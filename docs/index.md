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

The example is the killing of Michael Brown in Ferguson, Missouri, on
August 9, 2014, and the share of Americans who say the country spends
too little on improving the conditions of Blacks. The data are the
bundled extract of the General Social Survey, `gss_culture`. The call
below drops the 2014 interviews conducted after August 9 and estimates
the effect on each cohort aged 20 to 70 in 2016, from a local-linear fit
(`order = 1`) through the five surveys before the event (`H = 5`, the
surveys of 2006 to 2014), pooling respondents within five years of each
target age (`b = 5`).

``` r

library(cohortDD)
data(gss_culture)
d <- subset(gss_culture, age <= 84 & post_ferguson14 == 0)

fit <- cdd(d, outcome = "natrace", onset = 2015, wave = 2016,
           H = 5, order = 1, b = 5, ages = 20:70, levels = 1,
           controls = c("factor(race)", "factor(sex)", "educ"),
           reweight = c("factor(race)", "factor(sex)"))

head(as.data.frame(fit)[, c("age", "cohort", "ate", "se", "lower", "higher")], 4)
#>   age cohort   ate     se  lower higher
#> 1  20   1996 0.213 0.0762 0.0638  0.363
#> 2  21   1995 0.226 0.0704 0.0876  0.363
#> 3  22   1994 0.219 0.0653 0.0908  0.347
#> 4  23   1993 0.218 0.0613 0.0975  0.338
```

Each row is one cohort. The column `ate` is the estimated effect on the
share saying too little, `se` is its standard error, and `lower` and
`higher` bound the 95 percent sampling interval.

``` r

plot_design(subset(d, year <= 2018), "natrace", onset = 2015, wave = 2016, H = 5,
            from = 2000, level = 1, scale = 100) +
  ggplot2::labs(y = "Too little spent on Blacks (%)")
```

``` r

groups <- cdd_groups(d, "natrace", onset = 2015, wave = 2016, H = 5, order = 1, levels = 1,
                     controls = c("factor(race)", "factor(sex)", "educ"),
                     reweight = c("factor(race)", "factor(sex)"), align = "interview")
plot_profile(fit, groups = groups, scale = 100, ylab = "Effect (points)")
```

[TABLE]

[`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md)
shows the comparison for all ages pooled, and
[`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md)
shows it cohort by cohort. The share saying too little was about 17
points above the extrapolated trend in 2016, and the profile is positive
at every age: adults in their sixties moved as much as adults in their
twenties. A comparison of the young with the old would report a
difference near zero for this pattern, the same number it would report
had nobody moved. The [Get
started](https://wenhaojiangsoc.github.io/cohortDD/articles/cohortDD.md)
article goes through this case one specification at a time.

## Where to go next

| Question | Article | Main functions |
|----|----|----|
| What does each specification do, on one worked case? | [Get started](https://wenhaojiangsoc.github.io/cohortDD/articles/cohortDD.md) | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md), [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md), [`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md), [`plot_estimates()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_estimates.md) |
| What does the estimator compute, and how are the intervals built? | [The estimator and its inference](https://wenhaojiangsoc.github.io/cohortDD/articles/estimator.md) | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md), [`cdd_breakdown()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_breakdown.md), [`wave_weights()`](https://wenhaojiangsoc.github.io/cohortDD/reference/wave_weights.md) |
| Kernel mean or local-linear fit, and how many pre-shock surveys? | [Choosing the extrapolant and the window](https://wenhaojiangsoc.github.io/cohortDD/articles/bandwidth.md) | [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md), [`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md), [`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md) |
| Could the estimate arise without a shock? | [Tests and falsification](https://wenhaojiangsoc.github.io/cohortDD/articles/tests.md) | [`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md), [`cdd_adjust()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_adjust.md), [`cdd_placebo_summary()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo_summary.md) |
| Which figures does the package draw? | [Visualization](https://wenhaojiangsoc.github.io/cohortDD/articles/visualization.md) | [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md), [`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md), [`plot_estimates()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_estimates.md), [`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md), [`plot_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_bandwidth.md) |
| How do I summarize by age group or follow cohorts over time? | [Groups, trajectories and population averages](https://wenhaojiangsoc.github.io/cohortDD/articles/groups.md) | [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md), [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md), [`cdd_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_design.md) |
| How does the design relate to a difference-in-differences? | [Replicating a difference-in-differences](https://wenhaojiangsoc.github.io/cohortDD/articles/floyd.md) | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md), [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md) |

## References

Jiang, W., Mark, N., and Wu, L. L. The Cohort Discontinuity Design.
Working paper.

Keskintürk, T. (2026). Generational imprinting: How political events
shape cohorts. *Social Forces*. <doi:10.1093/sf/soag143>
