# Cinema tickets become their own records, so one film can have several
# (seeing it again) and a ticket doesn't need a rating. Every rating already
# marked "seen at the cinema" gets a ticket with the same details.
class CreateTickets < ActiveRecord::Migration[7.0]
  def up
    create_table :tickets do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :api_id, null: false
      t.date :seen_on, null: false
      t.string :cinema
      t.string :screen
      t.time :showtime
      # Made by ticking "Seen at the cinema" on the rating form. The feed
      # already shows that rating, so these aren't posted again.
      t.boolean :from_rating, null: false, default: false
      t.timestamps
    end
    add_index :tickets, [:user_id, :api_id]

    execute <<~SQL
      INSERT INTO tickets (user_id, api_id, seen_on, cinema, screen, showtime, from_rating, created_at, updated_at)
      SELECT user_id, api_id, COALESCE(seen_on, created_at::date), cinema, screen, showtime, TRUE, created_at, updated_at
      FROM ratings
      WHERE seen_at_cinema = TRUE
    SQL
  end

  def down
    drop_table :tickets
  end
end
