# Friends added by email used to get a starting username taken from their
# email (jo.smith@gmail.com -> jo.smith), which anyone could see in search.
# Anyone who hasn't logged in and picked their own username yet gets a private
# placeholder instead. They choose their real username on first login.
class HideEmailsInPendingUsernames < ActiveRecord::Migration[7.0]
  class User < ActiveRecord::Base
    self.table_name = "users"
  end

  def up
    User.where(must_change_password: true).where.not("username LIKE ?", "newfriend-%").find_each do |user|
      name = nil
      loop do
        name = "newfriend-#{SecureRandom.random_number(10_000..99_999)}"
        break unless User.exists?(username: name)
      end
      user.update_columns(username: name)
    end
  end

  def down
    # Nothing to undo: the old names came from their emails.
  end
end
