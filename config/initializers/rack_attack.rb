class Rack::Attack
  # ##--------------------------------------
  ### 1. Safelist: allow known safe bots
  # ##--------------------------------------
  safelist("allow_trusted_bots") do |req|
    ua = req.user_agent.to_s.downcase

    ua.include?("googlebot") ||
      ua.include?("bingbot")   ||
      ua.include?("applebot")  ||
      ua.include?("twitterbot")
  end


  # ##--------------------------------------
  ### 2. Block PHP / WP scanners
  # ##--------------------------------------

  BLOCKED_PATHS = %w[
    /server_info.php
    /admin/server_info.php
    /phpinfo
    /wp-login.php
    /wp-admin
    /test.php
    /app_dev.php
    /app_dev.php/_profiler/phpinfo
  ]

  blocklist("block_php_scanners") do |req|
    BLOCKED_PATHS.include?(req.path)
  end


  # ##--------------------------------------
  ### 3. Throttle SIGN-IN brute force
  # ##--------------------------------------

  throttle("logins/ip", limit: 10, period: 60.seconds) do |req|
    if req.path == "/users/sign_in" && req.post?
      req.ip
    end
  end


  # ##--------------------------------------
  ### 4. Throttle SIGN-UP spam
  # ##--------------------------------------

  throttle("signups/ip", limit: 5, period: 1.minute) do |req|
    if req.path == "/users" && req.post?
      req.ip
    end
  end


  # ##--------------------------------------
  ### 5. General rate limit
  # ##--------------------------------------

  throttle("req/ip", limit: 120, period: 1.minute) do |req|
    req.ip
  end


  # ##--------------------------------------
  ### 6. Response customization
  # ##--------------------------------------
  self.blocklisted_responder = lambda do |_env|
    [
      403,
      { "Content-Type" => "text/plain" },
      [ "Forbidden\n" ]
    ]
  end

  self.throttled_responder   = lambda do |_env|
    [
      429,
      { "Content-Type" => "text/plain" },
      [ "Rate limit exceeded. Try again later.\n" ]
    ]
  end
end

# ---------------------------------------------------------
# Fail2Ban: Auto-ban pentesters & scanners
# ---------------------------------------------------------

Rack::Attack.blocklist("fail2ban-pentesters") do |req|
  Rack::Attack::Fail2Ban.filter(
    "pentesters-#{req.ip}",
    maxretry: 3,
    findtime: 10.minutes,
    bantime: 60.minutes
  ) do
    path = req.path

    path.include?("/etc/passwd")         ||
      path.include?("/wp-")              ||
      path.include?("server_info.php")   ||
      path.include?("phpinfo")           ||
      path.include?("test.php")          ||
      path.include?("app_dev.php")       ||
      path.include?(".php")              ||
      path.include?("config")            ||
      path.include?(".env")              ||
      path.include?(".git")
  end
end


# ---------------------------------------------------------
# Logging for Rack::Attack
# ---------------------------------------------------------

ActiveSupport::Notifications.subscribe("rack.attack") do |name, start, finish, id, payload|
  req = payload[:request]

  Rails.logger.warn(
    "[Rack::Attack] " \
      "EVENT=#{payload[:match_type]} " \
      "FILTER=#{payload[:match_discriminator]} " \
      "IP=#{req.ip} " \
      "METHOD=#{req.request_method} " \
      "PATH=#{req.path} " \
      "UA=#{req.user_agent}"
  )
end
