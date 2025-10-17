require "sidekiq/web"

Sidekiq::Web.use Rack::Auth::Basic do |username, password|
  secure_user = ENV.fetch("SIDEKIQ_USERNAME", "admin")
  secure_pass = ENV.fetch("SIDEKIQ_PASSWORD", "password")
  ActiveSupport::SecurityUtils.secure_compare(username, secure_user) &
    ActiveSupport::SecurityUtils.secure_compare(password, secure_pass)
end

Sidekiq.configure_server do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
end

Sidekiq.configure_client do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
end
