# HTTP core of the iGaming Tools client: auth, retries, errors, pagination.
#
# The endpoint functions in resources-*.R are generated from the published
# OpenAPI document and all call igt_call() below. Behaviour follows the
# Python and JavaScript clients of the same API:
#   * the token is sent only to the origin of `base_url`; redirects are
#     followed by hand and only inside that origin, so the Authorization
#     header can never travel to another host;
#   * the `next` URL comes from the response body, which makes it untrusted
#     input: it is checked against `base_url` before it is requested;
#   * a body that is not JSON is an error, never an empty result;
#   * nothing is written to disk.

igt_default_base_url <- "https://i-gaming.tools"
igt_token_env <- "IGAMING_TOOLS_TOKEN"

#' Create an API client
#'
#' Holds the settings used by every `igt_*()` endpoint function. Most users
#' never call it directly: endpoint functions create a default client that
#' reads the token from the `IGAMING_TOOLS_TOKEN` environment variable.
#'
#' The bundled data sets ([slots], [rtp_variants], [bonus_buys],
#' [providers], [licences]) need no client and no token.
#'
#' @param token API token. Defaults to the `IGAMING_TOOLS_TOKEN` environment
#'   variable. Tokens are issued with a free account on the 'iGaming Tools'
#'   website.
#' @param base_url Root of the API. Change it only for testing.
#' @param timeout Time limit for one request, in seconds.
#' @param max_retries How many times to retry a request that failed with
#'   HTTP 429 or 5xx, or did not reach the server.
#' @param user_agent Optional text appended to the user agent string.
#' @return An object of class `igt_client`.
#' @export
#' @examples
#' client <- igt_client(token = "")
#' client
igt_client <- function(token = Sys.getenv(igt_token_env),
                       base_url = igt_default_base_url,
                       timeout = 30, max_retries = 3, user_agent = NULL) {
  if (!is.character(token) || length(token) != 1L || is.na(token)) {
    stop("`token` must be a single string.", call. = FALSE)
  }
  if (!is.character(base_url) || length(base_url) != 1L || is.na(base_url) ||
      !grepl("^https?://[^/?#]+/?$", base_url)) {
    stop("`base_url` must be a URL like \"https://i-gaming.tools\".",
         call. = FALSE)
  }
  if (!is.numeric(timeout) || length(timeout) != 1L || is.na(timeout) ||
      timeout <= 0) {
    stop("`timeout` must be a positive number of seconds.", call. = FALSE)
  }
  if (!is.numeric(max_retries) || length(max_retries) != 1L ||
      is.na(max_retries) || max_retries < 0) {
    stop("`max_retries` must be zero or a positive number.", call. = FALSE)
  }
  base_url <- sub("/$", "", base_url)
  host <- igt_origin(base_url)
  if (!startsWith(base_url, "https://") &&
      !grepl("^http://(localhost|127\\.0\\.0\\.1|\\[::1\\])(:[0-9]+)?$", host)) {
    warning("`base_url` is not https: the token would travel unencrypted.",
            call. = FALSE)
  }
  agent <- paste0("igamingtools-r/", igt_version())
  if (!is.null(user_agent)) agent <- paste(agent, user_agent)
  structure(list(token = token, base_url = base_url, origin = host,
                 timeout = timeout, max_retries = as.integer(max_retries),
                 user_agent = agent),
            class = "igt_client")
}

#' @export
print.igt_client <- function(x, ...) {
  cat("<igt_client>\n")
  cat("  base_url: ", x$base_url, "\n", sep = "")
  cat("  token:    ", if (nzchar(x$token)) "set" else "not set", "\n", sep = "")
  invisible(x)
}

#' Is an API token configured?
#'
#' Checks the `IGAMING_TOOLS_TOKEN` environment variable. Useful to guard
#' code that calls the API, as the examples in this package do.
#'
#' @return `TRUE` or `FALSE`.
#' @export
#' @examples
#' igt_has_token()
igt_has_token <- function() {
  nzchar(Sys.getenv(igt_token_env))
}

igt_version <- function() {
  as.character(utils::packageVersion("igamingtools"))
}

# Scheme and host (with port) in lower case: "https://i-gaming.tools".
igt_origin <- function(url) {
  m <- regmatches(url, regexec("^([A-Za-z][A-Za-z0-9+.-]*)://([^/?#]+)", url))[[1]]
  if (length(m) != 3L) return(NA_character_)
  tolower(paste0(m[2], "://", m[3]))
}

igt_same_origin <- function(client, url) {
  identical(igt_origin(url), client$origin)
}

# Path from literal pieces and caller-supplied values. Values are data, not
# path: each is percent-encoded as one segment, and "." or ".." are refused
# because servers and proxies resolve them as directory steps.
igt_build_path <- function(pieces, args) {
  if (length(pieces) != length(args) + 1L) {
    stop("internal error: path pieces do not match arguments", call. = FALSE)
  }
  out <- pieces[1]
  for (i in seq_along(args)) {
    value <- args[[i]]
    name <- names(args)[i]
    if (!(is.character(value) || is.numeric(value)) || length(value) != 1L ||
        is.na(value) || !nzchar(as.character(value))) {
      stop(sprintf("`%s` must be a single non-empty string.", name), call. = FALSE)
    }
    value <- as.character(value)
    if (value %in% c(".", "..")) {
      stop(sprintf("`%s` cannot be \".\" or \"..\".", name), call. = FALSE)
    }
    out <- paste0(out, utils::URLencode(value, reserved = TRUE), pieces[i + 1L])
  }
  out
}

# Query string from named arguments. NULL drops a parameter, logicals become
# "true"/"false", vectors repeat the parameter (`?a=1&a=2`).
igt_query <- function(params) {
  if (!length(params)) return("")
  keys <- names(params)
  if (is.null(keys) || any(!nzchar(keys))) {
    stop("Query parameters must be named, e.g. `igt_slots(provider = \"bgaming\")`.",
         call. = FALSE)
  }
  parts <- character()
  for (i in seq_along(params)) {
    value <- params[[i]]
    if (is.null(value)) next
    if (!is.atomic(value)) {
      stop(sprintf("Query parameter `%s` must be a vector, not a %s.",
                   keys[i], class(value)[1]), call. = FALSE)
    }
    if (is.logical(value)) value <- ifelse(value, "true", "false")
    value <- as.character(value[!is.na(value)])
    if (!length(value)) next
    parts <- c(parts, paste0(utils::URLencode(keys[i], reserved = TRUE), "=",
                             utils::URLencode(value, reserved = TRUE)))
  }
  paste(parts, collapse = "&")
}

igt_url <- function(client, path, query = "") {
  url <- paste0(client$base_url, path)
  if (nzchar(query)) url <- paste0(url, "?", query)
  url
}

# A classed condition, so callers can catch exactly what they expect:
# tryCatch(igt_slot("x"), igt_not_found = function(e) NULL).
igt_abort <- function(class, message, status = NA_integer_, detail = NULL,
                      url = NULL) {
  cond <- structure(
    class = c(class, "igt_error", "error", "condition"),
    list(message = message, call = NULL, status = status, detail = detail,
         url = url)
  )
  stop(cond)
}

igt_http_error <- function(resp, url) {
  status <- httr2::resp_status(resp)
  detail <- tryCatch({
    body <- httr2::resp_body_string(resp)
    payload <- jsonlite::fromJSON(body, simplifyVector = FALSE)
    found <- NULL
    for (key in c("detail", "message", "error")) {
      if (is.character(payload[[key]]) && length(payload[[key]]) == 1L) {
        found <- payload[[key]]
        break
      }
    }
    found
  }, error = function(e) NULL)
  class <- if (status %in% c(401L, 403L)) {
    "igt_auth_error"
  } else if (status == 402L) {
    "igt_quota_exceeded"
  } else if (status == 404L) {
    "igt_not_found"
  } else if (status == 429L) {
    "igt_rate_limited"
  } else {
    "igt_api_error"
  }
  hint <- switch(class,
    igt_auth_error = paste0(" Set the ", igt_token_env,
                            " environment variable or pass `token` to igt_client()."),
    igt_quota_exceeded = " The monthly allowance is spent; retrying will not help.",
    ""
  )
  # Validation errors may carry more than `detail` (field names, codes):
  # show the rest of the body compactly, so a 400 says what to fix.
  extra <- tryCatch({
    payload <- jsonlite::fromJSON(httr2::resp_body_string(resp), simplifyVector = FALSE)
    payload$detail <- NULL
    if (is.list(payload) && length(payload)) {
      substr(as.character(jsonlite::toJSON(payload, auto_unbox = TRUE)), 1L, 300L)
    } else ""
  }, error = function(e) "")
  said <- if (is.null(detail)) "" else paste0(": ", sub("[.]+$", "", detail))
  msg <- sprintf("'iGaming Tools' API answered HTTP %d for %s%s.%s%s", status, url,
                 said, if (nzchar(extra)) paste0(" ", extra) else "", hint)
  igt_abort(class, msg, status = status, detail = detail, url = url)
}

# One GET, with retries on 429/5xx/network failure and same-origin redirects.
# Returns the body as a string.
igt_fetch <- function(client, url) {
  for (hop in 0:5) {
    resp <- igt_perform(client, url)
    status <- httr2::resp_status(resp)
    if (status >= 300L && status < 400L) {
      location <- httr2::resp_header(resp, "Location")
      if (is.null(location)) {
        igt_abort("igt_api_error", sprintf("HTTP %d without Location from %s", status, url),
                  status = status, url = url)
      }
      if (startsWith(location, "/") && !startsWith(location, "//")) {
        location <- paste0(client$origin, location)
      }
      if (!igt_same_origin(client, location)) {
        igt_abort("igt_transport_error",
                  sprintf("Refusing a redirect from %s to another host: %s", url, location),
                  url = url)
      }
      url <- location
      next
    }
    if (status >= 400L) igt_http_error(resp, url)
    return(httr2::resp_body_string(resp))
  }
  igt_abort("igt_transport_error", sprintf("Too many redirects from %s", url), url = url)
}

igt_perform <- function(client, url) {
  req <- httr2::request(url)
  req <- httr2::req_headers(req, Accept = "application/json")
  req <- httr2::req_user_agent(req, client$user_agent)
  if (nzchar(client$token) && igt_same_origin(client, url)) {
    req <- httr2::req_headers(req, Authorization = paste("Token", client$token))
  }
  req <- httr2::req_options(req, followlocation = 0L)
  req <- httr2::req_timeout(req, client$timeout)
  req <- httr2::req_error(req, is_error = function(resp) FALSE)
  req <- httr2::req_retry(
    req,
    max_tries = client$max_retries + 1L,
    retry_on_failure = TRUE,
    is_transient = function(resp) httr2::resp_status(resp) %in% c(429L, 500:599),
    backoff = function(i) min(2^(i - 1), 30)
  )
  tryCatch(
    httr2::req_perform(req),
    # Only transport failures: a bug of ours must not pass for "no network".
    httr2_failure = function(e) {
      igt_abort("igt_transport_error",
                paste0("Could not reach the 'iGaming Tools' API at ", url, ": ",
                       conditionMessage(e)),
                url = url)
    }
  )
}

igt_parse <- function(body, url, simplify) {
  if (!nzchar(body)) return(list())
  tryCatch(
    jsonlite::fromJSON(body, simplifyVector = simplify),
    error = function(e) {
      igt_abort("igt_transport_error",
                sprintf("Response from %s is not JSON: %s", url,
                        substr(body, 1L, 200L)),
                url = url)
    }
  )
}

# Shared body of every generated endpoint function.
igt_call <- function(client, pieces, args, query, paged, follow = FALSE,
                     max_pages = 1000) {
  if (!inherits(client, "igt_client")) {
    stop("`client` must come from igt_client().", call. = FALSE)
  }
  url <- igt_url(client, igt_build_path(pieces, args), igt_query(query))
  if (!paged) return(igt_parse(igt_fetch(client, url), url, simplify = TRUE))

  records <- list()
  seen <- character()
  pages <- 0L
  repeat {
    payload <- igt_parse(igt_fetch(client, url), url, simplify = FALSE)
    results <- if (is.list(payload)) payload$results else NULL
    # `"results": null` or a bare string must not turn into rows.
    if (is.list(results)) records <- c(records, results)
    nxt <- if (is.list(payload)) payload[["next"]] else NULL
    if (!is.character(nxt) || length(nxt) != 1L || !nzchar(nxt)) nxt <- NULL
    pages <- pages + 1L
    if (!isTRUE(follow) || is.null(nxt)) break
    # A silent stop would look like a complete export, so both limits raise.
    if (nxt %in% seen) {
      igt_abort("igt_api_error", paste("Pagination loops on", nxt), url = nxt)
    }
    if (pages >= max_pages) {
      igt_abort("igt_api_error",
                sprintf("Pagination exceeded max_pages = %d", as.integer(max_pages)),
                url = nxt)
    }
    if (!igt_same_origin(client, nxt)) {
      igt_abort("igt_transport_error",
                paste("Refusing to follow pagination to another host:", nxt),
                url = nxt)
    }
    seen <- c(seen, nxt)
    url <- nxt
  }
  out <- igt_records_to_df(records)
  attr(out, "next_url") <- if (isTRUE(follow)) NULL else nxt
  out
}

# Records (a list of JSON objects) to a data frame. Columns are the union of
# all keys; a field that is a scalar everywhere becomes an atomic column with
# NA where missing, anything nested becomes a list column. Lists of bare
# values (the `ids` endpoints) become a single column `value`.
igt_records_to_df <- function(records) {
  if (!length(records)) return(data.frame())
  is_scalar <- function(v) is.null(v) || (is.atomic(v) && length(v) == 1L)
  if (all(vapply(records, function(r) is_scalar(r), logical(1)))) {
    return(data.frame(value = igt_flatten(records), stringsAsFactors = FALSE))
  }
  records <- Filter(function(r) is.list(r) && !is.null(names(r)), records)
  keys <- unique(unlist(lapply(records, names), use.names = FALSE))
  keys <- keys[nzchar(keys)]
  out <- data.frame(row.names = seq_along(records))
  for (key in keys) {
    values <- lapply(records, function(r) r[[key]])
    if (all(vapply(values, is_scalar, logical(1)))) {
      out[[key]] <- igt_flatten(values)
    } else {
      out[[key]] <- values
    }
  }
  out
}

igt_flatten <- function(values) {
  unlist(lapply(values, function(v) if (is.null(v)) NA else v), use.names = FALSE)
}
