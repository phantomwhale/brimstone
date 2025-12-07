module HeroesHelper
  def available_portraits
    Dir.glob(Rails.root.join("app/assets/images/portraits/*.jpg")).map do |path|
      File.basename(path, ".jpg")
    end.sort
  end

  def portrait_display_name(portrait)
    return "No Portrait" if portrait.blank?

    # Parse portrait filename: "class_name_gender" -> class_key, gender
    parts = portrait.split('_')
    gender = parts.pop  # last part is gender (male/female)
    class_key = parts.join('_')

    # Look up display name from hero_classes config
    hero_class = HeroClasses.all[class_key]
    if hero_class
      display_name = hero_class["#{gender}_display_name"]
      return display_name if display_name.present?
    end

    # Fallback: titleize the class key
    class_key.titleize
  end
  
  # Returns array of all available sidebag token names (without extension)
  def available_sidebag_tokens
    Dir.glob(Rails.root.join("app/assets/images/tokens/sidebag/*.png")).map do |path|
      File.basename(path, ".png")
    end.sort
  end
  
  # Converts a token filename to a display name
  # e.g., "brimstone_ash" -> "Brimstone Ash"
  def token_display_name(token)
    return "Unknown" if token.blank?
    token.titleize.gsub("_", " ")
  end
  
  # Groups tokens by category for the picker UI
  def grouped_sidebag_tokens
    tokens = available_sidebag_tokens
    
    # Status effect tokens
    status_tokens = %w[bleeding burning death_mark ensnared noise poison potent_poison shaken stone stunned traumatized void_venom webbed]
    
    # Large tokens (elixers and amulet)
    large_tokens = %w[amulet_of_light elixer_of_fortitude elixer_of_purity elixer_of_vitality]
    
    # Everything else is a regular sidebag token
    sidebag_tokens = tokens - status_tokens - large_tokens
    
    {
      "Side Bag Tokens" => sidebag_tokens,
      "Large Tokens (2 slots)" => large_tokens,
      "Status Effects" => status_tokens
    }
  end
  
  # Format dice roll target values (e.g., 4 -> "4+", 5 -> "5+")
  # These represent the minimum dice roll needed for success
  def format_dice_target(value)
    return "-" if value.blank? || value.to_i == 0
    "#{value}+"
  end
end
