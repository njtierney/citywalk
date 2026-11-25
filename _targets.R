# When is the city busiest?

# ---- setup ----
source("packages.R")
tar_source("R")

tar_assign({
  # ---- read ----
  # Paths relative to the project root, not here()
  pedestrian_counts_paths <- c(
    "data-raw/pedestrian-counts-2026-09.csv",
    "data-raw/pedestrian-counts-2026-10.csv",
    "data-raw/pedestrian-counts-2026-11.csv"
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

  pedestrian_counts_hourly <- mean_hourly_counts(pedestrian_counts) |>
    tar_target()

  # ---- plots ----
  # plots using `+` must go inside tar_target(), or be functions
  gg_daily_box <- plot_daily_counts_box(pedestrian_counts_daily) |> tar_target()

  gg_hourly <- plot_mean_hourly_counts(pedestrian_counts_hourly) |> tar_target()

  # ---- outputs ----
  pedestrian_counts_daily_csv <- pedestrian_counts_daily |>
    write_csv_path("output/pedestrian-counts-daily.csv") |>
    tar_file()

  report <- tar_quarto(path = "docs/report.qmd")
})
