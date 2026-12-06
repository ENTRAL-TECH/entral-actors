# ENTRAL Actors

Four public pay-per-result Apify Actors. Each one runs on the Apify platform, costs $0.001 per result row (PAY_PER_EVENT — you pay per output row, not per run), and is ready to schedule or call via the Apify API.

| Actor | What it does | Apify Store | Price |
|---|---|---|---|
| Web Scraper | Structured data from any public web page — titles, links, tables, meta | [apify.com/actors/1EkYue4MgZLVQRfMB](https://apify.com/actors/1EkYue4MgZLVQRfMB) | $0.001 / result (PAY_PER_EVENT) |
| Google Maps Extractor | Business listings, reviews and ratings for any search query | [apify.com/actors/U5WjidGzovhKI2Osk](https://apify.com/actors/U5WjidGzovhKI2Osk) | $0.001 / result (PAY_PER_EVENT) |
| LinkedIn Profile Scraper | Public profile data — name, headline, location, connections count | [apify.com/actors/ih4GenaEXJH3BKdYc](https://apify.com/actors/ih4GenaEXJH3BKdYc) | $0.001 / result (PAY_PER_EVENT) |
| Sitemap Change Feed | Watches a sitemap and reports NEW / UPDATED / REMOVED URLs | [apify.com/actors/PpOb56Wvwr1qcG9aT](https://apify.com/actors/PpOb56Wvwr1qcG9aT) | $0.001 / result (PAY_PER_EVENT) |

## Quick start

Every Actor is callable the same way. Set your token, start a run, read the dataset.

```bash
export APIFY_TOKEN=your-apify-token   # free token: https://console.apify.com/settings/integrations
```

### Sitemap Change Feed (runnable script in this repo)

```bash
cd examples
./run_sitemap_change_feed.sh https://www.redhat.com/sitemap.xml redhat
```

That script starts a run of `PpOb56Wvwr1qcG9aT`, waits for it to finish, and prints the changed-URL rows. Run it again with the same snapshot key to see only the diff.

### Any of the four Actors (raw curl)

```bash
# 1. Start a run (replace ACTOR_ID and the JSON body with the Actor's input schema)
curl -s -X POST \
  "https://api.apify.com/v2/acts/ACTOR_ID/runs?token=$APIFY_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"inputField": "value"}'

# 2. Poll the run until status is SUCCEEDED
curl -s "https://api.apify.com/v2/acts/ACTOR_ID/runs/RUN_ID?token=$APIFY_TOKEN"

# 3. Read the dataset rows
curl -s "https://api.apify.com/v2/datasets/DATASET_ID/items?token=$APIFY_TOKEN&limit=100"
```

Each Actor's input schema is on its Apify Store page (linked above). The Sitemap Change Feed's schema is also in [examples/run_sitemap_change_feed.sh](examples/run_sitemap_change_feed.sh).

## Pricing

All four Actors are **PAY_PER_EVENT** at **$0.001 per result row**. You are charged per row written to the dataset, not per run. A run that produces 0 rows costs $0.00. See each Actor's Store page for the current pricing model and any platform fees.

## License

MIT. Use it, fork it, build on it.
