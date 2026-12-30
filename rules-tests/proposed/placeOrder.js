/**
 * PROPOSED fix, option B: a callable Cloud Function that creates orders
 * server-side. Deploy it next to proposed/firestore.rules.function-only,
 * which denies every client write to /orders.
 *
 * Why a function and not just rules: Firestore rules cannot sum a list or
 * look up a document per list element, so no rule can prove that an order's
 * total matches its items or that its product ids exist. Only server code can.
 *
 * The client sends nothing but the shipping address. Prices, totals and
 * availability all come from the products collection.
 *
 * functions/index.js
 */
const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

initializeApp();
const db = getFirestore();

exports.placeOrder = onCall(async (request) => {
  const uid = request.auth && request.auth.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Sign in first.');

  const shippingAddress = request.data && request.data.shippingAddress;
  if (!shippingAddress || typeof shippingAddress !== 'object') {
    throw new HttpsError('invalid-argument', 'shippingAddress is required.');
  }

  const cartSnap = await db.collection('users').doc(uid).collection('cart').get();
  if (cartSnap.empty) throw new HttpsError('failed-precondition', 'Your cart is empty.');

  const items = [];
  let total = 0;
  const products = new Map();

  for (const cartDoc of cartSnap.docs) {
    const line = cartDoc.data();
    const quantity = Math.trunc(Number(line.quantity) || 0);
    const productId = line.productId;
    if (!productId || quantity < 1) {
      throw new HttpsError('failed-precondition', 'Your cart has an invalid line.');
    }

    if (!products.has(productId)) {
      const snap = await db.collection('products').doc(productId).get();
      products.set(productId, snap.exists ? snap.data() : null);
    }
    const product = products.get(productId);
    if (!product || product.isActive === false) {
      throw new HttpsError('failed-precondition', 'A product in your cart is no longer available.');
    }

    const variant = (product.variants || []).find((v) => v.sku === line.sku);
    if (!variant) {
      throw new HttpsError('failed-precondition', 'A size or colour in your cart is no longer available.');
    }
    if ((variant.stock || 0) < quantity) {
      throw new HttpsError('failed-precondition', `Only ${variant.stock || 0} left in stock.`);
    }

    const unitPrice = product.price; // server price, never the cart's
    items.push({
      sku: line.sku,
      productId,
      title: product.title,
      size: variant.size,
      color: variant.color,
      unitPrice,
      quantity,
    });
    total += unitPrice * quantity;
  }

  const orderRef = db.collection('orders').doc();
  const batch = db.batch();
  batch.set(orderRef, {
    userId: uid,
    items,
    total,
    status: 'pending',
    createdAt: FieldValue.serverTimestamp(),
    shippingAddress,
  });
  for (const doc of cartSnap.docs) batch.delete(doc.ref);
  await batch.commit();

  return { orderId: orderRef.id, total };
});
