# "Request Access": someone without an account leaves their name and email,
# Tom gets an email with a button to Add a friend, and creates the account.
class AccessRequestsController < ApplicationController
  def new
    return redirect_to(root_path) if user_signed_in?

    @access_request = AccessRequest.new
  end

  def create
    return redirect_to(root_path) if user_signed_in?
    # Hidden field people can't see; bots fill it in. Pretend it worked.
    return redirect_to(access_request_path) if params[:website].present?

    @access_request = AccessRequest.new(access_request_params)
    repeat = AccessRequest.recent_for(@access_request.email)

    if @access_request.save
      notify_tom unless repeat || @access_request.already_member?
      session[:access_request_id] = @access_request.id
      redirect_to access_request_path
    else
      render :new, status: :unprocessable_entity
    end
  end

  # The thank-you page
  def show
    @access_request = AccessRequest.find_by(id: session[:access_request_id])
    redirect_to new_access_request_path unless @access_request
  end

  private

  # The request is saved either way, so a mail hiccup shouldn't show an error page.
  def notify_tom
    return unless Rails.configuration.x.mail_enabled

    AccessRequestMailer.new_request(@access_request).deliver_now
  rescue StandardError => e
    Rails.logger.error("Access request email failed: #{e.class}: #{e.message}")
  end

  def access_request_params
    params.require(:access_request).permit(:name, :email, :note)
  end
end
