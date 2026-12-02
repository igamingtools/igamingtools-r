# Generated from the published OpenAPI document by packages/gen_sdk.py.
# Do not edit by hand: regenerate after the API spec changes.
# Every function is a thin wrapper over igt_call() in client.R, so
# query parameters pass straight through and new ones need no release.

#' List regulators
#'
#' Wraps GET /api/v1/regulators/ of the 'iGaming Tools' REST API.
#'
#' @param ... Query parameters, sent to the API as they are. Known ones: `country`, `cursor`, `established_after`, `established_before`, `has_news`, `ordering`, `page_size`, `search`.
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
#'   igt_regulators(page_size = 5)
#' }
#' }
igt_regulators <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/regulators/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Get regulator detail
#'
#' Wraps GET /api/v1/regulators/:slug/ of the 'iGaming Tools' REST API.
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
#'   x <- igt_regulators(page_size = 5)
#'   if (nrow(x) > 0) igt_regulator(x$slug[1])
#' }
#' }
igt_regulator <- function(slug, ..., client = igt_client()) {
  igt_call(client, c("/api/v1/regulators/", "/"), list(slug = slug), list(...), paged = FALSE)
}

#' News for this brand
#'
#' Wraps GET /api/v1/regulators/:slug/news/ of the 'iGaming Tools' REST API.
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
#'   x <- igt_regulators(page_size = 5)
#'   if (nrow(x) > 0) igt_regulator_news(x$slug[1])
#' }
#' }
igt_regulator_news <- function(slug, ..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/regulators/", "/news/"), list(slug = slug), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}
