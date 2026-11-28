# citywalk

An analysis repo exploring the question:

> When is Melbourne's city centre busiest?

This repository contains code and data supporting [gentletargz](https://gentle-targz.njtierney.com), a three-hour gentle introduction to the [{targets}](https://books.ropensci.org/targets/) package. 

In this repo, we will go from a script, to functions, and then into a pipeline.

## How to get the data

If you are familiar with git, you can git clone this repository - perhaps by initially forking it.

If you aren't as familiar with git, you can access it with:

```r
usethis::use_course("njtierney/citywalk")
```

This downloads the whole directory onto your machine, and opens it up in RStudio.

Note that we are starting in a very basic place at first: a script and the data.

As I go through the course, we will develop the analysis live - but you don't necessarily need to keep up, as there are various checkpoints you can check out, discussed below.

## Analysis checkpoints

Throughout the workshop there will be natural stopping points - these are kept as branches here in this repo, so it will be easier to catch up, by downloading from that point with `use_course()` (more on that below). If you are comfortable with git, you can also check out those branches.

- `checkpoint-1`: the analysis, written as functions
- `checkpoint-2`: the analysis as a pipeline, in `_targets.R`
- `checkpoint-3`: November arrives, and days with hours missing are dropped
- `checkpoint-4`: a report, and a CSV, made by the pipeline
- `finished`: where we end up

For example, to get to checkpoint-2 above, you would do:

```r
usethis::use_course(
  "https://github.com/njtierney/citywalk/archive/refs/heads/checkpoint-2.zip"
)
```

Or, if you have checked out the git repo, you would do:

```bash
git checkout checkpoint-2
```

## Final analysis structure

By the end of the workshop, in branch `finished`, you will have the following structure:

- `data-raw/`: the data, as it arrived. Nothing writes to it
- `packages.R`: every `library()` call, in one place
- `R/functions.R`: the functions
- `_targets.R`: the pipeline. Each line is one target, inside `tar_assign()`
- `docs/report.qmd`: reads targets, and nothing else. `tar_make()` renders it
- `output/`: what the pipeline writes. You can delete it, and `tar_make()` makes it again

## Running a targets pipeline

From the project root:

```r
library(targets)
tar_make()        # build whatever is out of date
tar_visnetwork()  # see the pipeline as a graph
tar_outdated()    # list what would rerun
tar_read(gg_hourly)  # get a target's value from the store
```

In RStudio, the Addins menu has "Run a targets pipeline in the foreground" and "Load target at cursor", which you can bind to keys in Tools > Modify Keyboard Shortcuts. The [targets manual](https://books.ropensci.org/targets/) has the rest.

## The data

The pedestrian count data come from the City of Melbourne's [Pedestrian Counting System](https://data.melbourne.vic.gov.au/explore/dataset/pedestrian-counting-system-monthly-counts-per-hour/), and the sensor names from [Pedestrian Counting System - Sensor Locations](https://data.melbourne.vic.gov.au/explore/dataset/pedestrian-counting-system-sensor-locations/). Both are licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).

There are nine sensors in the city centre, from September to November 2026, which was downloaded with `data-raw/download-counts.R`.
