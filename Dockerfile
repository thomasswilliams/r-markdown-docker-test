# base R Shiny image
FROM rocker/shiny

# install required R packages (Shint already present)
RUN R -e "install.packages(c('dplyr', 'rmarkdown', 'sessioninfo', 'details'))"

# copy RMarkdown files into Shiny Server directory
COPY *.Rmd /srv/shiny-server/

# expose Shiny port
EXPOSE 3838

# start Shiny Server (default)
CMD ["/usr/bin/shiny-server"]