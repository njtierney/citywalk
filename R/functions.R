# One row per sensor per hour, named for the place the sensor is, and marked
# as a weekday or a weekend
tidy_counts <- function(pedestrian_counts_raw, sensors) {
  sensor_names <- sensors |>
    select(location_id, sensor_description) |>
    rename(sensor = sensor_description)

  pedestrian_counts <- pedestrian_counts_raw |>
    rename(
      date = sensing_date,
      hour = hourday,
      count = pedestriancount
    ) |>
    left_join(sensor_names, by = "location_id") |>
    mutate(
      # With the week starting on Monday, days 6 and 7 are Saturday and Sunday
      day_type = if_else(
        wday(date, week_start = 1) %in% c(6, 7),
        "weekend",
        "weekday"
      )
    ) |>
    select(sensor, date, day_type, hour, count)

  pedestrian_counts
}

# The total count at each sensor on each day
daily_counts <- function(pedestrian_counts) {
  pedestrian_counts |>
    group_by(sensor, date, day_type) |>
    summarise(count = sum(count)) |>
    ungroup()
}
