# Plot the dynamic profile: effect by elapsed time, one line per cohort group

Plot the dynamic profile: effect by elapsed time, one line per cohort
group

## Usage

``` r
plot_dynamics(
  groups,
  level = NULL,
  focal = "20-30",
  scale = 1,
  ylab = "Effect"
)
```

## Arguments

- groups:

  Output of
  [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md)
  with `align = "onset"` (has `k`, `group`).

- level:

  Outcome level.

- focal:

  Group label drawn in black with error bars; others in grey.

- scale:

  Multiply effects by this.

- ylab:

  Y-axis label.

## Value

A ggplot object.
