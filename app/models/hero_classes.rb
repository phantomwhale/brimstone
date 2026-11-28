require 'yaml'

module HeroClasses
  def self.[](key)
    @hero_classes ||= YAML.load_file('config/hero_classes.yml').each_with_object({}) do |(name, data), collection|
      attributes = data['attributes'] || {}
      collection[name] = Hero.new(attributes.merge(name:))
    end
    @hero_classes[key]
  end

  def self.[]=(key, value)
    @hero_classes[key.to_sym] = value
  end

  def self.all
    @hero_classes_data ||= YAML.load_file('config/hero_classes.yml')
  end

  def self.names
    all.keys.map(&:to_s).sort
  end

  def self.attributes_for(class_name)
    data = all[class_name.to_s] || all[class_name.to_sym]
    data&.dig('attributes')
  end

  # Keywords printed on the class card (e.g. "Outlaw", "Showman"); empty for
  # classes whose card hasn't been transcribed yet.
  def self.keywords_for(class_name)
    all.dig(class_name.to_s, 'keywords') || []
  end

  # Class pools such as Mana, Fury or Faith ({ "max_fury" => 6 }).
  def self.resources_for(class_name)
    all.dig(class_name.to_s, 'class_resources') || {}
  end

  # Non-gear cards from the class's starting deck (blessings, tricks, upgrades).
  def self.starting_cards_for(class_name)
    all.dig(class_name.to_s, 'starting_cards') || []
  end

  # 2D6 roll => Upgrade Bonus text from the class's "Leveling Up" chart
  # (config/level_up_charts.yml); empty when not transcribed.
  def self.level_up_chart_for(class_name)
    @level_up_charts ||= YAML.load_file('config/level_up_charts.yml')
    @level_up_charts[class_name.to_s] || {}
  end
end
