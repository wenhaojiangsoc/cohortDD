# Plot estimated mean squared error against the number of pre-shock surveys

Plot estimated mean squared error against the number of pre-shock
surveys

## Usage

``` r
plot_bandwidth(bw, level = NULL)
```

## Arguments

- bw:

  Output of
  [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md).

- level:

  Outcome level.

## Value

A ggplot object with one line per extrapolant, the selected `H` marked.
