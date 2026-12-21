/**
 * Parse character abilities from downloaded kri5.de HTML files
 * 
 * Usage:
 *   node scripts/parse_abilities.js
 * 
 * Output:
 *   config/abilities.yml
 */

const fs = require('fs');
const path = require('path');

const CLASS_ABILITIES_DIR = path.join(__dirname, '..', 'reference', 'ClassAbilities');
const OUTPUT_FILE = path.join(__dirname, '..', 'config', 'abilities.yml');

// Map file names to class keys - aligned with hero_classes.yml naming
const classNameMap = {
  'Assassin': 'assassin',
  'Bandida': 'bandido',  // Use consistent naming with hero_classes.yml
  'Conquistador': 'conquistador',
  'Cowboy': 'cowboy',
  'CursedEternal': 'cursed_eternal',
  'DarkStoneShaman': 'dark_stone_shaman',
  'Drifter': 'drifter',
  'Enforcer': 'enforcer',
  'FrontierDoc': 'frontier_doc',
  'Gambler': 'gambler',
  'Geisha': 'geisha',
  'Gunslinger': 'gunslinger',
  'IndianScout': 'indian_scout',
  'JaguarWarrior': 'jaguar_warrior',
  'JargonoNative': 'jargono_native',
  'Kabuki': 'kabuki',
  'Kitsune': 'kitsune',
  'Lawman': 'lawman',
  'Nun': 'nun',
  'Orphan': 'orphan',
  'Outlaw': 'outlaw',
  'PianoPlayer': 'piano_player',
  'Preacher': 'preacher',
  'Prospector': 'prospector',
  'Rancher': 'rancher',
  'SaloonGIrl': 'saloon_girl',
  'SamuraiWarrior': 'samurai_warrior',
  'Soldier': 'soldier',
  'Sorcerer': 'sorcerer',
  'Sumo': 'sumo',
  'TravellingMonk': 'travelling_monk',
  'TrederranStrikeTeam': 'trederran_strike_team',
  'TrederranVeteran': 'trederran_veteran',
  'USMarshal': 'us_marshal',
  'Valkyrie': 'valkyrie',
  'Viking': 'viking',
  'WanderingSamurai': 'wandering_samurai',
  'WarChief': 'war_chief',
};

function extractStatsFromHtml(html) {
  const stats = {};
  
  // Primary stats
  const statPatterns = [
    { id: 'newCharacterAgility', key: 'agility' },
    { id: 'newCharacterCunning', key: 'cunning' },
    { id: 'newCharacterSpirit', key: 'spirit' },
    { id: 'newCharacterStrength', key: 'strength' },
    { id: 'newCharacterLore', key: 'lore' },
    { id: 'newCharacterLuck', key: 'luck' },
    { id: 'newCharacterHealth', key: 'health' },
    { id: 'newCharacterDefense', key: 'defense' },
    { id: 'newCharacterArmor', key: 'armor' },
    // Combat stats
    { id: 'characterInitiative', key: 'initiative' },
    { id: 'characterCombat', key: 'combat' },
    { id: 'characterMaxgrit', key: 'max_grit' },
    { id: 'characterRanged', key: 'ranged' },
    { id: 'characterMelee', key: 'melee' },
    { id: 'characterMove', key: 'move' },
    // Sanity/Corruption
    { id: 'characterMaxCurrentCorruption', key: 'corruption' },
    { id: 'characterWillpowerCorruption', key: 'willpower' },
  ];

  for (const { id, key } of statPatterns) {
    const regex = new RegExp(`id="${id}"[^>]*>([^<]+)<`);
    const match = html.match(regex);
    if (match) {
      let value = match[1].trim();
      // Handle values like "4+" (target number format)
      if (value.endsWith('+')) {
        value = value.slice(0, -1) + '+';
      }
      // Store as number if numeric, otherwise as string
      stats[key] = /^\d+$/.test(value) ? parseInt(value) : value;
    }
  }

  // Also try to get sanity from alternative location
  const sanityMatch = html.match(/id="(?:newCharacter)?Sanity"[^>]*>(\d+)</);
  if (sanityMatch) {
    stats.sanity = parseInt(sanityMatch[1]);
  }

  return stats;
}

function extractAbilitiesFromHtml(html) {
  const abilities = {
    starting_abilities: [],
    starting_skill_options: [],
    future_abilities: []
  };

  // Find the abilityholder section - extract from id="abilityholder" to next major section
  const startIdx = html.indexOf('id="abilityholder"');
  if (startIdx === -1) {
    return abilities;
  }

  // Find end - look for the next div that starts a different section
  const content = html.substring(startIdx);
  const endIdx = content.indexOf('<div id="injuryCreator"');
  const abilityContent = endIdx > 0 ? content.substring(0, endIdx) : content.substring(0, 30000);

  // Parse tree sections and abilities
  const allAbilities = parseAbilityContent(abilityContent);

  // Categorize abilities based on tree section
  for (const ability of allAbilities) {
    const section = (ability.section || '').toUpperCase();
    const tree = (ability.tree || '').toLowerCase();

    if (section === 'START' || section === 'CHARACTER SHEET') {
      abilities.starting_abilities.push(ability);
    } else if (section === 'FIRSTSKILL' || section === 'CLAN') {
      abilities.starting_skill_options.push(ability);
    } else {
      abilities.future_abilities.push(ability);
    }
  }

  return abilities;
}

function parseAbilityContent(content) {
  const abilities = [];
  
  // Find all tree section titles and their positions
  const treeTitleRegex = /<div class="abilityTreeTitle"><p class="abilityTreeTitleText">([^<]+)<\/p><\/div>/g;
  const sections = [];
  let match;
  
  while ((match = treeTitleRegex.exec(content)) !== null) {
    sections.push({
      name: match[1].trim(),
      position: match.index + match[0].length
    });
  }

  // Find all ability cards - must match pattern with optional tag classes like BT, HL, etc
  // Pattern: <div class="abilityCard BT HL "> or <div class="abilityCard ">
  const cardRegex = /<div class="abilityCard((?:\s+[A-Z]{2})*)\s*">/g;
  const cards = [];
  
  while ((match = cardRegex.exec(content)) !== null) {
    cards.push({
      classes: match[1].trim(),
      position: match.index,
      startContent: match.index + match[0].length
    });
  }

  // For each card, determine its section and parse its content
  for (let i = 0; i < cards.length; i++) {
    const card = cards[i];
    
    // Determine which section this card belongs to
    let sectionName = 'General';
    for (let j = sections.length - 1; j >= 0; j--) {
      if (sections[j].position < card.position) {
        sectionName = sections[j].name;
        break;
      }
    }

    // Get card content - from this card to the next card or section
    const nextCardPos = i < cards.length - 1 ? cards[i + 1].position : content.length;
    const cardContent = content.substring(card.position, nextCardPos);

    // Parse the card
    const ability = parseAbilityCard(cardContent, card.classes, sectionName);
    if (ability) {
      abilities.push(ability);
    }
  }

  return abilities;
}

function parseAbilityCard(cardHtml, cardClasses, sectionName) {
  // Extract ability ID
  const idMatch = cardHtml.match(/<div class="(?:abilityID|startAbilityID)"[^>]*>(\d+)<\/div>/);
  const id = idMatch ? parseInt(idMatch[1]) : null;

  // Extract name
  let name = null;
  const titleMatch = cardHtml.match(/<div class="abilityCardTitle"[^>]*>([^<]+)/);
  if (titleMatch) {
    name = titleMatch[1].trim();
  }
  if (!name) {
    const altTitleMatch = cardHtml.match(/<div class="abilityCardAltTitle"[^>]*>([^<]+)/);
    if (altTitleMatch) {
      name = altTitleMatch[1].trim();
    }
  }

  // Extract tree (may have level like "Shadow(1)")
  const treeMatch = cardHtml.match(/<div class="abilityCardTree">([^<]+)<\/div>/);
  let tree = treeMatch ? treeMatch[1].trim() : sectionName;
  
  // Parse level from tree
  const levelMatch = tree.match(/\((\d+)\)/);
  const level = levelMatch ? parseInt(levelMatch[1]) : null;
  const treeName = tree.replace(/\(\d+\)/, '').trim();

  // Extract description
  const descMatch = cardHtml.match(/<p class="effectText">([\s\S]*?)(?:<span class="effectTextAutomated">|<\/p>)/);
  let description = descMatch ? descMatch[1].trim() : '';
  description = description
    .replace(/<br\s*\/?>/g, ' ')
    .replace(/<\/?b>/g, '')
    .replace(/<[^>]+>/g, '')
    .replace(/\s+/g, ' ')
    .trim();

  // Extract automated effects
  const effectMatch = cardHtml.match(/<span class="effectTextAutomated">([\s\S]*?)<\/span>/);
  let effects = {};
  if (effectMatch) {
    effects = parseEffects(effectMatch[1]);
  }

  // Parse tags from card classes
  const validTags = ['BT', 'HL', 'LT', 'TT', 'BD', 'XD', 'XG', 'MV', 'AR', 'CH', 'FA', 'SD', 'OW', 'OA', 'DS'];
  const tags = cardClasses.split(/\s+/).filter(c => validTags.includes(c));

  if (!name || !id) {
    return null;
  }

  return {
    id,
    name,
    section: sectionName,
    tree: treeName === 'Start Skill' ? sectionName : treeName,
    level,
    description: description || undefined,
    effects: Object.keys(effects).length > 0 ? effects : undefined,
    tags: tags.length > 0 ? tags : undefined
  };
}

function parseEffects(effectText) {
  const effects = {};
  
  const statPatterns = [
    { pattern: /\+(\d+)\s*Agility/i, key: 'agility' },
    { pattern: /\+(\d+)\s*Cunning/i, key: 'cunning' },
    { pattern: /\+(\d+)\s*Spirit(?!\s*Armor)/i, key: 'spirit' },
    { pattern: /\+(\d+)\s*Strength/i, key: 'strength' },
    { pattern: /\+(\d+)\s*Lore/i, key: 'lore' },
    { pattern: /\+(\d+)\s*Luck/i, key: 'luck' },
    { pattern: /\+(\d+)\s*Initiative/i, key: 'initiative' },
    { pattern: /\+(\d+)\s*Combat/i, key: 'combat' },
    { pattern: /\+(\d+)\s*(?:Max\s*)?Grit/i, key: 'max_grit' },
    { pattern: /\+(\d+)\s*Health/i, key: 'health' },
    { pattern: /\+(\d+)\s*Sanity/i, key: 'sanity' },
    { pattern: /\+(\d+)\s*Move/i, key: 'move' },
    { pattern: /\+(\d+)\s*Armor/i, key: 'armor' },
    { pattern: /\+(\d+)\s*Spirit\s*Armor/i, key: 'spirit_armor' },
    { pattern: /\+(\d+)\s*Ranged\s*to\s*Hit/i, key: 'ranged_to_hit' },
    { pattern: /\+(\d+)\s*Melee\s*to\s*Hit/i, key: 'melee_to_hit' },
    { pattern: /\+(\d+)\s*Side\s*Bag/i, key: 'side_bag_size' },
    { pattern: /Shots?:\s*(\d+)/i, key: 'shots' },
    { pattern: /Range:\s*(\d+)/i, key: 'range' },
  ];

  for (const { pattern, key } of statPatterns) {
    const match = effectText.match(pattern);
    if (match) {
      effects[key] = parseInt(match[1]);
    }
  }

  return effects;
}

function escapeYamlString(str) {
  if (!str) return '""';
  str = str.replace(/"/g, '\\"');
  if (/[:#\[\]{}|>*&!%@`]/.test(str) || /^[\s-]/.test(str) || str.includes('\n')) {
    return `"${str}"`;
  }
  return `"${str}"`;
}

function generateYaml(allClasses) {
  let yaml = `# Character Abilities for Shadows of Brimstone
# Extracted from kri5.de SOB Character Tracker
# Generated: ${new Date().toISOString()}

`;

  for (const [classKey, data] of Object.entries(allClasses)) {
    yaml += `${classKey}:\n`;

    // Starting abilities (auto-granted)
    if (data.starting_abilities && data.starting_abilities.length > 0) {
      yaml += `  starting_abilities:\n`;
      for (const ability of data.starting_abilities) {
        const key = ability.name.toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_|_$/g, '');
        yaml += `    ${key}:\n`;
        yaml += `      id: ${ability.id}\n`;
        yaml += `      name: ${escapeYamlString(ability.name)}\n`;
        yaml += `      section: ${escapeYamlString(ability.section)}\n`;
        if (ability.description) {
          yaml += `      description: ${escapeYamlString(ability.description)}\n`;
        }
        if (ability.effects && Object.keys(ability.effects).length > 0) {
          yaml += `      effects:\n`;
          for (const [effectKey, effectValue] of Object.entries(ability.effects)) {
            yaml += `        ${effectKey}: ${effectValue}\n`;
          }
        }
        if (ability.tags && ability.tags.length > 0) {
          yaml += `      tags: [${ability.tags.join(', ')}]\n`;
        }
      }
    }

    // Starting skill options (choose one)
    if (data.starting_skill_options && data.starting_skill_options.length > 0) {
      yaml += `  starting_skill_options:\n`;
      for (const ability of data.starting_skill_options) {
        const key = ability.name.toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_|_$/g, '');
        yaml += `    ${key}:\n`;
        yaml += `      id: ${ability.id}\n`;
        yaml += `      name: ${escapeYamlString(ability.name)}\n`;
        yaml += `      section: ${escapeYamlString(ability.section)}\n`;
        if (ability.description) {
          yaml += `      description: ${escapeYamlString(ability.description)}\n`;
        }
        if (ability.effects && Object.keys(ability.effects).length > 0) {
          yaml += `      effects:\n`;
          for (const [effectKey, effectValue] of Object.entries(ability.effects)) {
            yaml += `        ${effectKey}: ${effectValue}\n`;
          }
        }
        if (ability.tags && ability.tags.length > 0) {
          yaml += `      tags: [${ability.tags.join(', ')}]\n`;
        }
      }
    }

    // Future abilities (skill trees)
    if (data.future_abilities && data.future_abilities.length > 0) {
      // Group by tree
      const trees = {};
      for (const ability of data.future_abilities) {
        const treeName = ability.tree || 'General';
        if (!trees[treeName]) trees[treeName] = [];
        trees[treeName].push(ability);
      }

      yaml += `  skill_trees:\n`;
      for (const [treeName, treeAbilities] of Object.entries(trees)) {
        const treeKey = treeName.toLowerCase().replace(/[^a-z0-9]+/g, '_').replace(/^_|_$/g, '') || 'general';
        yaml += `    ${treeKey}:\n`;

        // Sort by level
        treeAbilities.sort((a, b) => (a.level || 0) - (b.level || 0));

        for (const ability of treeAbilities) {
          yaml += `      - id: ${ability.id}\n`;
          yaml += `        name: ${escapeYamlString(ability.name)}\n`;
          if (ability.level) {
            yaml += `        level: ${ability.level}\n`;
          }
          if (ability.description) {
            yaml += `        description: ${escapeYamlString(ability.description)}\n`;
          }
          if (ability.effects && Object.keys(ability.effects).length > 0) {
            yaml += `        effects:\n`;
            for (const [effectKey, effectValue] of Object.entries(ability.effects)) {
              yaml += `          ${effectKey}: ${effectValue}\n`;
            }
          }
          if (ability.tags && ability.tags.length > 0) {
            yaml += `        tags: [${ability.tags.join(', ')}]\n`;
          }
        }
      }
    }

    yaml += '\n';
  }

  // Add tag legend
  yaml += `# Tag Legend:
# BT - Important while in Battle
# HL - Allows to Heal Wounds or Sanity Damage
# LT - Gives a bonus on finding Money, Loot or gaining XP
# TT - Allows Time Travel to Re-draw or Re-roll
# BD - Gives additional Dice on Attacks or Ability Tests
# XD - Does extra Damage
# XG - Allows to Recover Grit or Class Ability Tokens
# MV - Bonus on Move, Initiative or Escape Tests
# AR - Provides Armor, Defense or Protection to Status Effects
# CH - Affects Critical Hits
# FA - Free Attack
# SD - Affects the Darkness or Growing Dread Cards
# OW - Important while in Other World
# OA - Can be used Once per Adventure or at special Events
# DS - Dark Stone related
`;

  return yaml;
}

async function main() {
  console.log('Parsing character abilities from HTML files...\n');

  const allClasses = {};

  // Get all HTML files
  const files = fs.readdirSync(CLASS_ABILITIES_DIR)
    .filter(f => f.endsWith('.html'))
    .sort();

  console.log(`Found ${files.length} HTML files to process.\n`);

  for (const file of files) {
    const className = file.replace('.html', '');
    const classKey = classNameMap[className] || className.toLowerCase().replace(/[^a-z0-9]+/g, '_');

    console.log(`Processing: ${className} -> ${classKey}`);

    const filePath = path.join(CLASS_ABILITIES_DIR, file);
    const html = fs.readFileSync(filePath, 'utf8');

    const abilities = extractAbilitiesFromHtml(html);
    // Note: Stats from HTML files are not class-specific (all show U.S. Marshal defaults)
    // Stats should be maintained in hero_classes.yml instead

    allClasses[classKey] = abilities;

    const totalAbilities = abilities.starting_abilities.length + 
                          abilities.starting_skill_options.length + 
                          abilities.future_abilities.length;

    console.log(`  - Starting abilities: ${abilities.starting_abilities.length}`);
    console.log(`  - Skill options: ${abilities.starting_skill_options.length}`);
    console.log(`  - Future abilities: ${abilities.future_abilities.length}`);
    console.log(`  - Total: ${totalAbilities}`);
  }

  // Generate YAML
  const yaml = generateYaml(allClasses);

  // Write to file
  fs.writeFileSync(OUTPUT_FILE, yaml, 'utf8');

  console.log(`\n✓ Generated ${OUTPUT_FILE}`);
  console.log(`  Total classes: ${Object.keys(allClasses).length}`);
}

main().catch(console.error);
