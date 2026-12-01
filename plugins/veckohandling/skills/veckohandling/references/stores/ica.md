# ICA Handla (handlaprivatkund.ica.se)

Status: **verified** in weekly use since October 2026.

## Browser and sign-in

Use a browser where the user can sign in (the built-in browser or Claude in Chrome; read that browser's skill first). Open `storeUrl`. If not signed in, ask the user to sign in with BankID and wait. Never try to handle the login.

## URLs

- Store root (`storeUrl`): `https://handlaprivatkund.ica.se/stores/<storeId>`. Do **not** use handla.ica.se; it shows a generic, signed-out example shop.
- Orders: `<root>/orders`; each at `<root>/orders/<id>/details`.
- Cart: `<root>/basket`. Scheduled items (Favoriter → Schemalägg): `<root>/regulars`. Offers: `<root>/promotions`.
- Search: `<root>/search?q=<exact product name>`. Product pages: `<root>/products/<slug>/<id>`.
- ICA's own "Köpt" date on Schemalägg is the order date, one day before delivery; don't use it.

## Setup values to discover

- `storeUrl`: after sign-in the shop redirects to `/stores/<id>`; save the root.
- `regionId`: open `<root>/promotions` and read it from the `product-listing-pages/v1/pages/promotions` request in the network log. Save it in `settings/ica`.
- `freeDeliveryThreshold`: shown in the cart or checkout. Ask the user what counts toward it and save that as `freeDeliveryRule`.

## Recurring items

ICA has scheduled deliveries (Schemalägg), so the `recurring` collection applies. Import it during setup from `<root>/regulars` (name, quantity, frequency). Scheduled items are already in the cart when a new order starts.

Raising the cart quantity of a scheduled product does **not** change its Schemalägg quantity (verified 6 Oct 2026). Never edit anything on the Schemalägg tab.

## Filling the cart

- **Check the start page first:** it shows the booked delivery slot and how long it is reserved (typically 60 minutes, e.g. "släpps kl. 07:46"). Tell the user the deadline right away and repeat it in later updates.
- Read `<root>/basket` first to see which scheduled items this delivery contains. The cart list is virtualized: scroll to the bottom before reading. Trust the page's totals over the cart API, which lags and excludes fees. The page's "Totalt" includes fees; check the free-delivery rule for what counts.
- Adding works through buttons whose aria-labels are exactly `Lägg till <product name> i varukorg` and `Öka antalet av <product name> i varukorgen`; a small page script that clicks them (about 1.3 s between clicks) is reliable.
- Sold out shows "Slut i lager" with no add button. Some items (e.g. kvarg) disappear from search entirely when out of stock.

## Offers for top-ups

Fetch from the page (same origin): `<root>/api/product-listing-pages/v1/pages/promotions?includeAdditionalPageInfo=false&maxPageSize=300&maxProductsToDecorate=300&regionId=<regionId>`, follow `metadata.nextPageToken`, and filter `productGroups[].decoratedProducts` on `favorite` and `available`. Weighed items (fruit, vegetables, cheese) can come in a little lower at picking, so leave a margin.

## Order history

Order detail pages list items as `<qty>х <name>` lines (note: Cyrillic х) under "Produkter" and "Godkända ersättningsvaror"; skip "Saknades" and "Avvisade ersättningsvaror". During setup, read the last 6–8 orders to bootstrap `history` for extras and staples and to pre-fill `products`.
