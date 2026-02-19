r-markdown-docker-test
----------------------

helps with limits - R processes, worker limit, number of concurrent users etc.
helps with keeping apps separated - less inter-dependency issues
  can have different versions of R, different versions of supporting libraries (so not everyone has to upgrade their libraries at the same time - just per app)
IT operational eye
scaling (not covered here)
to the end user looks largely the same - suggest going extra and routing through something like Traefik so users go to URLs like https://myawesomeapp.company.org instead of the (harder to remember) https://server1/myawesomeapp:3838


Quick test of Dockerising a folder of R Markdown files, run using `shiny`. Adapted from <https://www.appsilon.com/post/r-shiny-docker-getting-started>, <https://peacelily.quarto.pub/scaling-shiny-applications/>, <https://github.com/tidy-intelligence/quarto-dashboard-shiny-docker> and <https://code.markedmondson.me/shiny-cloudrun/>.

Requires Docker.

* have a default R Markdown file name `index.Rmd` - this will be the default page, it can be any R Markdown page (but it needs to explicitly be named `index.Rmd`)
  * can have as many R Markdown files as you like, all will be "Dockerized"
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

* from a terminal window in the current directory, build the image from the Dockerfile (the first time will take some time): `docker build --platform=linux/amd64 --no-cache -t r-markdown-docker-test .`
  * I'm using a Mac, so I'm specifying the platform for maximum compatibility
  * note only *.Rmd files will be copied to the container as I'm focusing on R Markdown - can be changed on line 11 above
* once built, run: `docker run --platform=linux/amd64 -p 3838:3838 r-markdown-docker-test`
* open a web browser to `debug.Rmd` <http://localhost:3838/debug.Rmd>
* stop the running container with CTRL+C
* after making changes to any R Markdown files, build and run the container again

Further notes: 

- Shiny logs will be at _/var/log/shiny-server/_ inside the container
  - could be enhanced by saving the logs on a Docker volume so they're accessible even after the container stops
- another improvement may be to disable web sockets if they're not needed - for an example of how to do this, create a custom `shiny-customized.config`, see <https://code.markedmondson.me/shiny-cloudrun/>
