class WatchlistsController < ApplicationController
  before_action :authenticate_user!, except: :index

  def index
    @user = User.find(params[:user_id])
    require_visible_profile(@user)
    @watchlists = Watchlist.where(user_id: @user.id).order(created_at: :desc).to_a
    @films = FilmDetail.for(@watchlists.map(&:api_id))
  end

  def create
    current_user.watchlists.create(api_id: params[:id])
    redirect_back_or_to movie_path(params[:id])
  end

  def destroy
    current_user.watchlists.find_by(api_id: params[:id])&.destroy
    redirect_back_or_to movie_path(params[:id])
  end

  private

  def watchlist_params
    params.require(:watchlist).permit(:user_id, :api_id)
  end
end
