test_that("bundled tables have the documented shape", {
  expect_equal(dim(slots), c(1373L, 36L))
  expect_equal(dim(rtp_variants), c(2724L, 5L))
  expect_equal(dim(bonus_buys), c(1107L, 5L))
  expect_equal(dim(providers), c(9L, 16L))
  expect_equal(dim(licences), c(19L, 5L))
})

test_that("keys are unique and joins hold", {
  expect_false(anyDuplicated(slots$slug) > 0)
  expect_false(anyDuplicated(providers$slug) > 0)
  expect_true(all(rtp_variants$slot_slug %in% slots$slug))
  expect_true(all(bonus_buys$slot_slug %in% slots$slug))
  expect_true(all(slots$provider_slug %in% providers$slug))
  expect_true(all(licences$provider_slug %in% providers$slug))
})

test_that("columns have R types, not strings", {
  expect_type(slots$rtp_default, "double")
  expect_type(slots$reels, "integer")
  expect_type(slots$has_bonus_buy, "logical")
  expect_s3_class(slots$release_date, "Date")
  expect_s3_class(slots$captured_at, "POSIXct")
  expect_type(rtp_variants$is_default, "logical")
  expect_type(bonus_buys$cost_x, "double")
  expect_s3_class(providers$verified_at, "POSIXct")
})

test_that("values are in plausible ranges", {
  rtp <- c(slots$rtp_default, rtp_variants$rtp)
  rtp <- rtp[!is.na(rtp)]
  expect_true(all(rtp > 50 & rtp < 100))
  expect_true(all(bonus_buys$cost_x > 0))
  # each game recorded with RTP has exactly one default version
  defaults <- tapply(rtp_variants$is_default, rtp_variants$slot_slug, sum)
  expect_true(all(defaults == 1))
})

test_that("text keeps its original UTF-8 spelling", {
  expect_true("Calle Pi\u00f1ata" %in% slots$name)
  expect_true(any(grepl("\u2122", slots$name)))
  expect_true(all(validUTF8(slots$name)))
})
