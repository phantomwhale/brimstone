class AddGenderToHeroes < ActiveRecord::Migration[8.0]
  def change
    add_column :heros, :gender, :string
  end
end
