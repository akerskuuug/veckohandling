# Veckohandling

En Claude-skill som gör om veckans matlapp till en fylld varukorg hos ICA, Willys, Hemköp, Coop eller Mathem.

Fota lappen, skicka den till Claude, och skillen:

- läser måltiderna och de extra varorna på lappen
- matchar dem mot sparade recept (och föreslår ingredienser för nya rätter, som du rättar)
- räknar ihop ingredienserna, skalar till rätt antal portioner och hoppar över det du har hemma
- håller koll på schemalagda varor så att inget köps dubbelt
- föreslår sånt som brukar ta slut, utifrån hur ofta ni köper det
- fyller varukorgen i butikens webbshop, med de produkter du har valt tidigare

**Du loggar in och betalar själv.** Claude rör aldrig inloggning, leveranstid eller betalning, och lägger inte till varor för att nå gränsen för fri leverans utan att fråga.

All data (recept, produkter, inköpshistorik) ligger i en egen sida, *Veckohandlingen*, som skapas i ditt Claude-konto första gången. Där kan du också läsa och rätta recepten från mobilen.

## Installera

**claude.ai / Claude-appen:** ladda ner `veckohandling.zip` från [senaste releasen](https://github.com/akerskuuug/veckohandling/releases/latest) och lägg till den under *Customize → Skills → Upload skill*.

**Som plugin (marketplace):**

```
/plugin marketplace add akerskuuug/veckohandling
/plugin install veckohandling@veckohandling
```

Skillen behöver en webbläsare som Claude kan styra (den inbyggda webbläsaren i Claude-appen eller Claude in Chrome) och artefakter med databas, som finns på claude.ai.

## Kom igång

Skriv *"Sätt upp veckohandlingen"* eller skicka bara ett foto av lappen. Första gången frågar Claude vilken butik du handlar i och hur er lapp brukar se ut, skapar databassidan och läser de senaste beställningarna för att lära sig vad ni brukar köpa.

## Butiker

| Kedja | Status |
|---|---|
| ICA (handlaprivatkund.ica.se) | Används varje vecka sedan oktober 2026 |
| Willys, Hemköp, Coop, Mathem | Ej verifierade. Claude lär sig sidan vid första körningen. |

Har du kört en annan kedja? Skicka gärna en PR med det Claude lärde sig till `plugins/veckohandling/skills/veckohandling/references/stores/<kedja>.md`.

## Anpassa

Hushållets regler ligger i databasen, inte i skillen: antal portioner, hur lappen läses, varor som alltid ska frågas om, produkter som ska varieras och tillfälliga "köp inte"-regler. Säg till Claude i chatten så sparas det. Se [`data-model.md`](plugins/veckohandling/skills/veckohandling/references/data-model.md).

## English

A Claude skill that turns a photo of a handwritten weekly meal note into a filled online grocery cart at Swedish chains (ICA verified; others learned on first run). It keeps a recipe and product database in a claude.ai artifact, never signs in or pays, and asks before adding anything not on the list. Install the zip from Releases via *Customize → Skills*, or add this repo as a plugin marketplace.

## Licens

MIT
