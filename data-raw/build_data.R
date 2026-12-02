# Builds data/*.rda from one release of the open dataset "iGaming Slot Specs".
#
# Input: a directory with slots.csv, rtp_variants.csv, bonus_buys.csv,
#        providers.csv and licences.csv of the release (CC BY 4.0,
#        doi:10.5281/zenodo.24331735). In the main repository that is
#        data/open_datasets/<version>/.
# Output: data/<table>.rda, xz-compressed, typed columns.
#
# Run from packages/r:  Rscript data-raw/build_data.R <csv-dir>
#
# Text stays UTF-8 exactly as released: game titles and regulator names keep
# their dashes, apostrophes and accents. R CMD check reports the marked UTF-8
# strings as a NOTE; that is expected and explained in cran-comments.md.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !dir.exists(args[1])) {
  stop("usage: Rscript data-raw/build_data.R <directory with the CSV release>")
}
src <- args[1]
if (!file.exists("DESCRIPTION")) stop("run from the package root (packages/r)")

read_table <- function(name) {
  path <- file.path(src, paste0(name, ".csv"))
  df <- utils::read.csv(path, colClasses = "character", na.strings = "",
                        encoding = "UTF-8", fileEncoding = "UTF-8",
                        check.names = FALSE)
  for (col in names(df)) df[[col]] <- enc2utf8(df[[col]])
  df
}

num <- function(x) as.numeric(x)
int <- function(x) as.integer(x)
yes_no <- function(x) {
  stopifnot(all(x %in% c("yes", "no", "unknown")))
  ifelse(x == "unknown", NA, x == "yes")
}
true_false <- function(x) {
  stopifnot(all(x %in% c("True", "False")))
  x == "True"
}
# ISO 8601 with a numeric offset ("2026-08-02T12:47:37.054+03:00") to UTC.
iso_time <- function(x) {
  base <- as.POSIXct(substr(x, 1L, 19L), format = "%Y-%m-%dT%H:%M:%S", tz = "UTC")
  off <- regmatches(x, regexpr("[+-][0-9]{2}:[0-9]{2}$", x))
  stopifnot(length(off) == length(x), !anyNA(base))
  sign <- ifelse(substr(off, 1L, 1L) == "-", -1, 1)
  secs <- sign * (as.integer(substr(off, 2L, 3L)) * 3600 + as.integer(substr(off, 5L, 6L)) * 60)
  base - secs
}

slots <- read_table("slots")
for (col in c("rtp_default", "rtp_min", "rtp_max", "max_win_x", "min_bet",
              "max_bet", "bonus_buy_cost_x", "ante_bet_cost")) slots[[col]] <- num(slots[[col]])
for (col in c("rtp_variants_count", "mechanic_value", "reels", "rows",
              "coverage_gap_count")) slots[[col]] <- int(slots[[col]])
slots$release_date <- as.Date(slots$release_date)
slots$has_bonus_buy <- yes_no(slots$has_bonus_buy)
slots$has_autoplay <- yes_no(slots$has_autoplay)
slots$captured_at <- iso_time(slots$captured_at)

rtp_variants <- read_table("rtp_variants")
rtp_variants$rtp <- num(rtp_variants$rtp)
rtp_variants$is_default <- true_false(rtp_variants$is_default)

bonus_buys <- read_table("bonus_buys")
bonus_buys$cost_x <- num(bonus_buys$cost_x)
bonus_buys$is_default <- true_false(bonus_buys$is_default)

providers <- read_table("providers")
for (col in c("founded", "offices_count", "licences_count", "games_count")) {
  providers[[col]] <- int(providers[[col]])
}
for (col in c("rtp_min", "rtp_median", "rtp_max")) providers[[col]] <- num(providers[[col]])
providers$verified_at <- iso_time(providers$verified_at)

licences <- read_table("licences")

# Integrity: the joins the documentation promises must hold.
stopifnot(
  !anyDuplicated(slots$slug), !anyDuplicated(providers$slug),
  all(rtp_variants$slot_slug %in% slots$slug),
  all(bonus_buys$slot_slug %in% slots$slug),
  all(slots$provider_slug %in% providers$slug),
  all(licences$provider_slug %in% providers$slug)
)

dir.create("data", showWarnings = FALSE)
for (name in c("slots", "rtp_variants", "bonus_buys", "providers", "licences")) {
  obj <- get(name)
  rownames(obj) <- NULL
  assign(name, obj)
  save(list = name, file = file.path("data", paste0(name, ".rda")),
       compress = "xz", version = 2)
  message(sprintf("%-13s %5d rows %3d cols  %7d bytes", name, nrow(obj),
                  ncol(obj), file.size(file.path("data", paste0(name, ".rda")))))
}
