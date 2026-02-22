r-markdown-docker-test
----------------------

Quick demo of Dockerising a folder of R Markdown files, run using `shiny`. See my blog post at <https://thomasswilliams.github.io/development/r/2026/02/27/dockerizing-r-markdown-shiny> and further reading at <https://www.appsilon.com/post/r-shiny-docker-getting-started>, <https://peacelily.quarto.pub/scaling-shiny-applications/>, <https://github.com/tidy-intelligence/quarto-dashboard-shiny-docker> and <https://code.markedmondson.me/shiny-cloudrun/>.

Requires Docker.

- start with an existing R Markdown file, like `debug.Rmd`
- I've added a default R Markdown file name `index.Rmd` - this will be the default page, it can be any R Markdown page (but it needs to be explicitly named `index.Rmd`) which automatically redirects to `debug.Rmd`
  - can have as many R Markdown files as you like, all will be run via Docker
* create a `Dockerfile`; be sure to install all packages required for any of your R Markdown files (line 5) in the Docker container:

```Dockerfile
# base R Shiny image, latest
FROM rocker/shiny

# install required R packages (Shiny already present)
RUN R -e "install.packages(c('dplyr', 'rmarkdown', 'sessioninfo', 'details'))"

# remove sample files from Shiny Server base directory
RUN rm -rf /srv/shiny-server/

# copy R Markdown files from this repo into Shiny Server base directory
COPY *.Rmd /srv/shiny-server/

# make use of in-built "shiny" user in image to run as non-root
# set permissions on copied files, so "shiny" user can read
RUN chown -R shiny:shiny /srv/shiny-server

# switch to the "shiny" non-root user
# when container runs, following commands run as this user
USER shiny

# expose Shiny port
EXPOSE 3838

# start Shiny Server (default)
CMD ["/usr/bin/shiny-server"]
```

- from a terminal window in the current directory, build the image from the Dockerfile (the first time will take some time): `docker build --platform=linux/amd64 --no-cache -t r-markdown-docker-test .`
  - I'm using a Mac, so I'm specifying the platform for compatibility
  - note only *.Rmd files will be copied to the container as I'm focusing on R Markdown - can be changed on line 11 above
- once built, run: `docker run --platform=linux/amd64 -p 3838:3838 r-markdown-docker-test`
- open a web browser to `debug.Rmd` <http://localhost:3838/debug.Rmd>
- stop the running container with CTRL+C
- after making changes to any R Markdown files, build and run the container again

Further notes: 

- Shiny logs will be at _/var/log/shiny-server/_ inside the container
  - could be enhanced by saving the logs on a Docker volume so they're accessible even after the container stops
- another improvement may be to disable web sockets if they're not needed - for an example of how to do this via as custom `shiny.config`, see <https://code.markedmondson.me/shiny-cloudrun/>
