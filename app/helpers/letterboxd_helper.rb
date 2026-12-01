# Letterboxd companion: shows a ReelScore score as Letterboxd stars, with a
# link to log it there. Only for people who switched it on in Settings > Profile.
module LetterboxdHelper
  # 0-10 score -> half stars, rounded to the nearest half (8.6 -> 4.5)
  def letterboxd_stars(score)
    halves = score.to_f.round.clamp(1, 10)
    ("★" * (halves / 2)) + (halves.odd? ? "½" : "")
  end

  # Letterboxd finds films by their TMDB id, the same id ReelScore uses
  def letterboxd_film_url(api_id)
    "https://letterboxd.com/tmdb/#{api_id.to_i}/"
  end
end
