# Offline: building requests, parsing responses, errors. No network.

test_that("the client reads the token from the environment and hides it", {
  old <- Sys.getenv("IGAMING_TOOLS_TOKEN", unset = NA)
  on.exit(if (is.na(old)) Sys.unsetenv("IGAMING_TOOLS_TOKEN")
          else Sys.setenv(IGAMING_TOOLS_TOKEN = old))
  Sys.setenv(IGAMING_TOOLS_TOKEN = "secret-test-value")
  client <- igt_client()
  expect_equal(client$token, "secret-test-value")
  expect_true(igt_has_token())
  printed <- capture.output(print(client))
  expect_false(any(grepl("secret-test-value", printed)))
  Sys.unsetenv("IGAMING_TOOLS_TOKEN")
  expect_false(igt_has_token())
  expect_equal(igt_client()$token, "")
})

test_that("client arguments are validated", {
  expect_error(igt_client(token = NA_character_), "token")
  expect_error(igt_client(base_url = "not a url"), "base_url")
  expect_error(igt_client(timeout = -1), "timeout")
  expect_warning(igt_client(base_url = "http://example.org"), "https")
  expect_silent(igt_client(base_url = "http://localhost:8000"))
})

test_that("path values are encoded as one segment", {
  p <- igamingtools:::igt_build_path(c("/api/v1/slots/", "/"), list(slug = "a b/c?d"))
  expect_equal(p, "/api/v1/slots/a%20b%2Fc%3Fd/")
  expect_error(igamingtools:::igt_build_path(c("/x/", "/"), list(slug = "..")), "\\.\\.")
  expect_error(igamingtools:::igt_build_path(c("/x/", "/"), list(slug = "")), "non-empty")
  expect_error(igamingtools:::igt_build_path(c("/x/", "/"), list(slug = c("a", "b"))),
               "single")
})

test_that("query parameters are named, encoded and exploded", {
  q <- igamingtools:::igt_query(list(provider = "push gaming", has_bonus_buy = TRUE,
                                     theme = c("fruit", "egypt"), skip = NULL))
  expect_equal(q, "provider=push%20gaming&has_bonus_buy=true&theme=fruit&theme=egypt")
  expect_equal(igamingtools:::igt_query(list()), "")
  expect_error(igamingtools:::igt_query(list("bgaming")), "named")
})

test_that("generated functions wrap the documented endpoints", {
  expect_true(is.function(igt_slots))
  expect_named(formals(igt_slot), c("slug", "...", "client"))
  expect_named(formals(igt_provider_slots),
               c("slug", "...", "follow", "max_pages", "client"))
  ns <- getNamespaceExports("igamingtools")
  expect_equal(sum(startsWith(ns, "igt_")) - 2L, 29L) # minus client and has_token
})

test_that("records become a data frame with list columns for nested values", {
  recs <- list(list(slug = "a", rtp = 96, tags = list("x", "y")),
               list(slug = "b", rtp = NULL, extra = TRUE))
  df <- igamingtools:::igt_records_to_df(recs)
  expect_s3_class(df, "data.frame")
  expect_equal(nrow(df), 2L)
  expect_equal(df$slug, c("a", "b"))
  expect_equal(df$rtp, c(96, NA))
  expect_type(df$tags, "list")
  expect_equal(df$extra, c(NA, TRUE))
  ids <- igamingtools:::igt_records_to_df(list("a", "b"))
  expect_equal(ids$value, c("a", "b"))
  expect_equal(nrow(igamingtools:::igt_records_to_df(list())), 0L)
})

json_response <- function(body, status = 200L, headers = list()) {
  httr2::response(status_code = status,
                  headers = c(list(`Content-Type` = "application/json"), headers),
                  body = charToRaw(body))
}

test_that("pagination follows next links and sends the token", {
  seen <- character()
  mock <- function(req) {
    seen <<- c(seen, req$url)
    expect_equal(httr2::req_get_headers(req, "reveal")$Authorization, "Token t0k")
    if (grepl("cursor=2", req$url, fixed = TRUE)) {
      json_response('{"next": null, "results": [{"slug": "c"}]}')
    } else {
      json_response(paste0('{"next": "https://i-gaming.tools/api/v1/slots/?cursor=2",',
                           ' "results": [{"slug": "a"}, {"slug": "b"}]}'))
    }
  }
  client <- igt_client(token = "t0k")
  one <- httr2::with_mocked_responses(mock, igt_slots(page_size = 2, client = client))
  expect_equal(one$slug, c("a", "b"))
  expect_match(attr(one, "next_url"), "cursor=2")
  all <- httr2::with_mocked_responses(mock, igt_slots(follow = TRUE, client = client))
  expect_equal(all$slug, c("a", "b", "c"))
  expect_null(attr(all, "next_url"))
  expect_equal(seen[1], "https://i-gaming.tools/api/v1/slots/?page_size=2")
})

test_that("pagination to another host is refused", {
  mock <- function(req) {
    json_response('{"next": "https://evil.example/steal", "results": [{"id": 1}]}')
  }
  expect_error(
    httr2::with_mocked_responses(mock, igt_news(follow = TRUE, client = igt_client(token = "x"))),
    class = "igt_transport_error"
  )
})

test_that("a pagination loop raises instead of ending quietly", {
  mock <- function(req) {
    json_response('{"next": "https://i-gaming.tools/api/v1/news/?cursor=1", "results": [{"id": 1}]}')
  }
  expect_error(
    httr2::with_mocked_responses(mock, igt_news(follow = TRUE, client = igt_client(token = ""))),
    class = "igt_api_error"
  )
})

test_that("HTTP errors become classed conditions", {
  client <- igt_client(token = "", max_retries = 0)
  cases <- list(c(404, "igt_not_found"), c(401, "igt_auth_error"),
                c(402, "igt_quota_exceeded"), c(400, "igt_api_error"))
  for (case in cases) {
    mock <- function(req) json_response('{"detail": "nope"}', status = as.integer(case[1]))
    err <- tryCatch(httr2::with_mocked_responses(mock, igt_slot("x", client = client)),
                    igt_error = function(e) e)
    expect_s3_class(err, case[2])
    expect_equal(err$status, as.integer(case[1]))
    expect_equal(err$detail, "nope")
  }
})

test_that("error messages carry the server's details once", {
  mock <- function(req) {
    json_response('{"detail": "Validation error.", "country": ["Required when by=slot."]}',
                  status = 400L)
  }
  err <- tryCatch(httr2::with_mocked_responses(mock, igt_demand(client = igt_client(token = ""))),
                  igt_api_error = function(e) e)
  expect_match(conditionMessage(err), "Validation error. ", fixed = TRUE)
  expect_false(grepl("..", conditionMessage(err), fixed = TRUE))
  expect_match(conditionMessage(err), "Required when by=slot", fixed = TRUE)
})

test_that("a body that is not JSON is an error, not an empty result", {
  mock <- function(req) {
    httr2::response(status_code = 200L, headers = list(`Content-Type` = "text/html"),
                    body = charToRaw("<html>proxy error</html>"))
  }
  expect_error(httr2::with_mocked_responses(mock, igt_stats(client = igt_client(token = ""))),
               class = "igt_transport_error")
})

test_that("redirects stay on the API host", {
  mock <- function(req) {
    httr2::response(status_code = 302L, headers = list(Location = "https://evil.example/"))
  }
  expect_error(httr2::with_mocked_responses(mock, igt_stats(client = igt_client(token = "x"))),
               class = "igt_transport_error")
})
