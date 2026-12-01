# A store without a verified guide

Use this for any chain whose file is marked **unverified**, or that has no file. The weekly flow is the same; only the website work differs. Go slowly on the first run and write down what you learn.

## Browser and sign-in

Use a browser where the user can sign in (the built-in browser or Claude in Chrome; read that browser's skill first). Ask the user to sign in themselves (BankID or password) and wait. Never type credentials.

## Learn the site on the first run

Find and save to the store settings doc:

1. `storeUrl` — the signed-in shop root for the user's store or delivery area.
2. Cart URL, search URL pattern, product page URL pattern, order history URL.
3. How to add to cart and raise quantity: look for stable buttons (aria-labels, data attributes). Prefer clicking real buttons over private APIs. Space clicks about 1–1.5 s apart.
4. Whether the cart list is virtualized (scroll to the bottom before reading).
5. Delivery slot: where it shows and whether it is reserved for a limited time.
6. Minimum order and free-delivery threshold, and what counts toward it (ask the user). Save as `freeDeliveryThreshold` and `freeDeliveryRule`.
7. Scheduled or recurring deliveries: does the chain have them? If not, leave `recurring` empty and skip the recurring step.
8. Where offers are listed, and whether they can be filtered to products the household has bought before.
9. Order history format, to bootstrap `history` and `products` from recent orders.

## Write it back

When the run is done, offer the user a short summary of what worked (URLs, button labels, quirks) so it can be added to `references/stores/<chain>.md` in the skill's repository. Store the household-specific values (store id, region) only in their database, never in the skill.
