# One trip to the cinema. A film seen twice has two tickets. The score shown
# on a ticket is the owner's current rating of the film, if they have one.
class Ticket < ApplicationRecord
  belongs_to :user

  validates :api_id, presence: true
  validates :seen_on, presence: true
  validates :cinema, length: { maximum: 100 }
  validates :screen, length: { maximum: 30 }
  validate :not_in_the_future

  before_validation :tidy

  # Oldest first: by day, then showtime, then when it was added.
  def sort_key
    [seen_on || Date.current, showtime ? showtime.seconds_since_midnight.to_i : 0, created_at || Time.current]
  end

  def rating
    return @rating if defined?(@rating)

    @rating = user.ratings.find_by(api_id: api_id)
  end
  attr_writer :rating

  # Numbers a user's tickets in the order seen (No. 1 = first trip) and marks
  # repeat trips to the same film. Returns { ticket_id => [number, again?] }.
  def self.numbering(tickets)
    seen = Hash.new(0)
    tickets.sort_by(&:sort_key).each_with_index.to_h do |ticket, i|
      seen[ticket.api_id] += 1
      [ticket.id, [i + 1, seen[ticket.api_id] > 1]]
    end
  end

  private

  def tidy
    self.cinema = cinema.to_s.strip.presence
    self.screen = screen.to_s.strip.presence
  end

  def not_in_the_future
    errors.add(:seen_on, "can't be in the future") if seen_on && seen_on > Date.current
  end
end
