# Dockerfile
# Brady Sokora, ST 558 Final Project
# Builds an image that runs my plumber API on port 8000.
# Based on the Dockerfile from the course notes, with the packages and
# copied files updated for this project.

FROM rstudio/plumber

# system libraries the tidyverse packages need
RUN apt-get update -qq && apt-get install -y \
    libssl-dev libcurl4-gnutls-dev libxml2-dev \
    libfontconfig1-dev libfreetype6-dev libharfbuzz-dev libfribidi-dev \
    libpng-dev libtiff5-dev libjpeg-dev pandoc

# R packages the API uses
RUN R -e "install.packages(c('tidyverse', 'tidymodels', 'ranger', 'plumber'))"

# the API, the helper functions, and the data it fits the model on
COPY API.R API.R
COPY helpers.R helpers.R
COPY data/melb_data.csv data/melb_data.csv

EXPOSE 8000

ENTRYPOINT ["R", "-e", \
 "pr <- plumber::plumb('API.R'); pr$run(host='0.0.0.0', port=8000)"]