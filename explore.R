# When is the city busiest? A first look at pedestrian counts, September and October 2026.

# ---- packages ----
library(fs)
library(janitor)
library(scales)
library(tidyverse)
library(visdat)

# ---- read ----
# read_csv() reads several files at once, and stacks them
pedestrian_counts_raw <- read_csv(c(
  "data-raw/pedestrian-counts-2026-09.csv",
  "data-raw/pedestrian-counts-2026-10.csv"
)) |>
  clean_names()

sensors <- read_csv("data-raw/sensor-locations.csv") |>
  clean_names()

# ---- look ----
glimpse(pedestrian_counts_raw)
vis_dat(pedestrian_counts_raw)

# Each sensor should have 24 hours in a day
pedestrian_counts_raw |>
  count(location_id)
pedestrian_counts_raw |>
  count(location_id, sensing_date, name = "hours")

# validate all are 24 by counting again
pedestrian_counts_raw |>
  count(location_id, sensing_date, name = "hours") |>
  count(hours)

# ---- tidy ----
sensor_names <- sensors |>
  select(location_id, sensor_description) |>
  rename(sensor = sensor_description)

# join the location ID back to name
sensor_names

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

# ---- daily ----
pedestrian_counts_daily <- pedestrian_counts |>
  group_by(sensor, date, day_type) |>
  summarise(count = sum(count)) |>
  ungroup()

ggplot(pedestrian_counts_daily, aes(x = date, y = count, colour = day_type)) +
  geom_point() +
  facet_wrap(vars(sensor)) +
  scale_y_continuous(
    labels = label_number()
  )

# ---- hourly ----
pedestrian_counts_hourly <- pedestrian_counts |>
  group_by(sensor, day_type, hour) |>
  summarise(mean_count = mean(count)) |>
  ungroup()

ggplot(
  pedestrian_counts_hourly,
  aes(x = hour, y = mean_count, colour = day_type)
) +
  geom_line() +
  facet_wrap(vars(sensor)) +
  scale_y_continuous(
    labels = label_number()
  )

# ---- weekdays and weekends ----
pedestrian_counts_daily_week_end <- pedestrian_counts_daily |>
  group_by(sensor, day_type) |>
  summarise(
    mean_count = mean(count),
    total_count = sum(count)
  ) |>
  ungroup()

# relevel the order of sensors by total count
sensor_order <- pedestrian_counts_daily_week_end |>
  mutate(
    sensor = fct_infreq(sensor, w = mean_count)
  )

pedestrian_counts_daily_ordered <- pedestrian_counts_daily |>
  mutate(
    sensor = factor(sensor, levels = rev(levels(sensor_order$sensor)))
  )

ggplot(pedestrian_counts_daily, aes(x = count, y = sensor, fill = day_type)) +
  geom_boxplot() +
  scale_x_continuous(
    labels = label_number()
  )

ggplot(
  pedestrian_counts_daily_ordered,
  aes(x = count, y = sensor, fill = day_type)
) +
  geom_boxplot() +
  scale_x_continuous(
    labels = label_number()
  )

ggplot(
  pedestrian_counts_daily_week_end,
  aes(
    x = total_count,
    y = reorder(sensor, total_count),
    fill = day_type
  )
) +
  geom_col(
    position = position_dodge()
  ) +
  scale_x_continuous(
    labels = label_number()
  )

# as a table
pedestrian_counts_daily_week_end |>
  select(-total_count) |>
  pivot_wider(names_from = day_type, values_from = mean_count) |>
  arrange(-weekday)


# ---- save ----
dir_create("output")
write_csv(pedestrian_counts_daily, "output/pedestrian-counts-daily.csv")
