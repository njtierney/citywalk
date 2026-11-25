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

# The total count at each sensor on each day. A day with hours missing is
# dropped: a day has 24 hours, or 23 on the day the clocks go forward.
daily_counts <- function(pedestrian_counts, min_hours = 23) {
  pedestrian_counts |>
    group_by(sensor, date, day_type) |>
    summarise(
      count = sum(count),
      hours = n()
    ) |>
    ungroup() |>
    filter(hours >= min_hours)
}

# The average count in each hour of the day, at each sensor, on weekdays and
# on weekends
mean_hourly_counts <- function(pedestrian_counts) {
  pedestrian_counts |>
    group_by(sensor, day_type, hour) |>
    summarise(mean_count = mean(count)) |>
    ungroup()
}

# The spread of daily counts at each sensor, busiest sensor at the top
plot_daily_counts_box <- function(pedestrian_counts_daily) {
  # relevel the order of sensors by mean count
  sensor_order <- pedestrian_counts_daily |>
    group_by(sensor, day_type) |>
    summarise(mean_count = mean(count)) |>
    ungroup() |>
    mutate(
      sensor = fct_infreq(sensor, w = mean_count)
    )

  pedestrian_counts_daily_ordered <- pedestrian_counts_daily |>
    mutate(
      sensor = factor(sensor, levels = rev(levels(sensor_order$sensor)))
    )

  ggplot(
    pedestrian_counts_daily_ordered,
    aes(x = count, y = sensor, fill = day_type)
  ) +
    geom_boxplot() +
    scale_x_continuous(
      labels = label_number()
    )
}

# The average count in each hour of the day at each sensor
plot_mean_hourly_counts <- function(pedestrian_counts_hourly) {
  ggplot(
    pedestrian_counts_hourly,
    aes(x = hour, y = mean_count, colour = day_type)
  ) +
    geom_line() +
    facet_wrap(vars(sensor)) +
    scale_y_continuous(
      labels = label_number()
    )
}

# Write a CSV and return its path, so tar_file() can watch it
write_csv_path <- function(x, path) {
  dir_create(path_dir(path))
  write_csv(x, path)
  path
}
