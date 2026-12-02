# Documentation of the bundled data sets. The objects themselves are built by
# data-raw/build_data.R from one release of the open dataset.

#' Slot game specifications
#'
#' One row per game: identity, maths, grid, mechanics, bonus economics and
#' the date the values were recorded. Values come from the official demo
#' version of each game, opened in a headless browser; numbers read from the
#' screen are verified with optical character recognition. Missing values
#' are missing, not guessed.
#'
#' @format A data frame with 1,373 rows and 36 columns:
#' \describe{
#'   \item{slug}{Stable game identifier; joins `rtp_variants$slot_slug` and
#'     `bonus_buys$slot_slug`.}
#'   \item{name}{Game title.}
#'   \item{provider_slug, provider_name}{Studio; `provider_slug` joins
#'     `providers$slug`.}
#'   \item{provider_ref}{The studio's own internal game code.}
#'   \item{game_category, game_subtype}{For example `video_slot`, `crash`,
#'     `instant_win`, `table`.}
#'   \item{series}{Franchise the game belongs to, if any.}
#'   \item{release_date, release_date_precision}{Release date and whether it
#'     is exact to the `day`, `month` or `year`.}
#'   \item{rtp_default}{Return to player of the default version, in percent.}
#'   \item{rtp_variants_count, rtp_min, rtp_max}{How many RTP versions the
#'     game has and their range, in percent. Details in [rtp_variants].}
#'   \item{volatility}{As stated by the studio.}
#'   \item{max_win_x}{Largest possible win, as a multiple of the stake.}
#'   \item{min_bet, max_bet}{Stake limits seen in the demo, demo currency.}
#'   \item{mechanic, mechanic_value}{How wins are formed (`lines`, `ways`,
#'     `cluster`, ...) and the number of lines or ways.}
#'   \item{reels, rows, payline_direction}{Grid.}
#'   \item{has_bonus_buy}{Whether the feature can be bought directly; `NA`
#'     when this could not be established.}
#'   \item{bonus_buy_cost_x}{Price of the default bonus purchase, as a
#'     multiple of the stake. All options are in [bonus_buys].}
#'   \item{ante_bet_cost}{Stake multiplier of the optional side bet, if any.}
#'   \item{jackpot_type, jackpot_tiers}{Jackpot kind; tiers as a JSON string.}
#'   \item{themes, features}{Pipe-separated slugs from the theme and feature
#'     taxonomies.}
#'   \item{has_autoplay}{Whether autoplay is offered; `NA` when unknown.}
#'   \item{coverage_gap_count}{Number of items that could not be recorded.}
#'   \item{captured_at}{When the demo was recorded (UTC).}
#'   \item{capture_method}{How the values were recorded.}
#'   \item{demo_url, source_url}{Embeddable demo and the game page.}
#' }
#' @section Licence:
#' The data are released under the Creative Commons Attribution 4.0
#' International licence (CC BY 4.0), unlike the package code, which is MIT.
#' Credit the source when you reuse them; see `citation("igamingtools")`.
#' @source 'iGaming Tools', "iGaming Slot Specs", version 2026-12-01,
#'   \doi{10.5281/zenodo.24331735}, <https://i-gaming.tools/>.
#' @family bundled data
#' @examples
#' head(slots[, c("name", "provider_name", "rtp_default", "volatility")])
#' table(slots$game_category)
"slots"

#' Return-to-player versions of each game
#'
#' Many games ship with several RTP configurations, and the operator running
#' the game picks one. Each configuration is a row, with the condition under
#' which it applies when the game states one.
#'
#' @format A data frame with 2,724 rows and 5 columns:
#' \describe{
#'   \item{slot_slug}{Game; joins `slots$slug`.}
#'   \item{rtp}{Return to player, in percent.}
#'   \item{variant}{Kind of configuration: `default`, `operator_config`
#'     (a build the operator can choose), `player_config` (a setting the
#'     player can change), `bonus_buy`, `ante_bet` or `feature`.}
#'   \item{condition}{When the configuration applies, as stated by the game;
#'     `NA` when nothing is stated.}
#'   \item{is_default}{`TRUE` for the configuration seen in the demo.}
#' }
#' @inheritSection slots Licence
#' @inherit slots source
#' @family bundled data
#' @examples
#' versions <- table(rtp_variants$slot_slug)
#' table(versions)
"rtp_variants"

#' Bonus purchase options
#'
#' Games with a bonus buy let the player pay a fixed multiple of the stake to
#' start the bonus round directly. One row per option.
#'
#' @format A data frame with 1,107 rows and 5 columns:
#' \describe{
#'   \item{slot_slug}{Game; joins `slots$slug`.}
#'   \item{label}{Name of the option as shown in the game.}
#'   \item{cost_x}{Price as a multiple of the stake.}
#'   \item{effect}{What the option does, when the game says more than its
#'     label.}
#'   \item{is_default}{`TRUE` for the option offered first.}
#' }
#' @inheritSection slots Licence
#' @inherit slots source
#' @family bundled data
#' @examples
#' summary(bonus_buys$cost_x)
"bonus_buys"

#' Game studios
#'
#' Profile of each studio covered by the snapshot.
#'
#' @format A data frame with 9 rows and 16 columns:
#' \describe{
#'   \item{slug, name, aliases}{Identifier (joins `slots$provider_slug`),
#'     name and pipe-separated alternative names.}
#'   \item{hq_city, hq_country}{Headquarters.}
#'   \item{founded}{Year founded, where known.}
#'   \item{offices_count, offices_countries}{Offices; countries are
#'     pipe-separated.}
#'   \item{licences_count}{Number of rows in [licences].}
#'   \item{games_count}{Number of games in [slots].}
#'   \item{rtp_min, rtp_median, rtp_max}{Spread of default RTP across the
#'     studio's games, in percent.}
#'   \item{releases_by_year}{Releases per year, as a JSON string.}
#'   \item{verified_at}{When the profile was last checked (UTC).}
#'   \item{source_url}{Studio page.}
#' }
#' @inheritSection slots Licence
#' @inherit slots source
#' @family bundled data
#' @examples
#' providers[, c("name", "hq_country", "games_count", "rtp_median")]
"providers"

#' Regulatory licences of game studios
#'
#' @format A data frame with 19 rows and 5 columns:
#' \describe{
#'   \item{provider_slug}{Studio; joins `providers$slug`.}
#'   \item{authority}{Regulator that issued the licence.}
#'   \item{licence_ref}{Licence number, where published.}
#'   \item{jurisdiction}{Country or territory.}
#'   \item{status}{Status as published by the regulator, where stated.}
#' }
#' @inheritSection slots Licence
#' @inherit slots source
#' @family bundled data
#' @examples
#' table(licences$jurisdiction)
"licences"
