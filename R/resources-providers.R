# Generated from the published OpenAPI document by packages/gen_sdk.py.
# Do not edit by hand: regenerate after the API spec changes.
# Every function is a thin wrapper over igt_call() in client.R, so
# query parameters pass straight through and new ones need no release.

#' List slot providers
#'
#' Wraps GET /api/v1/providers/ of the 'iGaming Tools' REST API.
#'
#' @param ... Query parameters, sent to the API as they are. Known ones: `country`, `cursor`, `established_after`, `established_before`, `has_news`, `ordering`, `page_size`, `search`, `updated_since`.
#' @param follow If `TRUE`, walk every page and bind them into one data frame.
#' @param max_pages Upper bound on pages walked with `follow = TRUE`.
#' @param client A client from [igt_client()].
#' @return A data frame, one row per item. Nested fields are list columns.
#'   Without `follow`, the URL of the next page is in `attr(x, "next_url")`.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   igt_providers(page_size = 5)
#' }
#' }
igt_providers <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/providers/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Reconcile - all public provider slugs
#'
#' Wraps GET /api/v1/providers/ids/ of the 'iGaming Tools' REST API.
#'
#' @param ... Query parameters, sent to the API as they are. Known ones: `cursor`, `page_size`.
#' @param follow If `TRUE`, walk every page and bind them into one data frame.
#' @param max_pages Upper bound on pages walked with `follow = TRUE`.
#' @param client A client from [igt_client()].
#' @return A data frame, one row per item. Nested fields are list columns.
#'   Without `follow`, the URL of the next page is in `attr(x, "next_url")`.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   igt_providers_ids(page_size = 5)
#' }
#' }
igt_providers_ids <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/providers/ids/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Get provider detail
#'
#' Wraps GET /api/v1/providers/:slug/ of the 'iGaming Tools' REST API.
#'
#' @param slug Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are.
#' @param client A client from [igt_client()].
#' @return A list parsed from the JSON response.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_providers(page_size = 5)
#'   if (nrow(x) > 0) igt_provider(x$slug[1])
#' }
#' }
igt_provider <- function(slug, ..., client = igt_client()) {
  igt_call(client, c("/api/v1/providers/", "/"), list(slug = slug), list(...), paged = FALSE)
}

#' Search demand for this provider
#'
#' Wraps GET /api/v1/providers/:slug/demand/ of the 'iGaming Tools' REST API.
#'
#' @param slug Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are.
#' @param client A client from [igt_client()].
#' @return A list parsed from the JSON response.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_providers(page_size = 5)
#'   if (nrow(x) > 0) igt_provider_demand(x$slug[1])
#' }
#' }
igt_provider_demand <- function(slug, ..., client = igt_client()) {
  igt_call(client, c("/api/v1/providers/", "/demand/"), list(slug = slug), list(...), paged = FALSE)
}

#' Job vacancies for this provider
#'
#' Wraps GET /api/v1/providers/:slug/jobs/ of the 'iGaming Tools' REST API.
#'
#' @param slug Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are. Known ones: `city`, `company`, `country`, `cursor`, `employment_type`, `igaming_segment`, `include_closed`, `ordering`, `page_size`, `posted_after`, `posted_before`, `q`, `remote_mode`, `seniority`, `skills`, `source`, `updated_since`.
#' @param follow If `TRUE`, walk every page and bind them into one data frame.
#' @param max_pages Upper bound on pages walked with `follow = TRUE`.
#' @param client A client from [igt_client()].
#' @return A data frame, one row per item. Nested fields are list columns.
#'   Without `follow`, the URL of the next page is in `attr(x, "next_url")`.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_providers(page_size = 5)
#'   if (nrow(x) > 0) igt_provider_jobs(x$slug[1])
#' }
#' }
igt_provider_jobs <- function(slug, ..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/providers/", "/jobs/"), list(slug = slug), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' News for this brand
#'
#' Wraps GET /api/v1/providers/:slug/news/ of the 'iGaming Tools' REST API.
#'
#' @param slug Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are. Known ones: `cursor`, `host`, `language`, `page_size`, `published_after`, `published_before`, `updated_since`.
#' @param follow If `TRUE`, walk every page and bind them into one data frame.
#' @param max_pages Upper bound on pages walked with `follow = TRUE`.
#' @param client A client from [igt_client()].
#' @return A data frame, one row per item. Nested fields are list columns.
#'   Without `follow`, the URL of the next page is in `attr(x, "next_url")`.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_providers(page_size = 5)
#'   if (nrow(x) > 0) igt_provider_news(x$slug[1])
#' }
#' }
igt_provider_news <- function(slug, ..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/providers/", "/news/"), list(slug = slug), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Slots for this provider
#'
#' Wraps GET /api/v1/providers/:slug/slots/ of the 'iGaming Tools' REST API.
#'
#' @param slug Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are. Known ones: `cursor`, `feature`, `game_category`, `has_bonus_buy`, `jackpot_type`, `max_win_max`, `max_win_min`, `mechanic`, `ordering`, `page_size`, `provider`, `released_after`, `released_before`, `rtp_max`, `rtp_min`, `search`, `series`, `theme`, `updated_since`, `volatility`.
#' @param follow If `TRUE`, walk every page and bind them into one data frame.
#' @param max_pages Upper bound on pages walked with `follow = TRUE`.
#' @param client A client from [igt_client()].
#' @return A data frame, one row per item. Nested fields are list columns.
#'   Without `follow`, the URL of the next page is in `attr(x, "next_url")`.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_providers(page_size = 5)
#'   if (nrow(x) > 0) igt_provider_slots(x$slug[1])
#' }
#' }
igt_provider_slots <- function(slug, ..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/providers/", "/slots/"), list(slug = slug), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Key team members for this provider
#'
#' Wraps GET /api/v1/providers/:slug/team/ of the 'iGaming Tools' REST API.
#'
#' @param slug Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are.
#' @param client A client from [igt_client()].
#' @return A list parsed from the JSON response.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_providers(page_size = 5)
#'   if (nrow(x) > 0) igt_provider_team(x$slug[1])
#' }
#' }
igt_provider_team <- function(slug, ..., client = igt_client()) {
  igt_call(client, c("/api/v1/providers/", "/team/"), list(slug = slug), list(...), paged = FALSE)
}
