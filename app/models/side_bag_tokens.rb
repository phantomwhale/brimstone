# frozen_string_literal: true

# Loads side bag token configuration from config/side_bag_tokens.yml
# Provides lookup methods for token data including name, description, and slots
class SideBagTokens
  class << self
    def all
      @all ||= YAML.load_file(Rails.root.join("config", "side_bag_tokens.yml"))
    end

    def find(key)
      all[key.to_s]
    end

    def keys
      all.keys
    end

    # Reload configuration (useful for development/testing)
    def reload!
      @all = nil
      all
    end
  end
end
