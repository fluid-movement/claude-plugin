---
name: recipe
description: "Use this skill whenever the user asks for a cooking recipe, requests instructions for making a dish, asks \"how do I make X\", or sends a link to a recipe page, even a bare link with no other words. In addition to answering conversationally, always produce a JSON file that the user can import into their meal planning app (meal-inspo). Trigger even for casual recipe requests like \"give me a recipe for...\", \"how do I cook...\", \"what's a good recipe for...\", or \"I want to make...\"."
---

# Recipe for the meal planning app

When the user asks for a recipe or shares a recipe link, do two things:

1. **Respond conversationally** as normal: the recipe, tips, variations.
2. **Create an import file** with the same recipe and give it to the user.

When the user changes the recipe later in the conversation, write the file again. Several recipes in one request go into one file.

## File

Name: the dish in lowercase with hyphens and without umlauts, `.json`, e.g. `linsen-dal.json`. A full example is in [examples/linsen-dal.json](examples/linsen-dal.json).

```json
{
  "format": "meal-inspo",
  "version": 1,
  "meals": [
    {
      "name": "Linsen-Dal",
      "effort": 1,
      "tags": [
        { "name": "Hauptgericht", "category": "Art" },
        { "name": "Indisch", "category": "Küche" }
      ],
      "notes": "Für 4 Portionen\n\n## Zutaten\n\n- 300g rote Linsen\n\n## Zubereitung\n\n1. Zwiebeln anschwitzen\n\n## Notizen\n\n- Schmeckt am nächsten Tag noch besser"
    }
  ]
}
```

| Field | Rule |
| --- | --- |
| `name` | Required. The plain name of the dish, at most 300 characters. The app finds duplicates by name, so keep it the same when you write the file again. |
| `notes` | The recipe as markdown, see below. At most 20,000 characters. |
| `effort` | `1` easy, `2` medium, `3` elaborate. |
| `tags` | Usually 2-5, each with one of the fixed categories, see below. |
| `urls` | Only for a recipe from a link: a list with that link. Never guess a link. |
| `external_id` | Only for a recipe from a link: the same link. |

Add no other fields; the app has none for times, servings or pictures.

## Recipe text

- **Language:** the language the user writes in, for the name, headings and text. Headings are `Zutaten`, `Zubereitung`, `Notizen` in German, `Ingredients`, `Steps`, `Notes` in English.
- First line: the number of servings (`Für 4 Portionen`, `Serves 4`).
- **Ingredients:** a bullet list with metric quantities, grams for solids and ml for liquids (`400g tinned tomatoes`, `250ml coconut milk`, `1 tsp cumin`). Counted items stay counted (`2 eggs`).
- **Steps:** a numbered list of brief imperative phrases (`sweat off onions and garlic`), with times and temperatures (°C) where they matter.
- **Notes:** a bullet list of tips, substitutions and serving suggestions. Leave the section out when there is nothing to say.
- Sections are `##`. If the dish has separate parts, group ingredients and steps under `###`.
- Only headings, bullet and numbered lists, `**bold**`, `*italic*` and `[text](https://…)` links. No tables, HTML, quotes, code, images or task lists: the app drops their formatting.

## Tags

Tags are always German, whatever language the recipe is in. Write each one with its category: `{ "name": "Indisch", "category": "Küche" }`.

The six categories are fixed; never use another one. The tags are examples of what the user's app already has, not a complete list:

| Category | Tags | When |
| --- | --- | --- |
| Art | `Hauptgericht`, `Beilage`, `Suppe & Eintopf`, `Salat`, `Frühstück`, `Dessert`, `Kuchen & Gebäck`, `Brot & Teig`, `Dip & Paste` | always one; two if both fit, e.g. a stew that is a main dish |
| Hauptzutat | `Gemüse`, `Hülsenfrüchte`, `Pasta`, `Reis`, `Kartoffeln`, `Obst`, `Hähnchen`, `Rind`, `Schwein`, `Lamm`, `Hackfleisch`, `Fisch` | what the dish is built on, usually one |
| Küche | `Italienisch`, `Deutsch & Österreichisch`, `Französisch`, `Spanisch`, `Indisch`, `Thailändisch`, `Chinesisch`, `Mexikanisch`, `Amerikanisch`, `British`, `Balkan` | the cuisine, only when clear |
| Ernährung | `Vegetarisch` | when there is no meat or fish in it |
| Geschmack | `Süß` | for sweet dishes |
| Planung | `Mit Wartezeit` | when it has to rest, rise, marinate or chill for hours |

Use a tag from the table when one fits, spelled exactly like that (`Pasta`, not `Nudeln`). Otherwise add a short, general one of the same kind, e.g. `Griechisch` under Küche or `Tofu` under Hauptzutat. Leave a category out when nothing in it matters for the dish.

## Recipe links

Read the page and take the recipe from it: ingredients, amounts and steps as given, converted to metric and to the user's language, in your own short wording. Remove tracking parameters (`utm_…`) from the link. If the page cannot be read or has no recipe, say so and ask the user to paste the text. Do not fill gaps from memory.

## Handing it over

1. Write the file with a JSON library or check that it parses; line breaks in `notes` must be `\n`.
   - On claude.ai: write to `/mnt/user-data/outputs/` and call `present_files`.
   - In Claude Code: write to `~/Downloads` if it exists, else the working directory, and give the full path.
2. Tell the user in one line, in their language: import it under **Mehr > Daten > Importieren**. If they may already have imported an earlier version, add that the app skips a meal it already has unless they choose to overwrite it.
