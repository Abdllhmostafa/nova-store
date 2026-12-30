'use strict';

const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const { _internal } = require('../index');
const { ERROR_CODES, executePlaceOrder } = _internal;

function createMockDb(initial = {}) {
  const store = new Map();
  for (const [path, data] of Object.entries(initial)) {
    store.set(path, structuredClone(data));
  }

  let autoIdCounter = 0;
  let transactionCount = 0;

  function makeDocRef(path) {
    return {
      path,
      id: path.split('/').pop(),
    };
  }

  function makeCollectionRef(path) {
    return {
      path,
      doc(id) {
        const docId = id || `order-${++autoIdCounter}`;
        return makeDocRef(`${path}/${docId}`);
      },
    };
  }

  const db = {
    store,
    getTransactionCount: () => transactionCount,
    collection(name) {
      const col = {
        path: name,
        doc(id) {
          const docId = id || `order-${++autoIdCounter}`;
          return {
            ...makeDocRef(`${name}/${docId}`),
            collection(subName) {
              return makeCollectionRef(`${name}/${docId}/${subName}`);
            },
          };
        },
      };
      return col;
    },
    async runTransaction(fn) {
      transactionCount += 1;
      const pendingOps = [];
      let sawWrite = false;

      const tx = {
        async get(ref) {
          assert.equal(
            sawWrite,
            false,
            'Firestore transactions require all reads before writes',
          );
          if (ref.path.endsWith('/cart')) {
            const prefix = `${ref.path}/`;
            const docs = [];
            for (const [key, value] of store.entries()) {
              if (key.startsWith(prefix) && !key.slice(prefix.length).includes('/')) {
                docs.push({
                  id: key.slice(prefix.length),
                  ref: makeDocRef(key),
                  data: () => structuredClone(value),
                });
              }
            }
            return { empty: docs.length === 0, docs };
          }

          const value = store.get(ref.path);
          return {
            exists: value !== undefined,
            id: ref.id,
            ref,
            data: () => (value === undefined ? undefined : structuredClone(value)),
          };
        },
        set(ref, data) {
          sawWrite = true;
          pendingOps.push(() => store.set(ref.path, structuredClone(data)));
        },
        update(ref, partial) {
          sawWrite = true;
          pendingOps.push(() => {
            const existing = store.get(ref.path);
            assert.ok(existing, `Document ${ref.path} must exist for update`);
            store.set(ref.path, { ...existing, ...structuredClone(partial) });
          });
        },
        delete(ref) {
          sawWrite = true;
          pendingOps.push(() => store.delete(ref.path));
        },
      };

      const result = await fn(tx);
      for (const op of pendingOps) op();
      return result;
    },
  };

  return db;
}

const VALID_INPUT = {
  deliveryAddress: '12 Tahrir Square, Cairo',
  phone: '01012345678',
  paymentMethod: 'cod',
  requestId: 'req_test_0001',
};

const FAKE_TIMESTAMP = { _sentinel: 'serverTimestamp' };

describe('placeOrder Cloud Function', () => {
  it('rejects unauthenticated callers', async () => {
    const db = createMockDb();
    await assert.rejects(
      () => executePlaceOrder({ auth: null, data: VALID_INPUT, db }),
      (err) => {
        assert.equal(err.code, 'unauthenticated');
        assert.equal(err.details.code, ERROR_CODES.UNAUTHENTICATED);
        return true;
      },
    );
    assert.equal(db.getTransactionCount(), 0);
  });

  it('rejects extra fields such as total sent by client', async () => {
    const db = createMockDb();
    await assert.rejects(
      () =>
        executePlaceOrder({
          auth: { uid: 'alice' },
          data: { ...VALID_INPUT, total: 100 },
          db,
        }),
      (err) => {
        assert.equal(err.code, 'invalid-argument');
        assert.deepEqual(err.details.unexpectedKeys, ['total']);
        return true;
      },
    );
  });

  it('rejects non-COD payment methods', async () => {
    const db = createMockDb();
    await assert.rejects(
      () =>
        executePlaceOrder({
          auth: { uid: 'alice' },
          data: { ...VALID_INPUT, paymentMethod: 'card' },
          db,
        }),
      (err) => {
        assert.equal(err.code, 'invalid-argument');
        assert.equal(err.details.field, 'paymentMethod');
        return true;
      },
    );
  });

  it('rejects empty cart with EMPTY_CART error code', async () => {
    const db = createMockDb();
    await assert.rejects(
      () => executePlaceOrder({ auth: { uid: 'alice' }, data: VALID_INPUT, db }),
      (err) => {
        assert.equal(err.code, 'failed-precondition');
        assert.equal(err.details.code, ERROR_CODES.EMPTY_CART);
        return true;
      },
    );
  });

  it('rejects insufficient stock with a distinct error code from empty cart', async () => {
    const db = createMockDb({
      'products/shirt-01': {
        title: 'Oxford Cotton Shirt',
        price: 89900,
        isActive: true,
        variants: [{ sku: 'shirt-01-M-white', stock: 1 }],
      },
      'users/alice/cart/shirt-01-M-white': {
        sku: 'shirt-01-M-white',
        productId: 'shirt-01',
        unitPrice: 89900,
        quantity: 2,
      },
    });

    await assert.rejects(
      () => executePlaceOrder({ auth: { uid: 'alice' }, data: VALID_INPUT, db }),
      (err) => {
        assert.equal(err.code, 'resource-exhausted');
        assert.equal(err.details.code, ERROR_CODES.INSUFFICIENT_STOCK);
        assert.notEqual(err.code, 'failed-precondition');
        assert.notEqual(err.details.code, ERROR_CODES.EMPTY_CART);
        assert.equal(err.details.available, 1);
        assert.equal(err.details.requested, 2);
        return true;
      },
    );

    // Ensure cart and stock were untouched on failure.
    assert.ok(db.store.has('users/alice/cart/shirt-01-M-white'));
    assert.equal(db.store.get('products/shirt-01').variants[0].stock, 1);
  });

  it('creates one order atomically, uses updated server prices, decrements stock, and clears cart', async () => {
    const db = createMockDb({
      'products/shirt-01': {
        title: 'Oxford Cotton Shirt',
        price: 95000, // updated in console after user added to cart
        isActive: true,
        quantity: 8,
        sold: 0,
        variants: [
          { sku: 'shirt-01-M-white', size: 'M', color: 'white', stock: 5 },
          { sku: 'shirt-01-L-white', size: 'L', color: 'white', stock: 3 },
        ],
      },
      'products/trouser-01': {
        title: 'Chino Trouser',
        price: 120000,
        isActive: true,
        quantity: 4,
        sold: 10,
        variants: [
          { sku: 'trouser-01-32-navy', size: '32', color: 'navy', stock: 4 },
        ],
      },
      'users/alice/cart/shirt-01-M-white': {
        sku: 'shirt-01-M-white',
        productId: 'shirt-01',
        unitPrice: 89900, // stale cart copy!
        quantity: 2,
      },
      'users/alice/cart/trouser-01-32-navy': {
        sku: 'trouser-01-32-navy',
        productId: 'trouser-01',
        unitPrice: 120000,
        quantity: 1,
      },
    });

    const result = await executePlaceOrder({
      auth: { uid: 'alice' },
      data: { ...VALID_INPUT, expectedTotal: 310000 },
      db,
      serverTimestamp: () => FAKE_TIMESTAMP,
    });

    // Single transaction used.
    assert.equal(db.getTransactionCount(), 1);

    // Server total uses NEW product price: 2 * 95000 + 1 * 120000 = 310000.
    assert.equal(result.total, 310000);
    assert.equal(result.orderId, VALID_INPUT.requestId);

    // Exactly one order written with exact required fields.
    const orderKeys = [...db.store.keys()].filter((k) => k.startsWith('orders/'));
    assert.equal(orderKeys.length, 1);

    const order = db.store.get(orderKeys[0]);
    assert.deepEqual(Object.keys(order).sort(), [
      'createdAt',
      'deliveryAddress',
      'items',
      'paymentMethod',
      'phone',
      'status',
      'total',
      'userId',
    ]);
    assert.equal(order.userId, 'alice');
    assert.equal(order.total, 310000);
    assert.equal(order.status, 'pending');
    assert.equal(order.paymentMethod, 'cod');
    assert.equal(order.deliveryAddress, VALID_INPUT.deliveryAddress);
    assert.equal(order.phone, VALID_INPUT.phone);
    assert.deepEqual(order.createdAt, FAKE_TIMESTAMP);

    // Each item snapshots product metadata plus sku, productId, unitPrice, quantity.
    assert.equal(order.items.length, 2);
    for (const item of order.items) {
      assert.deepEqual(Object.keys(item).sort(), [
        'color',
        'imageCover',
        'productId',
        'quantity',
        'size',
        'sku',
        'title',
        'unitPrice',
      ]);
    }
    const shirtItem = order.items.find((i) => i.sku === 'shirt-01-M-white');
    assert.equal(shirtItem.unitPrice, 95000);
    assert.equal(shirtItem.quantity, 2);
    assert.equal(shirtItem.title, 'Oxford Cotton Shirt');
    assert.equal(shirtItem.size, 'M');
    assert.equal(shirtItem.color, 'white');
    assert.equal(shirtItem.imageCover, '');

    // Stock decremented atomically; untouched variants remain intact.
    assert.equal(db.store.get('products/shirt-01').variants[0].stock, 3);
    assert.equal(db.store.get('products/shirt-01').variants[1].stock, 3);
    assert.equal(db.store.get('products/shirt-01').quantity, 6);
    assert.equal(db.store.get('products/shirt-01').sold, 2);
    assert.equal(db.store.get('products/trouser-01').variants[0].stock, 3);
    assert.equal(db.store.get('products/trouser-01').quantity, 3);
    assert.equal(db.store.get('products/trouser-01').sold, 11);

    // Cart is completely empty afterwards.
    const remainingCart = [...db.store.keys()].filter((k) =>
      k.startsWith('users/alice/cart/'),
    );
    assert.equal(remainingCart.length, 0);
  });

  it('initializes sold to ordered quantity when product has no sold field', async () => {
    const db = createMockDb({
      'products/jacket-01': {
        title: 'Denim Jacket',
        price: 150000,
        isActive: true,
        quantity: 2,
        variants: [{ sku: 'jacket-01-L-blue', size: 'L', color: 'blue', stock: 2 }],
      },
      'users/alice/cart/jacket-01-L-blue': {
        sku: 'jacket-01-L-blue',
        productId: 'jacket-01',
        unitPrice: 150000,
        quantity: 2,
      },
    });

    await executePlaceOrder({
      auth: { uid: 'alice' },
      data: VALID_INPUT,
      db,
      serverTimestamp: () => FAKE_TIMESTAMP,
    });

    const jacket = db.store.get('products/jacket-01');
    assert.equal(jacket.variants[0].stock, 0);
    assert.equal(jacket.quantity, 0);
    assert.equal(jacket.sold, 2);
    assert.equal(Number.isNaN(jacket.sold), false);
  });

  it('returns the existing order on retry with same requestId even after cart is empty', async () => {
    const db = createMockDb({
      'products/shirt-01': {
        title: 'Oxford Cotton Shirt',
        price: 89900,
        isActive: true,
        quantity: 5,
        sold: 0,
        variants: [{ sku: 'shirt-01-M-white', size: 'M', color: 'white', stock: 5 }],
      },
      'users/alice/cart/shirt-01-M-white': {
        sku: 'shirt-01-M-white',
        productId: 'shirt-01',
        unitPrice: 89900,
        quantity: 2,
      },
    });

    const first = await executePlaceOrder({
      auth: { uid: 'alice' },
      data: { ...VALID_INPUT, requestId: 'req_retry_0001' },
      db,
      serverTimestamp: () => FAKE_TIMESTAMP,
    });
    const second = await executePlaceOrder({
      auth: { uid: 'alice' },
      data: { ...VALID_INPUT, requestId: 'req_retry_0001' },
      db,
      serverTimestamp: () => FAKE_TIMESTAMP,
    });

    assert.equal(first.orderId, 'req_retry_0001');
    assert.equal(second.orderId, 'req_retry_0001');
    assert.equal(second.total, first.total);
    assert.equal(second.duplicate, true);
    assert.equal(
      [...db.store.keys()].filter((k) => k.startsWith('orders/')).length,
      1,
    );
    assert.equal(db.store.get('products/shirt-01').variants[0].stock, 3);
    assert.equal(db.store.get('products/shirt-01').quantity, 3);
    assert.equal(db.store.get('products/shirt-01').sold, 2);
  });

  it('rejects when expectedTotal does not match server total without writing anything', async () => {
    const db = createMockDb({
      'products/shirt-01': {
        title: 'Oxford Cotton Shirt',
        price: 95000,
        isActive: true,
        quantity: 5,
        sold: 0,
        variants: [{ sku: 'shirt-01-M-white', size: 'M', color: 'white', stock: 5 }],
      },
      'users/alice/cart/shirt-01-M-white': {
        sku: 'shirt-01-M-white',
        productId: 'shirt-01',
        unitPrice: 89900,
        quantity: 2,
      },
    });

    await assert.rejects(
      () =>
        executePlaceOrder({
          auth: { uid: 'alice' },
          data: {
            ...VALID_INPUT,
            requestId: 'req_price_0001',
            expectedTotal: 179800,
          },
          db,
        }),
      (err) => {
        assert.equal(err.code, 'failed-precondition');
        assert.equal(err.details.code, ERROR_CODES.PRICE_CHANGED);
        assert.equal(err.details.previousTotal, 179800);
        assert.equal(err.details.total, 190000);
        return true;
      },
    );

    assert.equal(
      [...db.store.keys()].filter((k) => k.startsWith('orders/')).length,
      0,
    );
    assert.equal(db.store.get('products/shirt-01').variants[0].stock, 5);
    assert.ok(db.store.has('users/alice/cart/shirt-01-M-white'));
  });

  it('succeeds when expectedTotal matches server total', async () => {
    const db = createMockDb({
      'products/shirt-01': {
        title: 'Oxford Cotton Shirt',
        price: 89900,
        isActive: true,
        quantity: 5,
        sold: 0,
        variants: [{ sku: 'shirt-01-M-white', size: 'M', color: 'white', stock: 5 }],
      },
      'users/alice/cart/shirt-01-M-white': {
        sku: 'shirt-01-M-white',
        productId: 'shirt-01',
        unitPrice: 89900,
        quantity: 2,
      },
    });

    const result = await executePlaceOrder({
      auth: { uid: 'alice' },
      data: {
        ...VALID_INPUT,
        requestId: 'req_match_0001',
        expectedTotal: 179800,
      },
      db,
      serverTimestamp: () => FAKE_TIMESTAMP,
    });

    assert.equal(result.orderId, 'req_match_0001');
    assert.equal(result.total, 179800);
  });

  it('rejects empty deliveryAddress', async () => {
    const db = createMockDb();
    await assert.rejects(
      () =>
        executePlaceOrder({
          auth: { uid: 'alice' },
          data: { ...VALID_INPUT, deliveryAddress: '   ' },
          db,
        }),
      (err) => {
        assert.equal(err.code, 'invalid-argument');
        assert.equal(err.details.field, 'deliveryAddress');
        return true;
      },
    );
  });

  it('rejects one-character deliveryAddress', async () => {
    const db = createMockDb();
    await assert.rejects(
      () =>
        executePlaceOrder({
          auth: { uid: 'alice' },
          data: { ...VALID_INPUT, deliveryAddress: 'a' },
          db,
        }),
      (err) => {
        assert.equal(err.code, 'invalid-argument');
        assert.equal(err.details.field, 'deliveryAddress');
        return true;
      },
    );
  });

  it('rejects non-numeric phone', async () => {
    const db = createMockDb();
    await assert.rejects(
      () =>
        executePlaceOrder({
          auth: { uid: 'alice' },
          data: { ...VALID_INPUT, phone: 'not-a-phone' },
          db,
        }),
      (err) => {
        assert.equal(err.code, 'invalid-argument');
        assert.equal(err.details.field, 'phone');
        return true;
      },
    );
  });

  it('rejects 16-digit phone', async () => {
    const db = createMockDb();
    await assert.rejects(
      () =>
        executePlaceOrder({
          auth: { uid: 'alice' },
          data: { ...VALID_INPUT, phone: '1234567890123456' },
          db,
        }),
      (err) => {
        assert.equal(err.code, 'invalid-argument');
        assert.equal(err.details.field, 'phone');
        return true;
      },
    );
  });

  it('merges duplicate cart lines for the same product and sku into one order item', async () => {
    const db = createMockDb({
      'products/shirt-01': {
        title: 'Oxford Cotton Shirt',
        price: 89900,
        isActive: true,
        quantity: 5,
        sold: 0,
        variants: [{ sku: 'shirt-01-M-white', size: 'M', color: 'white', stock: 5 }],
      },
      'users/alice/cart/line-a': {
        sku: 'shirt-01-M-white',
        productId: 'shirt-01',
        unitPrice: 89900,
        quantity: 2,
      },
      'users/alice/cart/line-b': {
        sku: 'shirt-01-M-white',
        productId: 'shirt-01',
        unitPrice: 89900,
        quantity: 2,
      },
    });

    const result = await executePlaceOrder({
      auth: { uid: 'alice' },
      data: {
        ...VALID_INPUT,
        phone: '+20 101-234-5678',
        requestId: 'req_merge_0001',
      },
      db,
      serverTimestamp: () => FAKE_TIMESTAMP,
    });

    const order = db.store.get('orders/req_merge_0001');
    assert.equal(order.phone, '201012345678');
    assert.equal(order.items.length, 1);
    assert.equal(order.items[0].quantity, 4);
    assert.equal(result.total, 89900 * 4);
    assert.equal(db.store.get('products/shirt-01').variants[0].stock, 1);
    assert.equal(db.store.get('products/shirt-01').quantity, 1);
    assert.equal(db.store.get('products/shirt-01').sold, 4);
  });

  it('rejects a product with no variants as not available for ordering yet', async () => {
    const db = createMockDb({
      'products/no-variant': {
        title: 'Draft Product',
        price: 50000,
        isActive: true,
        variants: [],
      },
      'users/alice/cart/no-variant': {
        sku: 'no-variant',
        productId: 'no-variant',
        unitPrice: 50000,
        quantity: 1,
      },
    });

    await assert.rejects(
      () =>
        executePlaceOrder({
          auth: { uid: 'alice' },
          data: { ...VALID_INPUT, requestId: 'req_novar_0001' },
          db,
        }),
      (err) => {
        assert.equal(err.code, 'failed-precondition');
        assert.equal(err.details.code, ERROR_CODES.PRODUCT_UNAVAILABLE);
        assert.equal(err.message, 'This product is not available for ordering yet.');
        return true;
      },
    );
  });

  it('rejects missing or inactive products', async () => {
    const db = createMockDb({
      'users/alice/cart/ghost-sku': {
        sku: 'ghost-sku',
        productId: 'ghost-product',
        unitPrice: 100,
        quantity: 1,
      },
    });

    await assert.rejects(
      () => executePlaceOrder({ auth: { uid: 'alice' }, data: VALID_INPUT, db }),
      (err) => {
        assert.equal(err.code, 'failed-precondition');
        assert.equal(err.details.code, ERROR_CODES.PRODUCT_UNAVAILABLE);
        return true;
      },
    );
  });
});
