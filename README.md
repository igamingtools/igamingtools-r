# igamingtools

R access to slot game specifications from [iGaming Tools](https://i-gaming.tools/):
return-to-player (RTP) versions of each game, bonus purchase costs, bet limits,
grid and mechanics, studio profiles and regulatory licences.

The values are recorded from the official demo version of each game: a headless
browser opens the demo, reads the rules, paytable and settings screens, and the
numbers are verified with OCR. Every row carries the date it was recorded.

Two ways to use it:

- **Bundled data, no network, no token.** Five tables from the open dataset
  *iGaming Slot Specs* (version 2026-12-01, CC BY 4.0,
  [doi:10.5281/zenodo.24331735](https://doi.org/10.5281/zenodo.24331735)).
- **The REST API, for current data.** One function per endpoint, generated from
  the [API's OpenAPI description](https://i-gaming.tools/docs/).

## Installation

```r
install.packages("igamingtools")
```

## Bundled data

```r
library(igamingtools)

# Default RTP by studio
aggregate(rtp_default ~ provider_name, data = slots, FUN = median)

# Games that ship more than one RTP version
multi <- slots[slots$rtp_variants_count > 1, c("name", "rtp_min", "rtp_max")]
head(multi[order(multi$rtp_min - multi$rtp_max), ])

# Every RTP version of one game
subset(rtp_variants, slot_slug == "fishin-frenzy-b31")
```

| table | rows | contents |
|---|---|---|
| `slots` | 1,373 | one row per game: maths, grid, mechanics, bonus economics, capture date |
| `rtp_variants` | 2,724 | each RTP configuration a game ships with, and its condition |
| `bonus_buys` | 1,107 | bonus purchase options and their price in stakes |
| `providers` | 9 | studio profiles |
| `licences` | 19 | studio licences by regulator |

## The API

Set a token once, for example in `~/.Renviron`:

```
IGAMING_TOOLS_TOKEN=your-token
```

Then:

```r
page <- igt_slots(provider = "bgaming", page_size = 50)   # one page
all  <- igt_slots(has_bonus_buy = TRUE, follow = TRUE)    # every page
game <- igt_slot("sweet-bonanza-b7")                      # one game, as a list
```

Lists come back as data frames, single objects as lists. Query parameters are
passed through as they are, so a new API filter works without a package update.

| area | functions |
|---|---|
| games | `igt_slots()`, `igt_slot()`, `igt_slot_demand()`, `igt_slots_ids()` |
| studios | `igt_providers()`, `igt_provider()`, `igt_provider_slots()`, `igt_provider_news()`, `igt_provider_jobs()`, `igt_provider_team()`, `igt_provider_demand()`, `igt_providers_ids()` |
| regulators | `igt_regulators()`, `igt_regulator()`, `igt_regulator_news()` |
| news and jobs | `igt_news()`, `igt_news_item()`, `igt_news_stats()`, `igt_jobs()`, `igt_job()`, `igt_jobs_stats()` |
| taxonomy | `igt_series()`, `igt_series_item()`, `igt_themes()`, `igt_features()` |
| other | `igt_demand()`, `igt_sources()`, `igt_source()`, `igt_stats()` |

Requests that hit HTTP 429 or 5xx are retried with backoff. Errors have class
`igt_error` plus a narrower one (`igt_auth_error`, `igt_not_found`,
`igt_quota_exceeded`, `igt_rate_limited`, `igt_transport_error`), so they can be
caught precisely:

```r
tryCatch(igt_slot("no-such-game"), igt_not_found = function(e) NULL)
```

The token is sent only to the API host, and redirects or pagination links that
point elsewhere are refused.

## Citation

The package code is MIT. The bundled data are CC BY 4.0: credit the source when
you reuse them. `citation("igamingtools")` prints both references.

iGaming Tools is a data provider, not a gambling operator: it runs no games and
takes no bets.
