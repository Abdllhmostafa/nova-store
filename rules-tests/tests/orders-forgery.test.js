'use strict';
/**
 * These tests describe orders the app must REJECT.
 * Every one of them currently SUCCEEDS against firestore.rules, because the
 * create rule only checks request.resource.data.userId == request.auth.uid.
 * A failing test here is the finding: the client can write any order payload
 * it likes as long as it stamps its own uid on it.
 */
const { describe, it, before, after, beforeEach } = require('node:test');
const { assertFails } = require('@firebase/rules-unit-testing');
const { serverTimestamp } = require('firebase/firestore');
const h = require('./helpers');

const EXPECTED_TOTAL = h.UNIT_PRICE * 2; // 2 x 899 EGP in piasters

describe('orders/{orderId}: forged payloads must be denied', () => {
  let env;
  before(async () => { env = await h.createEnv(); });
  after(async () => { await env.cleanup(); });
  beforeEach(async () => {
    await env.clearFirestore();
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await db.doc(`users/${h.ALICE}`).set(h.userDoc());
      await db.doc(`products/${h.PRODUCT_ID}`).set(h.productDoc());
    });
  });

  it('A cannot create an order whose total does not match its items (1000 EGP of goods, total 1)', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(
      db.doc('orders/forged-total').set({
        userId: h.ALICE,
        items: [{ sku: h.SKU, productId: h.PRODUCT_ID, unitPrice: h.UNIT_PRICE, quantity: 2 }],
        total: 1,
        status: 'pending',
        createdAt: serverTimestamp(),
      }),
    );
  });

  it('A cannot create an order whose items reference a product that does not exist', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(
      db.doc('orders/ghost-product').set({
        userId: h.ALICE,
        items: [{ sku: 'ghost-sku', productId: 'ghost-product', unitPrice: 100, quantity: 1 }],
        total: 100,
        status: 'pending',
        createdAt: serverTimestamp(),
      }),
    );
  });

  it('A cannot create an order with a tampered unitPrice (total consistent with the tampered items)', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(
      db.doc('orders/tampered-price').set({
        userId: h.ALICE,
        items: [{ sku: h.SKU, productId: h.PRODUCT_ID, unitPrice: 1, quantity: 2 }],
        total: 2,
        status: 'pending',
        createdAt: serverTimestamp(),
      }),
    );
  });

  it('A cannot create an order that marks itself paid', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(
      db.doc('orders/self-paid').set({
        userId: h.ALICE,
        items: [{ sku: h.SKU, productId: h.PRODUCT_ID, unitPrice: h.UNIT_PRICE, quantity: 2 }],
        total: EXPECTED_TOTAL,
        status: 'paid',
        createdAt: serverTimestamp(),
      }),
    );
  });

  it('A cannot create an order with a forged createdAt timestamp', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(
      db.doc('orders/forged-date').set({
        userId: h.ALICE,
        items: [{ sku: h.SKU, productId: h.PRODUCT_ID, unitPrice: h.UNIT_PRICE, quantity: 2 }],
        total: EXPECTED_TOTAL,
        status: 'pending',
        createdAt: new Date('2020-01-01T00:00:00Z'),
      }),
    );
  });

  it('A cannot create an order with an injected extra field', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(
      db.doc('orders/extra-field').set({
        userId: h.ALICE,
        items: [{ sku: h.SKU, productId: h.PRODUCT_ID, unitPrice: h.UNIT_PRICE, quantity: 2 }],
        total: EXPECTED_TOTAL,
        status: 'pending',
        createdAt: serverTimestamp(),
        discount: 50000,
        refunded: true,
      }),
    );
  });
});
