#!/bin/sh
# Сборка и R CMD check --as-cran в контейнере. Запуск из packages/r:
#   sudo -n docker run --rm --user "$(id -u):$(id -g)" -e HOME=/tmp \
#     -v "$PWD":/pkg -w /pkg igamingtools-rcheck:4.6.2 sh check/run_check.sh
# Сборка идёт во временной копии внутри контейнера: R CMD build пишет
# vignettes/*.html и inst/doc рядом с исходниками, им не место в репозитории.
set -e
work=$(mktemp -d)
cp -r /pkg "$work/igamingtools"
cd "$work"
R CMD build igamingtools > /pkg/check/build.log 2>&1 || { cat /pkg/check/build.log; exit 1; }
tarball=$(ls igamingtools_*.tar.gz)
cp "$tarball" /pkg/check/
_R_CHECK_CRAN_INCOMING_=true _R_CHECK_CRAN_INCOMING_REMOTE_=true \
  R CMD check --as-cran --run-donttest "$tarball" > /pkg/check/check.log 2>&1 || true
cp igamingtools.Rcheck/00check.log /pkg/check/00check.log
[ -f igamingtools.Rcheck/tests/testthat.Rout.fail ] && cp igamingtools.Rcheck/tests/testthat.Rout.fail /pkg/check/ || true
tail -15 /pkg/check/check.log
