# Generated from the published OpenAPI document by packages/gen_sdk.py.
# Do not edit by hand: regenerate after the API spec changes.
# Every function is a thin wrapper over igt_call() in client.R, so
# query parameters pass straight through and new ones need no release.

#' List public slots
#'
#' Wraps GET /api/v1/slots/ of the 'iGaming Tools' REST API.
#'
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
#'   igt_slots(page_size = 5)
#' }
#' }
igt_slots <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/slots/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Reconcile - all public slot slugs
#'
#' Wraps GET /api/v1/slots/ids/ of the 'iGaming Tools' REST API.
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
#'   igt_slots_ids(page_size = 5)
#' }
#' }
igt_slots_ids <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/slots/ids/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Get slot detail
#'
#' Wraps GET /api/v1/slots/:slug/ of the 'iGaming Tools' REST API.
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
#'   x <- igt_slots(page_size = 5)
#'   if (nrow(x) > 0) igt_slot(x$slug[1])
#' }
#' }
igt_slot <- function(slug, ..., client = igt_client()) {
  igt_call(client, c("/api/v1/slots/", "/"), list(slug = slug), list(...), paged = FALSE)
}

#' Slot demand snapshot
#'
#' Wraps GET /api/v1/slots/:slug/demand/ of the 'iGaming Tools' REST API.
#'
#' @param slug Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are. Known ones: `months`.
#' @param client A client from [igt_client()].
#' @return A list parsed from the JSON response.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_slots(page_size = 5)
#'   if (nrow(x) > 0) igt_slot_demand(x$slug[1])
#' }
#' }
igt_slot_demand <- function(slug, ..., client = igt_client()) {
  igt_call(client, c("/api/v1/slots/", "/demand/"), list(slug = slug), list(...), paged = FALSE)
}
