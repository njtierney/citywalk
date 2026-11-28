# When is the city busiest?

# ---- setup ----
source("packages.R")
tar_source("R")

tar_assign({
  # ---- read ----
  # Paths relative to the project root, not here()
  pedestrian_counts_paths <- c(
    "data-raw/pedestrian-counts-2026-09.csv",
    "data-raw/pedestrian-counts-2026-10.csv"
  ) |>
    tar_file()

  sensors_path <- "data-raw/sensor-locations.csv" |> tar_file()

  pedestrian_counts_raw <- read_csv(pedestrian_counts_paths) |>
    clean_names() |>
    tar_target()

  sensors <- read_csv(sensors_path) |> clean_names() |> tar_target()

  # ---- tidy ----
  pedestrian_counts <- tidy_counts(pedestrian_counts_raw, sensors) |>
    tar_target()

  pedestrian_counts_daily <- daily_counts(pedestrian_counts) |> tar_target()
})
