# Generated from the published OpenAPI document by packages/gen_sdk.py.
# Do not edit by hand: regenerate after the API spec changes.
# Every function is a thin wrapper over igt_call() in client.R, so
# query parameters pass straight through and new ones need no release.

#' Public aggregate statistics
#'
#' Wraps GET /api/v1/stats/ of the 'iGaming Tools' REST API.
#'
#' @param ... Query parameters, sent to the API as they are.
#' @param client A client from [igt_client()].
#' @return A list parsed from the JSON response.
#' @family API endpoints
#' @export
#' @examples
#' \donttest{
#' if (igt_has_token()) {
#'   igt_stats()
#' }
#' }
igt_stats <- function(..., client = igt_client()) {
  igt_call(client, c("/api/v1/stats/"), list(), list(...), paged = FALSE)
}
