# nova-store rules tests

A runnable test suite for the shipped Firestore security rules in
`../firestore.rules`. It runs against the Firestore emulator, so it needs no
Firebase project, no billing and no real data.

Before running the suite, the `pretest` script copies `../firestore.rules` into
this folder as a gitignored file so the emulator always evaluates the exact
ruleset deployed by the app.

## What you need

- Node.js 18 or newer (tested on Node 22)
- Java 11 or newer on your `PATH` (the Firestore emulator is a JAR)
- Nothing else. `npm install` pulls `firebase-tools`, `firebase` and
  `@firebase/rules-unit-testing` locally; there are no global installs.

## Run it

```bash
cd rules-tests
npm install
npm test
```

`npm test` copies `../firestore.rules` into `rules-tests/firestore.rules`,
starts the Firestore emulator on port **8085** (see `firebase.json`), runs the
suite against it, then shuts the emulator down.

If port 8085 is busy on your machine, change it in `firebase.json` and in
nothing else:

```json
{ "emulators": { "firestore": { "port": 8085 } } }
```

To run the same suite against a different rules file, set `RULES_FILE`:

```bash
RULES_FILE=/path/to/firestore.rules npm test
```

On Windows PowerShell: `$env:RULES_FILE="../firestore.rules"; npm test`.

## Layout

```
rules-tests/
  package.json               npm scripts (with pretest sync) + dev dependencies
  firebase.json              emulator config for this folder
  tests/helpers.js           env setup + fixtures shaped like the app's models
  tests/catalogue.test.js    products, categories
  tests/users.test.js        users/{uid} profile docs
  tests/cart-wishlist.test.js users/{uid}/cart, users/{uid}/wishlist
  tests/orders.test.js       order ownership and lifecycle
  tests/orders-forgery.test.js forged order payloads that must be rejected
```

## firebase.json

This folder ships its own `firebase.json` with emulator port `8085`, so
`npm test` works standalone inside `rules-tests/`. The repository root
`firebase.json` configures `firestore.rules`, `firestore.indexes.json`, and
`functions/`.

To run the emulator from the repository root instead, run
`firebase emulators:start --only firestore` from the root (adding an `emulators`
block if you want a fixed port) and execute
`node --test --test-concurrency=1 tests/*.test.js` from `rules-tests/`.

## Order contract

Orders are created exclusively by the `placeOrder` callable Cloud Function in
`functions/index.js` using the Admin SDK. Clients can only read their own
orders and cannot create, update, or delete any document under `/orders`.

Prices are integer piasters, matching `CartItemEntity.unitPrice` (`89900` =
899 EGP). `total` is computed strictly server-side from product documents read
inside the transaction; the client never sends `total` to charge.

```
orders/{orderId}
  userId:          string      must equal caller uid
  items:           list<map>   [{ sku, productId, title, size, color, imageCover, unitPrice, quantity }]
  total:           int         piasters, computed server-side as sum(unitPrice * quantity)
  status:          string      'pending' on creation
  paymentMethod:   string      'cod'
  deliveryAddress: string      validated delivery address
  phone:           string      validated phone number
  createdAt:       timestamp   server timestamp
```

## Results against the shipped rules

**42 tests: 41 pass, 1 fail.**

All 6 forgery tests in `tests/orders-forgery.test.js` pass (denied), catalogue
reads are public and writes are denied, users can only touch their own profile
and cannot change `role`, cart and wishlist are private to their owner, and
orders cannot be read, updated, or deleted by anyone but their owner.

The single failing test is `A creates an order with userId = A` in
`tests/orders.test.js`. That failure is **expected by design**: under the
server-side policy, clients cannot create orders directly at all.

## Why server-only order writes

Firestore rules cannot sum a list or look up a document per list element, so no
rule can prove that an order's total matches its items or that its product ids
and prices are authentic. Moving order creation into the `placeOrder` callable
in `functions/index.js` closes that gap completely by reading authoritative
product docs inside a single transaction and setting `allow write: if false` on
`/orders/{orderId}`.
