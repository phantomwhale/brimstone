#!/usr/bin/env python3
"""
Extract upgrade chart data from ALL hero class images (including verified ones)
for reconciliation against existing YAML data.

This script processes all available TTS upgrade chart images and outputs
the extracted data to reference/extracted_upgrades/ for comparison.

Usage:
    python scripts/extract_all_upgrade_charts.py
    python scripts/extract_all_upgrade_charts.py --only-verified
    python scripts/extract_all_upgrade_charts.py --class cowboy
    python scripts/extract_all_upgrade_charts.py --batch 5  # Process 5 at a time
"""

import argparse
import base64
import json
import os
import sys
import time
from datetime import datetime
from pathlib import Path

try:
    import requests
except ImportError:
    print("Error: requests library required. Install with: pip install requests")
    sys.exit(1)

# Configuration
LM_STUDIO_URL = "http://127.0.0.1:1234/v1/chat/completions"
REFERENCE_DIR = Path(__file__).parent.parent / "reference"
TTS_FILES_DIR = REFERENCE_DIR / "TTS-files"
OUTPUT_DIR = REFERENCE_DIR / "extracted_upgrades"

# Complete hero class to upgrade chart image mapping
HERO_IMAGE_MAP = {
    # Western Classes
    "bandido": "LPdTalA.jpg",
    "cowboy": "FAmm9Zv.jpg",
    "dark_stone_shaman": "yhwyeww.jpg",
    "drifter": "BMylda1.jpg",
    "frontier_doc": "d6P56Vm.jpg",
    "gambler": "gqxeGip.jpg",
    "gunslinger": "J8KuEaH.jpg",
    "indian_scout": "y2GMzlR.jpg",
    "jargono_native": "9h6MGmG.jpg",
    "lawman": "2kuwRDl.jpg",
    "orphan": "qtkTOit.jpg",
    "outlaw": "Z9hizzU.jpg",
    "preacher": "ApxfR6Y.jpg",
    "prospector": "1ADfbJm.jpg",
    "rancher": "F2BH4aW.jpg",
    "saloon_girl": "rPlZRxp.jpg",
    "us_marshal": "XkzYf7M.jpg",
    
    # Forbidden Fortress Classes
    "assassin": "kJJZnA0.png",
    "daimyo": "SSI9ldE.png",
    "enforcer": "kp1UQGl.png",
    "geisha": "Y9C8drL.png",
    "kitsune": "bsQKvWO.png",
    "samurai_warrior": "2iL6HNO.png",
    "soldier": "DhYJXiO.png",
    "sorceress": "afHxhDH.png",
    "sumo": "KaXsywp.png",
    "traveling_monk": "g1TYEis.png",
    
    # Expansion Classes
    "trederran_veteran": "qjLQVXH.jpg",
    "wandering_samurai": "zi7KEuJ.jpg",
}

# Classes previously verified manually (from progress notes)
VERIFIED_CLASSES = [
    "cowboy", "frontier_doc", "daimyo", "kitsune", "wandering_samurai",
    "enforcer", "jargono_native", "dark_stone_shaman", "gambler", "drifter",
    "orphan", "outlaw", "prospector", "gunslinger", "indian_scout",
    "lawman", "preacher", "rancher", "saloon_girl", "us_marshal", "bandido"
]

EXTRACTION_PROMPT = """You are analyzing an upgrade chart image from the board game "Shadows of Brimstone".

This image shows skill trees/upgrade paths for a hero class. Please extract ALL upgrade information visible in the image.

For each skill tree column, identify:
1. The tree name (usually at the top of each column)
2. Each upgrade in the tree (typically 4 levels per tree)

For each upgrade, extract:
- **Name**: The upgrade title (exact spelling)
- **Level**: Position in tree (1=top/first, 2, 3, 4=bottom/last)
- **Description**: The COMPLETE rules text explaining what the upgrade does
- **Effects**: Any stat bonuses shown (e.g., +1 Health, +1 Combat, Defense 3+, +1 Max Grit, +1 Max Fury, +1 Mana, etc.)
- **Tags**: Any ability type indicators visible

Output format - use this exact markdown structure:

# [Hero Class Name] Upgrade Chart

## Tree: [Tree Name]

### Level 1: [Upgrade Name]
**Description:** [Full description text - be thorough and accurate]
**Effects:** [List ALL stat effects, or "None"]
**Tags:** [Any tags visible, or "None visible"]

### Level 2: [Upgrade Name]
...

## Tree: [Next Tree Name]
...

IMPORTANT NOTES:
- Read ALL text carefully - this is game rules data that must be EXACT
- Include the COMPLETE description text, not summaries
- Note Defense values (like "Defense 3+" or "Defense 4+") 
- Note Willpower values (like "Willpower 3+")
- Note To Hit values (like "Melee To Hit 3+", "Ranged To Hit 2+")
- Note Max Fury, Max Ki, Max Grit, Mana effects
- If text is unclear, indicate with [unclear] but make your best attempt
- Each tree typically has 4 upgrades (levels 1-4)
- There are usually 4 skill trees per hero class
- Pay attention to punctuation and exact wording
"""


def encode_image_to_base64(image_path: Path) -> str:
    """Read an image file and encode it as base64."""
    with open(image_path, "rb") as f:
        return base64.b64encode(f.read()).decode("utf-8")


def get_image_mime_type(image_path: Path) -> str:
    """Get the MIME type based on file extension."""
    suffix = image_path.suffix.lower()
    mime_types = {
        ".jpg": "image/jpeg",
        ".jpeg": "image/jpeg",
        ".png": "image/png",
        ".gif": "image/gif",
        ".webp": "image/webp",
    }
    return mime_types.get(suffix, "image/jpeg")


def call_vision_model(image_path: Path, hero_class: str, api_url: str) -> str:
    """Send the image to LM Studio's vision model and get the extraction."""
    
    base64_image = encode_image_to_base64(image_path)
    mime_type = get_image_mime_type(image_path)
    
    payload = {
        "model": "local-model",
        "messages": [
            {
                "role": "user",
                "content": [
                    {
                        "type": "text",
                        "text": f"This is the upgrade chart for the {hero_class.replace('_', ' ').title()} class.\n\n{EXTRACTION_PROMPT}"
                    },
                    {
                        "type": "image_url",
                        "image_url": {
                            "url": f"data:{mime_type};base64,{base64_image}"
                        }
                    }
                ]
            }
        ],
        "max_tokens": 4096,
        "temperature": 0.1,
    }
    
    print(f"  Sending request to LM Studio...")
    
    try:
        response = requests.post(
            api_url,
            headers={"Content-Type": "application/json"},
            json=payload,
            timeout=300
        )
        response.raise_for_status()
    except requests.exceptions.ConnectionError:
        print("  ERROR: Could not connect to LM Studio.")
        print(f"  Make sure LM Studio is running with a vision model loaded.")
        print(f"  Expected endpoint: {api_url}")
        return None
    except requests.exceptions.Timeout:
        print("  ERROR: Request timed out.")
        return None
    except requests.exceptions.HTTPError as e:
        print(f"  ERROR: HTTP {e.response.status_code}")
        print(f"  {e.response.text[:500]}")
        return None
    
    result = response.json()
    
    if "choices" not in result or len(result["choices"]) == 0:
        print("  ERROR: Unexpected response format")
        return None
    
    return result["choices"][0]["message"]["content"]


def extract_hero_upgrades(hero_class: str, api_url: str, force: bool = False) -> Path:
    """Extract upgrade data for a specific hero class."""
    
    hero_key = hero_class.lower().replace(" ", "_").replace("-", "_")
    
    if hero_key not in HERO_IMAGE_MAP:
        print(f"  ERROR: Unknown hero class '{hero_class}'")
        return None
    
    image_filename = HERO_IMAGE_MAP[hero_key]
    image_path = TTS_FILES_DIR / image_filename
    output_path = OUTPUT_DIR / f"{hero_key}_upgrades.md"
    
    # Check if already extracted (unless force)
    if output_path.exists() and not force:
        print(f"  Skipping {hero_key} - already extracted (use --force to re-extract)")
        return output_path
    
    if not image_path.exists():
        print(f"  ERROR: Image file not found: {image_path}")
        return None
    
    print(f"Processing: {hero_key}")
    print(f"  Image: {image_filename}")
    
    extracted_text = call_vision_model(image_path, hero_key, api_url)
    
    if extracted_text is None:
        return None
    
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    
    header = f"""# {hero_key.replace('_', ' ').title()} - Extracted Upgrade Data

**Source Image:** `reference/TTS-files/{image_filename}`
**Extracted:** {datetime.now().strftime('%Y-%m-%d %H:%M')}
**Verification Status:** {'Previously verified' if hero_key in VERIFIED_CLASSES else 'New extraction'}

---

"""
    
    with open(output_path, "w") as f:
        f.write(header)
        f.write(extracted_text)
    
    print(f"  Output: {output_path.name}")
    return output_path


def list_classes():
    """List all available hero classes and their status."""
    print("Available Hero Classes:\n")
    print(f"{'Class':<25} {'Image':<20} {'Verified':<12} {'Extracted'}")
    print("-" * 75)
    
    for hero_class in sorted(HERO_IMAGE_MAP.keys()):
        image = HERO_IMAGE_MAP[hero_class]
        verified = "Yes" if hero_class in VERIFIED_CLASSES else "No"
        output_path = OUTPUT_DIR / f"{hero_class}_upgrades.md"
        extracted = "Yes" if output_path.exists() else "No"
        print(f"{hero_class:<25} {image:<20} {verified:<12} {extracted}")
    
    print(f"\nTotal: {len(HERO_IMAGE_MAP)} classes")
    print(f"Previously verified: {len(VERIFIED_CLASSES)}")
    
    extracted_count = sum(1 for h in HERO_IMAGE_MAP if (OUTPUT_DIR / f"{h}_upgrades.md").exists())
    print(f"Extracted: {extracted_count}")


def main():
    parser = argparse.ArgumentParser(
        description="Extract upgrade chart data from ALL hero class images for reconciliation"
    )
    parser.add_argument(
        "--list",
        action="store_true",
        help="List all available hero classes and their status"
    )
    parser.add_argument(
        "--only-verified",
        action="store_true",
        help="Only process classes that were previously manually verified"
    )
    parser.add_argument(
        "--class",
        dest="hero_class",
        help="Process a specific hero class"
    )
    parser.add_argument(
        "--all",
        action="store_true",
        help="Process ALL classes (including already extracted)"
    )
    parser.add_argument(
        "--force",
        action="store_true",
        help="Re-extract even if output file already exists"
    )
    parser.add_argument(
        "--batch",
        type=int,
        default=0,
        help="Process N classes at a time (0 = all)"
    )
    parser.add_argument(
        "--delay",
        type=float,
        default=2.0,
        help="Delay between extractions in seconds (default: 2.0)"
    )
    parser.add_argument(
        "--url",
        default=LM_STUDIO_URL,
        help=f"LM Studio API URL (default: {LM_STUDIO_URL})"
    )
    
    args = parser.parse_args()
    
    if args.list:
        list_classes()
        return
    
    if args.hero_class:
        extract_hero_upgrades(args.hero_class, args.url, args.force)
        return
    
    # Determine which classes to process
    if args.only_verified:
        classes_to_process = VERIFIED_CLASSES
        print(f"Processing {len(classes_to_process)} previously verified classes...\n")
    elif args.all:
        classes_to_process = list(HERO_IMAGE_MAP.keys())
        print(f"Processing all {len(classes_to_process)} classes...\n")
    else:
        # Default: process verified classes that haven't been extracted yet
        classes_to_process = [
            c for c in VERIFIED_CLASSES 
            if not (OUTPUT_DIR / f"{c}_upgrades.md").exists() or args.force
        ]
        if not classes_to_process:
            print("All verified classes have been extracted.")
            print("Use --all to process all classes, or --force to re-extract.")
            return
        print(f"Processing {len(classes_to_process)} classes...\n")
    
    # Apply batch limit if specified
    if args.batch > 0:
        classes_to_process = classes_to_process[:args.batch]
        print(f"(Limited to batch of {args.batch})\n")
    
    # Process classes
    successful = 0
    failed = 0
    skipped = 0
    
    for i, hero_class in enumerate(classes_to_process):
        if i > 0 and args.delay > 0:
            time.sleep(args.delay)
        
        result = extract_hero_upgrades(hero_class, args.url, args.force)
        
        if result is None:
            failed += 1
        elif "Skipping" in str(result):
            skipped += 1
        else:
            successful += 1
        
        print()
    
    # Summary
    print("=" * 50)
    print(f"Extraction complete!")
    print(f"  Successful: {successful}")
    print(f"  Skipped: {skipped}")
    print(f"  Failed: {failed}")
    print(f"\nOutput directory: {OUTPUT_DIR}")


if __name__ == "__main__":
    main()
