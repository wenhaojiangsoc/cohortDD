# Plot the dynamic profile: effect by elapsed time, one line per cohort group

One line per cohort group against years since onset. The group named in
`focal` is drawn in the main colour with two vertical bars at each
survey, a thick one for the sampling interval and a thin one for the
bias-aware interval; the other groups are drawn in a lighter shade
without bars.

## Usage

``` r
plot_dynamics(
  groups,
  level = NULL,
  focal = "20-30",
  scale = 1,
  ylab = "Effect",
  honest = TRUE,
  col = "#00539B"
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

  Group label drawn in the main colour with interval bars; others in a
  lighter shade.

- scale:

  Multiply effects by this.

- ylab:

  Y-axis label.

- honest:

  Logical; draw the thin bias-aware bar for the focal group when the
  columns `honest_lower` and `honest_higher` are present.

- col:

  Main colour.

## Value

A ggplot object.
