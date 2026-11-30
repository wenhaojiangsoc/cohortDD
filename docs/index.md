# cohortDD

A period shock reaches everyone alive at the same date, so no unexposed
group exists at that date. The cohort discontinuity design (CDD)
compares respondents of a given age in a survey taken after the shock
with respondents who were the same age in the surveys just before it,
and it uses the trend across those earlier cohorts to extrapolate what
the exposed cohort would have reported without the shock. The gap
between the observed mean and the extrapolated one estimates the effect
of the shock on that cohort, `Delta_c(k)`, at `k` years since onset, and
repeating the comparison age by age gives the effect for every birth
cohort.

The package needs only repeated cross-sectional surveys with the survey
year, the age of the respondent, and a survey weight.

## Installation

``` r

# install.packages("remotes")
remotes::install_github("wenhaojiangsoc/cohortDD")
```

## A minimal example

The bundled extract of the General Social Survey, `gss_culture`,
contains the item on sexual relations between adults of the same sex
(`homosex`, where level 1 is “always wrong”). The share answering
“always wrong” was flat for two decades and fell after the gay-rights
controversy of 1992-93. The shock onset is 1992 and the first exposed
survey is 1993. The call below estimates the effect on each cohort aged
20 to 70 in 1993, using a local-linear fit (`order = 1`) through the
five pre-shock surveys of 1987 to 1991 (`H = 5`) and pooling respondents
within five years of each target age (`b = 5`).

``` r

library(cohortDD)
data(gss_culture)

fit <- cdd(gss_culture, outcome = "homosex", onset = 1992, wave = 1993,
           H = 5, b = 5, order = 1, ages = 20:70, levels = 1,
           controls = c("factor(race)", "factor(sex)", "educ"),
           reweight = c("factor(race)", "factor(sex)"))

head(as.data.frame(fit)[, c("age", "cohort", "ate", "se", "lower", "higher")])
#>   age cohort    ate     se  lower  higher
#> 1  20   1973 -0.175 0.0747 -0.322 -0.0288
#> 2  21   1972 -0.175 0.0723 -0.317 -0.0335
#> 3  22   1971 -0.205 0.0671 -0.337 -0.0738
#> 4  23   1970 -0.174 0.0627 -0.297 -0.0514
#> 5  24   1969 -0.140 0.0597 -0.257 -0.0225
#> 6  25   1968 -0.136 0.0590 -0.252 -0.0205
```

Each row is one cohort. The column `ate` is the estimated effect on the
probability of answering “always wrong”, `se` is its standard error, and
`lower` and `higher` bound the 95 percent confidence interval.

``` r

plot_profile(fit, level = "1", scale = 100, ylab = "Effect (percentage points)")
```

![Estimated effect of the 1992-93 shock on the share answering always
wrong, by age in 1993.](reference/figures/README-profile-1.png)

The line is the estimated effect by age in 1993. The dark band is the 95
percent confidence interval and the light band is the bias-aware
interval, which adds the largest bias the extrapolation can have when
the curvature of the cohort trend is bounded.

## Where to go next

| Question | Article | Main functions |
|----|----|----|
| How do I run the design from start to finish? | [Get started](https://wenhaojiangsoc.github.io/cohortDD/articles/cohortDD.md) | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md), [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md), [`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md) |
| What does the estimator compute, and how are the intervals built? | [The estimator and its inference](https://wenhaojiangsoc.github.io/cohortDD/articles/estimator.md) | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md), [`cdd_breakdown()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_breakdown.md), [`wave_weights()`](https://wenhaojiangsoc.github.io/cohortDD/reference/wave_weights.md) |
| Kernel mean or local-linear fit, and how many pre-shock surveys? | [Choosing the extrapolant and the window](https://wenhaojiangsoc.github.io/cohortDD/articles/bandwidth.md) | [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md), [`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md), [`cdd_risk_ideal()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_risk_ideal.md) |
| Could the estimate arise without a shock? | [Tests and falsification](https://wenhaojiangsoc.github.io/cohortDD/articles/tests.md) | [`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md), [`cdd_adjust()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_adjust.md), [`cdd_placebo_summary()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo_summary.md) |
| Which figures does the package draw? | [Visualization](https://wenhaojiangsoc.github.io/cohortDD/articles/visualization.md) | [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md), [`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md), [`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md), [`plot_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_bandwidth.md) |
| How do I summarize by age group or follow cohorts over time? | [Groups, trajectories and population averages](https://wenhaojiangsoc.github.io/cohortDD/articles/groups.md) | [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md), [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md), [`cdd_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_design.md) |

## Reference

Jiang, W., Mark, N., and Wu, L. L. The Cohort Discontinuity Design.
Working paper.
