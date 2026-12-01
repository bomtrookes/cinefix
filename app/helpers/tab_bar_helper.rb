# Phone bottom bar: Feed, Search, Profile
module TabBarHelper
  # Pages with their own bottom action bar (rating and ticket forms) skip it
  def show_tab_bar?
    user_signed_in? && !current_user.must_change_password? && !(%w[ratings ticket_stubs].include?(controller_name) && %w[new create edit update].include?(action_name))
  end

  def current_tab
    return :feed if controller_name == "activities"
    return :search if %w[movies people comparisons].include?(controller_name)

    own = @user.nil? || @user == current_user
    return :profile if own && %w[users watched_films watchlists ticket_stubs follows].include?(controller_name)
    return :profile if controller_name == "settings"

    nil
  end
end
