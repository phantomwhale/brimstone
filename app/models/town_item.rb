# frozen_string_literal: true

# Loads town item configuration from config/town_items.yml
# Provides lookup methods for items available at town locations
class TownItem
  LOCATIONS = %w[
    general_store
    blacksmith
    saloon
    church
    doctors_office
    sheriffs_office
    street_market
    mutant_quarter
    indian_trading_post
    gambling_hall
  ].freeze

  LOCATION_DISPLAY_NAMES = {
    "general_store" => "General Store",
    "blacksmith" => "Blacksmith",
    "saloon" => "Saloon",
    "church" => "Church",
    "doctors_office" => "Doc's Office",
    "sheriffs_office" => "Sheriff's Office",
    "street_market" => "Street Market",
    "mutant_quarter" => "Mutant Quarter",
    "indian_trading_post" => "Indian Trading Post",
    "gambling_hall" => "Gambling Hall"
  }.freeze

  class << self
    def all
      @all ||= YAML.load_file(Rails.root.join("config", "town_items.yml"))
    end

    def find(key)
      all[key.to_s]
    end

    def keys
      all.keys
    end

    # Find all items at a specific town location
    def by_location(location)
      all.select { |_key, data| data["location"] == location.to_s }
    end

    # Search items by name (partial match)
    def search(query)
      all.select do |key, data|
        key.include?(query.downcase.gsub(/\s+/, "_")) ||
          data["name"]&.downcase&.include?(query.downcase)
      end
    end

    # Get display name for a location
    def location_display_name(location)
      LOCATION_DISPLAY_NAMES[location.to_s] || location.to_s.titleize
    end

    # Get all locations that have items
    def locations
      all.map { |_key, data| data["location"] }.compact.uniq.sort
    end

    # Reload configuration (useful for development/testing)
    def reload!
      @all = nil
      all
    end
  end
end
