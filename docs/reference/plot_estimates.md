# Plot a set of estimates with sampling and bias-aware intervals

A coefficient plot for estimates that differ by group, date, or
specification. Each estimate is a point with two vertical bars: a thick
bar for the sampling interval (`lower`, `higher`) and a thin bar for the
bias-aware interval (`honest_lower`, `honest_higher`). Use it for cohort
groups
([`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md)),
for placebo dates next to the exposed surveys
([`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md),
[`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md)),
or for a grid of specifications.

## Usage

``` r
plot_estimates(
  x,
  by = "group",
  series = NULL,
  open = NULL,
  level = NULL,
  scale = 1,
  honest = TRUE,
  ref = NULL,
  vline = NULL,
  facet = NULL,
  n = NULL,
  ncol = NULL,
  xlab = NULL,
  ylab = "Effect",
  col = "#00539B",
  dodge = 0.5
)
```

## Arguments

- x:

  A data frame of estimates with columns `ate, lower, higher` and, for
  the thin bars, `honest_lower, honest_higher`; for example the rows
  returned by
  [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md)
  or
  [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md),
  stacked with [`rbind()`](https://rdrr.io/r/base/cbind.html).

- by:

  Name of the column placed on the horizontal axis. A numeric column
  (survey year, number of surveys) gives a continuous axis; any other
  column gives a discrete one in the order of appearance.

- series:

  Optional name of a column that splits the estimates into series drawn
  side by side in shades of `col` (for example the exposed survey or the
  extrapolant).

- open:

  Optional name of a logical column; estimates for which it is `TRUE`
  are drawn in grey with open markers (for example placebo dates).

- level:

  Outcome level to plot (default: first).

- scale:

  Multiply effects by this (100 for percentage points).

- honest:

  Logical; draw the thin bias-aware bars.

- ref:

  Optional single-row data frame (for example the population estimate)
  drawn as a dashed line with a band for its sampling interval.

- vline:

  Optional position of a dashed vertical line (for example the onset on
  a year axis).

- facet:

  Optional name of a column that splits the estimates into panels drawn
  side by side on a common vertical scale, each with its own horizontal
  axis (for example one panel per specification that is varied). With
  `facet`, the `by` column is treated as discrete.

- n:

  Optional name of a column with sample sizes, appended to the labels of
  a discrete axis as a second line.

- ncol:

  Number of columns of panels.

- xlab, ylab:

  Axis labels.

- col:

  Base colour. Further series use lighter shades of it.

- dodge:

  Horizontal offset between series.

## Value

A ggplot object.

## Examples

``` r
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
g <- cdd_groups(d, "natrace", onset = 2015, waves = 2016, H = 5, levels = 1)
plot_estimates(g, by = "group", scale = 100, ylab = "Effect (points)")
```
