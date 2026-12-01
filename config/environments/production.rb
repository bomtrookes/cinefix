require "active_support/core_ext/integer/time"

Rails.application.configure do
  # Settings specified here will take precedence over those in config/application.rb.

  # Code is not reloaded between requests.
  config.cache_classes = true

  # Eager load code on boot. This eager loads most of Rails and
  # your application in memory, allowing both threaded web servers
  # and those relying on copy on write to perform better.
  # Rake tasks automatically ignore this option for performance.
  config.eager_load = true

  # Full error reports are disabled and caching is turned on.
  config.consider_all_requests_local       = false
  config.action_controller.perform_caching = true

  # Ensures that a master key has been made available in either ENV["RAILS_MASTER_KEY"]
  # or in config/master.key. This key is used to decrypt credentials (and other encrypted files).
  # config.require_master_key = true

  # Disable serving static files from the `/public` folder by default since
  # Apache or NGINX already handles this.
  config.public_file_server.enabled = ENV["RAILS_SERVE_STATIC_FILES"].present?

  # Compress CSS using a preprocessor.
  # config.assets.css_compressor = :sass

  # Do not fallback to assets pipeline if a precompiled asset is missed.
  config.assets.compile = false

  # Enable serving of images, stylesheets, and JavaScripts from an asset server.
  # config.asset_host = "http://assets.example.com"

  # Specifies the header that your server uses for sending files.
  # config.action_dispatch.x_sendfile_header = "X-Sendfile" # for Apache
  # config.action_dispatch.x_sendfile_header = "X-Accel-Redirect" # for NGINX

  # Store uploaded files on the local file system (see config/storage.yml for options).
  config.active_storage.service = :local

  # if Rails.root.join("tmp/caching-dev.txt").exist?
  #   config.action_controller.perform_caching = true
  #   config.action_controller.enable_fragment_cache_logging = true

  #   config.cache_store = :memory_store
  #   config.public_file_server.headers = {
  #     "Cache-Control" => "public, max-age=#{2.days.to_i}"
  #   }
  # else
  #   config.action_controller.perform_caching = false
  #   config.action_mailer.delivery_method = :smtp
  #   config.action_mailer.smtp_settings = {
  #     address:              'smtp.gmail.com',
  #     port:                 587,
  #     domain:               'gmail.com',
  #     user_name:            ENV['GMAIL_USERNAME'],
  #     password:             ENV['GMAIL_PASSWORD'],
  #     authentication:       'login',
  #     enable_starttls_auto: true
  #   }
  #   config.cache_store = :null_store
  # end

  config.action_mailer.raise_delivery_errors = true

  # Email (password reset, new-friend logins, feedback). Set these in the
  # server's env file (~/stacks/reelscore/.env):
  #   SMTP_USERNAME  app.reelscore@gmail.com
  #   SMTP_PASSWORD  the Gmail app password (16 letters, no spaces)
  # Optional, with defaults:
  #   SMTP_ADDRESS   smtp.gmail.com
  #   SMTP_PORT      587 (STARTTLS)
  #   MAIL_FROM      ReelScore <app.reelscore@gmail.com>
  #   APP_HOST       reelscore.tombrookes.dev (used to build links in emails)
  # Until SMTP_USERNAME and SMTP_PASSWORD are set, no mail is sent and
  # "Forgot password?" links stay hidden.
  config.action_mailer.default_url_options = { host: ENV.fetch("APP_HOST", "reelscore.tombrookes.dev"), protocol: "https" }
  config.x.mail_enabled = ENV["SMTP_USERNAME"].present? && ENV["SMTP_PASSWORD"].present?
  if config.x.mail_enabled
    config.action_mailer.delivery_method = :smtp
    config.action_mailer.smtp_settings = {
      address:              ENV.fetch("SMTP_ADDRESS", "smtp.gmail.com"),
      port:                 ENV.fetch("SMTP_PORT", 587).to_i,
      domain:               ENV.fetch("APP_HOST", "reelscore.tombrookes.dev"),
      user_name:            ENV["SMTP_USERNAME"],
      password:             ENV["SMTP_PASSWORD"].delete(" "),
      authentication:       :plain,
      enable_starttls_auto: true,
      open_timeout:         10,
      read_timeout:         10
    }
  else
    config.action_mailer.delivery_method = :test
  end

  # Mount Action Cable outside main process or domain.
  # config.action_cable.mount_path = nil
  # config.action_cable.url = "wss://example.com/cable"
  # config.action_cable.allowed_request_origins = [ "http://example.com", /http:\/\/example.*/ ]

  # Force all access to the app over SSL, use Strict-Transport-Security, and use secure cookies.
  # config.force_ssl = true

  # Include generic and useful information about system operation, but avoid logging too much
  # information to avoid inadvertent exposure of personally identifiable information (PII).
  config.log_level = :info

  # Prepend all log lines with the following tags.
  config.log_tags = [ :request_id ]

  # Use a different cache store in production.
  # config.cache_store = :mem_cache_store

  # Use a real queuing backend for Active Job (and separate queues per environment).
  # config.active_job.queue_adapter     = :resque
  # config.active_job.queue_name_prefix = "cinefix_production"

  config.action_mailer.perform_caching = false

  # Ignore bad email addresses and do not raise email delivery errors.
  # Set this to true and configure the email server for immediate delivery to raise delivery errors.
  # config.action_mailer.raise_delivery_errors = false

  # Enable locale fallbacks for I18n (makes lookups for any locale fall back to
  # the I18n.default_locale when a translation cannot be found).
  config.i18n.fallbacks = true

  # Don't log any deprecations.
  config.active_support.report_deprecations = false

  # Use default logging formatter so that PID and timestamp are not suppressed.
  config.log_formatter = ::Logger::Formatter.new

  # Use a different logger for distributed setups.
  # require "syslog/logger"
  # config.logger = ActiveSupport::TaggedLogging.new(Syslog::Logger.new "app-name")

  if ENV["RAILS_LOG_TO_STDOUT"].present?
    logger           = ActiveSupport::Logger.new(STDOUT)
    logger.formatter = config.log_formatter
    config.logger    = ActiveSupport::TaggedLogging.new(logger)
  end

  # Cloudinary.config do |config|
  #   config.cloud_name = 'dzxuvey8d'
  #   config.api_key = ENV["CLOUDINARY_API_KEY"]
  #   config.api_secret = ENV["CLOUDINARY_SECRET"]
  #   config.secure = true
  # end

  # Do not dump schema after migrations.
  config.active_record.dump_schema_after_migration = false
end
