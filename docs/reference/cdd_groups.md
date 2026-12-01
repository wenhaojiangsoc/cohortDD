# Age-group, cohort-aligned, and population-average effects

Each group is estimated once with
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md) at
the group's midpoint age with the group's half-width as the age band, so
the estimate is the group- averaged effect. With `align = "onset"`
groups are defined by age at the onset of the event and the target age
advances with the wave, so that the same cohorts are followed across
waves (the dynamic profile); with `align = "interview"` groups are
defined by age at interview (the age profile).

## Usage

``` r
cdd_groups(
  data,
  outcome,
  onset,
  wave = NULL,
  waves = wave,
  groups = data.frame(label = c("20-30", "30-44", "45-59", "60-74"), mid = c(25, 37, 52,
    67), hw = c(5, 7, 7, 7)),
  align = c("onset", "interview"),
  ...
)
```

## Arguments

- data:

  A data frame of repeated cross-sections.

- outcome:

  Name of the outcome column. Categorical outcomes are expanded into one
  linear probability equation per level unless `continuous = TRUE`.

- onset:

  Onset year of the event. Pre-event waves are those strictly before it.

- wave:

  The treated survey wave (year) whose respondents are the treated
  sample.

- waves:

  Vector of treated waves; defaults to `wave`.

- groups:

  A data frame with columns `label`, `mid`, `hw`. The default gives four
  groups 20-30, 30-44, 45-59, 60-74.

- align:

  `"onset"` or `"interview"`.

- ...:

  Further arguments passed to
  [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md).

## Value

A data frame with one row per group, wave, and level, with the columns
of a `cdd` object plus `group`, `wave`, `onset`, `align`.

## Examples

``` r
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
g <- cdd_groups(d, "natrace", onset = 2015, waves = c(2016, 2018), H = 5, levels = 1)
g[, c("group", "wave", "age", "ate", "se")]
#>   group wave age        ate         se
#> 1 20-30 2016  26 0.16656352 0.06064767
#> 2 30-44 2016  38 0.12157380 0.05104812
#> 3 45-59 2016  53 0.19593820 0.04990343
#> 4 60-74 2016  68 0.16221783 0.05852641
#> 5 20-30 2018  28 0.24061134 0.07131396
#> 6 30-44 2018  40 0.26244710 0.06200617
#> 7 45-59 2018  55 0.18273333 0.06110805
#> 8 60-74 2018  70 0.07298391 0.07469400
```
