#!/usr/bin/env bash
set -euo pipefail

tmp_dir="$(mktemp -d)"
cleanup() {
  rm -rf "${tmp_dir}"
}
trap cleanup EXIT

cat >"${tmp_dir}/override.yml" <<'YAML'
imagemagick:
  enabled: false
YAML

# Exercise production rendering and a non-empty baseurl as well as the root
# deployment checked by the deploy workflow.
JEKYLL_ENV=production bundle exec jekyll build \
  --config "_config.yml,${tmp_dir}/override.yml" \
  --baseurl /al-folio -d "${tmp_dir}/site" >/dev/null

bundle exec ruby test/verify_site.rb "${tmp_dir}/site" /al-folio
