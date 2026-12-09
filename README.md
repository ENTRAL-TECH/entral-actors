# ENTRAL Actors

Seven pay-per-result Apify Actors for website teams that ship deploys: two **sitemap change feeds** (v2 and v0.7), a **robots.txt / noindex regression check**, two **inquiry / contact-form regression** checks, an **SSL certificate expiry monitor**, and an **HTTP security header audit**. All seven are public in the Apify Store under the account `beaming_radiance_p9c`. Each carries the PAY_PER_EVENT price **$0.001 per dataset row** (a run with 0 rows has no per-row charge). Every Actor can be called from any language over the Apify API with one curl command; each section below includes a curl example you can paste into a terminal.

## Quick start

```bash
export APIFY_TOKEN=apify_api_your_token_here   # from the Apify console (Settings > Integrations)
```

Then run any example script (each prints its input JSON with `--dry-run`, or calls the Actor for real):

```bash
examples/run-sitemap-change-feed-v2.sh --dry-run   # show the input JSON
examples/run-sitemap-change-feed-v2.sh             # run the Actor, print dataset rows
```

## Actors

| Actor | Price | Example |
|---|---|---|
| Sitemap Change Feed v2 (`PpOb56Wvwr1qcG9aT`) | $0.001 / row | [run-sitemap-change-feed-v2.sh](examples/run-sitemap-change-feed-v2.sh) | [Store](https://apify.com/beaming_radiance_p9c/sitemap-change-feed-v2) |
| Sitemap Change Feed v0.7 (`1EkYue4MgZLVQRfMB`) | $0.001 / row | [run-sitemap-change-feed.sh](examples/run-sitemap-change-feed.sh) | [Store](https://apify.com/beaming_radiance_p9c/sitemap-change-feed) |
| Robots / Noindex Regression Check (`ih4GenaEXJH3BKdYc`) | $0.001 / row | [run-noindex-regression-check.sh](examples/run-noindex-regression-check.sh) | [Store](https://apify.com/beaming_radiance_p9c/deployment-seo-robots-noindex-regression-check) |
| Inquiry Entry Regression Monitor (`U5WjidGzovhKI2Osk`) | $0.001 / row | [run-inquiry-entry-regression.sh](examples/run-inquiry-entry-regression.sh) | [Store](https://apify.com/beaming_radiance_p9c/inquiry-entry-regression-monitor) |
| Inquiry Path Regression Checker (`2xy3nW4Zdw8Q1gV4P`) | $0.001 / row | [run-inquiry-path-regression-checker.sh](examples/run-inquiry-path-regression-checker.sh) | [Store](https://apify.com/beaming_radiance_p9c/inquiry-path-regression-checker) |
| SSL Certificate Expiry Monitor (`br1hCJllBRJPWFM9c`) | $0.001 / row | [run-ssl-cert-expiry-monitor.sh](examples/run-ssl-cert-expiry-monitor.sh) | [Store](https://apify.com/beaming_radiance_p9c/ssl-cert-expiry-monitor) |
| HTTP Security Header Audit (`a7PCC0NOvD1cKwwuY`) | $0.001 / row | [run-http-security-header-audit.sh](examples/run-http-security-header-audit.sh) | [Store](https://apify.com/beaming_radiance_p9c/http-security-header-audit) |
| DNS Record Auditor (`dVFuw1vSN8E0amgn0`) | $0.001 / row | [run-dns-record-auditor.sh](examples/run-dns-record-auditor.sh) | [Store](https://apify.com/beaming_radiance_p9c/dns-record-auditor) |

### Apify Store

All eight Actors are public under the account `beaming_radiance_p9c`:

- [Sitemap Change Feed v2](https://apify.com/beaming_radiance_p9c/sitemap-change-feed-v2)
- [Sitemap Change Feed v0.7](https://apify.com/beaming_radiance_p9c/sitemap-change-feed) · [Robots / Noindex Regression Check](https://apify.com/beaming_radiance_p9c/deployment-seo-robots-noindex-regression-check)
- [Inquiry Entry Regression Monitor](https://apify.com/beaming_radiance_p9c/inquiry-entry-regression-monitor) · [Inquiry Path Regression Checker](https://apify.com/beaming_radiance_p9c/inquiry-path-regression-checker)
- [SSL Certificate Expiry Monitor](https://apify.com/beaming_radiance_p9c/ssl-cert-expiry-monitor) · [HTTP Security Header Audit](https://apify.com/beaming_radiance_p9c/http-security-header-audit)
- [DNS Record Auditor](https://apify.com/beaming_radiance_p9c/dns-record-auditor)

## 1. Sitemap Change Feed v2 (`PpOb56Wvwr1qcG9aT`)

Watches a sitemap and reports NEW / UPDATED / REMOVED URLs since the last run. Input: `targetUrl` (sitemap URL), `snapshotKey` (reuse the same key to get only the diff). $0.001 per dataset row.

```bash
curl -s -X POST "$APIFY_API/v2/acts/PpOb56Wvwr1qcG9aT/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"targetUrl":"https://www.redhat.com/sitemap.xml","snapshotKey":"my-site"}'
```

## 2. Sitemap Change Feed v0.7 (`1EkYue4MgZLVQRfMB`)

The earlier (v0.7) line of the same sitemap diff. Same input fields and output rows as v2. Fails (status `FAILED`, 0 rows) when `targetUrl` is not reachable or is not sitemap XML. $0.001 per dataset row.

```bash
curl -s -X POST "$APIFY_API/v2/acts/1EkYue4MgZLVQRfMB/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"targetUrl":"https://www.redhat.com/sitemap.xml","snapshotKey":"my-site"}'
```

## 3. Robots / Noindex Regression Check (`ih4GenaEXJH3BKdYc`)

Audits `robots.txt` and `noindex` meta tags on a set of critical pages after a deploy. Input: `criticalPages` (JSON array of URLs). $0.001 per dataset row.

```bash
curl -s -X POST "$APIFY_API/v2/acts/ih4GenaEXJH3BKdYc/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"criticalPages":["https://www.redhat.com"]}'
```

## 4. Inquiry Entry Regression Monitor (`U5WjidGzovhKI2Osk`)

Checks that inquiry / contact pages still show their call-to-action after a deploy. Input: `urls` (JSON array of contact pages), `cta` (the CTA text each page must show). $0.001 per dataset row.

```bash
curl -s -X POST "$APIFY_API/v2/acts/U5WjidGzovhKI2Osk/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"urls":["https://httpbin.org/forms/post"],"cta":"Submit order"}'
```

## 5. Inquiry Path Regression Checker (`2xy3nW4Zdw8Q1gV4P`)

Walks a multi-step inquiry path and reports which step broke. Input: `urls` (JSON array of path pages). $0.001 per dataset row.

```bash
curl -s -X POST "$APIFY_API/v2/acts/2xy3nW4Zdw8Q1gV4P/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"urls":["https://httpbin.org/forms/post"]}'
```

## 6. SSL Certificate Expiry Monitor (`br1hCJllBRJPWFM9c`)

Checks TLS certificate expiry for a set of hostnames. Input: `domains` (JSON array of hostnames). $0.001 per dataset row.

```bash
curl -s -X POST "$APIFY_API/v2/acts/br1hCJllBRJPWFM9c/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"domains":["www.redhat.com"]}'
```

## 7. HTTP Security Header Audit (`a7PCC0NOvD1cKwwuY`)

Audits HTTP security headers (CSP, HSTS, X-Frame-Options, etc.) on a set of pages. Input: `urls` (JSON array of pages). $0.001 per dataset row.

```bash
curl -s -X POST "$APIFY_API/v2/acts/a7PCC0NOvD1cKwwuY/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"urls":["https://www.redhat.com"]}'
```

## 8. DNS Record Auditor (`dVFuw1vSN8E0amgn0`)

Audits DNS records (A, AAAA, MX, TXT, NS, CAA, etc.) for a set of domains. Input: `domains` (JSON array of domain names) or `domain` (a single domain). $0.001 per dataset row.

```bash
curl -s -X POST "$APIFY_API/v2/acts/dVFuw1vSN8E0amgn0/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"domains":["example.com"]}'
```

## Pricing

You pay per row written to the dataset, not per run; a run with 0 rows costs $0.00. Apify platform usage is billed by Apify under your account's plan; the Store page of each Actor shows the current price.

## Tests

```bash
tests/test_example.sh   # offline: stubs curl, checks all 7 examples/run-*.sh scripts
check-repo.sh           # offline repo check: README rows, store links, curl commands, .gitignore, no token
```

## License

MIT.
Force raw cache refresh
