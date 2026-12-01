class UserMailer < ApplicationMailer
  # Login details for a friend added through Admin > Add a friend.
  def welcome(user, temp_password, added_by)
    @user = user
    @temp_password = temp_password
    @added_by = added_by.username.presence || "A friend"
    @login_url = new_user_session_url

    mail to: user.email, subject: "#{@added_by} added you to ReelScore"
  end
end
