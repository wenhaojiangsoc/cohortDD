# Changelog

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
