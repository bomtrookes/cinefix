class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAIL_FROM", "ReelScore <app.reelscore@gmail.com>")
  layout "mailer"
end
