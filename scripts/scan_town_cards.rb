#!/usr/bin/env ruby
# frozen_string_literal: true

# Script to scan town item cards from Shadows of Brimstone using LM Studio's vision model
# and extract data for the Rails app's config/town_items.yml

require 'net/http'
require 'uri'
require 'json'
require 'base64'
require 'yaml'
require 'fileutils'

# Configuration
LM_STUDIO_URL = ENV.fetch('LM_STUDIO_URL', 'http://localhost:1234')
MODEL_NAME = ENV.fetch('LM_STUDIO_MODEL', 'qwen/qwen2.5-vl-7b')
CARDS_DIR = ENV.fetch('CARDS_DIR', '/Users/ben/Library/CloudStorage/GoogleDrive-ben.turner@gmail.com/.shortcut-targets-by-id/1yRW3y0VWUOey4ECK8mbL9UYyVpNfshJy/Brimstone Revised/Town Items/Old West')
OUTPUT_FILE = ENV.fetch('OUTPUT_FILE', File.join(__dir__, '..', 'config', 'town_items_extracted.yml'))
MAX_CARDS = ENV.fetch('MAX_CARDS', '0').to_i  # 0 = process all
DRY_RUN = ENV.fetch('DRY_RUN', 'false') == 'true'
START_FROM = ENV.fetch('START_FROM', '0').to_i  # Skip first N cards (for resuming)

# Location mapping based on folder names
LOCATION_MAP = {
  'Blacksmith' => 'blacksmith',
  'Church' => 'church',
  'Doc_s Office' => 'doctors_office',
  'Docs Office' => 'doctors_office',
  'Frontier Outpost' => 'frontier_outpost',
  'Gambling Hall' => 'gambling_hall',
  'General Store' => 'general_store',
  'Indian Trading Post' => 'indian_trading_post',
  'Mutant Quarter' => 'mutant_quarter',
  'Saloon' => 'saloon',
  'Sheriff_s Office' => 'sheriffs_office',
  'Sheriffs Office' => 'sheriffs_office',
  'Smuggler_s Den' => 'smugglers_den',
  'Smugglers Den' => 'smugglers_den',
  'Street Market' => 'street_market'
}.freeze

# Files to skip (back cards, dividers, etc.)
SKIP_PATTERNS = [
  /Back/i,
  /Divider/i,
  /\.DS_Store/,
  /Bounty/i,       # Bounty cards are a different type
  /Curse/i,        # Curse cards are a different type
  /Location Event/i, # Location events are different
  /Special Town Type/i # Special town type events
].freeze

class CardScanner
  def initialize
    @uri = URI.parse("#{LM_STUDIO_URL}/v1/chat/completions")
    @http = Net::HTTP.new(@uri.host, @uri.port)
    @http.read_timeout = 120
    @http.open_timeout = 30
  end

  def scan_card(image_path)
    puts "  Scanning: #{File.basename(image_path)}"
    
    # Read and encode image
    image_data = File.binread(image_path)
    base64_image = Base64.strict_encode64(image_data)
    
    # Determine mime type
    mime_type = image_path.downcase.end_with?('.png') ? 'image/png' : 'image/jpeg'
    
    # Build the prompt for card extraction
    prompt = <<~PROMPT
      This is a game card from "Shadows of Brimstone". Please extract the following information from this card and return it as JSON:

      1. "name": The exact name of the item shown on the card (at the top)
      2. "price": The gold cost to purchase this item (usually shown with a coin symbol or as a number)
      3. "keywords": Any keywords shown on the card (like "Hat", "Ranged Weapon", "Clothing", "2 Hands", "Accessory", "Side Bag", "Horse", "Melee Weapon", etc.)
      4. "slots": Equipment slot if shown (like "Hat", "Clothing", "Side Bag", "2 Hands", "1 Hand", etc.)
      5. "description": The full text description/ability text of the card
      6. "weight": If shown (often as a number indicating how heavy the item is)
      7. "damage": For weapons, any damage dice shown (like "D6", "2D6", etc.)
      8. "range": For ranged weapons, the range value if shown

      Return ONLY a valid JSON object with these fields. Use null for any fields not present on the card.
      Do not include any explanation, just the JSON.

      Example response format:
      {"name": "Pistol", "price": 150, "keywords": ["Ranged Weapon", "1 Hand"], "slots": "1 Hand", "description": "Range 6. Shots 6.", "weight": 1, "damage": "D6", "range": 6}
    PROMPT

    request = Net::HTTP::Post.new(@uri.path)
    request['Content-Type'] = 'application/json'
    
    body = {
      model: MODEL_NAME,
      messages: [
        {
          role: 'user',
          content: [
            {
              type: 'image_url',
              image_url: {
                url: "data:#{mime_type};base64,#{base64_image}"
              }
            },
            {
              type: 'text',
              text: prompt
            }
          ]
        }
      ],
      max_tokens: 1000,
      temperature: 0.1
    }
    
    request.body = body.to_json
    
    response = @http.request(request)
    
    if response.code.to_i == 200
      result = JSON.parse(response.body)
      content = result.dig('choices', 0, 'message', 'content')
      parse_card_response(content)
    else
      puts "    ERROR: HTTP #{response.code} - #{response.body}"
      nil
    end
  rescue StandardError => e
    puts "    ERROR: #{e.message}"
    nil
  end

  def parse_card_response(content)
    return nil unless content

    # Try to extract JSON from the response
    # Sometimes the model wraps it in markdown code blocks
    json_match = content.match(/```(?:json)?\s*(\{.*?\})\s*```/m)
    json_str = json_match ? json_match[1] : content
    
    # Clean up the string
    json_str = json_str.strip
    
    # Try to parse
    JSON.parse(json_str)
  rescue JSON::ParserError => e
    puts "    WARNING: Could not parse JSON response: #{e.message}"
    puts "    Raw content: #{content[0..200]}..."
    # Return a minimal structure
    { 'name' => nil, 'raw_response' => content }
  end
end

class YamlGenerator
  def initialize
    @items = {}
  end

  def add_item(location, data, source_file)
    return unless data && data['name']
    
    key = generate_key(data['name'])
    
    @items[key] = {
      'name' => data['name'],
      'location' => location,
      'price' => normalize_price(data['price']),
      'keywords' => data['keywords'],
      'slots' => data['slots'],
      'description' => data['description'],
      'weight' => data['weight'],
      'damage' => data['damage'],
      'range' => data['range'],
      'source_file' => source_file
    }.compact
  end

  def normalize_price(price)
    return nil if price.nil?
    
    # Handle string prices like "$1,000" or "1000 gold"
    if price.is_a?(String)
      # Remove $, commas, "gold", and whitespace, then convert to integer
      cleaned = price.gsub(/[$,]/, '').gsub(/\s*gold\s*/i, '').strip
      cleaned.to_i
    else
      price.to_i
    end
  end

  def generate_key(name)
    return 'unknown' unless name
    
    name.downcase
        .gsub(/[''']/, '')
        .gsub(/[^a-z0-9]+/, '_')
        .gsub(/^_|_$/, '')
  end

  def to_yaml
    header = <<~HEADER
      # Town Location Items for Shadows of Brimstone
      # Extracted from card images using OCR
      # Generated on #{Time.now.strftime('%Y-%m-%d %H:%M:%S')}
      #
      # Fields:
      #   name: Display name of the item
      #   location: Town location where this item is available
      #   price: Cost in gold
      #   keywords: Item keywords (array)
      #   slots: Equipment slot(s)
      #   description: Card text
      #   weight: Item weight
      #   damage: Damage dice (for weapons)
      #   range: Range value (for ranged weapons)

    HEADER

    # Group by location for organization
    by_location = @items.group_by { |_k, v| v['location'] }
    
    yaml_content = header
    
    by_location.sort.each do |location, items|
      yaml_content += "\n# === #{location.upcase.gsub('_', ' ')} ===\n\n"
      
      items.sort_by { |k, _v| k }.each do |key, data|
        yaml_content += "#{key}:\n"
        data.each do |field, value|
          yaml_content += "  #{field}: #{format_yaml_value(value)}\n"
        end
        yaml_content += "\n"
      end
    end
    
    yaml_content
  end

  def format_yaml_value(value)
    case value
    when nil
      'null'
    when Array
      value.empty? ? '[]' : value.inspect
    when String
      if value.include?("\n") || value.include?('"')
        "|\n    #{value.gsub("\n", "\n    ")}"
      else
        %("#{value}")
      end
    else
      value.to_s
    end
  end

  def save(filename)
    File.write(filename, to_yaml)
    puts "\nSaved #{@items.size} items to #{filename}"
  end
end

def should_skip?(filepath)
  filename = File.basename(filepath)
  SKIP_PATTERNS.any? { |pattern| pattern.match?(filename) }
end

def extract_location(filepath)
  # Get the parent folder name
  parent_dir = File.basename(File.dirname(filepath))
  LOCATION_MAP[parent_dir] || parent_dir.downcase.gsub(/[^a-z0-9]+/, '_')
end

def main
  puts "=" * 60
  puts "Shadows of Brimstone - Town Card Scanner"
  puts "=" * 60
  puts "\nCards directory: #{CARDS_DIR}"
  puts "Output file: #{OUTPUT_FILE}"
  puts "LM Studio URL: #{LM_STUDIO_URL}"
  puts "Model: #{MODEL_NAME}"
  puts "Max cards: #{MAX_CARDS.zero? ? 'all' : MAX_CARDS}"
  puts "Start from: #{START_FROM}"
  puts "Dry run: #{DRY_RUN}"
  puts
  
  if ARGV.include?('--help') || ARGV.include?('-h')
    puts <<~HELP
      Usage: ruby #{$PROGRAM_NAME} [options]
      
      Environment variables:
        LM_STUDIO_URL   - LM Studio API URL (default: http://localhost:1234)
        LM_STUDIO_MODEL - Model name (default: qwen/qwen2.5-vl-7b)
        CARDS_DIR       - Directory containing card images
        OUTPUT_FILE     - Output YAML file path
        MAX_CARDS       - Maximum cards to process (0 = all)
        START_FROM      - Skip first N cards (for resuming)
        DRY_RUN         - Set to 'true' to list files without processing
      
      Examples:
        # Process all cards
        ruby #{$PROGRAM_NAME}
        
        # Process first 5 cards only
        MAX_CARDS=5 ruby #{$PROGRAM_NAME}
        
        # Dry run to see what would be processed
        DRY_RUN=true ruby #{$PROGRAM_NAME}
        
        # Resume from card 50
        START_FROM=50 ruby #{$PROGRAM_NAME}
        
        # Use a different model
        LM_STUDIO_MODEL=qwen/qwen3-vl-30b ruby #{$PROGRAM_NAME}
    HELP
    return
  end

  # Find all card images
  image_files = Dir.glob(File.join(CARDS_DIR, '**', '*.{png,jpg,jpeg}'))
  image_files.reject! { |f| should_skip?(f) }
  image_files.sort!  # Consistent ordering
  
  # Skip if START_FROM is set
  if START_FROM.positive?
    puts "Skipping first #{START_FROM} cards..."
    image_files = image_files.drop(START_FROM)
  end
  
  # Limit if MAX_CARDS is set
  image_files = image_files.first(MAX_CARDS) if MAX_CARDS.positive?
  
  puts "Found #{image_files.size} card images to process"
  puts

  if DRY_RUN
    puts "DRY RUN - Would process these files:"
    image_files.each_with_index do |filepath, index|
      location = extract_location(filepath)
      puts "  [#{index + 1}] #{File.basename(filepath)} (#{location})"
    end
    return
  end

  scanner = CardScanner.new
  generator = YamlGenerator.new
  
  processed = 0
  errors = 0
  start_time = Time.now
  
  image_files.each_with_index do |filepath, index|
    location = extract_location(filepath)
    puts "[#{index + 1}/#{image_files.size}] Processing: #{File.basename(filepath)} (#{location})"
    
    data = scanner.scan_card(filepath)
    
    if data && data['name']
      generator.add_item(location, data, File.basename(filepath))
      processed += 1
      price_display = data['price'] ? "(#{data['price']})" : "(no price)"
      puts "    -> #{data['name']} #{price_display}"
    else
      errors += 1
      puts "    -> FAILED to extract data"
    end
    
    # Small delay to avoid overwhelming the API
    sleep(0.5)
    
    # Progress estimate
    if (index + 1) % 10 == 0
      elapsed = Time.now - start_time
      rate = (index + 1) / elapsed
      remaining = (image_files.size - index - 1) / rate
      puts "    [Progress: #{((index + 1).to_f / image_files.size * 100).round(1)}% | ETA: #{(remaining / 60).round(1)} min]"
    end
  end
  
  elapsed_total = Time.now - start_time
  
  puts "\n" + "=" * 60
  puts "Processing complete!"
  puts "  Processed: #{processed}"
  puts "  Errors: #{errors}"
  puts "  Time: #{(elapsed_total / 60).round(1)} minutes"
  puts "=" * 60
  
  generator.save(OUTPUT_FILE)
end

if __FILE__ == $PROGRAM_NAME
  main
end
