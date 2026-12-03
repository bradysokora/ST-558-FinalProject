# Predicting Melbourne Housing Prices

Brady Sokora, ST 558 Final Project

**Rendered site:** https://bradysokora.github.io/ST-558-FinalProject/

## What this is

I took the Melbourne Housing Snapshot data from my Project 2 Shiny app and built models to predict a property's sale price. I tuned a regression tree and a random forest with 5 fold cross validation, compared the best of each on a test set, and the random forest won. That model is served through a plumber API, and the API runs inside a Docker container.

## Data

Melbourne Housing Snapshot from Kaggle: https://www.kaggle.com/datasets/dansbecker/melbourne-housing-snapshot

Each row is one property sale in Melbourne from 2016 and 2017.

## Files

- `index.qmd` is the modeling vignette. It renders to the site above.
- `helpers.R` has the reading and cleaning functions shared by the vignette and the API.
- `API.R` refits the best model (random forest, mtry = 4, 300 trees) on the full data and defines the API.
- `Dockerfile` builds the image that runs the API.
- `data/` holds the csv.
- `docs/` is the rendered site for GitHub Pages.

The Docker image itself (`melb-api.tar`) is too big for GitHub, so it lives on Google Drive and is ignored in `.gitignore`.

## API endpoints

- `/pred` takes `rooms`, `bathrooms`, `distance`, `land_size`, `type` (House, Townhouse, Unit), and `region_group` (Metro, Regional), and returns a predicted sale price. Any input left out defaults to its mean (numeric) or most common level (categorical).
- `/info` returns my name and the link to the rendered site.

## Running it with Docker

Load the image from the .tar file:

    docker load -i melb-api.tar

Run the container:

    docker run --rm -p 8000:8000 melb-api

Then try these in a browser:

    http://localhost:8000/pred
    http://localhost:8000/pred?rooms=4&bathrooms=2&distance=8&land_size=650&type=House&region_group=Metro
    http://localhost:8000/pred?rooms=2&bathrooms=1&distance=3.5&land_size=0&type=Unit&region_group=Metro
    http://localhost:8000/info

## Building the image yourself

From the repo folder:

    docker build -t melb-api .