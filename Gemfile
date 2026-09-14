source "https://rubygems.org"

gem "rails", "~> 8.1.0"
# The modern asset pipeline for Rails [https://github.com/rails/propshaft]
gem "propshaft"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
# Bundle and transpile JavaScript [https://github.com/rails/jsbundling-rails]
gem "jsbundling-rails"
# Hotwire's SPA-like page accelerator [https://turbo.hotwired.dev]
gem "turbo-rails"
# Hotwire's modest JavaScript framework [https://stimulus.hotwired.dev]
gem "stimulus-rails"
# Bundle and process CSS [https://github.com/rails/cssbundling-rails]
gem "cssbundling-rails"
gem "devise", "~> 4.9"
gem "omniauth"
gem "omniauth-google-oauth2"
gem "omniauth-rails_csrf_protection"
gem "openai", "~> 0.33.0"
gem "httparty"
gem "sidekiq", "~> 8.0"
gem "redis", ">= 5.4.1"
gem "rack-attack"
gem "pagy"

# Windows does not include zoneinfo files, so bundle the tzinfo-data gem
gem "tzinfo-data", platforms: %i[ windows jruby ]

# Reduces boot times through caching; required in config/boot.rb
gem "bootsnap", require: false

# Add HTTP asset caching/compression and X-Sendfile acceleration to Puma [https://github.com/basecamp/thruster/]
gem "thruster", require: false
gem "resend"
gem "stripe"
gem "pundit", "~> 2.5"

group :development, :test do
  gem "pry-byebug"
  gem "brakeman", require: false
  gem "letter_opener"
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails", "~> 8.0.0"
  gem "factory_bot_rails"
  gem "ffaker"
  gem "vcr"
  gem "webmock"
  gem "bullet"
  gem "sitemap_generator"
end

group :development do
  gem "web-console"
end
