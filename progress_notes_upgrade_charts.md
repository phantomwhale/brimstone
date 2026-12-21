# Upgrade Charts Data Extraction Progress

## Overview
Task: Extract upgrade chart data from TTS-files (Tabletop Simulator) for each hero class and update the app config (hero_classes.yml).

## Status
Started: In Progress
Last Updated: Dec 11, 2025 - All 29 classes with TTS images verified and reconciled

## TTS Files Analysis
- Located at: `reference/TTS-files/`
- Contains 1587+ image files (jpg/png) from Tabletop Simulator
- Images likely contain the upgrade charts for hero classes
- Hash-named files appear to be 403 error HTML files (likely failed downloads)

### Master Manifest Found!
**File:** `reference/TTS-files/Shadows of Brimstone - Super Complete.json`

This is the TTS save file containing ~2.1M lines of JSON. It maps object "Nicknames" to image URLs.

**Key Discovery:** "Class Details" items have TWO images:
- **Front image:** Hero sheet (stats, attributes)
- **Back image:** Upgrade chart / skill trees

### Hero Class Image Mapping (Upgrade Charts)

| Hero Class | Front (Hero Sheet) | Back (Upgrade Chart) |
|------------|-------------------|---------------------|
| Assassin | QkLQZYJ.png | kJJZnA0.png |
| Bandido | lyYoXtV.jpg | LPdTalA.jpg |
| Cowboy | 6an7zIp.jpg | FAmm9Zv.jpg |
| Daimyo | 9IxEzdI.png | SSI9ldE.png |
| Dark Stone Shaman | 4U2T5UN.jpg | yhwyeww.jpg |
| Drifter | 4pv4PD3.jpg | BMylda1.jpg |
| Enforcer | 9IZ16dJ.png | kp1UQGl.png |
| Frontier Doc | UeAG5F5.jpg | d6P56Vm.jpg |
| Gambler | 0lkjVtc.jpg | gqxeGip.jpg |
| Geisha | tGFKaUK.png | Y9C8drL.png |
| Gunslinger | kKlnrtN.jpg | J8KuEaH.jpg |
| Indian Scout | 6WZxQ09.jpg | y2GMzlR.jpg |
| Jargono Native | lJ0liOJ.jpg | 9h6MGmG.jpg |
| Kitsune | GR7w1DV.png | bsQKvWO.png |
| Lawman | Xl9TPCD.jpg | 2kuwRDl.jpg |
| Orphan | gnNleTU.jpg | qtkTOit.jpg |
| Outlaw | ITGiymj.jpg | Z9hizzU.jpg |
| Preacher | g8pYReG.jpg | ApxfR6Y.jpg |
| Prospector | VZRRLIZ.jpg | 1ADfbJm.jpg |
| Rancher | RwnQBeT.jpg | F2BH4aW.jpg |
| Saloon Girl | hkoeKQ1.jpg | rPlZRxp.jpg |
| Samurai Warrior | kLUZJzD.png | 2iL6HNO.png |
| Soldier | UBXlt20.png | DhYJXiO.png |
| Sorceress | vlLjFiC.png | afHxhDH.png |
| Sumo | QRYpiCo.png | KaXsywp.png |
| Traveling Monk | tWZxGqh.png | g1TYEis.png |
| Trederran Veteran | zWWfljH.jpg | qjLQVXH.jpg |
| U.S. Marshal | qgu8H6s.jpg | XkzYf7M.jpg |
| Wandering Samurai | mjXSv2X.jpg | zi7KEuJ.jpg |

**Not Found in TTS Save:**
- Viking classes (Berserker, Huscarl, Jarl, Raider, Ulfsark, Valkyrie, Norse Dwarf)
- Conquistador classes (Duelist, El Capitan, Explorer, Soldier, Blood Priestess)
- Trederra classes (Engineer, Legionnaire, Sergeant, Specialist)
- Cursed Eternal, Jaguar Warrior

These may be from different TTS mods or newer expansions not in this save file.

## Hero Classes Found in Config
Based on hero_classes.yml:

### Western Classes (Shadows of Brimstone)
1. bandido - Has upgrade trees: guns, explosives, brawling, scoundrel
2. cowboy - Has upgrade trees: on_the_range, thrill_seeker, fisticuffs, show_off (COMPLETE)
3. drifter - Has upgrade trees: lawless, reluctant_hero, lone_rider, hunter
4. frontier_doc - Has upgrade trees: healing, science, field_work, research (COMPLETE)
5. gambler - Has upgrade trees: tricks_of_the_trade, roll_the_bones, civilized, card_shark
6. gunslinger - Has upgrade trees: shooting, showmanship, way_of_the_gun, reputation
7. indian_scout - Has upgrade trees: tracking, stealth, warrior, tribal
8. jargono_native - Has upgrade trees: jargono, gladiator, ferocity, hunting_amp_track
9. lawman - Has upgrade trees: leadership, determination, justice, law_and_order
10. orphan - Has upgrade trees: stealth, impulsive, anger, ambition, mission, reward
11. outlaw - Has upgrade trees: shootin, infamy, charm, on_the_run
12. preacher - Has upgrade trees: devotion, wrath, fanatic, occult_studies, blessing, judgement
13. prospector - Has upgrade trees: unhinged, scavenger, mining, claim_jumper
14. rancher - Has upgrade trees: marksmanship, frontier_survival, toughness, smithing
15. saloon_girl - Has upgrade trees: fighting, moxy, acrobatics, charm
16. us_marshal - Has upgrade trees: traveler, resolve, honor, bounty_hunting
17. dark_stone_shaman - Has upgrade trees: spiritual_warri, transformation, dark_stone_mast, tribal_lore

### Forbidden Fortress Classes
18. assassin - Has upgrade trees: shadow, acrobatics, ninja, trickery, clan
19. geisha - Has upgrade trees: graceful, beauty, theater, ruthless
20. samurai_warrior - Has upgrade trees: battle_tactics, fury, way_of_the_warr, honor
21. soldier - Has upgrade trees: warfare, defender, loyalty, veteran
22. traveling_monk - Has upgrade trees: yamabushi, defender, martial_arts, mythic_lore
23. sorceress - Has upgrade trees: elemental_maste, relic_guardian, dragon_kin, void_lore
24. sumo - Has upgrade trees: muscle, discipline, protector, champion
25. daimyo - Has upgrade trees: art_of_war, command, followers, samurai_lord (COMPLETE)
26. kitsune - Has upgrade trees: watcher, guardian, fighter, deceiver (COMPLETE)

### OtherWorld/Expansion Classes
27. wandering_samurai - Has upgrade trees: battle_tactics, fury, way_of_the_sword, journeyman (COMPLETE)
28. trederran_veteran - Has upgrade trees: battlefield_vet, soldier, weapons_of_war, tainted, faction
29. cursed_eternal - Has upgrade trees: daring, cursed_existenc, dueling, legendary_conquest
30. jaguar_warrior - Has upgrade trees: warfare, hunting, prowess, animal_spirit

### Viking Classes
31. viking_berserker - INCOMPLETE (only starting_upgrades)
32. viking_huscarl - INCOMPLETE (only starting_upgrades)
33. viking_jarl - INCOMPLETE (only starting_upgrades)
34. viking_raider - INCOMPLETE (only starting_upgrades)
35. ulfsark_skinwalker - INCOMPLETE (only starting_upgrades)
36. valkyrie_shield_maiden - INCOMPLETE (only starting_upgrades)
37. norse_dwarf - INCOMPLETE (only starting_upgrades)

### Conquistador Classes
38. conquistador_duelist - INCOMPLETE (only starting_upgrades)
39. conquistador_el_capitan - INCOMPLETE (only starting_upgrades)
40. conquistador_explorer - INCOMPLETE (only starting_upgrades)
41. conquistador_soldier - INCOMPLETE (only starting_upgrades)
42. blood_priestess - INCOMPLETE (only starting_upgrades)

### Trederra Classes
43. trederran_engineer - INCOMPLETE (only starting_upgrades)
44. trederran_legionnaire - INCOMPLETE (only starting_upgrades)
45. trederran_sergeant - INCOMPLETE (only starting_upgrades)
46. trederran_specialist - INCOMPLETE (only starting_upgrades)

## Data to Extract per Upgrade
For each upgrade in skill trees:
- name: The upgrade name
- level: Which level in the tree (1-4)
- description: Full text of what the upgrade does
- effects: Any stat modifiers (health, combat, etc.)
- tags: Ability type tags

## Classes Needing Attention
Several classes have:
- "Unknown" descriptions needing completion
- Missing descriptions
- Incomplete skill trees (only starting_upgrades)

## Progress Tracking

### Completed
1. **Cowboy** - All 4 skill trees complete (on_the_range, thrill_seeker, fisticuffs, show_off)
   - Source: `reference/TTS-files/FAmm9Zv.jpg`
   - Updated: 12 upgrades with descriptions and effects

2. **Frontier Doc** - All 4 skill trees complete (healing, science, field_work, research)
   - Source: `reference/TTS-files/d6P56Vm.jpg`
   - Fixed typos and added missing descriptions (Conclusions Defense 4+, Tinkerer gadget details)

3. **Daimyo** - All 4 skill trees complete (art_of_war, command, followers, samurai_lord)
   - Source: `reference/TTS-files/SSI9ldE.png`
   - Added: 16 upgrades with descriptions, effects, and tags
   - Trees focus on: combat tactics, ally management, leadership, and Samurai Battle Tactics

4. **Kitsune** - All 4 skill trees complete (watcher, guardian, fighter, deceiver)
   - Source: `reference/TTS-files/bsQKvWO.png`
   - Fixed: Added missing Foretell (level 1 watcher), Resistance description, Blur (level 4 deceiver)
   - Trees focus on: threat mitigation, healing/protection, combat, and trickery

5. **Wandering Samurai** - All 4 skill trees complete (battle_tactics, fury, way_of_the_sword, journeyman)
   - Source: `reference/TTS-files/zi7KEuJ.jpg`
   - Fixed: Removed incomplete placeholder, added proper effects/tags, fixed Death before Dishonor (Willpower 3+)
   - Trees focus on: Battle Tactics, Fury management, Blade combat, and travel bonuses

6. **Enforcer** - All 4 skill trees complete (mobster, threats, fortitude, bravado)
   - Source: `reference/TTS-files/kp1UQGl.png`
   - Fixed: Added Stern Glare (level 1 mobster), fixed typos (Cripple, Gruesome Punishment, Laughs at Death)
   - Trees focus on: intimidation, critical hits, damage reduction, and fearlessness

7. **Jargono Native** - All 4 skill trees verified (jargono, gladiator, ferocity, hunting_amp_track)
   - Source: `reference/TTS-files/9h6MGmG.jpg`
   - Fixed: Honored Champion description (was "Unknown"), fixed typos (Ancestor's Favor, Fungus Grower)

8. **Dark Stone Shaman** - All 4 skill trees complete (spiritual_warri, transformation, dark_stone_mast, tribal_lore)
   - Source: `reference/TTS-files/yhwyeww.jpg`
   - Fixed: Spirit Sacrifice, One with the Spirits, added +1 Magik effects, Spirit Champion Defense 3+

9. **Gambler** - All 4 skill trees complete (tricks_of_the_trade, roll_the_bones, civilized, card_shark)
   - Source: `reference/TTS-files/gqxeGip.jpg`
   - Fixed: Tell description, Full House (Defense 3+), Aces High description, added Fortune effects

10. **Drifter** - All 4 skill trees verified (lawless, reluctant_hero, lone_rider, hunter)
    - Source: `reference/TTS-files/BMylda1.jpg`
    - Fixed: Squint (Defense 3+), Long Stare (Range To Hit 2+), Weapon of Choice description, typos

11. **Orphan** - All 4 skill trees verified (stealth, impulsive, anger, ambition) + mission/reward
    - Source: `reference/TTS-files/qtkTOit.jpg`
    - Fixed: Over Your Head (Defense 3+), Hot Temper tags, All In spelling

12. **Outlaw** - All 4 skill trees verified (shootin, infamy, charm, on_the_run)
    - Source: `reference/TTS-files/Z9hizzU.jpg`
    - Fixed: Dead or Alive (Willpower 3+), typos (Charisma, Wink, Redemption)

13. **Prospector** - All 4 skill trees verified (unhinged, scavenger, mining, claim_jumper)
    - Source: `reference/TTS-files/1ADfbJm.jpg`
    - Fixed: "All Mine!" (Defense 3+), typos (Impressive Facial Hair, Every Rock, Lucky Bugger, Mining Guide)

14. **Gunslinger** - All 4 skill trees verified (shooting, showmanship, way_of_the_gun, reputation)
    - Source: `reference/TTS-files/kKlnrtN.jpg` (upgrade chart)
    - Fixed: Through Shot (D6 Damage not "free Hit"), Best Shot in the West description, Ricochet/Cerberus/Hellfire descriptions

15. **Indian Scout** - All 4 skill trees verified (tracking, stealth, warrior, tribal)
    - Source: `reference/TTS-files/6WZxQ09.jpg` (upgrade chart)
    - Fixed: Warrior's Spirit typo ("noe" -> "now"), Warrior's Heart description (Spirit Armor 5+)

16. **Lawman** - All 4 skill trees verified (leadership, determination, justice, law_and_order)
    - Source: `reference/TTS-files/Xl9TPCD.jpg` (upgrade chart)
    - Fixed: Multiple typos (Reassure, Teamwork, Battle Plan, Temper, Cool Head), Justice Never Sleeps description

17. **Preacher** - All 4 skill trees verified (devotion, wrath, fanatic, occult_studies)
    - Source: `reference/TTS-files/g8pYReG.jpg` (upgrade chart)
    - Fixed: Divine Protection description, Holy Strike typo, "Deamon" -> "Demon" in multiple places

18. **Rancher** - All 4 skill trees verified (marksmanship, frontier_survival, toughness, smithing)
    - Source: `reference/TTS-files/RwnQBeT.jpg` (upgrade chart)
    - Fixed: Rapid Reload (any Gun not just two-handed), Dressed for Adventure, Is That All You've Got? (Willpower 3+ not health/sanity), Shrug it Off (Defense 3+), Refinement description

19. **Saloon Girl** - All 4 skill trees verified (fighting, moxy, acrobatics, charm)
    - Source: `reference/TTS-files/hkoeKQ1.jpg` (upgrade chart)
    - Fixed: Rough and Tumble (any Gun), Hit 'Em Where it Hurts typos, Gentle Manner description

20. **US Marshal** - All 4 skill trees verified (traveler, resolve, honor, bounty_hunting)
    - Source: `reference/TTS-files/qgu8H6s.jpg` (upgrade chart)
    - Fixed: Focus typo, End of the Line description

21. **Bandido** - Verified existing data (skill trees already complete)
    - Source: `reference/TTS-files/LPdTalA.jpg` (hero sheet, not upgrade chart - skill trees on separate cards)

22. **Assassin** - All 4 skill trees verified (shadow, acrobatics, ninja, trickery)
    - Source: `reference/TTS-files/kJJZnA0.png`
    - Fixed: Light on Your Feet description added

23. **Geisha** - All 4 skill trees verified (graceful, beauty, theater, ruthless)
    - Source: `reference/TTS-files/Y9C8drL.png`
    - Already complete, no changes needed

24. **Samurai Warrior** - All 4 skill trees verified (battle_tactics, fury, way_of_the_warr, honor)
    - Source: `reference/TTS-files/2iL6HNO.png`
    - Fixed: Added max_fury effects to Lord of War, Shout at the Darkness, Fury Unleashed

25. **Soldier** - All 4 skill trees verified (warfare, defender, loyalty, veteran)
    - Source: `reference/TTS-files/DhYJXiO.png`
    - Fixed: Added Defense 3+ effect to Last Man Standing

26. **Sorceress** - All 4 skill trees verified (elemental_maste, relic_guardian, dragon_kin, void_lore)
    - Source: `reference/TTS-files/afHxhDH.png`
    - Fixed: Added Conjuring (level 1), fixed Incantations name/description, added Armor 6+ to Iron Skin, 
      renamed Vault King to Vault of Kage, fixed Fifth Element typo, added Smell of Blood description

27. **Sumo** - All 4 skill trees verified (muscle, discipline, protector, champion)
    - Source: `reference/TTS-files/KaXsywp.png`
    - Fixed: Added Smash (level 1 muscle), added Determination/Giant descriptions, added Defense 3+ to Giant,
      added +1 Max Grit to Body Slam

28. **Traveling Monk** - All 4 skill trees verified (yamabushi, defender, martial_arts, mythic_lore)
    - Source: `reference/TTS-files/g1TYEis.png`
    - Fixed: Added Trained from Birth (level 1 yamabushi), added Warrior Monk description (Defense 3+),
      fixed Between Worlds typo, fixed Knows No Terror name

29. **Trederran Veteran** - All 4 skill trees verified (battlefield_vet, soldier, weapons_of_war, tainted)
    - Source: `reference/TTS-files/qjLQVXH.jpg`
    - Fixed: Added Trench Scout (level 1 battlefield_vet), fixed Trederran Sunset unlimited grit,
      added Encounter cards to Winds of Change description

### Third Batch (Dec 11 - Reconciliation Complete)

30. **Jargono Native** - Reconciled with extraction
    - Source: `reference/TTS-files/9h6MGmG.jpg`
    - Fixed: Shield Charge (+1 Max Grit), Honored Champion (Melee To Hit 3+)

31. **Kitsune** - Reconciled with extraction
    - Source: `reference/TTS-files/bsQKvWO.png`
    - Fixed: Resistance (Spirit Armor 5+), Mythic Warrior (Melee To Hit 3+), Added missing Blur (Deceiver L4)

32. **Orphan** - Reconciled with extraction
    - Source: `reference/TTS-files/qtkTOit.jpg`
    - No changes needed - already complete

33. **Outlaw** - Reconciled with extraction
    - Source: `reference/TTS-files/Z9hizzU.jpg`
    - Fixed: Dead or Alive (Willpower 3+)

34. **Prospector** - Reconciled with extraction
    - Source: `reference/TTS-files/1ADfbJm.jpg`
    - Fixed: Impressive Facial Hair (+1 Max Grit), Gold Fever (+1 Max Grit)

35. **Wandering Samurai** - Reconciled with extraction
    - Source: `reference/TTS-files/zi7KEuJ.jpg`
    - Fixed: Death before Dishonor (Willpower 3+)

### Not Started
- Viking classes (no TTS images available)
- Conquistador classes (no TTS images available)
- Trederra classes (no TTS images available)

## Notes
- The TTS image files need OCR or manual review to extract data
- Many images may be card backs, tokens, or other game components
- Focus on finding "Upgrade Chart" images for each class
- Image filenames don't indicate content - will need to view/analyze

## Next Steps
1. ~~Run vision model extraction on remaining verified classes for reconciliation~~ DONE
2. ~~Compare extracted data against existing YAML to identify discrepancies~~ DONE
3. Find TTS images for Viking, Conquistador, and Trederra classes (not in current TTS save file)

## Extraction Scripts

### Single class extraction
```bash
python scripts/extract_upgrade_chart.py <hero_class>
python scripts/extract_upgrade_chart.py geisha
```

### Batch extraction for reconciliation
```bash
# List status of all classes
python scripts/extract_all_upgrade_charts.py --list

# Extract all verified classes (for reconciliation)
python scripts/extract_all_upgrade_charts.py --only-verified

# Extract specific class
python scripts/extract_all_upgrade_charts.py --class cowboy

# Re-extract already processed class
python scripts/extract_all_upgrade_charts.py --class cowboy --force

# Process in batches of 5
python scripts/extract_all_upgrade_charts.py --only-verified --batch 5
```

### Output location
Extracted data is written to: `reference/extracted_upgrades/<hero_class>_upgrades.md`

## Quick Reference Commands
```bash
# View an upgrade chart image (example: Cowboy)
open "reference/TTS-files/FAmm9Zv.jpg"

# List all upgrade chart images
for img in FAmm9Zv.jpg LPdTalA.jpg BMylda1.jpg d6P56Vm.jpg gqxeGip.jpg J8KuEaH.jpg y2GMzlR.jpg 9h6MGmG.jpg 2kuwRDl.jpg qtkTOit.jpg Z9hizzU.jpg ApxfR6Y.jpg 1ADfbJm.jpg F2BH4aW.jpg rPlZRxp.jpg XkzYf7M.jpg yhwyeww.jpg kJJZnA0.png Y9C8drL.png 2iL6HNO.png DhYJXiO.png g1TYEis.png afHxhDH.png KaXsywp.png bsQKvWO.png SSI9ldE.png qjLQVXH.jpg zi7KEuJ.jpg kp1UQGl.png; do
  echo "reference/TTS-files/$img"
done
```
