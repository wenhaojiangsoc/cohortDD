# Plot estimated mean squared error against the number of pre-event surveys

Plot estimated mean squared error against the number of pre-event
surveys

## Usage

``` r
plot_bandwidth(bw, level = NULL, scale = 1, col = "#00539B")
```

## Arguments

- bw:

  Output of
  [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md).

- level:

  Outcome level.

- scale:

  Multiply the root mean squared error by this (100 for percentage
  points).

- col:

  Colour of the lines and markers.

## Value

A ggplot object with one line per extrapolant, the selected `H` marked.
