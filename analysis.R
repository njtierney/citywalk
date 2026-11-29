# When is the city busiest?
# Analysis is a list of named steps, each being a function, from R/

source("packages.R")
# source all R functions in R/
lapply(dir_ls("R"), source)

pedestrian_counts_raw <- read_csv(c(
  "data-raw/pedestrian-counts-2026-09.csv",
  "data-raw/pedestrian-counts-2026-10.csv"
)) |>
  clean_names()
sensors <- read_csv("data-raw/sensor-locations.csv") |> clean_names()

pedestrian_counts <- tidy_counts(pedestrian_counts_raw, sensors)
pedestrian_counts_daily <- daily_counts(pedestrian_counts)
pedestrian_counts_hourly <- mean_hourly_counts(pedestrian_counts)

gg_daily_box <- plot_daily_counts_box(pedestrian_counts_daily)
gg_hourly <- plot_mean_hourly_counts(pedestrian_counts_hourly)
