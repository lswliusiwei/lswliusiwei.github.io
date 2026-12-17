# Personal website domain migration

The primary academic website moved from `868377.xyz` to `liusiwei.cv` on
17 December 2026 (Japan time).
GitHub Pages hosts the website, and Cloudflare manages both DNS zones.

## Verified migration result

- `https://liusiwei.cv/`, `/publications/`, and `/projects/` serve the website.
- HTTP and `www` website variants on both domains redirect with status `301`
  to `https://liusiwei.cv`, preserving the path and query string.
- Canonical links, all 17 sitemap entries, and the robots.txt sitemap URL use
  the new domain. The deployed `gh-pages` branch contains a single-domain CNAME.
- The VPN address, MX, SPF, DKIM, Zoho verification, dynamic DNS alias, and
  GitHub verification records match the pre-migration snapshot.
- `go.868377.xyz` returns `200`; `mail.868377.xyz` retains its `302` redirect
  to Zoho. Authenticated VPN connections and mailbox delivery were not tested.
- Website HTTPS and canonical redirects are enforced at Cloudflare. The new
  domain retains its existing automatic **Full** origin TLS mode. GitHub Pages
  does not currently expose a native certificate for the new domain, so its
  separate `https_enforced` setting is false; Cloudflare's HTTPS certificate and
  website-only redirect provide the public HTTPS endpoint. Do not switch the
  website DNS to DNS-only without provisioning the native Pages certificate.
- [The production build and deployment succeeded](https://github.com/lswliusiwei/lswliusiwei.github.io/actions/runs/49994714475).
  Formatting, upgrade checks, and the published-site broken-link check passed.
  The existing comments integration test fails because it expects the deleted
  sample post `/blog/2022/giscus-comments/`; this is independent of the domain
  migration and was not bypassed.

## Target configuration

| Hostname or record                                    | Intended behavior                                                                        |
| ----------------------------------------------------- | ---------------------------------------------------------------------------------------- |
| `liusiwei.cv`                                         | Primary website, served over HTTPS                                                       |
| `www.liusiwei.cv`                                     | Redirect to the primary website                                                          |
| `868377.xyz`, `www.868377.xyz`                        | Permanent redirect to the same path on `https://liusiwei.cv`, retaining the query string |
| `vpn.868377.xyz`                                      | Keep the existing VPN DNS record and proxy setting                                       |
| `go.868377.xyz`                                       | Keep the existing Cloudflare Pages service                                               |
| `mail.868377.xyz`                                     | Keep the existing Zoho login redirect                                                    |
| `lsw.868377.xyz`                                      | Keep the existing dynamic DNS alias                                                      |
| MX, SPF, DKIM, Zoho verification, GitHub verification | Keep the existing records                                                                |
| `go.liusiwei.cv`, `mail.liusiwei.cv`                  | Keep their existing redirects to the matching service on `868377.xyz`                    |

`CNAME` must contain **only** `liusiwei.cv`. GitHub Pages supports one custom
domain for this site; the old domain is retained through Cloudflare redirects.
`_config.yml` must use `url: https://liusiwei.cv` and an empty `baseurl` so that
canonical links, the sitemap, and the RSS feed use the new domain.

## Cloudflare rules

On `868377.xyz`, match only the two website hostnames:

```text
(http.host in {"868377.xyz" "www.868377.xyz"})
```

Use a dynamic redirect with status `301`, enable **Preserve query string**, and
set the target expression to:

```text
concat("https://liusiwei.cv", http.request.uri.path)
```

The apex A records and the `www` record must be proxied for the Cloudflare rule
to run. Keep their existing GitHub Pages targets. Do not use a wildcard hostname
match, which would also capture service subdomains. Do not replace the old apex
with a CNAME because that hostname also has MX and TXT records.

On `liusiwei.cv`, remove the apex and `www` from the old reverse redirect to
`868377.xyz`. Retain its service-only filter:

```text
(http.host in {"go.liusiwei.cv" "mail.liusiwei.cv"})
```

The existing service redirect target and status can remain unchanged. Point
`www.liusiwei.cv` directly to `lswliusiwei.github.io`, rather than to
`www.868377.xyz`.

The new domain also has a website-only normalization rule:

```text
(http.host eq "www.liusiwei.cv") or ((http.host eq "liusiwei.cv") and (not ssl))
```

It uses the same `concat("https://liusiwei.cv", http.request.uri.path)` target,
status `301`, and **Preserve query string**. All apex website A records and both
`www` records are proxied. Other service proxy settings are unchanged.

The Ruby workflows use the latest patch in the `3.3` series. Pinning an old
patch release can prevent `ruby/setup-ruby` from running after an
`ubuntu-latest` image upgrade.

## Deployment and verification

1. Record the existing DNS records, Pages settings, and redirect rules.
2. Publish the single-domain `CNAME` and matching Jekyll URL. The deployment
   workflow now watches `CNAME` changes explicitly.
3. Update the Pages custom domain and new-domain DNS as needed, then confirm
   public HTTPS certificate validity and HTTPS redirection at Cloudflare. Native
   Pages HTTPS enforcement also requires its own provisioned certificate.
4. Remove the new domain's reverse website redirect and enable the old domain's
   website-only redirect. Avoid a redirect loop during the switch.
5. Check the apex and `www` variants over HTTP and HTTPS, deep paths, query
   strings, canonical links, sitemap URLs, and the built `CNAME`.
6. Compare the old domain's service DNS records and mail records with the
   pre-migration snapshot. Checking DNS and public HTTP responses does not test
   authenticated VPN operation or mailbox delivery.

## Website review findings

The About / Publications / Projects navigation is a sensible structure for the
current academic website. The research themes and selected publications make
the site's purpose clear.

Before expanding the site, consider the following content work separately:

- Add a verified professional contact address or a dedicated contact section.
- Complete the CV and provide a current PDF before adding it to navigation.
- Reduce the portrait size on mobile: at a 390-pixel viewport, it occupies much
  of the first screen and pushes the research introduction below it. The mobile
  navigation opens correctly and the page has no horizontal overflow.
- Add representative results, figures, and linked papers to the project pages
  as those research descriptions develop.
- Remove unfinished or template pages from the sitemap, or stop publishing
  them: CV, bookshelf, people, teaching, repositories, news, blog, dropdown,
  and the al-folio plugin catalog are currently discoverable despite being
  absent from the main navigation.
- Fix the visible `\emph` markup in the selected publication about an in situ
  gas probe; the title currently exposes a LaTeX command in browser text.
- Consider enabling Open Graph metadata and adding a deliberate preview image
  for links shared through academic and social networks.

## References

- [GitHub Pages custom domains](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site)
- [GitHub Pages domain verification](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/verifying-your-custom-domain-for-github-pages)
- [Cloudflare domain redirects](https://developers.cloudflare.com/fundamentals/manage-domains/redirect-domain/)
