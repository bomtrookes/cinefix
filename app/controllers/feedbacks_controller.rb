class FeedbacksController < ApplicationController

  def new
    @feedback = Feedback.new
  end

  def create
    @feedback = Feedback.new(feedback_params)

    if @feedback.save
      send_feedback_email
      redirect_to root_path, notice: "Thanks, your message has been sent!"
    else
      render :new
    end
  end

  private

  # The feedback is saved either way, so a mail hiccup shouldn't show an error page.
  def send_feedback_email
    return unless Rails.configuration.x.mail_enabled

    FeedbackMailer.feedback_email(@feedback).deliver_now
  rescue StandardError => e
    Rails.logger.error("Feedback email failed: #{e.class}: #{e.message}")
  end

  def feedback_params
    params.require(:feedback).permit(:name, :email, :message)
  end
end
