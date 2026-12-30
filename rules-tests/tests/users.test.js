'use strict';
const { describe, it, before, after, beforeEach } = require('node:test');
const { assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const h = require('./helpers');

describe('users/{uid} profile documents', () => {
  let env;
  before(async () => { env = await h.createEnv(); });
  after(async () => { await env.cleanup(); });
  beforeEach(async () => {
    await env.clearFirestore();
    await env.withSecurityRulesDisabled(async (ctx) => {
      const db = ctx.firestore();
      await db.doc(`users/${h.ALICE}`).set(h.userDoc());
      await db.doc(`users/${h.BOB}`).set(h.userDoc({ name: 'Bob', email: 'bob@example.com' }));
    });
  });

  it('user A can read own profile', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertSucceeds(db.doc(`users/${h.ALICE}`).get());
  });

  it('user B cannot read A profile', async () => {
    const db = env.authenticatedContext(h.BOB).firestore();
    await assertFails(db.doc(`users/${h.ALICE}`).get());
  });

  it('anonymous cannot read a profile', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(db.doc(`users/${h.ALICE}`).get());
  });

  it('user A can create own profile without a role field', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await env.withSecurityRulesDisabled(async (ctx) => { await ctx.firestore().doc(`users/${h.ALICE}`).delete(); });
    const { role, ...noRole } = h.userDoc();
    await assertSucceeds(db.doc(`users/${h.ALICE}`).set(noRole));
  });

  it('user A can create own profile with role "user"', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await env.withSecurityRulesDisabled(async (ctx) => { await ctx.firestore().doc(`users/${h.ALICE}`).delete(); });
    await assertSucceeds(db.doc(`users/${h.ALICE}`).set(h.userDoc({ role: 'user' })));
  });

  it('user A cannot create own profile with role "admin"', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await env.withSecurityRulesDisabled(async (ctx) => { await ctx.firestore().doc(`users/${h.ALICE}`).delete(); });
    await assertFails(db.doc(`users/${h.ALICE}`).set(h.userDoc({ role: 'admin' })));
  });

  it('user A cannot create a profile at another user path', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await env.withSecurityRulesDisabled(async (ctx) => { await ctx.firestore().doc(`users/${h.BOB}`).delete(); });
    await assertFails(db.doc(`users/${h.BOB}`).set(h.userDoc()));
  });

  it('user A can update own profile while keeping role', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertSucceeds(db.doc(`users/${h.ALICE}`).update({ name: 'Alice M.', phone: '01000000000' }));
  });

  it('user A cannot promote self to admin', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc(`users/${h.ALICE}`).update({ role: 'admin' }));
  });

  it('user A cannot update B profile', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc(`users/${h.BOB}`).update({ name: 'Hacked' }));
  });

  it('user A cannot delete own profile', async () => {
    const db = env.authenticatedContext(h.ALICE).firestore();
    await assertFails(db.doc(`users/${h.ALICE}`).delete());
  });
});
