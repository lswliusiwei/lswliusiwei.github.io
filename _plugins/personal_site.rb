# frozen_string_literal: true

require "cgi"
require "digest"

# Site-specific metadata and styling; the theme's templates remain gem-owned.
Jekyll::Hooks.register [:pages, :documents], :post_render do |page|
  next unless page.output_ext == ".html"

  additions = []
  if page.data["noindex"] == true
    additions << '<meta name="robots" content="noindex, follow">'
  end

  if page.data["layout"] == "about" && page.data["profile"]
    stylesheet = "assets/css/site-profile.css"
    version = Digest::SHA256.file(page.site.in_source_dir(stylesheet)).hexdigest[0, 12]
    href = "#{page.site.baseurl}/#{stylesheet}?v=#{version}"
    additions << %(<link rel="stylesheet" href="#{CGI.escapeHTML(href)}">)
  end

  unless additions.empty?
    page.output = page.output.sub(%r{</head>}i, "#{additions.join("\n")}\n</head>")
  end
end
