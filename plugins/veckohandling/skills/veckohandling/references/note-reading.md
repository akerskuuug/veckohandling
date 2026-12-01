# Reading the note

The layout comes from `settings/household.noteConventions`. When the field is missing, use the defaults below. During setup, ask how the household's note works and store the answers.

## `noteConventions` fields

| Field | Default | Meaning |
|---|---|---|
| `layout` | `rolling-notch` | `rolling-notch` (a running list with a marker for where the last order ended), `weekly` (every meal on the note is for this order), or `typed` (a typed list in chat) |
| `extrasSeparator` | `full-width line` | what separates meals from extra items; lines after it are extras |
| `splitMarker` | `/` | marks one dish for adults and one for kids |
| `splitLabel` | `vuxna / barn` | stored as the meal's `split` |
| `splitServings` | half of `servings` | portions for each side of a split |
| `buyOnHave` | `köp X` | phrase on an already-stocked line meaning "buy only X" |
| `abbreviations` | `{"m": "med"}` | expanded when matching recipes |

## `rolling-notch` layout

- The meal list is a rolling list. A short tick in the left margin (the **notch**, not the full-width line) marks where the previous order ended.
- Meal lines **above the notch** are already stocked: store them with `have: true` and buy nothing for them, except an explicit `buyOnHave` phrase: store X in that meal's `buy` (`{item, qty?, unit?}`) and buy only that.
- Meal lines **below the notch** are what this order shops for.
- Old notches may still be visible, smudged or rubbed out. Use the clear ink one. If there is no notch, or two equally clear ones, ask.
- In the read-back, say which line the notch sits under and store it as `notchAfter`.

## All layouts

- Lines after `extrasSeparator` are extra items.
- Expand `abbreviations`.
- A `splitMarker` means one dish for adults and one for kids: store both recipes on the meal with `servings: splitServings` and `split: splitLabel`.
