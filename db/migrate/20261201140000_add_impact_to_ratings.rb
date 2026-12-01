# New "Impact" slider. Left nil on ratings made before it existed.
class AddImpactToRatings < ActiveRecord::Migration[7.0]
  def change
    add_column :ratings, :impact, :integer
  end
end
