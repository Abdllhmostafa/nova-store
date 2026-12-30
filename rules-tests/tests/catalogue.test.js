'use strict';
const { describe, it, before, after, beforeEach } = require('node:test');
const { assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const h = require('./helpers');

describe('catalogue: products and categories', () => {
  let env;
  before(async () => { env = await h.createEnv(); });
  after(async () => { await env.cleanup(); });
  beforeEach(async () => {
    await env.clearFirestore();
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await db.doc(`products/${h.PRODUCT_ID}`).set(h.productDoc());
      await db.doc('categories/shoes').set(h.categoryDoc());
    });
  });

  it('anonymous can read products', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertSucceeds(db.doc(`products/${h.PRODUCT_ID}`).get());
    await assertSucceeds(db.collection('products').get());
  });

  it('anonymous can read categories', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertSucceeds(db.doc('categories/shoes').get());
    await assertSucceeds(db.collection('categories').get());
  });

  it('signed-in user cannot create a product', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc('products/new-product').set(h.productDoc()));
  });

  it('signed-in user cannot update a product price', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc(`products/${h.PRODUCT_ID}`).update({ price: 1 }));
  });

  it('signed-in user cannot delete a product', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc(`products/${h.PRODUCT_ID}`).delete());
  });

  it('anonymous cannot write a product', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(db.doc('products/new-product').set(h.productDoc()));
  });

  it('signed-in user cannot write a category', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc('categories/new-cat').set(h.categoryDoc()));
    await assertFails(db.doc('categories/shoes').update({ name: 'Hacked' }));
    await assertFails(db.doc('categories/shoes').delete());
  });
});
