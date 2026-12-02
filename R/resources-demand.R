# Generated from the published OpenAPI document by packages/gen_sdk.py.
# Do not edit by hand: regenerate after the API spec changes.
# Every function is a thin wrapper over igt_call() in client.R, so
# query parameters pass straight through and new ones need no release.

#' Search-demand cut
#'
#' Wraps GET /api/v1/demand/ of the 'iGaming Tools' REST API.
#'
#' @param ... Query parameters, sent to the API as they are. Known ones: `by`, `country`, `coverage`, `cursor`, `feature`, `game_category`, `has_bonus_buy`, `jackpot_type`, `max_win_max`, `max_win_min`, `mechanic`, `ordering`, `page_size`, `provider`, `released_after`, `released_before`, `rtp_max`, `rtp_min`, `search`, `series`, `theme`, `volatility`.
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
#'   igt_demand(by = "slot_global", page_size = 5)
#' }
#' }
igt_demand <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/demand/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}
