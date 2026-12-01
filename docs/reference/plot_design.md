# Plot the design at the aggregate level

Survey means of the outcome for a given age range, each with its
sampling interval; the kernel-weighted fit through the `H` pre-event
surveys and its extension to the exposed survey; the extrapolated
counterfactual (a filled point); and the gap between it and the observed
mean (an arrow labeled with its value). Observed means are filled before
the event and open after.

## Usage

``` r
plot_design(
  data,
  outcome,
  onset,
  wave,
  H = 5,
  lo = 20,
  hi = 70,
  from = NULL,
  level = NULL,
  scale = 1,
  kernel = "triangular",
  year = "year",
  age = "age",
  weight = "weight",
  col_fit = "#00539B",
  col_window = "#EEF3F9",
  col_cf = "grey35",
  col_point = "black",
  digits = 1,
  gap_pad = 0.025,
  order = 1,
  bands = TRUE,
  M = NULL,
  conf = 0.95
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

- H:

  Number of pre-event waves (the bandwidth in waves).

- lo, hi:

  Age range of respondents to pool.

- from:

  First wave to display.

- level:

  Level of a categorical outcome to plot as a share (`NULL` for
  continuous).

- scale:

  Multiply by this.

- kernel:

  Kernel over wave rank, see
  [`cdd_kernel()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_kernel.md).

- year, age, weight:

  Names of the survey-year, age, and survey-weight columns.

- col_fit:

  Colour of the fit, its bands, and the counterfactual point.

- col_window:

  Fill of the pre-event window.

- col_cf:

  Colour of the gap arrow and its label.

- col_point:

  Colour of the survey means (filled before the onset, open after).

- digits:

  Digits for the gap label.

- gap_pad:

  Fraction of the vertical range by which the gap arrow is shortened at
  each end, so that it stops at the edges of the two points.

- order:

  0 for the kernel-weighted mean, 1 for the local-linear extrapolant.

- bands:

  Logical; draw the sampling band and the bias band of the fit and the
  sampling intervals of the survey means.

- M:

  Optional curvature bound used for the bias-aware interval. If `NULL`
  the rule-of-thumb curvature estimated at each age is used.

- conf:

  Confidence level for intervals.

## Value

A ggplot object. The attribute `"values"` holds the counterfactual, the
observed mean, the gap, the calibrated `M`, and the bias at the exposed
survey.

## Details

With `bands = TRUE` the fit carries two bands. The darker one is its
sampling band. The lighter one adds the worst-case bias of the fit at
each point, so it widens along the extension. For the local-linear fit
(`order = 1`) the bias is the curvature bound `M` times the bias factor
of the fit at that point. For the kernel mean (`order = 0`) it is the
slope bias, the absolute slope of the pre-event series times the
distance from the weighted centre of the window, plus the curvature
term. When `M` is `NULL` both the curvature and the slope are calibrated
as in
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md),
from a quadratic in survey year fitted to all pre-event surveys. The
figure uses no covariates and no composition weights, so its gap is the
raw one.

## Examples

``` r
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
plot_design(d, "natrace", onset = 2015, wave = 2016, H = 5, from = 2000, level = 1, scale = 100)
```
