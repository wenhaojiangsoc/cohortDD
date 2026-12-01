# Table of the window and extrapolant selection

Lays out the output of
[`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md)
as a table with one column per number of pre-event surveys `H` and one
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
  [`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md),
  or several outputs stacked with
  [`rbind()`](https://rdrr.io/r/base/cbind.html) (both types, both
  values of `order`). Each extrapolant's block then gains a
  leave-one-out row and a forward cross-validation row, the root mean
  squared prediction error of each criterion, for the rows that are
  present.

- level:

  Outcome level.

- scale:

  Multiply by this (100 for percentage points).

- digits:

  Digits after the decimal point.

- bold:

  Logical; mark with `**`, which
  [`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html) renders
  in bold, the smallest root mean squared error of each block and, when
  `cv` is given, the smallest leave-one-out error and the smallest
  forward cross-validation error of each block. The minimum is taken on
  the unrounded values, so cells that tie after rounding are not both
  marked.

## Value

A data frame of character cells with columns `Estimator`, `Quantity`,
and one column per `H`, ready for
[`knitr::kable()`](https://rdrr.io/pkg/knitr/man/kable.html).

## Examples

``` r
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
bw <- cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016, grid = 3:5,
                    ages = c(30, 50), b = 5, levels = 1)
cdd_bandwidth_table(bw, scale = 100)
#>          Estimator                Quantity H = 3   H = 4   H = 5
#> 1      Kernel mean         Worst-case bias   1.5     1.8     2.3
#> 2                           Standard error   4.6     4.4     4.3
#> 3                  Root mean squared error   4.8 **4.8**     4.8
#> 4 Local-linear fit         Worst-case bias   0.2     0.4     0.5
#> 5                           Standard error   7.5     6.5     5.8
#> 6                  Root mean squared error   7.5     6.5 **5.8**
```
