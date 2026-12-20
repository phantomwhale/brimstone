# Brimstone hero tracker plan

Brimstone is an online character sheet for Shadows of Brimstone that players update between sessions. Each permanent stat change is recorded with its reason, so any value on the sheet, such as 31 Health, can be traced back to the class's starting value.

This plan records the decisions made so far and the first few changes, in order. It also sets out the card data format that a separate extraction project should produce.

## Decisions

- **The app is used between sessions.** After a session, the player updates the hero to match the notes kept at the table. The app has no tools for running a game in progress.
- **Hero state is saved as plain values.** The sheet has places for current wounds, current sanity loss, and status conditions, so a hero can be saved mid-scenario or carried between campaign sessions. These are fields the player edits. Nothing counts them down during play.
- **History covers stat changes only.** Every permanent change to a stat (Health, Sanity, Agility, Defense, and so on) is recorded with its reason, its source, and the date. Gold, dark stone, experience, and items are plain values with no history and no accounting.
- **Equipped items still change stats.** An equipped item's printed modifiers apply while it is equipped. They are not permanent changes, so they are not recorded in the history, but the stat breakdown lists them.
- **The app does not roll dice or enforce rules.** There is no "roll for me" on the injury, madness, mutation, or level-up charts. To keep this an online character sheet rather than a copy of the game, the app avoids reproducing game rules.
- **Injuries, madness, and mutations are added and removed by hand.** Their printed modifiers apply to the sheet automatically while they are on the hero.
- **Abilities are not validated.** A player may add any of the class's abilities in any combination, regardless of level or prerequisites. This already works, and it should stay that way.
- **Phones come first.** Most people will use the app on a phone at the table, so every screen is designed for a phone first and must also work well in a desktop browser.
- **There is no sign-in during local development.** Everyone sees all heroes for now. Accounts with personal rosters come later.
- **Card data comes from a separate project.** That project scans and extracts the card decks. This app defines the format it should produce (see Card data format).
- **RSpec is the only test framework.** The suite stays fast, and front-to-back feature specs cover the main flows.

## First changes

They are listed in the order to build them. Changes 1 and 2 are independent of each other and of the rest. Changes 3 to 7 build on each other. Changes 8 and 9 can go alongside 3 to 7.

### 1. One fast test setup

Most of this step is done, as part of the [hero copy crash fix](https://ampcode.com/threads/T-01a290e3-e0a8-7667-89c5-5838cc8171a0). RSpec is the only suite (`bundle exec rspec`), and Minitest and `test/` are gone. Browser specs run on Cuprite instead of Selenium, and the orb setup puts Chrome on the PATH. All 375 examples pass in about 15 seconds.

What remains:

- Keep the suite fast. Use the plain Rack driver for feature specs that need no JavaScript, and Cuprite only for specs that do. Set up data with factories or a small shared fixture set rather than walking through the UI.
- Add one or two front-to-back feature specs for the main flows: create a hero, then record a change after a session.

Size: small.

### 2. Mobile-first hero sheet and roster

Redesign the roster, the new-hero form, and the hero sheet for a phone screen first (about 375 px wide), then check them at tablet and desktop widths. Dialogs (pickers, adding an item, adding an injury) need to work with a thumb, without zooming or sideways scrolling. Capture screenshots at phone and desktop widths for every changed screen.

Size: medium. Do it early, before the new screens below, so they start mobile-first.

### 3. Stat change history

Today a hero's base stats are copied from the class card at creation and can then be overwritten on the edit page with no record. Adjustments are named stat changes, but deleting one erases it.

- **Fix the starting values.** A hero's starting stats always come from its class card. Players can't edit them directly.
- **Record a change.** Each change records:
  - one or more stats and the amount for each
  - a reason in the player's words, such as "Mission reward: Lost Mine"
  - a source type: mission result, level-up, injury, madness, mutation, ability, or other
  - the date
  - an optional link to a session entry (change 6)
- **Cover every stat.** Changes can include the dice targets (Defense, Willpower, Ranged and Melee to hit), which today can only be overwritten.
- **Convert existing heroes.** Where a hero's stored base stats differ from its class card, add one "Unexplained difference" change per hero, so every current value stays the same.

The existing adjustment model (title plus a map of stat modifiers) is the natural starting point. Write a short design for the model and the conversion before building.

Size: medium. Everything after this builds on it.

### 4. Keep history when a change is undone

Removing an injury, madness, mutation, or recorded change keeps the original record and adds a reversal with its own reason and date, such as "Healed at Doc's Office". The sheet stops applying the modifiers, and the history shows both entries.

Size: small to medium.

### 5. Saved hero state

Add plain editable fields for the hero's current condition:

- current wounds and current sanity loss
- status conditions, such as Poison or Burning (token images already exist in `app/assets/images/tokens/status`)
- current grit, corruption points, and level, as plain numbers

These fields have no history and no automation. Grit, corruption, and level are suggestions to confirm while building.

Size: small.

### 6. End-of-session update

Add one screen that records a session: a name (mission or scenario), a date, and an optional note. From it, the player adds the session's stat changes (change 3), injuries, madness, and mutations, and updates the saved state (change 5). Every change made there links to the session.

Size: medium.

### 7. Stat breakdown and hero history

- **Stat breakdown.** Tapping a stat on the sheet shows the class starting value, each recorded change (with any reversal) that leads to the current value, the modifiers from equipped items, and the total.
- **Hero history.** A timeline of every stat change and reversal, grouped by session.

Size: small once changes 3 and 4 exist.

### 8. Card pickers with name search

Build one picker that every deck can use: gear, artifacts, town items, abilities, injuries, madness, mutations, and side bag tokens. It shows the full list, which the player can scroll, and a text box that narrows the list by a fuzzy match on the card name. Filters by deck, town location, or keyword come later. Very large decks (more than 500 artifacts) may need paging or lazy loading, which is a problem for when those decks are imported.

Size: medium. The first version can use today's data, which has names only for gear, artifacts, and town items.

### 9. Card data format

Publish the format below for the extraction project, and keep it in sync as fields are added. Writing it down is small. Importing the extracted data is a later change.

## Card data format

The format extends the shape already used by `config/starting_gear.yml`, so the existing loaders keep working.

- **One YAML file per deck,** under `config/cards/`, such as `gear.yml`, `artifacts_mine.yml`, `town_general_store.yml`, `injuries.yml`.
- **Top-level keys are stable snake_case card keys,** unique within the file, such as `dark_stone_barrel`. Heroes store these keys, so a key must never change once published.
- **Copies are not repeated.** A card printed in several sets appears once and lists every set.

Fields that apply to every card:

| Field | Type | Notes |
| --- | --- | --- |
| `name` | string | Exactly as printed. |
| `deck` | string | The deck the card belongs to, such as `gear`, `artifact_mine`, `town_item`, `injury`. |
| `sets` | list of strings | Every product the card appears in. |
| `keywords` | list of strings | As printed, one per entry, such as `[Gun, Pistol]`. |
| `text` | string | Full card text, with line breaks kept. |
| `modifiers` | map | Simple, always-on stat changes only, using the stat names in `Adjustment::ADJUSTABLE_ATTRIBUTES`, such as `{ health: 1, strength: -1 }`. Leave conditional or situational effects in `text`. |
| `source_image` | string | The scanned image the card was read from, for checking. |

Fields for items (gear, artifacts, town items):

| Field | Type | Notes |
| --- | --- | --- |
| `weight` | integer | Anvil icons. 0 when none. |
| `hands` | integer | Hands needed to equip. 0 when none. |
| `body_parts` | list of strings | Slots used, such as `[head]`, `[chest, coat]`. Use the names in `Item::BODY_PARTS`. |
| `upgrade_slots` | integer | 0 when none. |
| `dark_stone` | integer | Dark stone icons. 0 when none. |
| `price` | integer or null | Gold price; null when the card has none. |
| `sell_value` | integer or null | Null when not printed. |
| `restriction` | string or null | The "X Only" banner, such as `Gunslinger`. |
| `location` | string | Town items only: the shop, such as `general_store`. |
| `weapon` | map | Weapons only: `range`, `shots`, `damage`, and `to_hit` when printed, as strings exactly as printed. |

Fields for injuries, madness, and mutations:

| Field | Type | Notes |
| --- | --- | --- |
| `roll` | integer or string | The chart entry, such as `5` or `3-4`, shown for reference. The app never rolls. |
| `permanent` | boolean | True when the card says it cannot be healed. |

Fields for abilities:

| Field | Type | Notes |
| --- | --- | --- |
| `class` | string | The class key from `config/hero_classes.yml`. |
| `tree` | string | The skill tree name; `starting` or `starting_upgrade` for starting abilities. |

Fields that are unknown or not printed are left out, rather than guessed. A field that should be on a card but couldn't be read is set to `TODO`, so it is easy to find.

## Later

- Filters in the pickers, by deck, town location, keyword, and set.
- Deployment instructions and a real README.
- Sign-in with a personal roster per player.
- Database backups, once the history holds real data.
- Card data for the 18 expansion classes that still have placeholder stats and no starting gear (Viking, Conquistador, Trederran, and others). This will come from the extraction project.
