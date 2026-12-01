# Package index

## Estimation

The estimator, its print and summary methods.

- [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
  : Cohort Discontinuity estimator
- [`summary(`*`<cdd>`*`)`](https://wenhaojiangsoc.github.io/cohortDD/reference/summary.cdd.md)
  : Summarize a cdd fit by outcome level
- [`cdd_bootstrap()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bootstrap.md)
  : Bootstrap standard errors (resampling within cohorts)

## Choosing the extrapolant and window

Estimated mean squared error of the kernel mean and the local-linear fit
for each number of pre-event surveys, forward cross-validation, and the
closed-form comparison in an idealized design.

- [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md)
  : Estimated risk and bandwidth selection for the two extrapolants
- [`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md)
  : Table of the window and extrapolant selection
- [`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md)
  : Cross-validation over the number of pre-event waves
- [`cdd_risk_ideal()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_risk_ideal.md)
  : Closed-form mean squared error and optimal window in the evenly
  spread design

## Placebo and falsification tests

Placebo dates, placebo adjustment, and the breakdown curvature.

- [`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md)
  : Placebo dates
- [`cdd_placebo_summary()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo_summary.md)
  : Placebo summary: dispersion of pseudo-effects
- [`cdd_adjust()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_adjust.md)
  : Placebo adjustment for cohort-specific deviations
- [`cdd_breakdown()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_breakdown.md)
  : Breakdown curvature

## Group and population summaries

Age groups, cohort groups followed across surveys, and the population
average.

- [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md)
  : Age-group, cohort-aligned, and population-average effects
- [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md)
  : Population-average effect
- [`cdd_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_design.md)
  : Run the full design for one outcome

## Plotting

- [`plot_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_bandwidth.md)
  : Plot estimated mean squared error against the number of pre-event
  surveys
- [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md)
  : Plot the design at the aggregate level
- [`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md)
  : Plot the dynamic profile: effect by elapsed time, one line per
  cohort group
- [`plot_estimates()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_estimates.md)
  : Plot a set of estimates with sampling and bias-aware intervals
- [`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md)
  : Plot an age profile of effects
- [`theme_cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/theme_cdd.md)
  : Minimal theme used by the package plots

## Data

- [`gss_ferguson`](https://wenhaojiangsoc.github.io/cohortDD/reference/gss_ferguson.md)
  : General Social Survey extract for the Ferguson example, 1972-2018
- [`ces_police`](https://wenhaojiangsoc.github.io/cohortDD/reference/ces_police.md)
  : Cooperative Election Study extract on attitudes toward the police,
  2016-2022

## Utilities

Kernels, survey weights of the kernel, and anything not listed above.

- [`cdd_kernel()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_kernel.md)
  : Kernel functions over wave rank
- [`wave_weights()`](https://wenhaojiangsoc.github.io/cohortDD/reference/wave_weights.md)
  : Wave weights from a kernel applied to wave rank
