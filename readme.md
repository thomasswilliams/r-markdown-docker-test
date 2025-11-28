r-markdown-docker-test
----------------------

Quick test of Dockerising a folder of RMarkdown files, run using `shiny`. Adapted from <https://www.appsilon.com/post/r-shiny-docker-getting-started>.

Requires Docker.

* have a default file name `index.Rmd`
* create a `Dockerfile`; be sure to install all packages required for any of your RMarkdown files (line 5):

```Dockerfile
# base R Shiny image
FROM rocker/shiny

# install required R packages (Shiny already present)
RUN R -e "install.packages(c('dplyr', 'rmarkdown', 'sessioninfo', 'details'))"

# remove sample files from Shiny Server base directory
RUN rm -rf /srv/shiny-server/

# copy RMarkdown files and favicon from this repo into Shiny Server base directory
COPY *.Rmd favicon.ico /srv/shiny-server/

# make use of in-built "shiny" user in image to run as non-root
# set permissions on copied files, so "shiny" user can read
RUN chown -R shiny:shiny /srv/shiny-server

# switch to the "shiny" non-root user
USER shiny

# expose Shiny port
EXPOSE 3838

# start Shiny Server (default)
CMD ["/usr/bin/shiny-server"]
```

* from a terminal window in the current directory, build the image from the Dockerfile (the first time will take some time): `docker build --platform=linux/amd64 -t r-markdown-docker-test .`
* once built, run: `docker run --platform=linux/amd64 -p 3838:3838 r-markdown-docker-test`
* open a web browser to http://localhost:3838 - your `index.Rmd` file will be loaded
* Shiny logs will be at _/var/log/shiny-server/_ inside the container
* stop the running container with CTRL+C
