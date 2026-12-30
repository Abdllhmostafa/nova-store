# nova-store rules tests

A runnable test suite for the Firestore security rules in `../firestore.rules`
(the rules the app currently ships). It runs against the Firestore emulator,
so it needs no Firebase project, no billing and no real data.

The suite asserts the behaviour the app **should** have. A red test means the
rules have a hole, not that the test is wrong.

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

`npm test` starts the Firestore emulator on port **8085** (see
`firebase.json`), runs the suite against `firestore.rules`, then shuts the
emulator down.

If port 8085 is busy on your machine, change it in `firebase.json` and in
nothing else:

```json
{ "emulators": { "firestore": { "port": 8085 } } }
```

To run the same suite against a different rules file, set `RULES_FILE`:

```bash
RULES_FILE=proposed/firestore.rules npm test
RULES_FILE=proposed/firestore.rules.function-only npm test
```

On Windows PowerShell: `$env:RULES_FILE="proposed/firestore.rules"; npm test`.

## Layout

```
rules-tests/
  package.json                        npm scripts + dev dependencies
  firebase.json                       emulator config for this folder
  firestore.rules                     copy of the app's current rules
  tests/helpers.js                    env setup + fixtures shaped like the app's models
  tests/catalogue.test.js             products, categories
  tests/users.test.js                 users/{uid} profile docs
  tests/cart-wishlist.test.js         users/{uid}/cart, users/{uid}/wishlist
  tests/orders.test.js                order ownership and lifecycle
  tests/orders-forgery.test.js        forged order payloads that must be rejected
  proposed/firestore.rules            fix, option A: harden the create rule
  proposed/firestore.rules.function-only  fix, option B: client writes no orders
  proposed/placeOrder.js              the callable function option B needs
```

## firebase.json

This folder ships its own `firebase.json`, so `npm test` works with no changes
to the app's root `firebase.json`. The root file currently has only a
`"flutter"` block and no `"firestore"` or `"emulators"` key, which is why the
emulator has nothing to load today.

If you would rather run the emulator from the repository root, merge this into
the root `firebase.json` (keep the existing `"flutter"` key):

```json
{
  "firestore": {
    "rules": "firestore.rules"
  },
  "emulators": {
    "firestore": {
      "port": 8085
    },
    "ui": {
      "enabled": false
    }
  }
}
```

Then `firebase emulators:start --only firestore` from the repo root, and run
`node --test --test-concurrency=1 tests/*.test.js` from `rules-tests/`.

## Order contract

The app has no checkout yet, so the suite pins the order shape a checkout
screen should write. Prices are integer piasters, matching
`CartItemEntity.unitPrice` (`89900` = 899 EGP).

```
orders/{orderId}
  userId:   string      must equal request.auth.uid
  items:    list<map>   [{ sku, productId, unitPrice, quantity }]
  total:    int         piasters, must equal sum(unitPrice * quantity)
  status:   string      'pending' on creation
  createdAt: timestamp  server timestamp
```

## Results against the current rules

42 tests: **36 pass, 6 fail**.

The 6 failures are all in `tests/orders-forgery.test.js`. Each one creates an
order with `userId` set to the caller, so the create rule
(`request.resource.data.userId == request.auth.uid`) lets it through:

| Forged order | Current rules |
| --- | --- |
| total does not match the items (1000 EGP of goods, total 1) | **allowed** |
| items reference a product id that does not exist | **allowed** |
| unitPrice tampered, total consistent with the tampered items | **allowed** |
| `status: 'paid'` on a new order | **allowed** |
| forged `createdAt` (2020 instead of server time) | **allowed** |
| injected extra fields (`discount`, `refunded`) | **allowed** |

Everything else passes: catalogue reads are public and writes are denied,
users can only touch their own profile and cannot change `role`, cart and
wishlist are private to their owner, and orders cannot be read, updated or
deleted by anyone but their owner.

## Proposed fix

Both options live in `proposed/` and are not applied to the app's rules.

**Option A (`proposed/firestore.rules`)** keeps client-side order creation and
adds: a field whitelist, `status == 'pending'`, `createdAt == request.time`,
`total` a positive int, and 1-20 items. Result: 39 pass, 3 fail. The three
remaining failures are the ones rules cannot express, because Firestore rules
have no way to sum a list or look up a document per list element: total
mismatch, missing products, tampered unit prices.

**Option B (`proposed/firestore.rules.function-only` + `proposed/placeOrder.js`)**
moves order creation into a callable Cloud Function that reads the cart and
the products, computes the total itself and writes the order with the Admin
SDK. The rules then deny every client write to `/orders`. Result: 41 pass,
1 fail. The single failure is `A creates an order with userId = A`, which is
expected: under option B the client is not allowed to create orders at all,
`placeOrder` does it. That test is the contract for option A.

Option B is the one that actually closes the money hole. Whichever you pick,
`total` must never come from the client.
