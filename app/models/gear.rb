# frozen_string_literal: true

# Loads gear configuration from config/gear.yml
# Provides lookup methods for gear data including name, category, keywords, and description
class Gear
  CATEGORIES = %w[
    guns
    melee_weapons
    ammunition
    armor
    clothing
    accessories
    consumables
    explosives
    equipment
    magical
    allies
    upgrades
    other
  ].freeze

  class << self
    def all
      @all ||= YAML.load_file(Rails.root.join("config", "gear.yml"))
    end

    def find(key)
      all[key.to_s]
    end

    def keys
      all.keys
    end

    # Find all gear in a specific category
    def by_category(category)
      all.select { |_key, data| data["category"] == category.to_s }
    end

    # Find all gear from a specific set/expansion
    def by_set(set_name)
      all.select do |_key, data|
        sets = data["sets"] || [data["set"]]
        sets&.any? { |s| s&.downcase&.include?(set_name.downcase) }
      end
    end

    # Find gear by keyword (e.g., "Pistol", "Rifle", "Shotgun")
    def by_keyword(keyword)
      all.select do |_key, data|
        data["keywords"]&.downcase&.include?(keyword.downcase)
      end
    end

    # Search gear by name (partial match)
    def search(query)
      all.select do |key, data|
        key.include?(query.downcase.gsub(/\s+/, "_")) ||
          data["name"]&.downcase&.include?(query.downcase)
      end
    end

    # Get all unique sets/expansions
    def sets
      all.flat_map do |_key, data|
        data["sets"] || [data["set"]]
      end.compact.uniq.sort
    end

    # Get all unique keywords
    def keywords
      all.flat_map do |_key, data|
        data["keywords"]&.split(" - ")&.map(&:strip)
      end.compact.uniq.sort
    end

    # Reload configuration (useful for development/testing)
    def reload!
      @all = nil
      all
    end
  end
end
