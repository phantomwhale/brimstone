#!/usr/bin/env python3
"""
Extract upgrade chart data from hero class images using LM Studio's vision model.

Usage:
    python scripts/extract_upgrade_chart.py <hero_class_name>
    python scripts/extract_upgrade_chart.py geisha
    python scripts/extract_upgrade_chart.py --all-unverified
    python scripts/extract_upgrade_chart.py --list

The script will:
1. Find the upgrade chart image for the specified hero class
2. Send it to LM Studio's vision model for extraction
3. Write the results to reference/extracted_upgrades/<hero_class>_upgrades.md
"""

import argparse
import base64
import json
import os
import sys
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

# Hero class to upgrade chart image mapping (from progress notes)
HERO_IMAGE_MAP = {
    "assassin": "kJJZnA0.png",
    "bandido": "LPdTalA.jpg",
    "cowboy": "FAmm9Zv.jpg",
    "daimyo": "SSI9ldE.png",
    "dark_stone_shaman": "yhwyeww.jpg",
    "drifter": "BMylda1.jpg",
    "enforcer": "kp1UQGl.png",
    "frontier_doc": "d6P56Vm.jpg",
    "gambler": "gqxeGip.jpg",
    "geisha": "Y9C8drL.png",
    "gunslinger": "J8KuEaH.jpg",
    "indian_scout": "y2GMzlR.jpg",
    "jargono_native": "9h6MGmG.jpg",
    "kitsune": "bsQKvWO.png",
    "lawman": "2kuwRDl.jpg",
    "orphan": "qtkTOit.jpg",
    "outlaw": "Z9hizzU.jpg",
    "preacher": "ApxfR6Y.jpg",
    "prospector": "1ADfbJm.jpg",
    "rancher": "F2BH4aW.jpg",
    "saloon_girl": "rPlZRxp.jpg",
    "samurai_warrior": "2iL6HNO.png",
    "soldier": "DhYJXiO.png",
    "sorceress": "afHxhDH.png",
    "sumo": "KaXsywp.png",
    "traveling_monk": "g1TYEis.png",
    "trederran_veteran": "qjLQVXH.jpg",
    "us_marshal": "XkzYf7M.jpg",
    "wandering_samurai": "zi7KEuJ.jpg",
}

# Classes already verified per progress notes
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
- **Name**: The upgrade title
- **Level**: Position in tree (1=top/first, 2, 3, 4=bottom/last)
- **Description**: The full rules text explaining what the upgrade does
- **Effects**: Any stat bonuses shown (e.g., +1 Health, +1 Combat, Defense 3+)
- **Tags**: Any ability type indicators (if visible)

Output format - use this exact markdown structure:

# [Hero Class Name] Upgrade Chart

## Tree: [Tree Name]

### Level 1: [Upgrade Name]
**Description:** [Full description text]
**Effects:** [Any stat effects, or "None"]
**Tags:** [Any tags visible, or "None visible"]

### Level 2: [Upgrade Name]
...

## Tree: [Next Tree Name]
...

Important notes:
- Read ALL text carefully - this is game rules data that must be accurate
- Include the COMPLETE description text, not summaries
- Note any Defense values (like "Defense 3+" or "Defense 4+")
- Note any Willpower values (like "Willpower 3+")
- If text is hard to read, indicate with [unclear] but make your best attempt
- Each tree typically has 4 upgrades (levels 1-4)
- There are usually 4 skill trees per hero class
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


def call_vision_model(image_path: Path, hero_class: str, api_url: str = LM_STUDIO_URL) -> str:
    """Send the image to LM Studio's vision model and get the extraction."""
    
    # Encode image
    base64_image = encode_image_to_base64(image_path)
    mime_type = get_image_mime_type(image_path)
    
    # Build the request
    payload = {
        "model": "local-model",  # LM Studio uses this for loaded model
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
        "temperature": 0.1,  # Low temperature for accurate extraction
    }
    
    print(f"Sending request to LM Studio at {api_url}...")
    
    try:
        response = requests.post(
            api_url,
            headers={"Content-Type": "application/json"},
            json=payload,
            timeout=300  # 5 minute timeout for large images
        )
        response.raise_for_status()
    except requests.exceptions.ConnectionError:
        print("Error: Could not connect to LM Studio.")
        print("Make sure LM Studio is running with a vision model loaded.")
        print(f"Expected endpoint: {api_url}")
        sys.exit(1)
    except requests.exceptions.Timeout:
        print("Error: Request timed out. The model may be processing a large image.")
        sys.exit(1)
    except requests.exceptions.HTTPError as e:
        print(f"Error: HTTP {e.response.status_code}")
        print(e.response.text)
        sys.exit(1)
    
    result = response.json()
    
    if "choices" not in result or len(result["choices"]) == 0:
        print("Error: Unexpected response format from LM Studio")
        print(json.dumps(result, indent=2))
        sys.exit(1)
    
    return result["choices"][0]["message"]["content"]


def extract_hero_upgrades(hero_class: str, api_url: str = LM_STUDIO_URL) -> Path:
    """Extract upgrade data for a specific hero class."""
    
    # Normalize hero class name
    hero_key = hero_class.lower().replace(" ", "_").replace("-", "_")
    
    if hero_key not in HERO_IMAGE_MAP:
        print(f"Error: Unknown hero class '{hero_class}'")
        print(f"Available classes: {', '.join(sorted(HERO_IMAGE_MAP.keys()))}")
        sys.exit(1)
    
    image_filename = HERO_IMAGE_MAP[hero_key]
    image_path = TTS_FILES_DIR / image_filename
    
    if not image_path.exists():
        print(f"Error: Image file not found: {image_path}")
        sys.exit(1)
    
    print(f"Processing: {hero_key}")
    print(f"Image: {image_path}")
    
    # Call the vision model
    extracted_text = call_vision_model(image_path, hero_key, api_url)
    
    # Ensure output directory exists
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    
    # Write output
    output_path = OUTPUT_DIR / f"{hero_key}_upgrades.md"
    
    header = f"""# {hero_key.replace('_', ' ').title()} - Extracted Upgrade Data

**Source Image:** `reference/TTS-files/{image_filename}`
**Extracted:** {__import__('datetime').datetime.now().strftime('%Y-%m-%d %H:%M')}

---

"""
    
    with open(output_path, "w") as f:
        f.write(header)
        f.write(extracted_text)
    
    print(f"Output written to: {output_path}")
    return output_path


def list_classes():
    """List all available hero classes and their verification status."""
    print("Available Hero Classes:\n")
    print(f"{'Class':<25} {'Image':<20} {'Status'}")
    print("-" * 60)
    
    for hero_class in sorted(HERO_IMAGE_MAP.keys()):
        image = HERO_IMAGE_MAP[hero_class]
        status = "VERIFIED" if hero_class in VERIFIED_CLASSES else "Not verified"
        print(f"{hero_class:<25} {image:<20} {status}")
    
    print(f"\nTotal: {len(HERO_IMAGE_MAP)} classes")
    print(f"Verified: {len(VERIFIED_CLASSES)}")
    print(f"Remaining: {len(HERO_IMAGE_MAP) - len(VERIFIED_CLASSES)}")


def get_unverified_classes():
    """Get list of classes that haven't been verified yet."""
    return [c for c in HERO_IMAGE_MAP.keys() if c not in VERIFIED_CLASSES]


def main():
    parser = argparse.ArgumentParser(
        description="Extract upgrade chart data from hero class images using LM Studio"
    )
    parser.add_argument(
        "hero_class",
        nargs="?",
        help="Hero class name (e.g., 'geisha', 'sorceress')"
    )
    parser.add_argument(
        "--list",
        action="store_true",
        help="List all available hero classes"
    )
    parser.add_argument(
        "--all-unverified",
        action="store_true",
        help="Process all unverified classes"
    )
    parser.add_argument(
        "--url",
        default=LM_STUDIO_URL,
        help=f"LM Studio API URL (default: {LM_STUDIO_URL})"
    )
    
    args = parser.parse_args()
    
    # Update URL if provided
    api_url = args.url
    
    if args.list:
        list_classes()
        return
    
    if args.all_unverified:
        unverified = get_unverified_classes()
        if not unverified:
            print("All classes have been verified!")
            return
        
        print(f"Processing {len(unverified)} unverified classes...\n")
        for hero_class in unverified:
            try:
                extract_hero_upgrades(hero_class, api_url)
                print()
            except Exception as e:
                print(f"Error processing {hero_class}: {e}\n")
        return
    
    if not args.hero_class:
        parser.print_help()
        print("\nExample usage:")
        print("  python scripts/extract_upgrade_chart.py geisha")
        print("  python scripts/extract_upgrade_chart.py --list")
        print("  python scripts/extract_upgrade_chart.py --all-unverified")
        sys.exit(1)
    
    extract_hero_upgrades(args.hero_class, api_url)


if __name__ == "__main__":
    main()
