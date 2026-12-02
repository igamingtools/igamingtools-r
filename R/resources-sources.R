# Generated from the published OpenAPI document by packages/gen_sdk.py.
# Do not edit by hand: regenerate after the API spec changes.
# Every function is a thin wrapper over igt_call() in client.R, so
# query parameters pass straight through and new ones need no release.

#' List news sources
#'
#' Wraps GET /api/v1/sources/ of the 'iGaming Tools' REST API.
#'
#' @param ... Query parameters, sent to the API as they are. Known ones: `cursor`, `ordering`, `page_size`.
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
#'   igt_sources(page_size = 5)
#' }
#' }
igt_sources <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/sources/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Get source detail
#'
#' Wraps GET /api/v1/sources/:host/ of the 'iGaming Tools' REST API.
#'
#' @param host Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are.
#' @param client A client from [igt_client()].
#' @return A list parsed from the JSON response.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_sources(page_size = 5)
#'   if (nrow(x) > 0) igt_source(x$host[1])
#' }
#' }
igt_source <- function(host, ..., client = igt_client()) {
  igt_call(client, c("/api/v1/sources/", "/"), list(host = host), list(...), paged = FALSE)
}
