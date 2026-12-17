# Personal website domain migration

The primary academic website is moving from `868377.xyz` to `liusiwei.cv`.
GitHub Pages hosts the website, and Cloudflare manages both DNS zones.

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

The Ruby workflows use the latest patch in the `3.3` series. Pinning an old
patch release can prevent `ruby/setup-ruby` from running after an
`ubuntu-latest` image upgrade.

## Deployment and verification

1. Record the existing DNS records, Pages settings, and redirect rules.
2. Publish the single-domain `CNAME` and matching Jekyll URL. The deployment
   workflow now watches `CNAME` changes explicitly.
3. Update the Pages custom domain and new-domain DNS as needed, then confirm
   HTTPS certificate provisioning. Keep HTTPS enforcement enabled.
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
