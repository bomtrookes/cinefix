# "Request Access" on the log in page. Saved so nothing is lost if the
# email to the ReelScore inbox fails.
class CreateAccessRequests < ActiveRecord::Migration[7.0]
  def change
    create_table :access_requests do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.text :note
      t.timestamps
    end
    add_index :access_requests, :email
  end
end
