# Cohort Discontinuity Design

`cohortDD` is an R package for the cohort discontinuity design (CDD). A
public event with a date reaches everyone alive at that date, so no
unexposed group exists afterward. The design compares respondents of a
given age in a survey taken after the event with respondents who were
the same age in the surveys just before it, and it uses the trend across
those earlier cohorts to extrapolate what the exposed cohort would have
reported without the event. The gap between the observed mean and the
extrapolated one estimates the effect of the event on that cohort a
given number of years after its onset, and repeating the comparison age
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
bundled extract of the General Social Survey for this case,
`gss_ferguson`. The call below drops the 2014 interviews conducted after
August 9 and estimates the effect on each cohort aged 20 to 70 in 2016,
from a local-linear fit (`order = 1`) through the five surveys before
the event (`H = 5`, the surveys of 2006 to 2014), pooling respondents
within five years of each target age (`b = 5`).

``` r

library(cohortDD)
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)

fit <- cdd(d, outcome = "natrace", onset = 2015, wave = 2016,
           H = 5, order = 1, b = 5, ages = 20:70, levels = 1,
           controls = c("factor(race)", "factor(sex)", "educ"),
           reweight = c("factor(race)", "factor(sex)"))

head(as.data.frame(fit)[, c("age", "cohort", "ate", "se", "lower", "higher")], 4)
#>   age cohort   ate     se  lower higher
#> 1  20   1996 0.211 0.0765 0.0611  0.361
#> 2  21   1995 0.225 0.0705 0.0871  0.363
#> 3  22   1994 0.220 0.0656 0.0911  0.348
#> 4  23   1993 0.220 0.0616 0.0991  0.341
```

Each row is one cohort. The column `ate` is the estimated effect on the
share saying too little, `se` is its standard error, and `lower` and
`higher` bound the 95 percent sampling interval.

``` r

library(patchwork)
titled <- function(p, title) p + ggplot2::labs(title = title) +
  ggplot2::theme(plot.title = ggplot2::element_text(face = "bold", size = 10))

a <- plot_design(d, "natrace", onset = 2015, wave = 2016, H = 5,
                 from = 2000, level = 1, scale = 100) +
  ggplot2::labs(y = "Too little spent on Blacks (%)")
b <- plot_profile(fit, scale = 100, ylab = "Effect in 2016 (points)")
titled(a, "A. The design") | titled(b, "B. The age profile")
```

![Two panels. A: share saying too little is spent on Blacks by survey
year for respondents aged 20 to 70, with the fit through the five
pre-event surveys extended to 2016. B: estimated effect of Ferguson on
that share by age in 2016.](reference/figures/README-example-1.png)

Panel A shows survey means for ages 20 to 70 with 95 percent intervals.
The line is the fit through the five pre-event surveys (shaded), with
its sampling band and, lighter, the worst-case bias, and the arrow is
the gap between its extension and the first survey after the event.
Panel B shows the estimated effect for each cohort by age in 2016, with
the 95 percent sampling interval as the darker band and the bias-aware
interval as the lighter one.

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
| Kernel mean or local-linear fit, and how many pre-event surveys? | [Choosing the extrapolant and the window](https://wenhaojiangsoc.github.io/cohortDD/articles/bandwidth.md) | [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md), [`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md), [`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md) |
| Could the estimate arise without an event? | [Tests and falsification](https://wenhaojiangsoc.github.io/cohortDD/articles/tests.md) | [`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md), [`cdd_adjust()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_adjust.md), [`cdd_placebo_summary()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo_summary.md) |
| Which figures does the package draw? | [Visualization](https://wenhaojiangsoc.github.io/cohortDD/articles/visualization.md) | [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md), [`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md), [`plot_estimates()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_estimates.md), [`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md), [`plot_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_bandwidth.md) |
| How do I summarize by age group or follow cohorts over time? | [Groups, trajectories and population averages](https://wenhaojiangsoc.github.io/cohortDD/articles/groups.md) | [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md), [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md), [`cdd_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_design.md) |
| How does the design relate to a difference-in-differences? | [Replicating a difference-in-differences](https://wenhaojiangsoc.github.io/cohortDD/articles/floyd.md) | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md), [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md) |

## References

Jiang, W., Mark, N., and Wu, L. L. The Cohort Discontinuity Design.
Working paper.

Keskintürk, T. (2026). Generational imprinting: How political events
shape cohorts. *Social Forces*. <doi:10.1093/sf/soag143>
