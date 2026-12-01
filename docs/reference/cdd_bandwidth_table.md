# Table of the window and extrapolant selection

Lays out the output of
[`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md)
as a table with one column per number of pre-shock surveys `H` and one
block of rows per extrapolant: the worst-case bias, the standard error,
and the root mean squared error (the smallest in each block marked in
bold). Estimates and cross-validation errors can be added as further
rows.

## Usage

``` r
cdd_bandwidth_table(
  bw,
  estimates = NULL,
  cv = NULL,
  level = NULL,
  scale = 1,
  digits = 1,
  bold = TRUE
)
```

## Arguments

- bw:

  Output of
  [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md).

- estimates:

  Optional data frame with columns `H`, `order`, `ate`, `lower`,
  `higher` (for example stacked rows of
  [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md));
  adds the estimate and its sampling interval under each block.

- cv:

  Optional output of
  [`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md)
  with `type = "forward"`; adds the root mean squared forward prediction
  error under the local-linear block.

- level:

  Outcome level.

- scale:

  Multiply by this (100 for percentage points).

- digits:

  Digits after the decimal point.

- bold:

  Logical; mark the smallest root mean squared error of each block with
  `**`, which
  [`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html) renders
  in bold.

## Value

A data frame of character cells with columns `Estimator`, `Quantity`,
and one column per `H`, ready for
[`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html).

## Examples

``` r
data(gss_culture)
bw <- cdd_bandwidth(gss_culture, "homosex", onset = 1992, wave = 1993, grid = 3:5,
                    ages = c(30, 50), b = 5, levels = 1)
cdd_bandwidth_table(bw, scale = 100)
#>          Estimator                Quantity   H = 3 H = 4   H = 5
#> 1      Kernel mean         Worst-case bias     3.1   3.6     4.2
#> 2                           Standard error     4.2   4.1     4.0
#> 3                  Root mean squared error **5.2**   5.4     5.8
#> 4 Local-linear fit         Worst-case bias     0.9   1.1     1.2
#> 5                           Standard error     8.3   6.9     5.8
#> 6                  Root mean squared error     8.4   6.9 **5.9**
```
