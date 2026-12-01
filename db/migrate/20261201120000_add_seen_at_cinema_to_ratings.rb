class AddSeenAtCinemaToRatings < ActiveRecord::Migration[7.0]
  def change
    add_column :ratings, :seen_at_cinema, :boolean, default: false, null: false
  end
end
