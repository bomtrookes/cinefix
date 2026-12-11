class ApplicationController < ActionController::Base
  before_action :require_password_change
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :configure_account_update_params, if: :devise_controller?

  Tmdb::Api.key(ENV["API_KEY"])

  def handle_routing_error
    respond_to do |format|
      format.html { render 'errors/not_found', status: :not_found }
      format.all { render plain: '404 Not Found', status: :not_found }
    end
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:username, :avatar])
  end

  def configure_account_update_params
    devise_parameter_sanitizer.permit(:account_update, keys: [:username, :avatar])
  end

  private

  # Logged-out visitors only see profiles (and their ratings and lists) that
  # the owner switched to public in Settings. Members see everyone.
  def require_visible_profile(user)
    authenticate_user! unless user_signed_in? || user.public_profile?
  end

  def require_password_change
    return unless user_signed_in? && current_user.must_change_password?
    return if devise_controller?
    redirect_to welcome_path
  end
end
