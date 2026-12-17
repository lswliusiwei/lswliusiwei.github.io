# Personal site integration checks

Run `bash test/integration_comments.sh` and `bash test/integration_distill.sh`
from the repository root with the Gemfile dependencies installed. These checks
use `fixture_site.sh` to create disposable copies of the site and add only the
articles in `fixtures/content/`. They no longer depend on public sample blog
posts. The source checkout is never modified, and `_config.yml` excludes
`test/` from the real website.

`bash test/integration_site_content.sh` builds the production site under the
`/al-folio` baseurl and checks the generated HTML and sitemap. The deployment
workflow runs the same `verify_site.rb` checks on the actual root build after
PurgeCSS, before publishing.

The personal site's `_plugins/personal_site.rb` adds the homepage's mobile-only
stylesheet and honors `noindex: true` in page front matter. Unfinished pages
also set `sitemap: false`. Remove both fields when a page is ready for indexing.
This site-specific plugin does not shadow any gem-owned template or runtime.

The Integration tests workflow supports manual runs on a candidate branch.
The Deploy site workflow can build that branch and save a `site-preview`
artifact for browser review; it publishes only from `main` or `master`.
