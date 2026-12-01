require "resolv"

# Lightweight sanity check for email addresses typed into ReelScore.
# Catches common domain typos (gmial.com), throwaway inboxes (mailinator.com)
# and domains that can't receive mail at all. The emailed login details are
# what really prove an address works.
class EmailCheck
  # Mainstream providers to compare typos against (UK-leaning list).
  COMMON_DOMAINS = %w[
    gmail.com googlemail.com hotmail.com hotmail.co.uk outlook.com live.co.uk
    yahoo.com yahoo.co.uk icloud.com btinternet.com protonmail.com
    virginmedia.com talktalk.net ntlworld.com sky.com live.com me.com aol.com msn.com
  ].freeze

  # Short domains are only accepted as typo targets on an exact known misspelling,
  # because one-letter changes there hit real domains.
  FUZZY_MIN_LENGTH = 9

  KNOWN_TYPOS = {
    "gmail.co" => "gmail.com", "gmail.con" => "gmail.com", "gmail.cm" => "gmail.com",
    "gmail.om" => "gmail.com", "gmail.co.uk" => "gmail.com", "gmai.com" => "gmail.com",
    "hotmail.con" => "hotmail.com", "outlook.con" => "outlook.com",
    "icloud.co" => "icloud.com", "icloud.con" => "icloud.com",
    "yahoo.con" => "yahoo.com", "me.con" => "me.com", "sky.con" => "sky.com"
  }.freeze

  DISPOSABLE_DOMAINS = %w[
    mailinator.com guerrillamail.com guerrillamail.net guerrillamail.org sharklasers.com
    grr.la 10minutemail.com 10minutemail.net temp-mail.org tempmail.com tempmail.net
    tempmailo.com tempr.email throwawaymail.com yopmail.com yopmail.net yopmail.fr
    trashmail.com trashmail.de getnada.com nada.email dispostable.com maildrop.cc
    mailnesia.com mintemail.com mohmal.com emailondeck.com fakeinbox.com
    spamgourmet.com mailcatch.com moakt.com burnermail.io inboxkitten.com
    tempinbox.com discard.email mail.tm emailfake.com fakemail.net 33mail.com
    getairmail.com mytemp.email tmail.ws tmpmail.org minuteinbox.com
  ].freeze

  Result = Struct.new(:error, :suggestion)

  def self.call(email, check_dns: true)
    new(email, check_dns: check_dns).result
  end

  def initialize(email, check_dns: true)
    @email = email.to_s.strip.downcase
    @check_dns = check_dns
  end

  def result
    local, domain = @email.split("@", 2)
    return Result.new(nil, nil) if local.blank? || domain.blank?

    if (fix = typo_fix(domain))
      return Result.new("might have a typo", "#{local}@#{fix}")
    end
    return Result.new("is a temporary inbox. Please use a real email address", nil) if disposable?(domain)
    return Result.new("doesn't look like it can receive email. Check the part after the @", nil) if @check_dns && !receives_mail?(domain)

    Result.new(nil, nil)
  end

  private

  def typo_fix(domain)
    return nil if COMMON_DOMAINS.include?(domain)
    return KNOWN_TYPOS[domain] if KNOWN_TYPOS.key?(domain)

    candidates = COMMON_DOMAINS.select { |d| d.length >= FUZZY_MIN_LENGTH }
    best = candidates.min_by { |d| distance(domain, d) }
    best if best && distance(domain, best) <= (best.length >= 12 ? 2 : 1)
  end

  def disposable?(domain)
    DISPOSABLE_DOMAINS.any? { |d| domain == d || domain.end_with?(".#{d}") }
  end

  # A domain can take mail if it has MX records, or failing that an A record.
  # If DNS doesn't work at all (gmail.com finds nothing either), let it through:
  # this is a hint, not a gate.
  def receives_mail?(domain)
    Resolv::DNS.open do |dns|
      dns.timeouts = 2
      return true if mail_records?(dns, domain)

      !mail_records?(dns, "gmail.com")
    end
  rescue StandardError
    true
  end

  def mail_records?(dns, domain)
    dns.getresources(domain, Resolv::DNS::Resource::IN::MX).any? ||
      dns.getresources(domain, Resolv::DNS::Resource::IN::A).any?
  end

  # Damerau-Levenshtein (optimal string alignment): swapped letters count as one edit.
  def distance(a, b)
    d = Array.new(a.length + 1) { |i| Array.new(b.length + 1) { |j| i.zero? ? j : (j.zero? ? i : 0) } }
    (1..a.length).each do |i|
      (1..b.length).each do |j|
        cost = a[i - 1] == b[j - 1] ? 0 : 1
        d[i][j] = [d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + cost].min
        if i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]
          d[i][j] = [d[i][j], d[i - 2][j - 2] + 1].min
        end
      end
    end
    d[a.length][b.length]
  end
end
