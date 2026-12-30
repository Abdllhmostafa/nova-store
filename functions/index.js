'use strict';

const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp, getApps } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

const ALLOWED_REQUEST_KEYS = new Set([
  'deliveryAddress',
  'phone',
  'paymentMethod',
  'expectedTotal',
  'requestId',
]);

const ERROR_CODES = Object.freeze({
  UNAUTHENTICATED: 'UNAUTHENTICATED',
  INVALID_ARGUMENT: 'INVALID_ARGUMENT',
  EMPTY_CART: 'EMPTY_CART',
  INVALID_CART_ITEM: 'INVALID_CART_ITEM',
  PRODUCT_UNAVAILABLE: 'PRODUCT_UNAVAILABLE',
  VARIANT_UNAVAILABLE: 'VARIANT_UNAVAILABLE',
  INVALID_PRICE: 'INVALID_PRICE',
  INSUFFICIENT_STOCK: 'INSUFFICIENT_STOCK',
  PRICE_CHANGED: 'PRICE_CHANGED',
});

/**
 * Validates the callable payload strictly.
 * The client may only send deliveryAddress, phone, and paymentMethod.
 * Any extra key (e.g. total, price, items, status) is rejected.
 */
function validatePlaceOrderInput(data) {
  if (!data || typeof data !== 'object' || Array.isArray(data)) {
    throw new HttpsError(
      'invalid-argument',
      'Request payload must be an object.',
      { code: ERROR_CODES.INVALID_ARGUMENT },
    );
  }

  const keys = Object.keys(data);
  const unexpectedKeys = keys.filter((key) => !ALLOWED_REQUEST_KEYS.has(key));
  if (unexpectedKeys.length > 0) {
    throw new HttpsError(
      'invalid-argument',
      `Unexpected fields: ${unexpectedKeys.join(', ')}.`,
      { code: ERROR_CODES.INVALID_ARGUMENT, unexpectedKeys },
    );
  }

  const deliveryAddress =
    typeof data.deliveryAddress === 'string' ? data.deliveryAddress.trim() : '';
  if (deliveryAddress.length < 5 || deliveryAddress.length > 500) {
    throw new HttpsError(
      'invalid-argument',
      'Delivery address must be 5 to 500 characters.',
      { code: ERROR_CODES.INVALID_ARGUMENT, field: 'deliveryAddress' },
    );
  }

  const phone = typeof data.phone === 'string' ? data.phone.trim() : '';
  const phoneDigits = phone.replace(/\D/g, '');
  if (
    !/^\+?[\d\s-]{8,20}$/.test(phone) ||
    phoneDigits.length < 8 ||
    phoneDigits.length > 15
  ) {
    throw new HttpsError(
      'invalid-argument',
      'Enter a phone number a courier can call.',
      { code: ERROR_CODES.INVALID_ARGUMENT, field: 'phone' },
    );
  }

  if (data.paymentMethod !== 'cod') {
    throw new HttpsError(
      'invalid-argument',
      'Only cash on delivery (cod) is supported.',
      { code: ERROR_CODES.INVALID_ARGUMENT, field: 'paymentMethod' },
    );
  }

  const expectedTotal = data.expectedTotal;
  if (
    expectedTotal !== undefined &&
    (!Number.isSafeInteger(expectedTotal) || expectedTotal < 0)
  ) {
    throw new HttpsError(
      'invalid-argument',
      'expectedTotal must be a non-negative integer.',
      { code: ERROR_CODES.INVALID_ARGUMENT, field: 'expectedTotal' },
    );
  }

  const requestId =
    typeof data.requestId === 'string' ? data.requestId.trim() : '';
  if (!/^[A-Za-z0-9_-]{8,64}$/.test(requestId)) {
    throw new HttpsError(
      'invalid-argument',
      'A requestId of 8 to 64 characters is required.',
      { code: ERROR_CODES.INVALID_ARGUMENT, field: 'requestId' },
    );
  }

  return {
    deliveryAddress,
    phone: phoneDigits,
    paymentMethod: 'cod',
    expectedTotal,
    requestId,
  };
}

/**
 * Core placeOrder logic, parameterized for unit testing.
 * Runs all reads, validations, total calculation, order creation,
 * variant stock decrements, and cart clearing inside one transaction.
 */
async function executePlaceOrder({
  auth,
  data,
  db,
  serverTimestamp = () => FieldValue.serverTimestamp(),
}) {
  const uid = auth && auth.uid;
  if (!uid) {
    throw new HttpsError('unauthenticated', 'Sign in first.', {
      code: ERROR_CODES.UNAUTHENTICATED,
    });
  }

  const { deliveryAddress, phone, paymentMethod, expectedTotal, requestId } =
    validatePlaceOrderInput(data);

  return db.runTransaction(async (tx) => {
    const orderRef = db.collection('orders').doc(requestId);

    // Idempotency: a retry after a lost response must return the original order,
    // not create a second one, and must not fail on the now-empty cart.
    const existingOrder = await tx.get(orderRef);
    if (existingOrder.exists) {
      const existing = existingOrder.data();
      return { orderId: orderRef.id, total: existing.total, duplicate: true };
    }

    const cartRef = db.collection('users').doc(uid).collection('cart');
    const cartSnap = await tx.get(cartRef);

    if (cartSnap.empty) {
      throw new HttpsError('failed-precondition', 'Your cart is empty.', {
        code: ERROR_CODES.EMPTY_CART,
      });
    }

    // Parse cart lines and collect unique product ids before issuing reads.
    const cartLines = [];
    const productIds = new Set();

    for (const cartDoc of cartSnap.docs) {
      const line = cartDoc.data() || {};
      const productId =
        typeof line.productId === 'string' ? line.productId.trim() : '';
      const sku =
        typeof line.sku === 'string' && line.sku.trim()
          ? line.sku.trim()
          : cartDoc.id;
      const quantity = line.quantity;

      if (!productId || !sku || !Number.isInteger(quantity) || quantity < 1) {
        throw new HttpsError(
          'failed-precondition',
          'Your cart contains an invalid item.',
          { code: ERROR_CODES.INVALID_CART_ITEM, sku },
        );
      }

      cartLines.push({ productId, sku, quantity, ref: cartDoc.ref });
      productIds.add(productId);
    }

    // Read every product inside the transaction for current price and stock.
    const productRefs = new Map();
    const products = new Map();

    for (const productId of productIds) {
      const ref = db.collection('products').doc(productId);
      productRefs.set(productId, ref);
      const snap = await tx.get(ref);
      products.set(productId, snap.exists ? snap.data() : null);
    }

    // Aggregate requested quantities per (productId, sku) in case of duplicates.
    const requestedByVariant = new Map();
    for (const line of cartLines) {
      const key = `${line.productId}::${line.sku}`;
      requestedByVariant.set(
        key,
        (requestedByVariant.get(key) || 0) + line.quantity,
      );
    }

    const itemsByVariant = new Map();
    let total = 0;

    // Validate all lines and compute total from authoritative product prices.
    for (const line of cartLines) {
      const product = products.get(line.productId);
      if (!product || product.isActive === false) {
        throw new HttpsError(
          'failed-precondition',
          'A product in your cart is no longer available.',
          { code: ERROR_CODES.PRODUCT_UNAVAILABLE, productId: line.productId },
        );
      }

      const unitPrice = product.price;
      if (!Number.isInteger(unitPrice) || unitPrice < 0) {
        throw new HttpsError(
          'failed-precondition',
          'A product in your cart has an invalid price.',
          { code: ERROR_CODES.INVALID_PRICE, productId: line.productId },
        );
      }

      if (!Array.isArray(product.variants) || product.variants.length === 0) {
        throw new HttpsError(
          'failed-precondition',
          'This product is not available for ordering yet.',
          { code: ERROR_CODES.PRODUCT_UNAVAILABLE, productId: line.productId },
        );
      }

      const variants = product.variants;
      const variant = variants.find((v) => v && v.sku === line.sku);
      if (!variant) {
        throw new HttpsError(
          'failed-precondition',
          'A selected variant in your cart is no longer available.',
          {
            code: ERROR_CODES.VARIANT_UNAVAILABLE,
            productId: line.productId,
            sku: line.sku,
          },
        );
      }

      const available = Number.isInteger(variant.stock) ? variant.stock : 0;
      const totalRequested = requestedByVariant.get(
        `${line.productId}::${line.sku}`,
      );
      if (available < totalRequested) {
        throw new HttpsError(
          'resource-exhausted',
          `Only ${available} left in stock for ${product.title || line.sku}.`,
          {
            code: ERROR_CODES.INSUFFICIENT_STOCK,
            productId: line.productId,
            sku: line.sku,
            available,
            requested: totalRequested,
          },
        );
      }

      const itemKey = `${line.productId}::${line.sku}`;
      const existingItem = itemsByVariant.get(itemKey);
      if (existingItem) {
        existingItem.quantity += line.quantity;
      } else {
        itemsByVariant.set(itemKey, {
          sku: line.sku,
          productId: line.productId,
          title: product.title || '',
          size: variant.size || '',
          color: variant.color || '',
          imageCover: product.imageCover || '',
          unitPrice,
          quantity: line.quantity,
        });
      }
      total += unitPrice * line.quantity;
    }

    const items = [...itemsByVariant.values()];

    if (!Number.isSafeInteger(total) || total < 0) {
      throw new HttpsError(
        'failed-precondition',
        'Computed order total is invalid.',
        { code: ERROR_CODES.INVALID_PRICE },
      );
    }

    if (Number.isSafeInteger(expectedTotal) && expectedTotal !== total) {
      throw new HttpsError(
        'failed-precondition',
        'Prices changed since you added these items.',
        {
          code: ERROR_CODES.PRICE_CHANGED,
          previousTotal: expectedTotal,
          total,
        },
      );
    }

    // Prepare updated variants arrays with decremented stock.
    const updatedProducts = new Map();
    for (const productId of productIds) {
      const product = products.get(productId);
      const variants = Array.isArray(product.variants) ? product.variants : [];
      const nextVariants = variants.map((variant) => {
        if (!variant || typeof variant !== 'object') return variant;
        const dec = requestedByVariant.get(`${productId}::${variant.sku}`);
        if (!dec) return variant;
        return {
          ...variant,
          stock: variant.stock - dec,
        };
      });
      updatedProducts.set(productId, nextVariants);
    }

    // Tally how many units of each product this order contains.
    const soldByProduct = new Map();
    for (const line of cartLines) {
      soldByProduct.set(
        line.productId,
        (soldByProduct.get(line.productId) || 0) + line.quantity,
      );
    }

    // Write the order, decrement stock, update product counters, and clear the cart atomically.
    tx.set(orderRef, {
      userId: uid,
      items,
      total,
      status: 'pending',
      paymentMethod,
      deliveryAddress,
      phone,
      createdAt: serverTimestamp(),
    });

    for (const [productId, nextVariants] of updatedProducts.entries()) {
      const product = products.get(productId);
      const nextQuantity = nextVariants.reduce(
        (sum, v) => sum + (v && Number.isInteger(v.stock) ? v.stock : 0),
        0,
      );
      tx.update(productRefs.get(productId), {
        variants: nextVariants,
        quantity: nextQuantity,
        sold:
          (Number.isInteger(product.sold) ? product.sold : 0) +
          (soldByProduct.get(productId) || 0),
      });
    }

    for (const line of cartLines) {
      tx.delete(line.ref);
    }

    return {
      orderId: orderRef.id,
      total,
    };
  });
}

function getDb() {
  if (getApps().length === 0) {
    initializeApp();
  }
  return getFirestore();
}

exports.placeOrder = onCall(async (request) => {
  return executePlaceOrder({
    auth: request.auth,
    data: request.data,
    db: getDb(),
  });
});

exports._internal = {
  ERROR_CODES,
  validatePlaceOrderInput,
  executePlaceOrder,
};
