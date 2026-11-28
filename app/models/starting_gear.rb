require 'yaml'

# Starting gear cards (config/starting_gear.yml) and the per-class lists of
# them (hero_classes.yml `starting_items`).
module StartingGear
  class << self
    def all
      @all ||= YAML.load_file(Rails.root.join('config', 'starting_gear.yml'))
    end

    def find_by_name(name)
      all.each_value.find { |card| card['name'] == name }
    end

    # Item attributes for each starting item of a class, in card order.
    # Names without a transcribed card become bare, name-only items.
    def item_attributes_for(class_name)
      names = HeroClasses.all.dig(class_name.to_s, 'starting_items') || []
      names.map { |name| item_attributes(name) }
    end

    private

    def item_attributes(name)
      card = find_by_name(name)
      return { name: name, modifiers: {} } unless card

      {
        name: name,
        description: description(card),
        weight: card['weight'],
        hands_required: card['hands'],
        body_parts: card['body_parts'] || [],
        modifiers: card['modifiers'] || {}
      }
    end

    def description(card)
      details = [card['keywords'].join(' • ')]
      details << "#{card['restriction']} only" if card['restriction']
      details << "#{card['upgrade_slots']} upgrade slots" if card['upgrade_slots'].to_i.positive?
      details << "$#{card['price']}" if card['price']
      "#{card['text']} — #{details.join(' · ')}"
    end
  end
end
