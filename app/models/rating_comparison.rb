# Two people's ratings of the same film, lined up category by category.
class RatingComparison
  Row = Struct.new(:label, :mine, :theirs, :mine_text, :theirs_text, :biggest_split, keyword_init: true) do
    def both_scored?
      !mine.nil? && !theirs.nil?
    end

    def gap
      both_scored? ? (mine - theirs).abs : nil
    end
  end

  attr_reader :mine, :theirs

  def initialize(mine, theirs)
    @mine = mine
    @theirs = theirs
  end

  # Labels follow the viewer's rating (feature or documentary).
  def rows
    @rows ||= begin
      rows = mine.categories.map do |field, (label, _hint)|
        Row.new(label: label,
                mine: mine.public_send(field), theirs: theirs.public_send(field),
                mine_text: score_text(mine, field), theirs_text: score_text(theirs, field))
      end
      split = rows.select(&:both_scored?).max_by(&:gap)
      split.biggest_split = true if split && split.gap >= 2
      rows
    end
  end

  def scored_rows
    rows.select(&:both_scored?)
  end

  # Categories where you're no more than a point apart.
  def close_count
    scored_rows.count { |row| row.gap <= 1 }
  end

  def biggest_split
    rows.find(&:biggest_split)
  end

  def different_types?
    mine.film_type != theirs.film_type
  end

  private

  # "N/A" when someone chose to skip a category, "–" when the rating is older
  # than the category (Impact).
  def score_text(rating, field)
    score = rating.public_send(field)
    return score.to_s unless score.nil?

    rating.respond_to?(:unrated?) && rating.unrated?(field) ? "–" : "N/A"
  end
end
