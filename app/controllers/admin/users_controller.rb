class Admin::UsersController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin

  def new
    @user = User.new(email: params[:email].to_s.strip.presence)
  end

  def create
    @temp_password = SecureRandom.alphanumeric(12)
    @user = User.new(user_params.merge(
      username: User.placeholder_username,
      password: @temp_password,
      password_confirmation: @temp_password,
      must_change_password: true
    ))

    if @user.save
      @email_sent = send_login_details
      render :created
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  # Emails the friend their temporary password. Returns :sent, :failed, or
  # :off (mail isn't set up on this server yet). The password is still shown
  # on screen either way, so a failed email never loses it.
  def send_login_details
    return :off unless Rails.configuration.x.mail_enabled

    UserMailer.welcome(@user, @temp_password, current_user).deliver_now
    :sent
  rescue StandardError => e
    Rails.logger.error("Welcome email to user #{@user.id} failed: #{e.class}: #{e.message}")
    :failed
  end

  def user_params
    params.require(:user).permit(:email)
  end

  def require_admin
    redirect_to root_path, alert: "Admins only." unless current_user.admin?
  end
end
