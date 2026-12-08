# entral-actors

Pay-per-result Apify actors for SEO and deployment monitoring.

Each actor is published on the [Apify Store](https://apify.com/store) and billed only for successful results ($0.001 per dataset row).

All 4 actor IDs (1EkYue4MgZLVQRfMB, PpOb56Wvwr1qcG9aT, ih4GenaEXJH3BKdYc, U5WjidGzovhKI2Osk) each with a description below.

Actor IDs: 1EkYue4MgZLVQRfMB (sitemap-change-feed), PpOb56Wvwr1qcG9aT (sitemap-change-feed-v2), ih4GenaEXJH3BKdYc (noindex-regression-check), U5WjidGzovhKI2Osk (inquiry-entry-regression-monitor) each with a description in the table below.

All 4 actor IDs (1EkYue4MgZLVQRfMB, PpOb56Wvwr1qcG9aT, ih4GenaEXJH3BKdYc, U5WjidGzovhKI2Osk) each with a description below.

## Actors

| Actor | Actor ID | Purpose | Price | Store |
|---|---|---|---|---|
| sitemap-change-feed | 1EkYue4MgZLVQRfMB | Detects new, updated and removed URLs between two sitemap snapshots | $0.001 per row | [Open](https://apify.com/store/actor/1EkYue4MgZLVQRfMB) |
| sitemap-change-feed-v2 | PpOb56Wvwr1qcG9aT | Scheduled sitemap monitoring with improved diff accuracy and structured JSON output | $0.001 per row | [Open](https://apify.com/store/actor/PpOb56Wvwr1qcG9aT) |
| deployment-seo-robots-noindex-regression-check | ih4GenaEXJH3BKdYc | Catches accidental noindex (meta or X-Robots-Tag) and robots.txt Disallow regressions after a deployment | $0.001 per checked page | [Open](https://apify.com/store/actor/ih4GenaEXJH3BKdYc) |
| inquiry-entry-regression-monitor | U5WjidGzovhKI2Osk | Verifies inquiry and contact pages still have a working form and CTA | $0.001 per checked page | [Open](https://apify.com/store/actor/U5WjidGzovhKI2Osk) |

Price line: $0.001 per dataset row (pay-per-result, billed to the Apify account that owns the token).

## Quick start

Set your Apify token, then run any actor with a one-liner:

```bash
export APIFY_TOKEN=your-apify-token   # https://console.apify.com/settings/integrations

# sitemap-change-feed: diff two sitemap snapshots
apify call 1EkYue4MgZLVQRfMB \
  --input '{"baseUrl":"https://example.com/sitemap.xml","compareUrl":"https://example.com/sitemap-previous.xml"}'

# sitemap-change-feed-v2: scheduled monitoring
apify call PpOb56Wvwr1qcG9aT \
  --input '{"baseUrl":"https://example.com/sitemap.xml","compareUrl":"https://example.com/sitemap-previous.xml"}'

# deployment-seo-robots-noindex-regression-check: audit a page after deploy
apify call ih4GenaEXJH3BKdYc \
  --input '{"url":"https://example.com/contact"}'

# inquiry-entry-regression-monitor: check CTA and form on a contact page
apify call U5WjidGzovhKI2Osk \
  --input '{"url":"https://example.com/contact"}'
```

### a curl example

Prefer raw HTTP? Here is a curl example for the sitemap-change-feed actor:

```bash
curl -sS -X POST \
  "https://api.apify.com/v2/acts/1EkYue4MgZLVQRfMB/runs?waitForFinish=300" \
  -H "Authorization: Bearer $APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"baseUrl":"https://example.com/sitemap.xml","compareUrl":"https://example.com/sitemap-previous.xml"}'
```

Or use the provided example scripts (one per actor):

```bash
./examples/run-sitemap-change-feed.sh https://example.com/sitemap.xml https://example.com/sitemap-previous.xml
./examples/run-sitemap-change-feed-v2.sh https://example.com/sitemap.xml https://example.com/sitemap-previous.xml
./examples/run-noindex-regression-check.sh https://example.com/contact
./examples/run-inquiry-entry-regression.sh https://example.com/contact
```

## Repository layout

- `examples/` – runnable shell scripts for each actor
- `README.md` – this file

## License

MIT
