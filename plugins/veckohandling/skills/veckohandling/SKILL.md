---
name: veckohandling
description: "Turn a photo of the weekly meal note (or a typed meal list) into a filled online grocery cart at ICA, Willys, Coop, Mathem or another Swedish chain, using a saved recipe database that learns recipes, products, staples and extra items. Use for 'veckohandling', 'gör beställningen', a photo of a meal or shopping list, or setting up grocery ordering."
---

# Veckohandling

Turns the household's weekly meal note into a filled cart at the user's grocery store. The user signs in and pays. Claude never handles a login and never places the order.

Talk to the user in their language (Swedish by default). Use the names and wording stored in their household profile.

## Files in this skill

- `references/setup.md`: first run for a new household (creates the database page and the profile). Read it when no household database is found.
- `references/data-model.md`: collections and fields. Read it before the first database read or write in a session.
- `references/note-reading.md`: how to read the note, driven by the profile's `noteConventions`.
- `references/stores/<chain>.md`: how to work that chain's website. Read the one for `settings/household.chain`. If none exists, use `references/stores/_new-store.md`.
- `assets/veckohandlingen.html`: the database page template that setup publishes.

## Find the household

1. Look for the household's database: an artifact named **Veckohandlingen** (or the name in the user's memory) whose page declares a database. Use the Artifact tool's list action, filtering by that name.
2. Read `settings/household`. If it is missing but `settings/ica` exists, this is a database from before the generic version: treat it as `chain: "ica"`, `storeSettings: "ica"` and apply the defaults in `data-model.md`. Do not rewrite the user's data to the new shape unless they ask.
3. Read `settings/<storeSettings>` (store URL, delivery day, thresholds, `skipRules`, free-text rules).
4. No database found → run `references/setup.md`.

**The profile overrides this file.** Every number and convention below has a profile field. Where the profile has a free-text rule (`rules[]`, `freeDeliveryRule`, `skipRules[].note`), follow it word for word, even when it is stricter than this file.

If no photo or list is attached, check `weeks` for the current ISO week: if a `draft` exists, continue from it instead of asking for a photo.

## Weekly flow

1. **Read the note** following `note-reading.md`. Show the full reading back in one message and ask about anything illegible before going on.
2. **Match recipes.** Compare each meal to shop for against `recipes` names and `aliases` (case-insensitive, ignore punctuation). `confirmed` → use as is. `draft` → mention it is still a draft.
3. **New recipes.** For unknown meals to shop for, draft a likely ingredient list for `household.servings` portions from common home cooking in the household's language and show it for correction; fixing a draft is faster than typing one. Save as `status: "draft"` (or `confirmed` if approved in chat), adding the note's spelling to `aliases`. Unknown meals already stocked can wait until they come up for shopping. Recipes can also be edited on the database page.
4. **Create the week.** Write `weeks/<ISO week>` with the meals, the note position marker (`notchAfter`) and extras. Upsert each extra into `extras` (no history change yet), except extras that match a `recurring` item: those get no `extras` doc.
5. **Merge.** Sum ingredients of meals without `have` by `item` + `unit`, scaling by `(meal.servings or week.servings) / recipe.servings`, and add every `buy` item from `have` meals. Drop staples, but list them once and ask "anything running low?".
6. **Apply skip rules.** For each `skipRules` entry still in force (no `until`, or delivery date ≤ `until`; or `deliveryDate` equals this delivery), drop matching items from recipes and extras. If `removeFromCartIfScheduled`, remove them from the cart when the store's scheduled delivery added them, without touching the store's schedule itself. Mention each skip once in the summary. Ignore expired rules.
7. **Apply recurring items** (only if the chain has scheduled deliveries; see the store file). Match merged lines and extras against `recurring` by `name` and `aliases`.
   - First work out whether the item is in **this** delivery: weekly items always are; for longer intervals compare `lastBought` + interval with the delivery date, and confirm against the cart, which already holds the scheduled items. The cart wins.
   - Recipe ingredient, `mode: "add"` (used up, e.g. tomat): buy the full recipe need **on top of** the recurring amount, without asking.
   - Extra on the note, `mode: "add"`: ask whether to buy extra on top or whether it was written by mistake. Group all such questions into one message; ask how many when the note doesn't say.
   - Extra on the note, `mode: "covers"` (lasts longer, e.g. kakao): if it is in this delivery, skip it without asking and list it in the overlap summary so the user can override. Otherwise buy as normal.
   - Recipe ingredient, `mode: "covers"`: if it is in this delivery, buy nothing extra.
   - Unclear mode: ask once, then save the answer. Rule of thumb: fresh produce, dairy, bread and meat are `add`; oils, spices, sauces, condiments and dry goods are `covers`.
   Summarize recurring overlaps in one short list before filling the cart.
8. **Suggest what might be out.** For every extra and staple with ≥ `suggest.minPurchases` dates in `history`, take the average gap between purchases. If days since the last purchase (counted to the delivery date) ≥ `suggest.dueRatio` × that gap and it isn't already on the list, suggest it ("Pepsi Max brukar köpas var 7:e dag, senast 30 sep — ska den med?"). Weight items with ≥ `suggest.preferPurchases` purchases higher; don't flood the user with low-evidence items. Always include every `standingItems` entry at its quantity without asking (out-of-stock handling is in its `ifMissing`). Ask what else is needed and save each new answer to `extras` and the week. If an item has been bought at a steady interval ≥ `suggest.scheduleAfter` times and the chain has scheduled deliveries, suggest scheduling it there instead.
9. **Fill the cart** following the store file and the product rules below. Start with the uncontroversial lines at once and ask open questions in parallel via SendUserMessage, because a booked delivery slot is often reserved only for a short time.
10. **Hand over.** Tell the user the cart is ready: items added, substitutions, anything not found, the goods total measured the way the free-delivery rule measures it, and the slot deadline. They choose the slot and pay.
11. **Record the order.** When the user confirms the order is placed, note anything they added themselves in the week's `userAdditions`. Set the week's `status` to `ordered` with `deliveryDate` (and each `varyProducts[].historyField`), and for every extra and staple bought (including their own additions) append the delivery date to `history`, set `lastBought`, increment `timesBought`, creating `extras` docs for new items. For recurring items in the delivery, set `lastBought`. Keep `history` to `historyLimit` dates.

## Products

- For each line, check `products` first (store product name is `storeName`, or `icaName` in older databases). If a `url` is saved, open it; otherwise search the exact saved name and add that product. Follow the product's `notes` and `variants`.
- **Vary rules:** for each `household.varyProducts` entry (e.g. pasta), never buy only one kind when several packs are needed; mix the product's `variants` and avoid the kinds recorded in the previous week's `historyField`.
- No product saved: search the ingredient and show the two or three most suitable results (name, size, price), or use the product from the order history when there is a clear match. Add the user's pick and save it to `products`. Round up to whole packs.
- Sold out: use `fallback` if saved; otherwise offer the closest alternative and ask before adding it. Don't overwrite the saved product unless the user says so.
- A `standingItems` entry that is out of stock is handled by its `ifMissing` (e.g. record in the week's `missing`, don't substitute).

## Free delivery and top-ups

Use the store settings' `freeDeliveryThreshold` and `freeDeliveryRule` (what counts: before/after discounts, with/without fees). If the cart is below it, **suggest** offers on products the household already buys (how to find them is in the store file), leaving a margin for weighed items. Never add items to reach the threshold without asking.

## Hard limits

Never sign in or type credentials, never change the delivery slot, never change the store's own scheduled-delivery settings, never apply payment, never press the final order button.
