class RatingsController < ApplicationController
  before_action :set_user, only: :show
  before_action :authenticate_user!, only: [:new, :create, :index, :edit, :update, :destroy]

  def new
    @movie = Tmdb::Movie.detail(params[:api_id])
    existing = current_user.ratings.find_by(api_id: @movie.id)
    return redirect_to edit_rating_path(@movie.id) if existing

    @rating = current_user.ratings.new(api_id: @movie.id, film_type: suggested_film_type(@movie))
  end

  def create
    @movie = Tmdb::Movie.detail(params[:rating][:api_id])
    @rating = current_user.ratings.new(rating_params)
    if @rating.save
      return redirect_to edit_ticket_stub_path(ticket_for(@rating), new: 1) if @rating.seen_at_cinema?

      redirect_to movie_path(@rating.api_id)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @rating = @user.ratings.find(params[:id])
    @default = helpers.asset_path("default-user.jpg")
  end

  def edit
    @user = current_user
    @movie = Tmdb::Movie.detail(params[:id])
    @rating = @user.ratings.find_by(api_id: params[:id])
    redirect_to new_rating_path(api_id: params[:id]) unless @rating
  end

  def update
    @rating = current_user.ratings.find(params[:id])
    @movie  = Tmdb::Movie.detail(@rating.api_id)

    if @rating.update(rating_params)
      # Just switched on "Seen at the cinema": make a ticket and offer its details next
      if @rating.saved_change_to_seen_at_cinema? && @rating.seen_at_cinema?
        return redirect_to edit_ticket_stub_path(ticket_for(@rating), new: 1)
      end

      redirect_to movie_path(@rating.api_id)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @rating = current_user.ratings.find_by(api_id: params[:id])
    @rating&.destroy
    redirect_to user_path(current_user)
  end

  private

  # The ticket that goes with ticking "Seen at the cinema". Reuses one made
  # today for this film (say, added from the film page just before rating).
  def ticket_for(rating)
    current_user.tickets.find_by(api_id: rating.api_id, seen_on: Date.current) ||
      current_user.tickets.create!(api_id: rating.api_id, seen_on: Date.current, from_rating: true)
  end

  def rating_params
    params.require(:rating)
      .permit(
        *RatingCategories::FIELDS, :api_id,
        :review, :spoilers, :film_type, :seen_at_cinema)
      .tap do |permitted|
        # An N/A category arrives as an empty string; store it as nil
        RatingCategories::FIELDS.each do |field|
          permitted[field] = nil if permitted.key?(field) && permitted[field].blank?
        end
      end
  end

  def suggested_film_type(movie)
    genre_ids = Array(movie.genres).map { |genre| genre.id }
    genre_ids.include?(RatingCategories::DOCUMENTARY_GENRE_ID) ? "documentary" : "feature"
  end

  def set_user
    @user = User.find(params[:user_id])
    require_visible_profile(@user)
  end

end
