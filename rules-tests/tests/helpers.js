'use strict';
/**
 * Shared setup for the nova-store Firestore rules tests.
 *
 * The rules under test are read from ../firestore.rules by default.
 * Set RULES_FILE to test a different ruleset (e.g. the proposed fix):
 *   RULES_FILE=proposed/firestore.rules npm test
 */
const fs = require('fs');
const path = require('path');
const { initializeTestEnvironment } = require('@firebase/rules-unit-testing');

const ROOT = path.resolve(__dirname, '..');
const RULES_FILE = process.env.RULES_FILE
  ? path.resolve(ROOT, process.env.RULES_FILE)
  : path.join(ROOT, 'firestore.rules');

const PROJECT_ID = 'demo-nova-store';

const ALICE = 'alice-uid';
const BOB = 'bob-uid';

// Data shapes mirror the app's real models (lib/features/...):
// prices are integer piasters (89900 = 899 EGP), cart docs are keyed by sku.
const PRODUCT_ID = 'runner-black';
const SKU = 'runner-black-42';
const UNIT_PRICE = 89900;

function productDoc(overrides = {}) {
  return {
    title: 'Runner Black',
    titleAr: 'رانر أسود',
    description: 'Everyday runner',
    categoryId: 'shoes',
    categoryName: 'Shoes',
    price: UNIT_PRICE,
    imageCover: 'runner.jpg',
    sizes: ['42'],
    colors: ['black'],
    variants: [{ sku: SKU, size: '42', color: 'black', colorHex: '#000000', stock: 10 }],
    isActive: true,
    ...overrides,
  };
}

function categoryDoc(overrides = {}) {
  return { name: 'Shoes', nameAr: 'أحذية', image: 'shoes.jpg', order: 1, ...overrides };
}

function userDoc(overrides = {}) {
  return { name: 'Alice', email: 'alice@example.com', phone: '', role: 'user', ...overrides };
}

function cartItemDoc(overrides = {}) {
  return {
    sku: SKU,
    productId: PRODUCT_ID,
    title: 'Runner Black',
    titleAr: 'رانر أسود',
    imageCover: 'runner.jpg',
    size: '42',
    color: 'black',
    colorHex: '#000000',
    unitPrice: UNIT_PRICE,
    quantity: 2,
    ...overrides,
  };
}

/**
 * Order shape the suite asserts (see README "Order contract").
 * The app has no orders feature yet, so this is the shape the rules must
 * defend: it is what a checkout screen would write.
 */
function orderDoc(userId, overrides = {}) {
  return {
    userId,
    items: [{ sku: SKU, productId: PRODUCT_ID, unitPrice: UNIT_PRICE, quantity: 2 }],
    total: UNIT_PRICE * 2,
    status: 'pending',
    createdAt: new Date('2026-12-29T10:00:00Z'),
    ...overrides,
  };
}

async function createEnv() {
  const rules = fs.readFileSync(RULES_FILE, 'utf8');
  return initializeTestEnvironment({ projectId: PROJECT_ID, firestore: { rules } });
}

module.exports = {
  RULES_FILE,
  PROJECT_ID,
  ALICE,
  BOB,
  PRODUCT_ID,
  SKU,
  UNIT_PRICE,
  productDoc,
  categoryDoc,
  userDoc,
  cartItemDoc,
  orderDoc,
  createEnv,
};
