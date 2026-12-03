# API.R
# Brady Sokora, ST 558 Final Project
#
# Plumber API for my best model from the modeling vignette (index.qmd).
# The random forest won on the test set, so this file reads in the data,
# refits that random forest (mtry = 4, 300 trees) on the full data set,
# and then serves predictions from it through two endpoints:
#   /pred  takes in the 6 predictors and returns a predicted sale price
#   /info  returns my name and the link to my rendered github pages site

library(plumber)
library(tidyverse)
library(tidymodels)

source("helpers.R")


# Read in the data and fit the best model --------------------------------

# same cleaning as the modeling file so everything lines up
housing    <- read_melb_data()
model_data <- prep_model_data(housing)

# same recipe as the modeling file
melb_rec <- recipe(price ~ ., data = model_data) |>
  step_dummy(all_nominal_predictors())

# best random forest from tuning, mtry = 4
rf_spec <- rand_forest(mtry = 4, trees = 300) |>
  set_engine("ranger") |>
  set_mode("regression")

# fit it to the entire data set, seed so the forest is the same every run
set.seed(558)
final_model <- workflow() |>
  add_recipe(melb_rec) |>
  add_model(rf_spec) |>
  fit(data = model_data)


# Default values for the pred endpoint -----------------------------------

# numeric predictors default to their mean
mean_rooms     <- mean(model_data$rooms)
mean_bathrooms <- mean(model_data$bathrooms)
mean_distance  <- mean(model_data$distance)
mean_land_size <- mean(model_data$land_size)

# categorical predictors default to their most common level
# (House and Metro by a long way)
mode_type <- model_data |>
  count(type, sort = TRUE) |>
  slice(1) |>
  pull(type) |>
  as.character()

mode_region_group <- model_data |>
  count(region_group, sort = TRUE) |>
  slice(1) |>
  pull(region_group) |>
  as.character()


# Endpoints --------------------------------------------------------------

#* Predict the sale price of a Melbourne property
#* @param rooms Number of rooms (default is the mean)
#* @param bathrooms Number of bathrooms (default is the mean)
#* @param distance Distance from the Melbourne CBD in km (default is the mean)
#* @param land_size Land size in square meters (default is the mean)
#* @param type Property type, one of House, Townhouse, or Unit (default is the most common)
#* @param region_group Metro or Regional (default is the most common)
#* @get /pred
function(rooms        = mean_rooms,
         bathrooms    = mean_bathrooms,
         distance     = mean_distance,
         land_size    = mean_land_size,
         type         = mode_type,
         region_group = mode_region_group) {
  
  # anything coming in through the url shows up as text, so convert the
  # numeric ones back to numbers
  rooms     <- as.numeric(rooms)
  bathrooms <- as.numeric(bathrooms)
  distance  <- as.numeric(distance)
  land_size <- as.numeric(land_size)
  
  # check the categorical ones are real levels before predicting
  if (!type %in% levels(model_data$type)) {
    return(list(error = paste("type must be one of:",
                              paste(levels(model_data$type), collapse = ", "))))
  }
  if (!region_group %in% levels(model_data$region_group)) {
    return(list(error = paste("region_group must be one of:",
                              paste(levels(model_data$region_group), collapse = ", "))))
  }
  
  # build a one row tibble that looks just like the modeling data
  new_property <- tibble(
    rooms        = rooms,
    bathrooms    = bathrooms,
    distance     = distance,
    land_size    = land_size,
    type         = factor(type, levels = levels(model_data$type)),
    region_group = factor(region_group, levels = levels(model_data$region_group))
  )
  
  pred <- predict(final_model, new_data = new_property) |>
    pull(.pred)
  
  # send back what was used plus the prediction so it's easy to check
  list(
    inputs          = new_property,
    predicted_price = round(pred, 0)
  )
}


#* Info about the author of this API
#* @get /info
function() {
  list(
    name = "Brady Sokora",
    url  = "https://bradysokora.github.io/ST-558-FinalProject/"
  )
}


# Example function calls -------------------------------------------------
# Copy and paste any of these into a browser while the API is running.

# 1. All defaults (mean rooms, bathrooms, distance, land size, House, Metro)
# http://localhost:8000/pred

# 2. A 4 room, 2 bath house 8 km out on 650 square meters in the Metro area
# http://localhost:8000/pred?rooms=4&bathrooms=2&distance=8&land_size=650&type=House&region_group=Metro

# 3. A 2 room, 1 bath unit close to the city with no land
# http://localhost:8000/pred?rooms=2&bathrooms=1&distance=3.5&land_size=0&type=Unit&region_group=Metro

# Info endpoint
# http://localhost:8000/info