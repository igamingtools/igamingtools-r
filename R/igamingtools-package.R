#' @keywords internal
#' @details
#' Two ways in:
#'
#' * **Bundled data**, no network and no token: [slots], [rtp_variants],
#'   [bonus_buys], [providers] and [licences], a snapshot of the open dataset
#'   "iGaming Slot Specs". Start with `vignette("igamingtools")`.
#' * **The REST API**, for current data: `igt_*()` functions such as
#'   [igt_slots()], [igt_slot()] or [igt_provider_slots()]. They need a token
#'   in the `IGAMING_TOOLS_TOKEN` environment variable; see [igt_client()].
#'
#' Errors raised by API functions have class `igt_error` and a narrower
#' class: `igt_auth_error`, `igt_quota_exceeded`, `igt_not_found`,
#' `igt_rate_limited`, `igt_api_error` or `igt_transport_error`.
"_PACKAGE"
