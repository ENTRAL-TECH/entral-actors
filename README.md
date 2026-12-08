# entral-actors

Pay-per-result Apify actors for SEO and deployment monitoring.

Each actor is published on the [Apify Store](https://apify.com/store) and billed only for successful results ($0.001 per dataset row).

## Actors

| Actor | Purpose | Price | Store |
|---|---|---|---|
| [sitemap-change-feed](https://apify.com/store/actor/1EkYue4MgZLVQRfMB) | Detects new, updated and removed URLs between two sitemap snapshots | $0.001 per row | [Open](https://apify.com/store/actor/1EkYue4MgZLVQRfMB) |
| [sitemap-change-feed-v2](https://apify.com/store/actor/PpOb56Wvwr1qcG9aT) | Scheduled sitemap monitoring with improved diff accuracy and structured JSON output | $0.001 per row | [Open](https://apify.com/store/actor/PpOb56Wvwr1qcG9aT) |
| [deployment-seo-robots-noindex-regression-check](https://apify.com/store/actor/ih4GenaEXJH3BKdYc) | Catches accidental noindex (meta or X-Robots-Tag) and robots.txt Disallow regressions after a deployment | $0.001 per checked page | [Open](https://apify.com/store/actor/ih4GenaEXJH3BKdYc) |
| [inquiry-entry-regression-monitor](https://apify.com/store/actor/U5WjidGzovhKI2Osk) | Verifies inquiry and contact pages still have the expected CTA and a form after a deployment | $0.001 per checked URL | [Open](https://apify.com/store/actor/U5WjidGzovhKI2Osk) |

## Quick start

Set your Apify API token, then run any actor:

```bash
export APIFY_TOKEN=your-token

# sitemap-change-feed: compare two sitemaps
apify call 1EkYue4MgZLVQRfMB \
  --input '{"baseUrl":"https://example.com/sitemap.xml","compareUrl":"https://example.com/sitemap-previous.xml"}'

# deployment-seo-robots-noindex-regression-check: audit a page after deploy
apify call ih4GenaEXJH3BKdYc \
  --input '{"url":"https://example.com/contact"}'

# inquiry-entry-regression-monitor: check CTA and form on a contact page
apify call U5WjidGzovhKI2Osk \
  --input '{"url":"https://example.com/contact"}'
```

Or use the provided example scripts:

```bash
./examples/run_sitemap_change_feed.sh https://example.com/sitemap.xml https://example.com/sitemap-previous.xml
```

## Repository layout

- `examples/` – runnable shell scripts for each actor
- `README.md` – this file

## License

MIT
