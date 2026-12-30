'use strict';
const { describe, it, before, after, beforeEach } = require('node:test');
const { assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const h = require('./helpers');

describe('users/{uid}/cart and users/{uid}/wishlist', () => {
  let env;
  before(async () => { env = await h.createEnv(); });
  after(async () => { await env.cleanup(); });
  beforeEach(async () => {
    await env.clearFirestore();
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await db.doc(`users/${h.ALICE}`).set(h.userDoc());
      await db.doc(`users/${h.BOB}`).set(h.userDoc({ name: 'Bob', email: 'bob@example.com' }));
      await db.doc(`users/${h.ALICE}/cart/${h.SKU}`).set(h.cartItemDoc());
      await db.doc(`users/${h.ALICE}/wishlist/${h.PRODUCT_ID}`).set({ productId: h.PRODUCT_ID, addedAt: new Date('2026-12-29T10:00:00Z') });
    });
  });

  it('A reads own cart', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertSucceeds(db.doc(`users/${h.ALICE}/cart/${h.SKU}`).get());
    await assertSucceeds(db.collection(`users/${h.ALICE}/cart`).get());
  });

  it('A writes own cart (add, update quantity, delete)', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertSucceeds(db.doc(`users/${h.ALICE}/cart/other-sku`).set(h.cartItemDoc({ sku: 'other-sku' })));
    await assertSucceeds(db.doc(`users/${h.ALICE}/cart/${h.SKU}`).update({ quantity: 3 }));
    await assertSucceeds(db.doc(`users/${h.ALICE}/cart/${h.SKU}`).delete());
  });

  it('B cannot read A cart', async () => {
    const db = env.authenticatedContext(h.BOB).firestore();
    await assertFails(db.doc(`users/${h.ALICE}/cart/${h.SKU}`).get());
    await assertFails(db.collection(`users/${h.ALICE}/cart`).get());
  });

  it('B cannot write A cart', async () => {
    const db = env.authenticatedContext(h.BOB).firestore();
    await assertFails(db.doc(`users/${h.ALICE}/cart/${h.SKU}`).set(h.cartItemDoc({ quantity: 99 })));
    await assertFails(db.doc(`users/${h.ALICE}/cart/${h.SKU}`).delete());
  });

  it('anonymous cannot read a cart', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(db.doc(`users/${h.ALICE}/cart/${h.SKU}`).get());
  });

  it('A reads own wishlist and can add to it', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertSucceeds(db.doc(`users/${h.ALICE}/wishlist/${h.PRODUCT_ID}`).get());
    await assertSucceeds(db.doc(`users/${h.ALICE}/wishlist/second-product`).set({ productId: 'second-product' }));
  });

  it('B cannot read or write A wishlist', async () => {
    const db = env.authenticatedContext(h.BOB).firestore();
    await assertFails(db.doc(`users/${h.ALICE}/wishlist/${h.PRODUCT_ID}`).get());
    await assertFails(db.doc(`users/${h.ALICE}/wishlist/${h.PRODUCT_ID}`).delete());
    await assertFails(db.doc(`users/${h.ALICE}/wishlist/evil`).set({ productId: 'evil' }));
  });

  it('anonymous cannot read a wishlist', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(db.doc(`users/${h.ALICE}/wishlist/${h.PRODUCT_ID}`).get());
  });
});
