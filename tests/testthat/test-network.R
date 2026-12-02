# Live API. Never on CRAN, never without a network or a token.

skip_live <- function() {
  skip_on_cran()
  skip_if_offline("i-gaming.tools")
  skip_if_not(igt_has_token(), "IGAMING_TOOLS_TOKEN is not set")
}

test_that("lists come back as data frames, details as lists", {
  skip_live()
  page <- igt_slots(page_size = 2)
  expect_s3_class(page, "data.frame")
  expect_equal(nrow(page), 2L)
  expect_true("slug" %in% names(page))
  expect_match(attr(page, "next_url"), "^https://i-gaming\\.tools/")
  one <- igt_slot(page$slug[1])
  expect_type(one, "list")
  expect_type(igt_stats(), "list")
})

test_that("follow walks to the last page", {
  skip_live()
  all <- igt_providers(page_size = 4, follow = TRUE)
  expect_s3_class(all, "data.frame")
  expect_gt(nrow(all), 4L)
  expect_false(anyDuplicated(all$slug) > 0)
  expect_null(attr(all, "next_url"))
})

test_that("ids endpoints give one column of identifiers", {
  skip_live()
  ids <- igt_slots_ids(page_size = 5)
  expect_named(ids, "value")
  expect_type(ids$value, "character")
})

test_that("demand works with an axis that needs no country", {
  skip_live()
  d <- igt_demand(by = "slot_global", page_size = 2)
  expect_s3_class(d, "data.frame")
})

test_that("unknown game and missing token give classed errors", {
  skip_live()
  expect_error(igt_slot("no-such-game-xyz"), class = "igt_not_found")
  expect_error(igt_stats(client = igt_client(token = "")), class = "igt_auth_error")
})
