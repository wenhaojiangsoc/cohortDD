# Cohort Discontinuity Design

`cohortDD` is an R package for the cohort discontinuity design (CDD). A
period shock reaches everyone alive at the same date, so no unexposed
group exists at that date. The design compares respondents of a given
age in a survey taken after the shock with respondents who were the same
age in the surveys just before it, and it uses the trend across those
earlier cohorts to extrapolate what the exposed cohort would have
reported without the shock. The gap between the observed mean and the
extrapolated one estimates the effect of the shock on that cohort,
`Delta_c(k)`, at `k` years since onset, and repeating the comparison age
by age gives the effect for every birth cohort.

The package needs only repeated cross-sectional surveys with the survey
year, the age of the respondent, and a survey weight.

## Installation

``` r

# install.packages("remotes")
remotes::install_github("wenhaojiangsoc/cohortDD")
```

## A minimal example

The running example is the killing of George Floyd on May 25, 2020 and
its effect on how safe the police make people feel. Keskintürk (2026)
studied it with a difference-in-differences between young and older
respondents, and the example here estimates the response of every
cohort. The bundled extract of the Cooperative Election Study,
`ces_police`, contains non-Hispanic White respondents of 2016, 2018,
2020 and 2022. The outcome `unsafe` is the answer to “Do the police make
you feel safe?”, coded from 0 (mostly safe) to 1 (mostly unsafe).

The item was asked once before the shock, in 2016, and then in 2020 and
2022. With one pre-shock survey (`H = 1`) the only available extrapolant
is the kernel mean (`order = 0`): each cohort in 2020 is compared with
respondents who were the same age in 2016. The call below estimates the
effect on each cohort aged 20 to 70 in 2020, pooling respondents within
two years of each target age (`b = 2`).

``` r

library(cohortDD)
data(ces_police)

fit <- cdd(ces_police, outcome = "unsafe", onset = 2020, wave = 2020,
           H = 1, b = 2, order = 0, ages = 20:70, continuous = TRUE,
           controls = c("factor(sex)", "factor(educ)"),
           reweight = "factor(sex)")

head(as.data.frame(fit)[, c("age", "cohort", "ate", "se", "lower", "higher")])
#>   age cohort    ate     se  lower higher
#> 1  20   2000 0.1073 0.0170 0.0741  0.141
#> 2  21   1999 0.1078 0.0161 0.0763  0.139
#> 3  22   1998 0.0996 0.0148 0.0706  0.129
#> 4  23   1997 0.0966 0.0133 0.0704  0.123
#> 5  24   1996 0.0950 0.0123 0.0709  0.119
#> 6  25   1995 0.0915 0.0117 0.0685  0.114
```

Each row is one cohort. The column `ate` is the estimated effect on the
0-1 scale, `se` is its standard error, and `lower` and `higher` bound
the 95 percent confidence interval.

``` r

plot_design(ces_police, "unsafe", onset = 2020, wave = 2020, H = 1, digits = 3) +
  ggplot2::scale_x_continuous(breaks = c(2016, 2020, 2022)) +
  ggplot2::labs(y = "Feeling unsafe (0-1 scale)")
```

``` r

plot_profile(fit, honest = FALSE, ylab = "Effect on feeling unsafe (0-1 scale)")
```

[TABLE]

[`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md)
shows the comparison for all ages pooled, and
[`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md)
shows it cohort by cohort. Cohorts younger than about 45 moved toward
feeling unsafe, by up to 0.1 on the 0-1 scale (0.4 of a pre-shock
standard deviation), and older cohorts did not move. A young-versus-old
difference-in-differences reports one number for this pattern; the
profile shows where the response stops.

## Where to go next

| Question | Article | Main functions |
|----|----|----|
| How do I run the design from start to finish? | [Get started](https://wenhaojiangsoc.github.io/cohortDD/articles/cohortDD.md) | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md), [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md), [`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md) |
| What does the estimator compute, and how are the intervals built? | [The estimator and its inference](https://wenhaojiangsoc.github.io/cohortDD/articles/estimator.md) | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md), [`cdd_breakdown()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_breakdown.md), [`wave_weights()`](https://wenhaojiangsoc.github.io/cohortDD/reference/wave_weights.md) |
| Kernel mean or local-linear fit, and how many pre-shock surveys? | [Choosing the extrapolant and the window](https://wenhaojiangsoc.github.io/cohortDD/articles/bandwidth.md) | [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md), [`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md), [`cdd_risk_ideal()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_risk_ideal.md) |
| Could the estimate arise without a shock? | [Tests and falsification](https://wenhaojiangsoc.github.io/cohortDD/articles/tests.md) | [`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md), [`cdd_adjust()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_adjust.md), [`cdd_placebo_summary()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo_summary.md) |
| Which figures does the package draw? | [Visualization](https://wenhaojiangsoc.github.io/cohortDD/articles/visualization.md) | [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md), [`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md), [`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md), [`plot_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_bandwidth.md) |
| How do I summarize by age group or follow cohorts over time? | [Groups, trajectories and population averages](https://wenhaojiangsoc.github.io/cohortDD/articles/groups.md) | [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md), [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md), [`cdd_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_design.md) |

## References

Jiang, W., Mark, N., and Wu, L. L. The Cohort Discontinuity Design.
Working paper.

Keskintürk, T. (2026). Generational imprinting: How political events
shape cohorts. *Social Forces*. <doi:10.1093/sf/soag143>
