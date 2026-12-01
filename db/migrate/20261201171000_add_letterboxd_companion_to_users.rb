class AddLetterboxdCompanionToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :letterboxd_companion, :boolean, default: false, null: false
  end
end
