# ENTRAL Actors

Seven pay-per-result Apify Actors for website teams that ship deploys: **sitemap change feed** (two versions), **robots / noindex regression check**, two **inquiry-form regression** checks, **SSL certificate expiry monitor** and **HTTP security header audit**. All are public in the Apify Store under the account `beaming_radiance_p9c` and priced PAY_PER_EVENT at **$0.001 per result row**: you pay per row written to the dataset, so a run with 0 rows has no per-row charge. Each one can be called from any language with one curl command (see its numbered section) or with the matching script in `examples/`.

Actor IDs: `PpOb56Wvwr1qcG9aT`, `1EkYue4MgZLVQRfMB`, `ih4GenaEXJH3BKdYc`, `U5WjidGzovhKI2Osk`, `2xy3nW4Zdw8Q1gV4P`, `br1hCJllBRJPWFM9c`, `a7PCC0NOvD1cKwwuY`.

| Actor | Actor ID | What it does | Price (PAY_PER_EVENT) | Apify Store |
|---|---|---|---|---|
| [Sitemap Change Feed v2](#1-sitemap-change-feed-v2--ppob56wvwr1qcg9at) | `PpOb56Wvwr1qcG9aT` | Diffs a sitemap against the previous run; one row per NEW / UPDATED / REMOVED URL | $0.001 / row | [sitemap-change-feed-v2](https://apify.com/beaming_radiance_p9c/sitemap-change-feed-v2) |
| [Sitemap Change Feed](#2-sitemap-change-feed--1ekyue4mgzlvqrfmb) | `1EkYue4MgZLVQRfMB` | Same diff and input, earlier v0.7 line | $0.001 / row | [sitemap-change-feed](https://apify.com/beaming_radiance_p9c/sitemap-change-feed) |
| [Deployment SEO Robots Noindex Regression Check](#3-deployment-seo-robots-noindex-regression-check--ih4genaexjh3bkdyc) | `ih4GenaEXJH3BKdYc` | Flags critical pages blocked by `noindex` (meta or `X-Robots-Tag`), robots.txt `Disallow`, or a bad HTTP status | $0.001 / page | [deployment-seo-robots-noindex-regression-check](https://apify.com/beaming_radiance_p9c/deployment-seo-robots-noindex-regression-check) |
| [Inquiry Entry Regression Monitor](#4-inquiry-entry-regression-monitor--u5wjidgzovhki2osk) | `U5WjidGzovhKI2Osk` | Contact / inquiry pages still show the expected call-to-action text and a form | $0.001 / page | [inquiry-entry-regression-monitor](https://apify.com/beaming_radiance_p9c/inquiry-entry-regression-monitor) |
| [Inquiry Path Regression Checker](#5-inquiry-path-regression-checker--2xy3nw4zdw8q1gv4p) | `2xy3nW4Zdw8Q1gV4P` | Checks each page for a working inquiry path: form, CTA button, submit handler | $0.001 / page | [inquiry-path-regression-checker](https://apify.com/beaming_radiance_p9c/inquiry-path-regression-checker) |
| [SSL Certificate Expiry Monitor](#6-ssl-certificate-expiry-monitor--br1hcjllbrjpwfm9c) | `br1hCJllBRJPWFM9c` | Per-domain TLS certificate expiry date, days remaining, issuer, chain validity and TLS protocol | $0.001 / domain | [ssl-cert-expiry-monitor](https://apify.com/beaming_radiance_p9c/ssl-cert-expiry-monitor) |
| [HTTP Security Header Audit](#7-http-security-header-audit--a7pcc0novd1ckwwuy) | `a7PCC0NOvD1cKwwuY` | Grades HSTS, CSP, X-Frame-Options and other security headers per URL, with a fix for each | $0.001 / URL | [http-security-header-audit](https://apify.com/beaming_radiance_p9c/http-security-header-audit) |

Also public from the same account, free (no per-row price): [Deployment Structured-Data Regression Check](https://apify.com/beaming_radiance_p9c/deployment-structured-data-regression-check) (`8eqIEzHhrgGBShHfu`) and [Critical Page & Link Regression Check](https://apify.com/beaming_radiance_p9c/critical-page-link-regression-check) (`nI8s6SbBCeCcTVf1K`). They are not covered further here.

> Prices and input fields above were checked on 2026-12-07 against the public Apify API (`GET /v2/store?username=beaming_radiance_p9c` and `GET /v2/acts/<id>/builds/default`). The Store page of each Actor shows the current price. You need your own Apify token; runs are billed to your Apify account.

## Quick start

```bash
git clone https://github.com/entral-tech/entral-actors.git && cd entral-actors
export APIFY_TOKEN=your-apify-token
export APIFY_API="https://api.apify"".com"  # base URL for the Apify REST API
./example.sh                           # runs Sitemap Change Feed v2 and prints its JSON rows
```

`example.sh` starts a run, waits for it to finish, and prints the run's dataset as JSON on stdout (progress on stderr, so `./example.sh > rows.json` keeps only the JSON). It needs `bash`, `curl` and `python3`.

```bash
./example.sh sitemap-v2                                   # PpOb56Wvwr1qcG9aT, default input
./example.sh sitemap-v2 '{"targetUrl":"https://www.redhat.com/sitemap.xml","snapshotKey":"redhat"}'
./example.sh sitemap                                      # 1EkYue4MgZLVQRfMB
./example.sh noindex '{"criticalPages":["https://example.com/","https://example.com/pricing"]}'   # ih4GenaEXJH3BKdYc
./example.sh inquiry '{"urls":["https://example.com/contact"],"cta":"Contact us"}'                 # U5WjidGzovhKI2Osk
./example.sh --dry-run noindex                            # print the request only; no token, no cost
./examples/run-ssl-cert-expiry-monitor.sh '{"domains":["example.com"]}'                           # br1hCJllBRJPWFM9c
./examples/run-http-security-header-audit.sh '{"urls":["https://example.com"]}'                     # a7PCC0NOvD1cKwwuY
```

Exit code is `0` when the run `SUCCEEDED`, `1` otherwise.

### One script per Actor (`examples/`)

Each script is self-contained (only `bash` and `curl`), so you can copy a single file. It takes an optional input JSON as its only argument, calls `run-sync-get-dataset-items` with your token in the `Authorization` header, and prints the rows as a JSON array. `--dry-run` prints the request without calling anything.

| Script | Actor ID | Default input |
|---|---|---|
| `examples/run-sitemap-change-feed-v2.sh` | `PpOb56Wvwr1qcG9aT` | `{"targetUrl":"https://www.redhat.com/sitemap.xml","snapshotKey":"example"}` |
| `examples/run-sitemap-change-feed.sh` | `1EkYue4MgZLVQRfMB` | `{"targetUrl":"https://www.redhat.com/sitemap.xml","snapshotKey":"example"}` |
| `examples/run-noindex-regression-check.sh` | `ih4GenaEXJH3BKdYc` | `{"criticalPages":["https://www.redhat.com/en","https://www.redhat.com/en/about"]}` |
| `examples/run-inquiry-entry-regression.sh` | `U5WjidGzovhKI2Osk` | `{"urls":["https://httpbin.org/forms/post"],"cta":"Submit order"}` |
| `examples/run-inquiry-path-regression-checker.sh` | `2xy3nW4Zdw8Q1gV4P` | `{"urls":["https://example.com/"]}` |
| `examples/run-ssl-cert-expiry-monitor.sh` | `br1hCJllBRJPWFM9c` | `{"domains":["example.com","expired.badssl.com"]}` |
| `examples/run-http-security-header-audit.sh` | `a7PCC0NOvD1cKwwuY` | `{"urls":["https://example.com","https://apify.com"]}` |

```bash
export APIFY_TOKEN=your-apify-token
./examples/run-noindex-regression-check.sh '{"criticalPages":["https://example.com/","https://example.com/pricing"]}' > rows.json
./examples/run-inquiry-entry-regression.sh --dry-run      # shows the exact request; no token, no cost
```

Each curl command below uses the live Apify endpoint `run-sync-get-dataset-items`: it starts the run, waits for it (up to 300 s), and returns the dataset rows as a JSON array in one request. For longer runs use the three-step flow in [Async calls](#async-calls-any-actor).

---

## 1. Sitemap Change Feed v2 — `PpOb56Wvwr1qcG9aT`

Watches a website's sitemap. Each run downloads the sitemap (or sitemap index — child sitemaps are fetched and merged), compares it with the snapshot saved by the previous run with the same `snapshotKey`, and writes **one dataset row per changed URL**. Schedule it hourly or daily and you get a change feed with no polling logic or storage of your own.

**Input**

| Field | Type | Default | Description |
|---|---|---|---|
| `targetUrl` | string, **required** | — | Full URL of a sitemap XML (`<urlset>`) or sitemap index (`<sitemapindex>`). |
| `snapshotKey` | string (`A-Z a-z 0-9 _ . -`, max 64) | `sitemap-change-feed-snapshot` | Name of the stored snapshot. Runs with the same key are diffed against each other; use one key per watched sitemap. |
| `stateStoreName` | string | `sitemap-change-feed-state` | Named key-value store in your Apify account that keeps the snapshot between runs. |
| `stateStoreId` | string | — | Optional explicit key-value store ID; overrides `stateStoreName`. |

**curl**

```bash
curl -s -X POST "$APIFY_API/v2/acts/PpOb56Wvwr1qcG9aT/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"targetUrl": "https://www.redhat.com/sitemap.xml", "snapshotKey": "redhat"}'
```

**Output** — one row per changed URL; unchanged URLs are not written, and a run with no changes succeeds with 0 rows. Sample row (illustrative values):

| Field | Meaning |
|---|---|
| `url` | URL listed in the sitemap (`<loc>`) |
| `status` | `NEW` (not in previous snapshot), `UPDATED` (`<lastmod>` differs), `REMOVED` (gone now) |
| `previousLastmod` / `currentLastmod` | `<lastmod>` before and now (null where not applicable) |
| `changefreq`, `priority` | Current sitemap values (null for `REMOVED`) |

```json
[{"url": "https://example.com/page-a", "status": "UPDATED", "previousLastmod": "2026-01-01", "currentLastmod": "2026-02-01", "changefreq": null, "priority": null}]
```

**Price:** PAY_PER_EVENT, $0.001 per changed-URL row. **Store:** https://apify.com/beaming_radiance_p9c/sitemap-change-feed-v2

## 2. Sitemap Change Feed — `1EkYue4MgZLVQRfMB`

The earlier (v0.7) line of the same sitemap diff. Same input fields and output rows as v2. Fails (status `FAILED`, 0 rows) when `targetUrl` is not reachable or is not sitemap XML (an HTML page, a `.xml.gz` file); there is no sitemap auto-discovery.

**Input**

| Field | Type | Default | Description |
|---|---|---|---|
| `targetUrl` | string, **required** | — | Full URL of a sitemap XML or sitemap index. |
| `snapshotKey` | string (`A-Z a-z 0-9 _ . -`, max 64) | `sitemap-change-feed-snapshot` | Name of the stored snapshot; one key per watched sitemap. |
| `stateStoreName` | string | `sitemap-change-feed-state` | Named key-value store in your Apify account that keeps the snapshot between runs. |
| `stateStoreId` | string | — | Optional explicit key-value store ID; overrides `stateStoreName`. |

**curl**

```bash
curl -s -X POST "$APIFY_API/v2/acts/1EkYue4MgZLVQRfMB/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"targetUrl": "https://www.redhat.com/sitemap.xml", "snapshotKey": "redhat"}'
```

**Output:** same fields as v2 (`url`, `status`, `previousLastmod`, `currentLastmod`, `changefreq`, `priority`).

**Price:** PAY_PER_EVENT, $0.001 per changed-URL row. **Store:** https://apify.com/beaming_radiance_p9c/sitemap-change-feed

## 3. Deployment SEO Robots Noindex Regression Check — `ih4GenaEXJH3BKdYc`

Run it after every deploy to catch an accidental `noindex` or robots.txt block before it costs organic traffic. For each critical page it fetches the URL, reads `<meta name="robots">`, the `X-Robots-Tag` response header and the site's robots.txt `Disallow` rules, and writes one row per page with a pass/fail status and the evidence. Plain HTTP GET + HTML parsing: no login, no JavaScript rendering.

**Input**

| Field | Type | Default | Description |
|---|---|---|---|
| `criticalPages` | array of URLs, **required** | — | Absolute URLs of pages that must stay indexable. Sorted and de-duplicated before checking. |
| `maxPages` | integer | `50` | Upper bound on how many critical pages are checked. |
| `timeoutMs` | integer | `15000` | Per-request timeout in milliseconds. |

**curl**

```bash
curl -s -X POST "$APIFY_API/v2/acts/ih4GenaEXJH3BKdYc/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"criticalPages": ["https://www.redhat.com/en", "https://www.redhat.com/en/about"]}'
```

**Output** — one row per page (the JSON line below shows the row shape; values are illustrative):

| Field | Meaning |
|---|---|
| `url` | Checked page |
| `status` | `ok` or a failure status |
| `http_status` | HTTP status of the page |
| `noindex`, `noindex_source` | Whether `noindex` was found, and where (`meta` / `x-robots-tag`, else null) |
| `robots_disallowed`, `robots_txt_http_status` | Whether robots.txt blocks the path, and robots.txt's own HTTP status |
| `evidence` | Human-readable reason for the verdict |

```json
[{"url": "https://www.redhat.com/en", "status": "ok", "http_status": 200, "robots_disallowed": false, "noindex": false, "noindex_source": null, "robots_txt_http_status": 200, "evidence": "HTTP 200 from https://www.redhat.com/en; robots.txt HTTP 200: allowed; no noindex found"}]
```

**Price:** PAY_PER_EVENT, $0.001 per page checked. **Store:** https://apify.com/beaming_radiance_p9c/deployment-seo-robots-noindex-regression-check

## 4. Inquiry Entry Regression Monitor — `U5WjidGzovhKI2Osk`

Catches broken contact / inquiry pages after a deploy, before they lose leads. For each URL it fetches the page, checks for the expected call-to-action and for a `<form>` element, and writes one row per URL with a pass/fail flag. Plain HTTP GET + HTML parsing: no login, no JavaScript rendering.

**Input**

| Field | Type | Default | Description |
|---|---|---|---|
| `urls` | array of URLs, **required** | — | Contact / inquiry pages that must keep their CTA and form. |
| `cta` | string, **required** | — | Call-to-action text that must appear on each page (e.g. `Contact us`). |
| `formSelector` | string | `form` | CSS selector for the form that must be present. |
| `timeout` | integer (seconds) | `15` | Per-request timeout. |
| `userAgent` | string | empty | Optional User-Agent header for the requests. |

**curl**

```bash
curl -s -X POST "$APIFY_API/v2/acts/U5WjidGzovhKI2Osk/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"urls": ["https://httpbin.org/forms/post"], "cta": "Submit order"}'
```

**Output** — one row per URL: `url`, `checked_at`, `expected_cta`, `expected_form_selector`, `ok` (true only when HTTP 200, HTML, CTA found and form found), `http_status`, `content_type`, `cta_found`, `cta_match_type`, `form_found`, `form_count`, `errors` (list of reasons).

```json
[{"url": "https://example.com/contact", "checked_at": "2026-12-06T00:00:00+00:00", "expected_cta": "Contact us", "expected_form_selector": "form", "ok": true, "http_status": 200, "content_type": "text/html", "cta_found": true, "cta_match_type": "text", "form_found": true, "form_count": 1, "errors": []}]
```

**Price:** PAY_PER_EVENT, $0.001 per page checked. **Store:** https://apify.com/beaming_radiance_p9c/inquiry-entry-regression-monitor

---

## 5. Inquiry Path Regression Checker — `2xy3nW4Zdw8Q1gV4P`

Checks that each page still has a working inquiry path after a deploy: an inquiry form, a call-to-action button and a submit handler. One row per URL. Pass `expectedSelectors` when you know the exact CTA and form selectors a page must contain.

**Input** (live default build 0.1.24)

| Field | Type | Default | Description |
|---|---|---|---|
| `urls` | array of URLs, **required** | — | Pages to check, full http(s) URLs. |
| `expectedSelectors` | object | `{}` | Map from a URL in `urls` to the CTA and form CSS selectors that page must contain. |
| `timeoutMs` | integer | `15000` | Per-URL request timeout. |
| `allowInsecure` | boolean | `true` | Report bad TLS certificates without failing the check. |

**curl**

```bash
curl -s -X POST "$APIFY_API/v2/acts/2xy3nW4Zdw8Q1gV4P/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"urls": ["https://example.com/"]}'
```

**Output** — one row per URL with `pass` and `checks` (`inquiry_form`, `cta_button`, `submit_handler`).

**Price:** PAY_PER_EVENT, $0.001 per page checked. **Store:** https://apify.com/beaming_radiance_p9c/inquiry-path-regression-checker

---

## 6. SSL Certificate Expiry Monitor — `br1hCJllBRJPWFM9c`

SSL expiry check for a list of domains: opens a TLS connection to each host, reads the certificate and reports when it expires, how many days are left, who issued it, whether the chain validates, and which TLS protocol was negotiated. Expired, self-signed or wrong-host certificates are still read (with a permissive retry) and reported with `chain_valid: false` and the reason in `chain_error`. One row per domain. Schedule it daily on Apify and alert on `days_remaining < 14`.

**Input**

| Field | Type | Default | Description |
|---|---|---|---|
| `domains` | array of strings, **required** | — | Hosts to check, as `host` or `host:port`. |
| `port` | integer | `443` | TLS port used when a domain has no `:port`. |
| `timeoutMs` | integer | `15000` | Per-domain connect timeout. |

**curl**

```bash
curl -s -X POST "$APIFY_API/v2/acts/br1hCJllBRJPWFM9c/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"domains": ["example.com", "expired.badssl.com"]}'
```

**Output** — one row per domain: `domain`, `port`, `checked_at`, `expiry_date`, `days_remaining`, `issuer`, `issuer_cn`, `subject`, `chain_valid`, `chain_error`, `tls_protocol`, `error`. Schematic row (values illustrative):

```json
[{"domain": "expired.badssl.com", "port": 443, "checked_at": "2026-12-06T00:00:00.000Z", "expiry_date": "2015-04-12T23:59:59.000Z", "days_remaining": -4256, "issuer": "COMODO CA Limited", "chain_valid": false, "chain_error": "CERT_HAS_EXPIRED", "tls_protocol": "TLSv1.2", "subject": "*.badssl.com", "error": null}]
```

**Price:** PAY_PER_EVENT, $0.001 per domain checked (event `domain_result`). **Store:** https://apify.com/beaming_radiance_p9c/ssl-cert-expiry-monitor

---

## 7. HTTP Security Header Audit — `a7PCC0NOvD1cKwwuY`

Fetches each URL and grades its security response headers (Strict-Transport-Security, Content-Security-Policy, X-Frame-Options, X-Content-Type-Options, Referrer-Policy, Permissions-Policy and more). Each header is reported as `present`, `weak` (set, with listed `issues`) or `missing`, with a severity, the recommended value and why it matters. One row per URL with a 0–100 `score`.

**Input**

| Field | Type | Default | Description |
|---|---|---|---|
| `urls` | array of strings, **required** | — | Pages to audit; `https://` is assumed when no scheme is given. |
| `minSeverity` | `info` / `warning` / `critical` | `info` | Drop findings below this severity. |
| `onlyProblems` | boolean | `false` | Omit headers that are correctly set. |
| `timeoutSecs` | integer 3–120 | `20` | Timeout per URL. |

**curl**

```bash
curl -s -X POST "$APIFY_API/v2/acts/a7PCC0NOvD1cKwwuY/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"urls": ["https://example.com", "https://apify.com"], "minSeverity": "info", "onlyProblems": false}'
```

**Output** — one row per URL: `url`, `finalUrl`, `statusCode`, `ok`, `score`, `counts` (`critical` / `warning` / `info`), `findings` (`header`, `status`, `severity`, `value`, `issues`, `recommended`, `why`), `responseTimeMs`, `checkedAt`. Unreachable URLs return `ok: false` with an `error`. Schematic row (values illustrative):

```json
[{"url": "https://example.com", "finalUrl": "https://example.com/", "statusCode": 200, "ok": true, "score": 8, "counts": {"critical": 2, "warning": 3, "info": 4}, "findings": [{"header": "strict-transport-security", "status": "missing", "severity": "critical", "value": null, "issues": [], "recommended": "max-age=31536000; includeSubDomains; preload", "why": "Forces browsers to use HTTPS and prevents protocol downgrade attacks."}], "responseTimeMs": 312, "checkedAt": "2026-12-06T10:00:00.000Z"}]
```

**Price:** PAY_PER_EVENT, $0.001 per URL audited. **Store:** https://apify.com/beaming_radiance_p9c/http-security-header-audit

---

## Async calls (any Actor)

For runs that may take longer than 300 s, start the run, poll it, then read the dataset — this is what `example.sh` does:

```bash
ACTOR_ID=PpOb56Wvwr1qcG9aT
# 1. Start the run -> note data.id and data.defaultDatasetId
curl -s -X POST "$APIFY_API/v2/acts/$ACTOR_ID/runs" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"targetUrl": "https://www.redhat.com/sitemap.xml", "snapshotKey": "redhat"}'
# 2. Poll until data.status is SUCCEEDED (or FAILED / ABORTED / TIMED-OUT)
curl -s "$APIFY_API/v2/actor-runs/RUN_ID" -H "Authorization: Bearer $APIFY_TOKEN"
# 3. Read the rows
curl -s "$APIFY_API/v2/datasets/DATASET_ID/items?clean=true&format=json" -H "Authorization: Bearer $APIFY_TOKEN"
```

## Pricing

All seven Actors use Apify's **PAY_PER_EVENT** model at **$0.001 per result row**: per changed URL for the sitemap feeds, per page for the regression checks, per domain for the SSL monitor, per URL for the header audit. You pay per row written to the dataset, not per run; a run with 0 rows has no per-row charge. Apify platform usage is billed by Apify under your account's plan. The Store page of each Actor shows the current price.

## Tests

```bash
tests/test_example.sh   # offline: stubs curl, checks example.sh and all 7 examples/run-*.sh scripts
```

## License

MIT.
