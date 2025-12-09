class AddSelectedAbilitiesToHeroes < ActiveRecord::Migration[8.0]
  def change
    add_column :heros, :selected_abilities, :text
  end
end
