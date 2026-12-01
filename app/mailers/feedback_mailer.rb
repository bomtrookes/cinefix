class FeedbackMailer < ApplicationMailer
  # Goes to the ReelScore inbox (or FEEDBACK_TO if set). Replying answers the sender.
  def feedback_email(feedback)
    @feedback = feedback
    mail to: ENV.fetch("FEEDBACK_TO") { ENV.fetch("SMTP_USERNAME", "app.reelscore@gmail.com") },
         reply_to: feedback.email.presence,
         subject: "ReelScore feedback from #{feedback.name}"
  end
end
