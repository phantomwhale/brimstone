module HeroesHelper
  def available_portraits
    @available_portraits ||= Dir.glob(Rails.root.join("app/assets/images/portraits/*.jpg")).map do |path|
      File.basename(path, ".jpg")
    end.sort
  end

  # Portrait names can outlive their image files; only render ones that exist.
  def hero_portrait?(hero)
    hero.portrait.present? && available_portraits.include?(hero.portrait)
  end

  # Returns portraits for a specific hero class as a hash with :male and :female keys
  # Each contains { filename: "class_name_gender", display_name: "Display Name" }
  def portraits_for_class(hero_class)
    return { male: nil, female: nil } if hero_class.blank?
    
    male_filename = "#{hero_class}_male"
    female_filename = "#{hero_class}_female"
    
    male_exists = File.exist?(Rails.root.join("app/assets/images/portraits/#{male_filename}.jpg"))
    female_exists = File.exist?(Rails.root.join("app/assets/images/portraits/#{female_filename}.jpg"))
    
    {
      male: male_exists ? { filename: male_filename, display_name: portrait_display_name(male_filename) } : nil,
      female: female_exists ? { filename: female_filename, display_name: portrait_display_name(female_filename) } : nil
    }
  end

  # Returns all portraits grouped by class for use in JavaScript
  # Includes full asset URLs for use in dynamic image loading
  def all_portraits_by_class
    portraits_by_class = {}
    
    available_portraits.each do |portrait|
      parts = portrait.split('_')
      gender = parts.pop
      class_key = parts.join('_')
      
      next unless %w[male female].include?(gender)
      
      portraits_by_class[class_key] ||= {}
      portraits_by_class[class_key][gender] = {
        filename: portrait,
        display_name: portrait_display_name(portrait),
        url: image_path("portraits/#{portrait}.jpg")
      }
    end
    
    portraits_by_class
  end

  def hero_class_display_name(hero)
    hero.hero_class.presence&.titleize || "Unknown Class"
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
  
  # Returns array of all available sidebag token keys
  def available_sidebag_tokens
    SideBagTokens.keys
  end

  # Returns the display name for a token
  def token_display_name(token)
    return "Unknown" if token.blank?
    SideBagTokens.find(token)&.dig("name") || token.titleize
  end

  # Returns the description for a token (or nil if none)
  def token_description(token)
    return nil if token.blank?
    SideBagTokens.find(token)&.dig("description")
  end

  # Returns the number of slots a token occupies (default 1)
  def token_slots(token)
    return 1 if token.blank?
    SideBagTokens.find(token)&.dig("slots") || 1
  end
  
  # Format dice roll target values (e.g., 4 -> "4+", 5 -> "5+")
  # These represent the minimum dice roll needed for success
  def format_dice_target(value)
    return "-" if value.blank? || value.to_i == 0
    "#{value}+"
  end
end
