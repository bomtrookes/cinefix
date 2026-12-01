class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum role: { member: 0, admin: 1, demo: 2 }

  has_many :ratings
  has_many :watchlists
  has_many :watched_films
  has_many :tickets, dependent: :destroy
  has_many :movies, through: :ratings
  has_one_attached :avatar

  validates :username, presence: true, uniqueness: true
  validate :avatar_is_a_small_photo
  validate :email_looks_real, if: :will_save_change_to_email?

  # Set by email_looks_real when the address looks like a typo of a common domain.
  attr_reader :email_suggestion

  has_many :received_follows, foreign_key: :followed_user_id, class_name: "Follow"
  has_many :followers, through: :received_follows, source: :follower
  has_many :given_follows, foreign_key: :follower_id, class_name: "Follow"
  has_many :followings, through: :given_follows, source: :followed_user

  include RatingsHelper

  # Log in with either an email address or a username. Devise passes whatever
  # was typed in the login box as :email.
  def self.find_for_database_authentication(conditions)
    login = (conditions[:email] || conditions["email"]).to_s.strip
    return nil if login.blank?

    find_by(email: login.downcase) ||
      find_by(username: login) ||
      where("LOWER(username) = ?", login.downcase).first
  end

  # A starting username for a friend added by email only, taken from the part
  # before the @ (jo.smith@gmail.com -> jo.smith). They can change it on
  # their first login.
  def self.username_from_email(email)
    base = email.to_s.split("@").first.to_s.downcase.gsub(/[^a-z0-9._-]/, "").first(20)
    base = "friend" if base.blank?
    candidate = base
    n = 1
    while exists?(username: candidate)
      n += 1
      candidate = "#{base}#{n}"
    end
    candidate
  end

  # Safety net for any path that attaches a photo without AvatarUpload.
  def avatar_is_a_small_photo
    return unless attachment_changes["avatar"] && avatar.attached?

    errors.add(:avatar, "must be a JPG, PNG, WebP or HEIC photo") unless AvatarUpload::TYPES.include?(avatar.blob.content_type)
    errors.add(:avatar, "must be 10 MB or smaller") if avatar.blob.byte_size > AvatarUpload::MAX_BYTES
  end

  # Catches typos (gmial.com) and throwaway inboxes when an email is added or changed.
  # The DNS lookup is skipped in tests.
  def email_looks_real
    return if errors.include?(:email)

    check = EmailCheck.call(email, check_dns: !Rails.env.test?)
    @email_suggestion = check.suggestion
    errors.add(:email, check.error) if check.error
  end

  def rank
    Rank.for(ratings.size)
  end

  # Ratings and cinema trips from people you follow, newest first. Tickets made
  # by ticking "Seen at the cinema" on a rating aren't posted twice.
  def feed_activities
    ratings = Rating.where(user_id: followings.select(:id)).order(created_at: :desc)
                    .includes(user: { avatar_attachment: :blob }).to_a
    tickets = Ticket.where(user_id: followings.select(:id), from_rating: false).order(created_at: :desc)
                    .includes(user: { avatar_attachment: :blob }).to_a
    scores = Rating.where(user_id: tickets.map(&:user_id).uniq, api_id: tickets.map(&:api_id).uniq)
                   .index_by { |r| [r.user_id, r.api_id] }
    numbering = Ticket.where(user_id: tickets.map(&:user_id).uniq).group_by(&:user_id)
                      .transform_values { |list| Ticket.numbering(list) }

    items = ratings.map { |rating| { user: rating.user, rating: rating, at: rating.created_at } }
    items += tickets.map do |ticket|
      ticket.rating = scores[[ticket.user_id, ticket.api_id]]
      { user: ticket.user, ticket: ticket, rating: ticket.rating, at: ticket.created_at,
        again: numbering.dig(ticket.user_id, ticket.id, 1) }
    end
    items.sort_by { |item| -item[:at].to_f }
  end


  include PgSearch::Model
    pg_search_scope :search_users,
                    against: [ :username ],
                    using: {
                      tsearch: { prefix: true }
                    }
end
