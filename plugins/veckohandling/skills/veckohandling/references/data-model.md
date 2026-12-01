# Data model

All state lives in the database of the household's **Veckohandlingen** artifact. Read and write it with the Artifact tool's database actions (`db_get`/`db_list`/`db_query`/`db_write`, or `read_db`/`write_db`, depending on the surface). Pass `ifVersion` on every write to an existing document. Batch writes (max 50 per call). Reading whole collections and parsing them locally is fastest.

All dates are **delivery dates** (YYYY-MM-DD), not order dates.

## Collections

| Collection | Doc id | Fields |
|---|---|---|
| `settings` | `household` | the household profile, see below |
| `settings` | chain key, e.g. `ica` | store settings, see below |
| `recipes` | slug of name | `name`, `aliases[]`, `servings`, `status` (`draft`/`confirmed`), `ingredients[]` of `{item, qty, unit, note?}`, `notes?` |
| `staples` | slug | `name`, `history[]`, `lastBought` — kept at home, not bought every week |
| `extras` | slug | `name`, `storeName?`, `url?`, `qty?`, `unit?`, `aliases?`, `notes?`, `timesBought`, `lastBought`, `history[]`, `missing?[]` |
| `products` | slug of ingredient | `ingredient`, `storeName`, `url?`, `packSize`, `variants?[]`, `notes?`, `fallback?`, `source`, `updatedAt` — the household's chosen product per ingredient |
| `recurring` | slug | `name`, `aliases[]`, `storeName`, `qty`, `unit`, `frequency`, `lastBought`, `mode` (`add`/`covers`), `notes?` — the store's scheduled items, if the chain has them |
| `weeks` | ISO week, e.g. `2026-W41` | `label`, `year`, `week`, `servings`, `status` (`draft`/`ordered`), `notchAfter`, `meals[]` of `{line, recipes[], servings?, split?, have?, buy?[]}`, `extras[]`, `staplesToBuy?[]`, `deliveryDate?`, `deliverySlot?`, `missing?[]`, `substitutions?[]`, `userAdditions?[]` (what the user added to the order themselves), `notes?`, `cartNotes?`, `approxTotal?`, `orderedAt?`, plus any `varyProducts[].historyField` |

**Legacy names.** Databases created by the first ICA-only version use `icaName` instead of `storeName` in `extras`, `products` and `recurring`. Read either; when writing, keep the field name the document (or collection) already uses. `settings/household.legacyFields` can name these explicitly, e.g. `{productName: "icaName", userAdditions: "viktorAdditions"}`; when present, write those names.

**Slugs:** lowercase, å/ä→a, ö→o, other non-alphanumerics → hyphens.

**Ingredient names** are lowercase and reused exactly across recipes so they merge (`gul lök`, `pasta`, `krossade tomater`); match case-insensitively. Units: `g`, `dl`, `ml`, `st`, `klyftor`, `tärningar`, `burk`, `förp`. Pantry items without a quantity use `qty: null`.

## `settings/household` (the profile)

Every field is optional; the default applies when missing. A database without this doc uses all defaults with `chain: "ica"`, `storeSettings: "ica"`.

| Field | Default | Meaning |
|---|---|---|
| `chain` | — | `ica`, `willys`, `coop`, `mathem`, `hemkop`, or another key with a store file |
| `storeSettings` | same as `chain` | id of the store settings doc |
| `userName` | — | what to call the person ordering |
| `noteWriter` | — | who writes the note, e.g. "frun"; if they don't follow the store's schedule, expect overlaps with recurring items |
| `language` | `sv` | language for chat and new recipes |
| `servings` | 4 | default portions per meal |
| `noteConventions` | see `note-reading.md` | how the note is laid out |
| `standingItems[]` | `[]` | `{item, qty, unit, ifMissing, note?}` — on every order, without asking |
| `legacyFields` | — | field names an older database uses, e.g. `{productName: "icaName", userAdditions: "viktorAdditions"}` |
| `varyProducts[]` | `[]` | `{ingredient, historyField}` — never buy only one kind; avoid last week's kinds stored in `weeks.<historyField>` |
| `suggest` | `{minPurchases: 2, preferPurchases: 3, dueRatio: 0.85, scheduleAfter: 4}` | "might be out" suggestions |
| `historyLimit` | 20 | dates kept per item |
| `rules[]` | `[]` | free-text household rules; follow them as written |

## `settings/<chain>` (store settings)

| Field | Meaning |
|---|---|
| `storeUrl` | root of the signed-in shop for the user's store |
| `ordersUrl` | order history |
| `cadence` | e.g. `varje vecka` |
| `usualDeliveryDay` | e.g. `onsdag` |
| `freeDeliveryThreshold` | number in kr, if the store has one |
| `freeDeliveryRule` | free text: what counts toward the threshold; follow as written |
| `skipRules[]` | `{items[], until?, deliveryDate?, removeFromCartIfScheduled?, note}` — temporary "don't buy" rules |
| other keys | chain-specific values the store file asks for (e.g. ICA `regionId`) |
