// seed.mjs — writes catalog.json into Firestore with the Admin SDK.
//
// The service-account key never lives in this folder, and never inside the repo.
// Keep it outside the Git working tree, for example ~/keys/nova-service-account.json,
// and point the Admin SDK at it:
//
//   export GOOGLE_APPLICATION_CREDENTIALS="$HOME/keys/nova-service-account.json"
//   node seed.mjs
//
// No variable set? The SDK falls back to Application Default Credentials
// (gcloud auth application-default login). A missing credential exits with a message.
//
// Local testing needs no key at all:
//   firebase emulators:start --only firestore
//   export FIRESTORE_EMULATOR_HOST=localhost:8080
//   node seed.mjs
//
// First run in a fresh folder:
//   npm init -y && npm i firebase-admin
//
// Re-running is safe: documents are written with merge, so ids stay stable.

import { readFileSync, existsSync, realpathSync } from 'node:fs';
import { homedir } from 'node:os';
import { resolve, relative, isAbsolute } from 'node:path';
import { initializeApp, cert, applicationDefault } from 'firebase-admin/app';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';

const emulator = process.env.FIRESTORE_EMULATOR_HOST;
const rawKeyPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;

function die(message) {
  console.error(`\nseed.mjs stopped.\n${message}\n`);
  process.exit(1);
}

function expand(path) {
  return path.startsWith('~') ? resolve(homedir(), path.slice(1)) : resolve(path);
}

function insideRepo(path) {
  const repo = realpathSync(process.cwd());
  const target = existsSync(path) ? realpathSync(path) : resolve(path);
  const rel = relative(repo, target);
  return rel === '' || (!rel.startsWith('..') && !isAbsolute(rel));
}

function initApp() {
  if (emulator) {
    console.log(`Firestore emulator at ${emulator}`);
    initializeApp({ projectId: process.env.GCLOUD_PROJECT || 'nova-store-dev' });
    return;
  }

  if (rawKeyPath) {
    const keyPath = expand(rawKeyPath);
    if (!existsSync(keyPath)) {
      die(`GOOGLE_APPLICATION_CREDENTIALS points to ${keyPath}, and no file is there.
Download the key from Firebase Console (Project settings, Service accounts, Generate new private key)
and save it OUTSIDE the repo, for example ~/keys/nova-service-account.json.`);
    }
    if (insideRepo(keyPath)) {
      die(`The key at ${keyPath} sits inside the repo working tree.
A public repo plus one careless git add leaks the whole project.
Move it outside the repo, for example ~/keys/nova-service-account.json, and set
GOOGLE_APPLICATION_CREDENTIALS to that path.`);
    }
    initializeApp({
      credential: cert(JSON.parse(readFileSync(keyPath, 'utf8'))),
    });
    return;
  }

  console.log('No GOOGLE_APPLICATION_CREDENTIALS set, using Application Default Credentials.');
  initializeApp({ credential: applicationDefault() });
}

initApp();
const db = getFirestore();

const { categories, products } = JSON.parse(readFileSync('./catalog.json', 'utf8'));

// Firestore allows 500 writes per batch; 450 leaves headroom.
async function writeAll(collection, docs) {
  let batch = db.batch();
  let pending = 0;
  let written = 0;

  for (const doc of docs) {
    const { id, ...data } = doc;
    if (data.createdAt) {
      data.createdAt = Timestamp.fromDate(new Date(data.createdAt));
    }
    batch.set(db.collection(collection).doc(id), data, { merge: true });
    pending += 1;
    written += 1;
    if (pending === 450) {
      await batch.commit();
      batch = db.batch();
      pending = 0;
    }
  }
  if (pending) await batch.commit();
  console.log(`${collection}: ${written} documents written`);
}

try {
  await writeAll('categories', categories);
  await writeAll('products', products);
  console.log('done');
} catch (error) {
  const message = String(error && error.message ? error.message : error);
  if (/credential|ADC|Could not load|UNAUTHENTICATED|PERMISSION_DENIED|default credentials/i.test(message)) {
    die(`Firestore rejected the connection: ${message}

Set the key path to a file outside the repo and run again:
  export GOOGLE_APPLICATION_CREDENTIALS="$HOME/keys/nova-service-account.json"
  node seed.mjs

Or test locally against the emulator with no key:
  firebase emulators:start --only firestore
  export FIRESTORE_EMULATOR_HOST=localhost:8080`);
  }
  throw error;
}
