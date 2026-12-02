#!/bin/sh
# Live run of the test suite (network tests included). Token comes from the
# environment only; nothing is written.
set -e
lib=$(mktemp -d)
R CMD INSTALL --no-docs -l "$lib" /pkg > /dev/null 2>&1
NOT_CRAN=true R_LIBS="$lib" Rscript -e 'library(testthat); library(igamingtools); test_dir("/pkg/tests/testthat", reporter = "summary", stop_on_failure = TRUE, package = "igamingtools", load_package = "installed")' 2>&1 | tail -30
