
<!-- README.md is generated from README.Rmd. Edit README.Rmd, then run
     devtools::build_readme() or rmarkdown::render("README.Rmd"). -->

# Cohort Discontinuity Design <img src="man/figures/logo-animated.svg" align="right" height="160" alt="cohortDD logo" />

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

<img src="man/figures/README-example-1.png" alt="Two panels. A: share saying too little is spent on Blacks by survey year for respondents aged 20 to 70, with the fit through the five pre-event surveys extended to 2016. B: estimated effect of Ferguson on that share by age in 2016." width="100%" />

Panel A shows survey means for ages 20 to 70 with 95 percent intervals.
The line is the fit through the five pre-event surveys (shaded), with
its sampling band and, lighter, the worst-case bias, and the arrow is
the gap between its extension and the first survey after the event.
Panel B shows the estimated effect for each cohort by age in 2016, with
the 95 percent sampling interval as the darker band and the bias-aware
interval as the lighter one.

`plot_design()` shows the comparison for all ages pooled, and
`plot_profile()` shows it cohort by cohort. The share saying too little
was about 17 points above the extrapolated trend in 2016, and the
profile is positive at every age: adults in their sixties moved as much
as adults in their twenties. A comparison of the young with the old
would report a difference near zero for this pattern, the same number it
would report had nobody moved. The [Get started](articles/cohortDD.html)
article goes through this case one specification at a time.

## Where to go next

| Question | Article | Main functions |
|----|----|----|
| What does each specification do, on one worked case? | [Get started](articles/cohortDD.html) | `cdd()`, `cdd_popavg()`, `cdd_bandwidth_table()`, `plot_estimates()` |
| What does the estimator compute, and how are the intervals built? | [The estimator and its inference](articles/estimator.html) | `cdd()`, `cdd_breakdown()`, `wave_weights()` |
| Kernel mean or local-linear fit, and how many pre-event surveys? | [Choosing the extrapolant and the window](articles/bandwidth.html) | `cdd_bandwidth()`, `cdd_bandwidth_table()`, `cdd_cv()` |
| Could the estimate arise without an event? | [Tests and falsification](articles/tests.html) | `cdd_placebo()`, `cdd_adjust()`, `cdd_placebo_summary()` |
| Which figures does the package draw? | [Visualization](articles/visualization.html) | `plot_design()`, `plot_profile()`, `plot_estimates()`, `plot_dynamics()`, `plot_bandwidth()` |
| How do I summarize by age group or follow cohorts over time? | [Groups, trajectories and population averages](articles/groups.html) | `cdd_groups()`, `cdd_popavg()`, `cdd_design()` |
| How does the design relate to a difference-in-differences? | [Replicating a difference-in-differences](articles/floyd.html) | `cdd()`, `cdd_groups()` |

## References

Jiang, W., Mark, N., and Wu, L. L. Who Responds to an Unsettled Time,
and for How Long? The Cohort Discontinuity Design and the Age Profile of
Cultural Change. Working paper.
[PDF](https://wenhaojiangsoc.github.io/assets/pdf/Jiang%20Mark%20Wu%20Cohort%20Discontinuity%20Design.pdf)

Keskintürk, T. (2026). Generational imprinting: How political events
shape cohorts. *Social Forces*. <doi:10.1093/sf/soag143>

Wu, L. L., Mark, N. D. E., and Hill, J. (2026). The effect of the Great
Recession on U.S. fertility: Causal estimates from a novel cohort
discontinuity design. *Demography* 63(3): 813–841.
