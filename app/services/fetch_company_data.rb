class FetchCompanyData
  def initialize(interview)
    @interview = interview
  end

  def call
    response = HTTParty.get(@interview.company_url, headers: { "User-Agent" => "DeepPrepBot/1.0" }, timeout: 10)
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
