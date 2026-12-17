#!/usr/bin/env bash

# Copy the site's real configuration, assets and plugins into a disposable
# source tree, then add integration-only articles. Never write into _posts/.
prepare_fixture_site() {
  bundle exec ruby -rfileutils -e '
    root, destination = ARGV
    excluded = %w[node_modules vendor _site test docs output test-results]
    FileUtils.mkdir_p(destination)
    Dir.children(root).each do |entry|
      next if entry.start_with?(".") || excluded.include?(entry)
      FileUtils.cp_r(File.join(root, entry), destination)
    end
    FileUtils.cp_r(File.join(root, "test/fixtures/content/.") , destination)
  ' "${PWD}" "$1"
}
