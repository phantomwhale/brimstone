class Hero < ApplicationRecord
  self.table_name = "heros"
  
  has_many :adjustments, dependent: :destroy
  has_many :items, dependent: :destroy
  has_many :injuries, dependent: :destroy
  has_many :madnesses, dependent: :destroy
  has_many :mutations, dependent: :destroy
  
  # Sidebag tokens are stored as a JSON array of token names
  serialize :sidebag_contents, coder: JSON
  
  # Selected abilities stored as JSON array of ability IDs
  serialize :selected_abilities, coder: JSON
  
  # Default number of hands a hero has
  DEFAULT_HANDS = 2
  
  # Validations
  validates :gender, presence: true, inclusion: { in: %w[male female] }, on: :create
  validates :portrait, presence: true, on: :create
  
  after_initialize :set_default_sidebag
  
  def initialize_dup(prototype)
    self.health = prototype.max_hit_points
    super
  end
  
  # Returns array of token names in the sidebag
  def sidebag_tokens
    sidebag_contents || []
  end
  
  # Sets the sidebag contents from an array of token names
  def sidebag_tokens=(tokens)
    self.sidebag_contents = tokens.is_a?(Array) ? tokens : []
  end
  
  # Check if sidebag has room for more tokens (using adjusted capacity)
  def sidebag_full?
    sidebag_slots_used >= adjusted_sidebag_capacity
  end
  
  # Number of tokens currently in sidebag
  def sidebag_count
    sidebag_tokens.length
  end
  
  # Total slots used by tokens (accounts for 2-slot tokens)
  def sidebag_slots_used
    sidebag_tokens.sum { |token| SideBagTokens.find(token)&.dig("slots") || 1 }
  end
  
  # Available slots in sidebag (using adjusted capacity)
  def sidebag_slots_remaining
    adjusted_sidebag_capacity - sidebag_slots_used
  end
  
  # Check if a specific token can fit in the sidebag
  def can_add_token?(token)
    token_slots = SideBagTokens.find(token)&.dig("slots") || 1
    sidebag_slots_remaining >= token_slots
  end
  
  # Calculate total adjustment for a given attribute from all effectively active adjustments
  # This considers both the adjustment's active flag AND whether item-based adjustments
  # have their item equipped
  def total_adjustment_for(attribute)
    adjustments.active.sum do |adj|
      adj.effectively_active? ? adj.modifier_for(attribute) : 0
    end
  end
  
  # Get the adjusted value for any adjustable attribute
  def adjusted_value_for(attribute)
    base_value = send(attribute).to_i
    adjustment = total_adjustment_for(attribute)
    base_value + adjustment
  end
  
  # Convenience methods for adjusted values
  Adjustment::ADJUSTABLE_ATTRIBUTES.each do |attr|
    define_method("adjusted_#{attr}") do
      adjusted_value_for(attr)
    end
  end
  
  # Check if an attribute has any active adjustments
  def has_adjustment_for?(attribute)
    total_adjustment_for(attribute) != 0
  end
  
  # Get a hash of all adjustments by attribute
  def all_adjustments_summary
    summary = {}
    Adjustment::ADJUSTABLE_ATTRIBUTES.each do |attr|
      adj = total_adjustment_for(attr)
      summary[attr] = adj if adj != 0
    end
    summary
  end
  
  def keywords
    return [] unless hero_class.present?
    HeroClasses.keywords_for(hero_class)
  end

  def class_resources
    HeroClasses.resources_for(hero_class)
  end

  def starting_cards
    HeroClasses.starting_cards_for(hero_class)
  end

  # ==================
  # Abilities Methods
  # ==================
  
  # Get all starting abilities for this hero's class (always granted)
  def starting_abilities
    return [] unless hero_class.present?
    HeroAbilities.starting_abilities(hero_class)
  end
  
  # Get starting upgrades (choose one at character creation)
  def starting_upgrades
    return [] unless hero_class.present?
    HeroAbilities.starting_upgrades(hero_class)
  end
  
  # Get all skill trees for this hero's class
  def skill_trees
    return {} unless hero_class.present?
    HeroAbilities.skill_trees(hero_class)
  end
  
  # Get all future abilities (for level up selection)
  def future_abilities
    return [] unless hero_class.present?
    HeroAbilities.all_future_abilities(hero_class)
  end
  
  # Find a specific ability by ID
  def ability_by_id(ability_id)
    return nil unless hero_class.present?
    HeroAbilities.ability_by_id(hero_class, ability_id)
  end
  
  # Get array of ability IDs this hero has selected
  def selected_ability_ids
    selected_abilities || []
  end
  
  # Get full ability data for all selected abilities
  def acquired_abilities
    selected_ability_ids.filter_map { |id| ability_by_id(id) }
  end
  
  # Check if hero has a specific ability
  def has_ability?(ability_id)
    selected_ability_ids.include?(ability_id)
  end
  
  # Add an ability by ID
  def add_ability(ability_id)
    return false if has_ability?(ability_id)
    return false unless ability_by_id(ability_id) # Validate ability exists for this class
    
    self.selected_abilities = selected_ability_ids + [ability_id]
    save
  end
  
  # Remove an ability by ID
  def remove_ability(ability_id)
    return false unless has_ability?(ability_id)
    
    self.selected_abilities = selected_ability_ids - [ability_id]
    save
  end
  
  # Get all available abilities that haven't been selected yet
  # Includes starting upgrades and skill tree abilities
  def available_abilities
    all_choosable = starting_upgrades + future_abilities
    all_choosable.reject { |a| has_ability?(a['id']) }
  end
  
  # Categorize available abilities by section/tree
  def available_abilities_by_category
    available = available_abilities
    
    categories = {}
    
    # Starting upgrades first
    starting_opts = available.select { |a| a['section'] == 'FIRSTSKILL' || a['section'] == 'CLAN' }
    categories['Starting Upgrades'] = starting_opts if starting_opts.any?
    
    # Then skill tree abilities grouped by tree
    skill_trees.each do |tree_name, abilities|
      tree_available = abilities.select { |a| !has_ability?(a['id']) }
      categories[tree_name.titleize] = tree_available if tree_available.any?
    end
    
    categories
  end
  
  # ==================
  # Item/Equipment Methods
  # ==================
  
  # Total number of hands available (includes adjustments from mutations, etc.)
  def total_hands
    DEFAULT_HANDS + total_adjustment_for('total_hands')
  end
  
  # Number of hands currently in use by equipped items
  def hands_in_use
    items.equipped.sum(:hands_required)
  end
  
  # Number of free hands available
  def free_hands
    total_hands - hands_in_use
  end
  
  # Get all body parts currently occupied by equipped items
  def occupied_body_parts
    items.equipped.flat_map { |item| item.body_parts_array }.uniq
  end
  
  # Check if a body part is available
  def body_part_available?(part)
    !occupied_body_parts.include?(part)
  end
  
  # Total weight of all items (sum of anvil icons)
  def total_item_weight
    items.sum(:weight)
  end
  
  # Maximum weight capacity (5 + adjusted strength)
  def weight_capacity
    5 + adjusted_strength
  end
  
  # Check if hero is over their weight capacity
  def over_weight_capacity?
    total_item_weight > weight_capacity
  end
  
  # How much weight over/under capacity
  def weight_capacity_remaining
    weight_capacity - total_item_weight
  end

  # Give the hero their class's starting gear cards, equipping each one that
  # still fits (hands and body parts) in card order.
  def add_starting_gear!
    StartingGear.item_attributes_for(hero_class).each do |attributes|
      modifiers = attributes.delete(:modifiers)
      item = items.create!(attributes)
      item.create_adjustment!(hero: self, title: item.name, active: true, modifiers:) if modifiers.any?
      item.equip!
    end
  end
  
  private
  
  def set_default_sidebag
    self.sidebag_capacity ||= 5
    self.sidebag_contents ||= []
    self.selected_abilities ||= []
  end
end
