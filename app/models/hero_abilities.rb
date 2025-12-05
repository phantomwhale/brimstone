require 'yaml'

module HeroAbilities
  class << self
    def all
      @abilities_data ||= load_abilities
    end

    def for_class(class_name)
      key = normalize_class_name(class_name)
      all[key]
    end

    def starting_abilities(class_name)
      abilities = for_class(class_name)
      return [] unless abilities

      abilities['starting_abilities']&.values || []
    end

    def starting_skill_options(class_name)
      abilities = for_class(class_name)
      return [] unless abilities

      abilities['starting_skill_options']&.values || []
    end

    def skill_trees(class_name)
      abilities = for_class(class_name)
      return {} unless abilities

      abilities['skill_trees'] || {}
    end

    def all_future_abilities(class_name)
      skill_trees(class_name).values.flatten
    end

    def ability_by_id(class_name, ability_id)
      abilities = for_class(class_name)
      return nil unless abilities

      # Search through all abilities
      [
        abilities['starting_abilities']&.values,
        abilities['starting_skill_options']&.values,
        abilities['skill_trees']&.values&.flatten
      ].flatten.compact.find { |a| a['id'] == ability_id }
    end

    def reload!
      @abilities_data = nil
      all
    end

    private

    def load_abilities
      hero_classes = YAML.load_file(Rails.root.join('config', 'hero_classes.yml'))
      # Extract abilities from each hero class into a flat hash keyed by class name
      hero_classes.each_with_object({}) do |(class_name, data), abilities|
        abilities[class_name] = data['abilities'] if data&.dig('abilities')
      end
    rescue Errno::ENOENT
      Rails.logger.warn "hero_classes.yml not found"
      {}
    end

    def normalize_class_name(class_name)
      class_name.to_s.downcase.gsub(/\s+/, '_')
    end
  end
end
