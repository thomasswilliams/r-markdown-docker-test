r-markdown-docker-test
----------------------

Quick test of Dockerising a folder of RMarkdown files, run using `shiny`.

Requires Docker.

* have a default file name `index.Rmd`
* create a `Dockerfile`; be sure to install all packages required for any of your RMarkdown files (line 5):

```Dockerfile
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
```

* from a terminal window in the current directory, build the image from the Dockerfile (the first time will take some time): `docker build --platform=linux/amd64 -t r-markdown-docker-test .`
* once built, run: `docker run -p 3838:3838 r-markdown-docker-test`
* open a web browser to http://localhost:3838 - your `index.Rmd` file will be loaded
