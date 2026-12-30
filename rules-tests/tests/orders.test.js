'use strict';
const { describe, it, before, after, beforeEach } = require('node:test');
const { assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { serverTimestamp } = require('firebase/firestore');
const h = require('./helpers');

/** A legitimate order as the checkout screen should write it. */
function legitOrder(userId) {
  const { createdAt, ...rest } = h.orderDoc(userId);
  return { ...rest, createdAt: serverTimestamp() };
}

describe('orders/{orderId}: ownership', () => {
  let env;
  before(async () => { env = await h.createEnv(); });
  after(async () => { await env.cleanup(); });
  beforeEach(async () => {
    await env.clearFirestore();
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await db.doc(`users/${h.ALICE}`).set(h.userDoc());
      await db.doc(`users/${h.BOB}`).set(h.userDoc({ name: 'Bob', email: 'bob@example.com' }));
      await db.doc('orders/order-alice').set(h.orderDoc(h.ALICE));
      await db.doc('orders/order-bob').set(h.orderDoc(h.BOB));
    });
  });

  // Expected failure by design: clients cannot create orders. The placeOrder
  // callable creates them with the Admin SDK, which bypasses these rules.
  // This test is the contract for the client-side create option we rejected.
  it('A creates an order with userId = A', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertSucceeds(db.doc('orders/order-new').set(legitOrder(h.ALICE)));
  });

  it('A cannot create an order with userId = B', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc('orders/order-new').set(legitOrder(h.BOB)));
  });

  it('anonymous cannot create an order', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(db.doc('orders/order-new').set(legitOrder(h.ALICE)));
  });

  it('A reads own order', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertSucceeds(db.doc('orders/order-alice').get());
  });

  it('A can list own orders with a userId query', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertSucceeds(db.collection('orders').where('userId', '==', h.ALICE).get());
  });

  it('A cannot read B order', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc('orders/order-bob').get());
  });

  it('A cannot list every order in the collection', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.collection('orders').get());
  });

  it('anonymous cannot read an order', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(db.doc('orders/order-alice').get());
  });

  it('A cannot update own order', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc('orders/order-alice').update({ total: 1 }));
  });

  it('A cannot delete own order', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc('orders/order-alice').delete());
  });
});
