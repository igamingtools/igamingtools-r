## Submission

This is a new submission.

## Test environments

* rocker/r-ver:4.6.2 (Ubuntu 26.04), R 4.6.2: `R CMD check --as-cran --run-donttest`

## R CMD check results

0 errors | 0 warnings | 1 note

* checking CRAN incoming feasibility ... NOTE
  New submission

If a "marked UTF-8 strings" NOTE appears on other platforms: the bundled data keep game titles and regulator names in their original UTF-8 spelling, as released.

## Notes for the reviewer

* The package code is MIT; the bundled data are CC BY 4.0. The difference
  is stated in `inst/COPYRIGHTS` and in the help page of each data set.
* Functions that call the web API need a token from the environment and do
  not run on CRAN: examples are in `\donttest{}` and guarded by
  `igt_has_token()`, network tests use `skip_on_cran()`, and both vignettes
  use the bundled data only. Without a network the functions fail with a
  classed, informative error.
* The package writes nothing to the user's file system.
