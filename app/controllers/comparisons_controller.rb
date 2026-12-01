class ComparisonsController < ApplicationController
  before_action :authenticate_user!

  def show
    @friend = User.find_by!(username: params[:username])
    return redirect_to movie_path(params[:id]) if @friend == current_user

    @mine = current_user.ratings.find_by(api_id: params[:id])
    @theirs = @friend.ratings.find_by(api_id: params[:id])
    return redirect_to movie_path(params[:id]), alert: "Rate this film first to compare" unless @mine
    return redirect_to movie_path(params[:id]), alert: "#{@friend.username} hasn't rated this film" unless @theirs

    @movie = Tmdb::Movie.detail(params[:id])
    @comparison = RatingComparison.new(@mine, @theirs)
    @default = helpers.asset_path("default-user.jpg")
  end
end
