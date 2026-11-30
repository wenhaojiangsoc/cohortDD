
<!-- README.md is generated from README.Rmd. Edit README.Rmd, then run
     devtools::build_readme() or rmarkdown::render("README.Rmd"). -->

# cohortDD <img src="man/figures/logo-animated.svg" align="right" height="160" alt="cohortDD logo" />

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

<img src="man/figures/README-profile-1.png" alt="Estimated effect of the 1992-93 shock on the share answering always wrong, by age in 1993." width="100%" />

The line is the estimated effect by age in 1993. The dark band is the 95
percent confidence interval and the light band is the bias-aware
interval, which adds the largest bias the extrapolation can have when
the curvature of the cohort trend is bounded.

## Where to go next

| Question | Article | Main functions |
|----|----|----|
| How do I run the design from start to finish? | [Get started](articles/cohortDD.html) | `cdd()`, `plot_design()`, `plot_profile()` |
| What does the estimator compute, and how are the intervals built? | [The estimator and its inference](articles/estimator.html) | `cdd()`, `cdd_breakdown()`, `wave_weights()` |
| Kernel mean or local-linear fit, and how many pre-shock surveys? | [Choosing the extrapolant and the window](articles/bandwidth.html) | `cdd_bandwidth()`, `cdd_cv()`, `cdd_risk_ideal()` |
| Could the estimate arise without a shock? | [Tests and falsification](articles/tests.html) | `cdd_placebo()`, `cdd_adjust()`, `cdd_placebo_summary()` |
| Which figures does the package draw? | [Visualization](articles/visualization.html) | `plot_design()`, `plot_profile()`, `plot_dynamics()`, `plot_bandwidth()` |
| How do I summarize by age group or follow cohorts over time? | [Groups, trajectories and population averages](articles/groups.html) | `cdd_groups()`, `cdd_popavg()`, `cdd_design()` |

## Reference

Jiang, W., Mark, N., and Wu, L. L. The Cohort Discontinuity Design.
Working paper.
