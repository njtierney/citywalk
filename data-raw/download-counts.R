# Download pedestrian count data from City of Melbourne's open data portal
#
# Files are already in `data-raw/`, but this is provided as provenance.
#
# The data, from the City of Melbourne, licensed under CC BY 4.0:
#   Pedestrian Counting System (counts per hour)
#   https://data.melbourne.vic.gov.au/explore/dataset/pedestrian-counting-system-monthly-counts-per-hour/
#   Pedestrian Counting System - Sensor Locations
#   https://data.melbourne.vic.gov.au/explore/dataset/pedestrian-counting-system-sensor-locations/
#
# Files in this repository were downloaded on 2026-11-26. The newest data
# then was from early on 25 November, so November stops part way through that
# day.

library(fs)
library(glue)
library(lubridate)

api <- "https://data.melbourne.vic.gov.au/api/explore/v2.1/catalog/datasets"

# Nine sensors in the city centre, out of about a hundred
sensor_ids <- c(1, 3, 4, 5, 24, 35, 41, 59, 66)

months <- c("2026-09", "2026-10", "2026-11")

# ---- counts ----
month_start <- ym(months)
month_end <- month_start + months(1)

where <- glue(
  'sensing_date >= "{month_start}" and sensing_date < "{month_end}" ',
  "and location_id in ({toString(sensor_ids)})"
)

counts_urls <- glue(
  "{api}/pedestrian-counting-system-monthly-counts-per-hour/exports/csv",
  "?where={URLencode(where, reserved = TRUE)}&delimiter=,"
)

counts_paths <- glue("data-raw/pedestrian-counts-{months}.csv")

download.file(counts_urls, counts_paths, method = "libcurl", mode = "wb")

# ---- sensors ----
# Every sensor, including the ones not counted here
sensors_url <- glue(
  "{api}/pedestrian-counting-system-sensor-locations/exports/csv?delimiter=,"
)

download.file(sensors_url, "data-raw/sensor-locations.csv", mode = "wb")
