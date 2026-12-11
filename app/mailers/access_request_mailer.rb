class AccessRequestMailer < ApplicationMailer
  # Goes to the ReelScore inbox (or FEEDBACK_TO if set), like feedback does.
  # Replying answers the person who asked.
  def new_request(access_request)
    @access_request = access_request
    @add_url = new_admin_user_url(email: access_request.email)
    mail to: ENV.fetch("FEEDBACK_TO") { ENV.fetch("SMTP_USERNAME", "app.reelscore@gmail.com") },
         reply_to: access_request.email,
         subject: "ReelScore access request from #{access_request.name}"
  end
end
