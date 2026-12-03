# helpers.R
# Brady Sokora, ST 558 Final Project
#
# Reading and cleaning functions for the Melbourne housing data. Most of this
# comes from my Project 2 helpers.R, trimmed down to just what the modeling
# file and the API need. Both of those source this file so they always see
# the data the same way.

library(tidyverse)


# Reading and cleaning ---------------------------------------------------

# read_melb_data()
# Reads the raw Kaggle csv and hands back a cleaned tibble with snake_case
# names, labeled factors, and a 2 level region group.
read_melb_data <- function(path = "data/melb_data.csv") {
  
  raw <- readr::read_csv(path, show_col_types = FALSE)
  
  raw |>
    # only keeping the columns I might use, renaming them while I'm at it
    dplyr::select(
      rooms     = Rooms,
      type      = Type,
      price     = Price,
      distance  = Distance,
      bathrooms = Bathroom,
      car_spots = Car,
      land_size = Landsize,
      region    = Regionname
    ) |>
    dplyr::mutate(
      # property type comes in as single letters, so I'm spelling them out
      type = factor(type,
                    levels = c("h", "t", "u"),
                    labels = c("House", "Townhouse", "Unit")),
      
      region = factor(region),
      
      # same 2 level region version I used in project 2
      # (anything "Metropolitan" vs the outer Victoria regions)
      region_group = dplyr::if_else(
        stringr::str_detect(region, "Metropolitan"), "Metro", "Regional"
      ) |>
        factor(levels = c("Metro", "Regional"))
    ) |>
    # can't model a sale that doesn't have a price
    dplyr::filter(!is.na(price))
}


# Modeling data ----------------------------------------------------------

# prep_model_data()
# Takes the cleaned data and keeps just the response (price) and the 6
# predictors I'm using in the models. Drops any rows with a missing value
# in those columns so tidymodels doesn't choke on them.
prep_model_data <- function(data) {
  
  data |>
    dplyr::select(price, rooms, bathrooms, distance, land_size,
                  type, region_group) |>
    tidyr::drop_na()
}