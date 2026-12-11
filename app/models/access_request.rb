# Someone without an account asking Tom to set one up for them.
class AccessRequest < ApplicationRecord
  validates :name, presence: true, length: { maximum: 80 }
  validates :email, presence: true, length: { maximum: 254 },
                    format: { with: URI::MailTo::EMAIL_REGEXP, allow_blank: true }
  validates :note, length: { maximum: 1000 }
  validate :email_looks_real

  before_validation { self.email = email.to_s.strip.downcase; self.name = name.to_s.strip }

  # Set by email_looks_real when the address looks like a typo of a common domain.
  attr_reader :email_suggestion

  # Same email asked recently: don't send Tom a second email.
  def self.recent_for(email)
    where(email: email.to_s.strip.downcase).where("created_at > ?", 7.days.ago).exists?
  end

  def already_member?
    User.exists?(email: email)
  end

  private

  def email_looks_real
    return if email.blank? || errors.include?(:email)

    check = EmailCheck.call(email, check_dns: !Rails.env.test?)
    @email_suggestion = check.suggestion
    errors.add(:email, check.error) if check.error
  end
end
