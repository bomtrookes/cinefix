# Profiles start private: only logged-in members can see them. A member can
# switch "Public profile" on in Settings so visitors without an account can
# see their profile, ratings, Watched, Watchlist and Tickets.
class AddPublicProfileToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :users, :public_profile, :boolean, default: false, null: false
  end
end
