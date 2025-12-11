# frozen_string_literal: true

# Loads artifact configuration from config/artifacts.yml
# Provides lookup methods for artifact data including name, deck, keywords, and description
class Artifact
  DECKS = %w[
    Mine
    Forbidden\ Fortress
    Swamps\ of\ Jargono
    Targa\ Plateau
    Blasted\ Wastes
    Belly\ of\ the\ Beast
    Canyon
    Forest\ of\ the\ Dead
    Derelict\ Ship
    Norse\ Lands
    Spanish\ Fort
    Trederra
    Caverns\ of\ Cynder
  ].freeze

  class << self
    def all
      @all ||= YAML.load_file(Rails.root.join("config", "artifacts.yml"))
    end

    def find(key)
      all[key.to_s]
    end

    def keys
      all.keys
    end

    # Find all artifacts in a specific deck (e.g., "Mine", "Forbidden Fortress")
    def by_deck(deck)
      all.select { |_key, data| data["deck"] == deck.to_s }
    end

    # Find all artifacts from a specific set/expansion
    def by_set(set_name)
      all.select do |_key, data|
        sets = data["sets"] || [data["set"]]
        sets&.any? { |s| s&.downcase&.include?(set_name.downcase) }
      end
    end

    # Find artifacts by keyword (e.g., "Pistol", "Blade", "Magik")
    def by_keyword(keyword)
      all.select do |_key, data|
        data["keywords"]&.downcase&.include?(keyword.downcase)
      end
    end

    # Search artifacts by name (partial match)
    def search(query)
      all.select do |key, data|
        key.include?(query.downcase.gsub(/\s+/, "_")) ||
          data["name"]&.downcase&.include?(query.downcase)
      end
    end

    # Get all unique decks
    def decks
      all.map { |_key, data| data["deck"] }.compact.uniq.sort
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
