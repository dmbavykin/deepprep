class FetchCompanyData
  CACHE_TTL = 24.hours

  def self.call(interview)
    url = interview.company_url.to_s.strip

    Rails.cache.fetch(cache_key(interview.id), expires_in: CACHE_TTL) do
      new(url).fetch
    end
  end

  def self.cache_key(id)
    "interview:company_data:#{id}"
  end

  def initialize(url)
    @url = url
  end

  def fetch
    response = HTTParty.get(@url, headers: { "User-Agent" => "DeepPrepBot/1.0" }, timeout: 2)
    html = Nokogiri::HTML(response.body)
    body = html.at("body")
    body.search("script, style, noscript, iframe, header, footer, nav, form, svg, button, input").remove
    text = body.xpath(".//text()").map(&:text).join(" ").squeeze(" ")
    cleaned = text.gsub(/\s+/, " ").strip
    lines = cleaned.split(/(?<=\.)\s+/) # split into sentences
    filtered_lines = lines.reject { |line| line.length < 30 || line =~ /\b(login|privacy|cookie|terms|signup)\b/i }
    content = filtered_lines.join(" ")
    content[0..6000] # roughly 6k characters (~1.5k tokens)
  end
end
