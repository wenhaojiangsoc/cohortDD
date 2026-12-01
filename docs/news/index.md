# Changelog

## cohortDD 0.2.4

- [`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md)
  also marks in bold the smallest leave-one-out error and the smallest
  forward cross-validation error of each extrapolant’s block.

## cohortDD 0.2.3

- `cdd_cv(type = "loo")` now computes the survey-level leave-one-out
  criterion: each window survey is dropped in turn, the extrapolant of
  the given `order` is fitted through the others with the window’s
  kernel weights, and the dropped survey’s mean is compared with its
  fitted value. The earlier version ignored `order` and the kernel and
  was on the scale of individual responses.
- [`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md)
  returns an `order` column, and
  [`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md)
  shows a leave-one-out row and a forward cross-validation row in each
  extrapolant’s block.

## cohortDD 0.2.2

- The bundled General Social Survey extract is renamed `gss_ferguson`
  and reduced to the Ferguson case: surveys 1972 to 2018, the two
  outcome items, and four items for negative-control checks.
  `gss_culture` no longer exists.
- The documentation now runs on one example, Ferguson in the GSS, plus
  the separate George Floyd replication with `ces_police`.
  [`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md)
  is redrawn in the style of the other figures.

## cohortDD 0.2.1

- Composition weights (`reweight`) now use only the surveys up to the
  exposed one. Before this fix, surveys fielded after the exposed survey
  entered the weighting model, so estimates that used `reweight` with
  later surveys in the data change slightly (the Ferguson example moves
  from 17.2 to 16.7 points) and no longer depend on which later surveys
  are present.

## cohortDD 0.2.0

- Exact worst-case bias factor (`bb_star`),
  [`plot_estimates()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_estimates.md),
  [`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md),
  a redrawn
  [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md),
  and the Ferguson items in `gss_culture`.
