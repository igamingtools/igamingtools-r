# Generated from the published OpenAPI document by packages/gen_sdk.py.
# Do not edit by hand: regenerate after the API spec changes.
# Every function is a thin wrapper over igt_call() in client.R, so
# query parameters pass straight through and new ones need no release.

#' List vacancies
#'
#' Wraps GET /api/v1/jobs/ of the 'iGaming Tools' REST API.
#'
#' @param ... Query parameters, sent to the API as they are. Known ones: `brand_slug`, `city`, `company`, `country`, `cursor`, `employment_type`, `igaming_segment`, `include_closed`, `ordering`, `page_size`, `posted_after`, `posted_before`, `q`, `remote_mode`, `seniority`, `skills`, `source`, `updated_since`.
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
#'   igt_jobs(page_size = 5)
#' }
#' }
igt_jobs <- function(..., follow = FALSE, max_pages = 1000, client = igt_client()) {
  igt_call(client, c("/api/v1/jobs/"), list(), list(...),
           paged = TRUE, follow = follow, max_pages = max_pages)
}

#' Jobs statistics (approximate)
#'
#' Wraps GET /api/v1/jobs/stats/ of the 'iGaming Tools' REST API.
#'
#' @param ... Query parameters, sent to the API as they are.
#' @param client A client from [igt_client()].
#' @return A list parsed from the JSON response.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   igt_jobs_stats()
#' }
#' }
igt_jobs_stats <- function(..., client = igt_client()) {
  igt_call(client, c("/api/v1/jobs/stats/"), list(), list(...), paged = FALSE)
}

#' Get vacancy detail
#'
#' Wraps GET /api/v1/jobs/:id/ of the 'iGaming Tools' REST API.
#'
#' @param id Identifier that goes into the URL path, a single string.
#' @param ... Query parameters, sent to the API as they are.
#' @param client A client from [igt_client()].
#' @return A list parsed from the JSON response.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   x <- igt_jobs(page_size = 5)
#'   if (nrow(x) > 0) igt_job(x$id[1])
#' }
#' }
igt_job <- function(id, ..., client = igt_client()) {
  igt_call(client, c("/api/v1/jobs/", "/"), list(id = id), list(...), paged = FALSE)
}
