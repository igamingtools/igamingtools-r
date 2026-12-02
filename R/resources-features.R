# Generated from the published OpenAPI document by packages/gen_sdk.py.
# Do not edit by hand: regenerate after the API spec changes.
# Every function is a thin wrapper over igt_call() in client.R, so
# query parameters pass straight through and new ones need no release.

#' List slot features
#'
#' Wraps GET /api/v1/features/ of the 'iGaming Tools' REST API.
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
#'   igt_features(page_size = 5)
#' }
#' }
igt_features <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/features/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}
