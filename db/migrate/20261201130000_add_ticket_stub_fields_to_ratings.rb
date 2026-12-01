# Optional ticket stub details for ratings marked "seen at the cinema".
class AddTicketStubFieldsToRatings < ActiveRecord::Migration[7.0]
  def change
    add_column :ratings, :seen_on, :date
    add_column :ratings, :cinema, :string
    add_column :ratings, :screen, :string
    add_column :ratings, :showtime, :time
    add_index :ratings, [:user_id, :seen_at_cinema]
  end
end
