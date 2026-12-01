# Cross-validation over the number of pre-event waves

Two criteria. `"forward"` holds out the last `gap` pre-event waves, fits
on the `H` waves that precede them, and records the squared
extrapolation error at the held-out wave; it targets the design's own
risk, extrapolation `gap` waves ahead, and is computed for every
feasible holdout position. `"loo"` drops each of the `H` window surveys
in turn, fits the extrapolant (`order`) through the other `H - 1` with
the kernel weights of the window, and compares the dropped survey's mean
with the fitted value there; the criterion is the mean squared
difference over surveys. It measures interpolation inside the window,
whereas `"forward"` measures the extrapolation the estimator performs.

## Usage

``` r
cdd_cv(
  data,
  outcome,
  onset,
  grid = 3:8,
  type = c("forward", "loo"),
  gap = 1,
  max_pre = 2 * max(grid),
  b = 5,
  ages = 20:70,
  order = 1,
  kernel = "triangular",
  controls = NULL,
  continuous = FALSE,
  levels = NULL,
  year = "year",
  age = "age",
  weight = "weight",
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

- grid:

  Candidate `H` values.

- type:

  `"forward"` or `"loo"`.

- gap:

  For `"forward"`, number of waves held out between the training window
  and the predicted wave (1 = predict the next wave).

- max_pre:

  For `"forward"`, use only the `max_pre` most recent pre-event waves as
  training and holdout material (default `2 * max(grid)`), so that the
  criterion describes extrapolation in the period near the event rather
  than over the whole history of the survey. `Inf` uses every pre-event
  wave.

- b:

  Age half-width; respondents aged `a - b` to `a + b` are pooled.

- ages:

  Integer vector of target ages.

- order:

  0 for the kernel-weighted mean, 1 for the local-linear extrapolant.

- kernel:

  Kernel over wave rank, see
  [`cdd_kernel()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_kernel.md).

- controls:

  Character vector of regression terms (e.g.
  `c("factor(race)", "educ")`) entering the extrapolation additively.
  `NULL` for none.

- continuous:

  Logical; treat the outcome as continuous (single equation).

- levels:

  Optional subset of outcome levels to estimate.

- year, age, weight:

  Names of the survey-year, age, and survey-weight columns.

- ...:

  Further arguments passed to
  [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
  for `"forward"`.

## Value

A data frame with `H`, `type`, `order`, `level`, `age`, the held-out
wave (`forward`) and the mean squared prediction error `mse`; the
attribute `"summary"` averages over ages and holdouts.

## Examples

``` r
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
cv <- cdd_cv(d, "natrace", onset = 2015, grid = 3:5, type = "forward",
             ages = c(30, 50), b = 5, levels = 1)
attr(cv, "summary")
#>   H    type level         mse
#> 1 3 forward     1 0.007949001
#> 2 4 forward     1 0.005832076
#> 3 5 forward     1 0.005023827
```
