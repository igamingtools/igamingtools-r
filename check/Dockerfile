# Окружение проверки R-пакета: R ставится только в контейнер, не в систему.
# Тег зафиксирован (текущий релиз R на 2026-12-02), CRAN — снимок P3M rocker.
FROM rocker/r-ver:4.6.2
RUN /rocker_scripts/install_pandoc.sh \
 && /rocker_scripts/install_texlive.sh \
 && apt-get update && apt-get install -y --no-install-recommends qpdf tidy \
    libcurl4-openssl-dev libssl-dev && rm -rf /var/lib/apt/lists/*
ENV PATH=/usr/local/texlive/bin/linux:$PATH
RUN tlmgr install inconsolata times helvetic courier fancyvrb natbib url ec \
    hyperref tools epstopdf-pkg amsfonts
RUN Rscript -e 'install.packages(c("httr2","jsonlite","testthat","knitr","rmarkdown","urlchecker"))' \
 && Rscript -e 'for (p in c("httr2","jsonlite","testthat","knitr","rmarkdown")) stopifnot(requireNamespace(p))'
# roxygen2 — только для перегенерации man/ и NAMESPACE, в пакет не попадает.
RUN Rscript -e 'install.packages("roxygen2"); stopifnot(requireNamespace("roxygen2"))'
WORKDIR /pkg
