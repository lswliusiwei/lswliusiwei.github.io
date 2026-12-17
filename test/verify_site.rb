# frozen_string_literal: true

require "nokogiri"
require "pathname"
require "uri"

destination = Pathname.new(ARGV.fetch(0))
baseurl = ARGV.fetch(1, "")
origin = "https://liusiwei.cv#{baseurl}"
failures = []

read_page = lambda do |route|
  path = destination.join(route.delete_prefix("/"), "index.html")
  raise "Missing built page: #{path}" unless path.file?

  Nokogiri::HTML(path.read)
end

sitemap = Nokogiri::XML(destination.join("sitemap.xml").read)
locations = sitemap.xpath("//*[local-name()='loc']").map(&:text)
unfinished = %w[/blog/ /books/ /cv/ /_pages/dropdown/ /news/ /plugins/ /people/ /repositories/ /teaching/]

unfinished.each do |route|
  document = read_page.call(route)
  robots = document.at_css('head meta[name="robots"]')
  unless robots && robots["content"].split(/\s*,\s*/).include?("noindex")
    failures << "#{route} must declare noindex in the document head"
  end
  failures << "#{route} leaked into the sitemap" if locations.include?("#{origin}#{route}")
end

locations.each do |location|
  unless location.start_with?("#{origin}/")
    failures << "Unexpected sitemap origin: #{location}"
    next
  end
  route = URI(location).path.delete_prefix(baseurl)
  document = read_page.call(route)
  if document.css('meta[name="robots"]').any? { |node| node["content"].to_s.include?("noindex") }
    failures << "Sitemap contains a noindex page: #{route}"
  end
end

%w[/ /publications/ /projects/].each do |route|
  document = read_page.call(route)
  failures << "#{route} is missing from the sitemap" unless locations.include?("#{origin}#{route}")
  canonical = document.at_css('head link[rel="canonical"]')
  failures << "Wrong canonical URL for #{route}" unless canonical && canonical["href"] == "#{origin}#{route}"
end

%w[/ /publications/].each do |route|
  text = read_page.call(route).text.gsub(/\s+/, " ")
  failures << "LaTeX command leaked into #{route}" if text.include?("\\emph")
  unless text.include?("Developing in Situ Probe")
    failures << "Expected readable in situ publication title on #{route}"
  end
end

homepage = read_page.call("/")
profile_style = homepage.css('head link[rel="stylesheet"]').find do |link|
  URI(link["href"]).path == "#{baseurl}/assets/css/site-profile.css"
end
failures << "Homepage is missing the personal profile stylesheet" unless profile_style
failures << "Personal profile stylesheet was not built" unless destination.join("assets/css/site-profile.css").file?

%w[test integration-fixtures].each do |directory|
  failures << "Test-only content was published: #{directory}" if destination.join(directory).exist?
end

abort failures.join("\n") unless failures.empty?

puts "Site content checks passed: #{unfinished.length} noindex pages, #{locations.length} indexable URLs, readable publication titles and no published fixtures."
