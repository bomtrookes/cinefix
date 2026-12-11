class MoviesController < ApplicationController

  def index
    @query = params[:query].to_s.strip
    @default = helpers.asset_path("default-user.jpg")
    @following_ids = current_user ? current_user.followings.pluck(:id) : []

    if @query.present?
      # TMDB orders by popularity; SearchRank moves close name matches to the top.
      @movies = SearchRank.sort(Array(Tmdb::Search.movie(@query)["results"]).first(20), @query) { |m| [m.title, m.original_title] }
      @people = SearchRank.sort(Array(Tmdb::Search.person(@query)["results"]).first(20), @query, &:name)
      @users  = SearchRank.sort(listable_users.search_users(@query).limit(20).to_a, @query, &:username)

      movie_ids = @movies.map(&:id)
      if current_user
        @my_scores = current_user.ratings.where(api_id: movie_ids).to_h { |r| [r.api_id, r.total_score] }
        @my_watchlist = current_user.watchlists.where(api_id: movie_ids).pluck(:api_id)
      end
    else
      @popular = Array(Tmdb::Movie.popular["results"]).sort_by { |movie| -movie.popularity.to_f }.first(12)
      @suggested = suggested_users
    end
    @my_scores ||= {}
    @my_watchlist ||= []
  end

 def show
  @user = current_user
  @rating = current_user&.ratings&.find_by(api_id: params[:id])
  @friend_ratings = if current_user
    Rating.where(api_id: params[:id], user_id: current_user.followings.select(:id))
          .includes(user: { avatar_attachment: :blob })
          .order(updated_at: :desc)
          .limit(20)
  else
    Rating.none
  end
  @default = helpers.asset_path("default-user.jpg")
  @watchlist = Watchlist.new
  @movie = Tmdb::Movie.detail(params[:id])

  credits = Tmdb::Resource.new("/movie/#{params[:id]}/credits").get
  @tmdb_cast = Array(credits["cast"]).map { |entry| Tmdb::Person.new(entry) }
  @tmdb_crew = Array(credits["crew"]).map { |entry| Tmdb::Person.new(entry) }

  @tmdb_similar = Tmdb::Movie.similar(params[:id])["results"]
  @tmdb_recommend = Tmdb::Movie.recommendations(params[:id])["results"]
  @trailer_url = trailer_url(params[:id])
 end

  private

  # Best YouTube trailer for the film (official trailer first, then any
  # trailer, then a teaser). Nil when TMDB has none or the lookup fails.
  def trailer_url(id)
    videos = Array(Tmdb::Resource.new("/movie/#{id}/videos").get["results"])
             .select { |v| v["site"] == "YouTube" && v["key"].present? }
    best = videos.min_by do |v|
      [v["type"] == "Trailer" ? 0 : (v["type"] == "Teaser" ? 1 : 2), v["official"] ? 0 : 1]
    end
    return unless best && %w[Trailer Teaser].include?(best["type"])

    "https://www.youtube.com/watch?v=#{best['key']}"
  rescue StandardError
    nil
  end

  # Most active raters the current user doesn't already follow
  def suggested_users
    excluded = @following_ids + [current_user&.id].compact
    listable_users.where.not(id: excluded)
        .left_joins(:ratings)
        .group("users.id")
        .order(Arel.sql("COUNT(ratings.id) DESC"))
        .limit(4)
  end

  # Members who can appear in search: visitors only see public profiles
  def listable_users
    user_signed_in? ? User.set_up : User.set_up.where(public_profile: true)
  end

  def movie_params
    params.require(:movie).permit(:title, :synopsis, :year, :poster_url)
  end

end
