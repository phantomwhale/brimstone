/**
 * Scrape character abilities from kri5.de SOB Character Tracker
 * 
 * Prerequisites:
 *   npm install playwright
 * 
 * Usage:
 *   node scripts/scrape_abilities.js
 * 
 * Output:
 *   config/abilities.yml
 */

const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const BASE_URL = 'https://kri5.de/SOB';
// Your kri5.de/SOB login, read from the environment so it never lands in the repo.
const USERNAME = process.env.SOB_USERNAME;
const PASSWORD = process.env.SOB_PASSWORD;
if (!USERNAME || !PASSWORD) {
  console.error('Set SOB_USERNAME and SOB_PASSWORD to your kri5.de/SOB login.');
  process.exit(1);
}

async function login(page) {
  console.log('Navigating to login page...');
  await page.goto(`${BASE_URL}/login.php`);
  
  console.log('Filling login form...');
  await page.fill('input[name="username"]', USERNAME);
  await page.fill('input[name="password"]', PASSWORD);
  
  console.log('Submitting login...');
  await page.click('input[type="submit"][value="Login"]');
  
  // Wait for navigation after login
  await page.waitForLoadState('networkidle');
  
  console.log('Logged in successfully!');
}

async function findCharacterClasses(page) {
  console.log('Looking for character class list...');
  
  // Try to find navigation or links to character classes
  // This will need to be adjusted based on actual site structure
  const links = await page.$$eval('a', anchors => 
    anchors.map(a => ({ href: a.href, text: a.textContent.trim() }))
  );
  
  console.log('Found links:', links.filter(l => l.text).slice(0, 20));
  return links;
}

async function explorePageStructure(page) {
  console.log('\n=== Exploring page structure ===');
  
  // Get current URL
  const currentUrl = page.url();
  console.log('Current URL:', currentUrl);
  
  // Get page title
  const title = await page.title();
  console.log('Page title:', title);
  
  // Get all navigation elements
  const navItems = await page.$$eval('nav a, .nav a, .navbar a, .menu a, [class*="nav"] a', 
    els => els.map(el => ({ href: el.href, text: el.textContent.trim() }))
  );
  console.log('Navigation items:', navItems);
  
  // Get all headings
  const headings = await page.$$eval('h1, h2, h3', 
    els => els.map(el => el.textContent.trim())
  );
  console.log('Headings:', headings);
  
  // Get main content area text
  const bodyText = await page.$$eval('body', els => els[0]?.textContent?.substring(0, 2000));
  console.log('Page content preview:', bodyText?.replace(/\s+/g, ' ').substring(0, 500));
  
  // Look for any select dropdowns (often used for character class selection)
  const selects = await page.$$eval('select', els => 
    els.map(el => ({
      name: el.name,
      id: el.id,
      options: Array.from(el.options).map(o => ({ value: o.value, text: o.textContent.trim() }))
    }))
  );
  console.log('Select dropdowns:', JSON.stringify(selects, null, 2));
  
  // Look for buttons
  const buttons = await page.$$eval('button, input[type="button"], input[type="submit"]', 
    els => els.map(el => ({ text: el.textContent?.trim() || el.value, id: el.id, class: el.className }))
  );
  console.log('Buttons:', buttons);
  
  return { navItems, headings, selects, buttons };
}

async function scrapeAbilities(page) {
  const abilities = {};
  
  // This function will need to be customized based on actual site structure
  // For now, let's explore what's available
  
  const structure = await explorePageStructure(page);
  
  // If there are character class selects, iterate through them
  if (structure.selects.length > 0) {
    for (const select of structure.selects) {
      if (select.options.length > 1) {
        console.log(`\nFound select with ${select.options.length} options:`, select.name || select.id);
        for (const option of select.options) {
          console.log(`  - ${option.value}: ${option.text}`);
        }
      }
    }
  }
  
  return abilities;
}

async function navigateAndDiscover(page) {
  console.log('\n=== Discovering site structure ===');
  
  // Get all links on the page
  const allLinks = await page.$$eval('a[href]', anchors => 
    anchors.map(a => ({ 
      href: a.href, 
      text: a.textContent.trim(),
      classes: a.className
    })).filter(l => l.href.includes('kri5.de'))
  );
  
  console.log('\nAll internal links:');
  const uniqueLinks = [...new Map(allLinks.map(l => [l.href, l])).values()];
  uniqueLinks.forEach(l => console.log(`  ${l.text || '[no text]'}: ${l.href}`));
  
  // Look for links that might lead to character/class/ability pages
  const relevantKeywords = ['character', 'class', 'hero', 'ability', 'skill', 'create', 'new', 'list', 'view'];
  const relevantLinks = uniqueLinks.filter(l => 
    relevantKeywords.some(kw => 
      l.href.toLowerCase().includes(kw) || l.text.toLowerCase().includes(kw)
    )
  );
  
  if (relevantLinks.length > 0) {
    console.log('\nPotentially relevant links:');
    relevantLinks.forEach(l => console.log(`  ${l.text}: ${l.href}`));
  }
  
  return uniqueLinks;
}

async function scrapeCharacterCreationPage(page) {
  console.log('\n=== Looking for character creation/class data ===');
  
  // Try common URLs for character-related pages
  const possibleUrls = [
    `${BASE_URL}/character.php`,
    `${BASE_URL}/characters.php`,
    `${BASE_URL}/create.php`,
    `${BASE_URL}/new.php`,
    `${BASE_URL}/hero.php`,
    `${BASE_URL}/heroes.php`,
    `${BASE_URL}/class.php`,
    `${BASE_URL}/classes.php`,
    `${BASE_URL}/abilities.php`,
    `${BASE_URL}/skills.php`,
    `${BASE_URL}/index.php`,
    `${BASE_URL}/main.php`,
    `${BASE_URL}/dashboard.php`,
    `${BASE_URL}/home.php`,
  ];
  
  for (const url of possibleUrls) {
    try {
      console.log(`\nTrying: ${url}`);
      const response = await page.goto(url, { timeout: 5000 });
      if (response && response.status() === 200) {
        const content = await page.content();
        if (!content.includes('login.php') && !content.includes('Login')) {
          console.log(`  SUCCESS - Found accessible page!`);
          await explorePageStructure(page);
          
          // Take a screenshot for debugging
          const screenshotName = url.split('/').pop().replace('.php', '') || 'page';
          await page.screenshot({ path: `scripts/screenshots/${screenshotName}.png`, fullPage: true });
          console.log(`  Screenshot saved: scripts/screenshots/${screenshotName}.png`);
        }
      }
    } catch (e) {
      console.log(`  Not found or error: ${e.message}`);
    }
  }
}

async function deepScrapeAbilities(page, characterClasses) {
  const allAbilities = {};
  
  for (const charClass of characterClasses) {
    console.log(`\nScraping abilities for: ${charClass.name}`);
    
    // Navigate to the character class page
    // This will need adjustment based on actual URL structure
    try {
      // Try to select/navigate to this class
      // Implementation depends on site structure
      
      // Extract abilities - adjust selectors based on actual HTML
      const abilities = await page.$$eval('.ability, .skill, [class*="ability"], [class*="skill"]', els =>
        els.map(el => ({
          name: el.querySelector('.name, .title, h3, h4')?.textContent?.trim(),
          description: el.querySelector('.description, .desc, p')?.textContent?.trim(),
          level: el.querySelector('.level, .lvl')?.textContent?.trim(),
        }))
      );
      
      if (abilities.length > 0) {
        allAbilities[charClass.key] = abilities;
        console.log(`  Found ${abilities.length} abilities`);
      }
    } catch (e) {
      console.log(`  Error scraping ${charClass.name}: ${e.message}`);
    }
  }
  
  return allAbilities;
}

function convertToYaml(abilities) {
  let yaml = "# Character Abilities for Shadows of Brimstone\n";
  yaml += "# Scraped from kri5.de SOB Character Tracker\n";
  yaml += `# Generated: ${new Date().toISOString()}\n\n`;
  
  for (const [className, classAbilities] of Object.entries(abilities)) {
    yaml += `${className}:\n`;
    yaml += `  abilities:\n`;
    
    for (const ability of classAbilities) {
      if (ability.name) {
        const key = ability.name.toLowerCase().replace(/[^a-z0-9]+/g, '_');
        yaml += `    ${key}:\n`;
        yaml += `      name: "${ability.name}"\n`;
        if (ability.description) {
          yaml += `      description: "${ability.description.replace(/"/g, '\\"')}"\n`;
        }
        if (ability.level) {
          yaml += `      level: ${ability.level}\n`;
        }
        yaml += `\n`;
      }
    }
  }
  
  return yaml;
}

async function main() {
  // Create screenshots directory
  const screenshotsDir = path.join(__dirname, 'screenshots');
  if (!fs.existsSync(screenshotsDir)) {
    fs.mkdirSync(screenshotsDir, { recursive: true });
  }
  
  console.log('Starting browser...');
  const browser = await chromium.launch({ 
    headless: false,  // Set to true for production, false to see what's happening
    slowMo: 100       // Slow down actions for debugging
  });
  
  const context = await browser.newContext();
  const page = await context.newPage();
  
  try {
    // Login
    await login(page);
    
    // Take screenshot after login
    await page.screenshot({ path: `${screenshotsDir}/after_login.png`, fullPage: true });
    console.log('Screenshot saved: scripts/screenshots/after_login.png');
    
    // Explore the page structure
    await explorePageStructure(page);
    
    // Navigate and discover available pages
    const links = await navigateAndDiscover(page);
    
    // Try to find character creation or class pages
    await scrapeCharacterCreationPage(page);
    
    // The actual scraping logic will need to be customized based on what we find
    // For now, let's output what we've discovered
    
    console.log('\n=== MANUAL INVESTIGATION NEEDED ===');
    console.log('Please review the screenshots in scripts/screenshots/');
    console.log('and update this script with the correct selectors and navigation paths.');
    console.log('\nThe site structure has been explored. Check the console output above');
    console.log('for links and page elements that might contain ability data.');
    
  } catch (error) {
    console.error('Error:', error);
    await page.screenshot({ path: `${screenshotsDir}/error.png`, fullPage: true });
  } finally {
    // Keep browser open for manual inspection (comment out for production)
    console.log('\nBrowser will stay open for 60 seconds for manual inspection...');
    console.log('Press Ctrl+C to close earlier.');
    await new Promise(resolve => setTimeout(resolve, 60000));
    
    await browser.close();
  }
}

main().catch(console.error);
