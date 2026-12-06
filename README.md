# ENTRAL Actors

Four pay-per-result [Apify](https://apify.com) Actors for website teams that ship deploys: two sitemap change feeds and two post-deploy regression checks. All four are public in the Apify Store under the account `beaming_radiance_p9c`, are priced PAY_PER_EVENT at $0.001 per dataset row (a run with 0 rows has no per-row charge), and can be called from any language over the Apify API.

This README lists all 4 actor IDs (1EkYue4MgZLVQRfMB, U5WjidGzovhKI2Osk, ih4GenaEXJH3BKdYc, PpOb56Wvwr1qcG9aT) each with a description, a pay-per-result price line, a curl example and a store link.

| Actor | Actor ID | What it does | Price | Store links |
|---|---|---|---|---|
| [Sitemap Change Feed v2](#1-sitemap-change-feed-v2--ppob56wvwr1qcg9at) | `PpOb56Wvwr1qcG9aT` | Diffs a sitemap against the previous run; one row per NEW / UPDATED / REMOVED URL | $0.001 / row | [store](https://apify.com/beaming_radiance_p9c/sitemap-change-feed-v2) |
| [Sitemap Change Feed](#2-sitemap-change-feed--1ekyue4mgzlvqrfmb) | `1EkYue4MgZLVQRfMB` | Same diff and input, earlier v0.7 line | $0.001 / row | [store](https://apify.com/beaming_radiance_p9c/sitemap-change-feed) |
| [Deployment SEO Robots Noindex Regression Check](#3-deployment-seo-robots-noindex-regression-check--ih4genaexjh3bkdyc) | `ih4GenaEXJH3BKdYc` | Flags critical pages blocked by `noindex` (meta or `X-Robots-Tag`), robots.txt `Disallow`, or a bad HTTP status | $0.001 / page | [store](https://apify.com/beaming_radiance_p9c/deployment-seo-robots-noindex-regression-check) |
| [Inquiry Entry Regression Monitor](#4-inquiry-entry-regression-monitor--u5wjidgzovhki2osk) | `U5WjidGzovhKI2Osk` | Checks that contact / inquiry pages still show the expected call-to-action text and a form | $0.001 / page | [store](https://apify.com/beaming_radiance_p9c/inquiry-entry-regression-monitor) |

> **Status (checked 2026-12-06 against the public Apify API `GET /v2/acts/<id>`):** all four Actors are public, have a `latest` build, and carry the PAY_PER_EVENT price `apify-default-dataset-item` = $0.001. You need your own Apify token to run them; runs are billed to your Apify account.

## Quick start

```bash
git clone <this repo> && cd entral-actors
export APIFY_TOKEN=your-apify-token    # free token: https://console.apify.com/settings/integrations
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
curl -s -X POST "https://api.apify.com/v2/acts/PpOb56Wvwr1qcG9aT/run-sync-get-dataset-items" \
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

**Price:** PAY_PER_EVENT, $0.001 per changed-URL row. **Store:** [apify.com/beaming_radiance_p9c/sitemap-change-feed-v2](https://apify.com/beaming_radiance_p9c/sitemap-change-feed-v2)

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
curl -s -X POST "https://api.apify.com/v2/acts/1EkYue4MgZLVQRfMB/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"targetUrl": "https://www.redhat.com/sitemap.xml", "snapshotKey": "redhat"}'
```

**Output:** same fields as v2 (`url`, `status`, `previousLastmod`, `currentLastmod`, `changefreq`, `priority`).

**Price:** PAY_PER_EVENT, $0.001 per changed-URL row. **Store:** [apify.com/beaming_radiance_p9c/sitemap-change-feed](https://apify.com/beaming_radiance_p9c/sitemap-change-feed)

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
curl -s -X POST "https://api.apify.com/v2/acts/ih4GenaEXJH3BKdYc/run-sync-get-dataset-items" \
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

**Price:** PAY_PER_EVENT, $0.001 per page checked. **Store:** [apify.com/beaming_radiance_p9c/deployment-seo-robots-noindex-regression-check](https://apify.com/beaming_radiance_p9c/deployment-seo-robots-noindex-regression-check)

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
curl -s -X POST "https://api.apify.com/v2/acts/U5WjidGzovhKI2Osk/run-sync-get-dataset-items" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"urls": ["https://httpbin.org/forms/post"], "cta": "Submit order"}'
```

**Output** — one row per URL: `url`, `checked_at`, `expected_cta`, `expected_form_selector`, `ok` (true only when HTTP 200, HTML, CTA found and form found), `http_status`, `content_type`, `cta_found`, `cta_match_type`, `form_found`, `form_count`, `errors` (list of reasons).

```json
[{"url": "https://example.com/contact", "checked_at": "2026-12-06T00:00:00+00:00", "expected_cta": "Contact us", "expected_form_selector": "form", "ok": true, "http_status": 200, "content_type": "text/html", "cta_found": true, "cta_match_type": "text", "form_found": true, "form_count": 1, "errors": []}]
```

**Price:** PAY_PER_EVENT, $0.001 per page checked. **Store:** [apify.com/beaming_radiance_p9c/inquiry-entry-regression-monitor](https://apify.com/beaming_radiance_p9c/inquiry-entry-regression-monitor)

---

## Async calls (any Actor)

For runs that may take longer than 300 s, start the run, poll it, then read the dataset — this is what `example.sh` does:

```bash
ACTOR_ID=PpOb56Wvwr1qcG9aT
# 1. Start the run -> note data.id and data.defaultDatasetId
curl -s -X POST "https://api.apify.com/v2/acts/$ACTOR_ID/runs" \
  -H "Authorization: Bearer $APIFY_TOKEN" -H "Content-Type: application/json" \
  -d '{"targetUrl": "https://www.redhat.com/sitemap.xml", "snapshotKey": "redhat"}'
# 2. Poll until data.status is SUCCEEDED (or FAILED / ABORTED / TIMED-OUT)
curl -s "https://api.apify.com/v2/actor-runs/RUN_ID" -H "Authorization: Bearer $APIFY_TOKEN"
# 3. Read the rows
curl -s "https://api.apify.com/v2/datasets/DATASET_ID/items?clean=true&format=json" -H "Authorization: Bearer $APIFY_TOKEN"
```

## Pricing

All four Actors use Apify's **PAY_PER_EVENT** model at **$0.001 per result row** (per changed URL for the sitemap feeds, per page checked for the regression checks). You pay per row written to the dataset, not per run; a run with 0 rows costs $0.00. Apify platform usage is billed by Apify under your account's plan; the Store page of each Actor shows the current price.

## Tests

```bash
tests/test_example.sh   # offline: stubs curl, checks example.sh and all 4 examples/run-*.sh scripts
```

## License

MIT.
