# Setup for a new household

Run this when no Veckohandlingen database exists. It takes one conversation; the first real order can follow straight after.

## 1. Ask (one message, few questions)

- Which chain and store? (ICA, Willys, Hemköp, Coop, Mathem, other)
- How often do you order, and which day is delivery usually?
- How many portions per meal?
- How does your list look? Ask for a photo of a recent note if they have one, and work out the layout with them: a rolling list with a marker for where the last order ended, or a fresh list every week, or typed in chat? How are extra items separated? Any shorthand (e.g. a slash for one adult dish and one kids' dish)?
- Anything that should be on every order (and how many)? Anything that must vary (e.g. different pasta each time)?

Don't ask about things the store website can tell you.

## 2. Create the database page

1. Publish `assets/veckohandlingen.html` as a new artifact titled **Veckohandlingen** with the Artifact tool. Replace nothing in the file; the page reads the chain name from the database.
2. Declare its capabilities as `{db: {}, user: {}}` (new page: publish first, then declare).
3. Write `settings/household` and `settings/<chain>` from the answers (fields in `data-model.md`). Store only what the user said or the site showed.

## 3. Learn the store

Open the store file (`references/stores/<chain>.md`, or `_new-store.md`). Ask the user to sign in, then collect the setup values it lists and save them to `settings/<chain>`.

If the store has order history, read the last 6–8 orders:
- items that come back across orders and aren't recipe ingredients → `extras` with `history` dates;
- long-lasting pantry items (rice, lentils, spices) → ask whether they are `staples`;
- the exact products bought → `products` for matching ingredients, `source: "orderhistorik"`.

If the chain has scheduled deliveries, import them into `recurring`, setting `mode` by the rule of thumb in SKILL.md and asking only where it's unclear.

## 4. Hand over

Tell the user the database page is ready (it opens as an artifact they can keep on their phone) and that recipes are learned as they come up: the first weeks involve a few more questions, then it gets quick. Then continue with the weekly flow if they attached a note.
