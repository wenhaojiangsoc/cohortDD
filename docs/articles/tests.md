# Tests and falsification

The design rests on one assumption that cannot be verified directly:
without the event, the cohort trend at a fixed age would have continued
smoothly into the exposed survey. This article collects the checks that
probe this assumption. For each check it states what is being tested,
how to run it, and how to read the result.

| Check | What it asks | Function |
|----|----|----|
| Placebo dates | Does the design find effects at dates when nothing happened? | [`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md), [`cdd_placebo_summary()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo_summary.md) |
| Placebo adjustment | Does the conclusion survive removing each cohort’s usual deviation? | [`cdd_adjust()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_adjust.md) |
| Permutation test | Is the effect distinguishable from zero without a normal approximation? | `cdd(permutation = TRUE)` |
| Negative-control outcomes | Do outcomes that the event should not affect stay put? | [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md) on other outcomes |
| Breakdown curvature | How much curvature in the cohort trend would overturn the conclusion? | [`cdd_breakdown()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_breakdown.md) |

``` r

library(cohortDD)
library(ggplot2)
library(patchwork)
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)

ctrl <- c("factor(race)", "factor(sex)", "educ")
comp <- c("factor(race)", "factor(sex)")
titled <- function(p, title) p + labs(title = title) + theme(plot.title = element_text(face = "bold", size = 10))
```

The running example is the case of the [Get
started](https://wenhaojiangsoc.github.io/cohortDD/articles/cohortDD.md)
article: Ferguson in the General Social Survey, the share saying too
little is spent on improving the conditions of Blacks (`natrace`, level
1), onset 2015, and exposed survey 2016, with the local-linear fit
through five pre-event surveys.

## Placebo dates

**What it tests.** A placebo date is a survey before the event, treated
as if it had been the first survey after one. Running the design there
should give an estimate near zero, because the cohort trend should
simply continue. Placebo estimates that are far from zero indicate that
the extrapolation fails in ordinary times, through curvature in the
cohort trend or through year-to-year disturbances that move one survey
relative to its neighbours.

**How to run it.**
[`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md)
applies
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md) at
each placebo date. Each date is a pair `c(onset, wave)`: the pair
`c(2011, 2012)` treats the 2012 survey as the first exposed one and uses
the five surveys before it as the window. All other arguments are passed
to [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
and should equal those of the main estimate, so that the placebo
estimates describe the same estimator.

``` r

main <- cdd(d, "natrace", onset = 2015, wave = 2016, H = 5, b = 5, order = 1,
            ages = 20:70, levels = 1, controls = ctrl, reweight = comp)

dates <- list(c(2005, 2006), c(2007, 2008), c(2009, 2010), c(2011, 2012), c(2013, 2014))
pl <- cdd_placebo(d, "natrace", dates = dates, H = 5, b = 5, order = 1,
                  ages = 20:70, levels = 1, controls = ctrl, reweight = comp)

head(pl[, c("onset", "wave", "age", "cohort", "ate", "se")])
#>   onset wave age cohort     ate     se
#> 1  2005 2006  20   1986  0.0272 0.0723
#> 2  2005 2006  21   1985  0.0350 0.0664
#> 3  2005 2006  22   1984  0.0280 0.0613
#> 4  2005 2006  23   1983  0.0127 0.0584
#> 5  2005 2006  24   1982 -0.0252 0.0568
#> 6  2005 2006  25   1981 -0.0215 0.0549
```

The result stacks the output of
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
for the placebo dates and adds the columns `onset` and `wave`. A date
that does not have `H` earlier surveys is skipped with a warning.

**How to read it.** The figure sets the placebo dates beside the real
one in two ways. Panel A reduces each date to one number, the effect on
everyone aged 20 to 70 from
[`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md),
with open markers for the placebo dates. Panel B overlays the age
profiles: the five placebo profiles as thin lines and the profile at the
real date with its bands.

``` r

pop <- function(p) cdd_popavg(d, "natrace", onset = p[1], waves = p[2], H = 5, order = 1,
                              levels = 1, controls = ctrl, reweight = comp)
pre  <- do.call(rbind, lapply(dates, pop)); real <- pop(c(2015, 2016))
both <- rbind(cbind(placebo = TRUE, pre), cbind(placebo = FALSE, real))

a <- plot_estimates(both, by = "wave", open = "placebo", scale = 100, vline = 2014.6,
                    xlab = "Survey treated as the first one after an event", ylab = "Estimate (points)") +
  scale_x_continuous(breaks = seq(2006, 2016, 2))
b <- plot_profile(main, scale = 100, ylab = "Estimate (points)") +
  geom_line(data = pl, aes(age, 100 * ate, group = wave), colour = "grey55", linewidth = 0.35)
titled(a, "A. Everyone aged 20 to 70") | titled(b, "B. By age: placebo dates (grey) and 2016")
```

![Two panels. A: population estimates at five placebo dates and at the
2016 survey. B: age profiles at the placebo dates and at the real
date.](tests_files/figure-html/placebo-plot-1.png)

The placebo estimates are 2.6, 3.7, -7.4, 1.4, 2.1 points, against 16.7
at the real date. One of them, at 2010, lies outside its own sampling
interval: the share saying too little was lower in that survey than in
those around it, and no choice of window removes it. Disturbances of
this kind, shared by everyone interviewed in one year, are not captured
by a sampling interval, so the spread of the placebo estimates is the
more appropriate yardstick. Their standard deviation is 4.5 points, and
the estimate at the real date is 3.7 times that.

[`cdd_placebo_summary()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo_summary.md)
reduces the age-by-age placebo estimates to a few numbers.

``` r

cdd_placebo_summary(pl)
#>   level   n     sd mean_abs   q025  q975
#> 1     1 255 0.0614   0.0459 -0.149 0.109

c(mean_main = mean(main$ate), mean_abs_main = mean(abs(main$ate)))
#>     mean_main mean_abs_main 
#>         0.166         0.166
```

`n` is the number of placebo estimates (ages times dates), `sd` is their
standard deviation, `mean_abs` is their mean absolute value, and `q025`
and `q975` are their 2.5 and 97.5 percent quantiles. If `sd` is much
larger than the typical standard error reported by
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md),
the standard errors understate the variability of the design, and the
main estimates should lie outside the interval from `q025` to `q975` if
the effect is to be distinguished from ordinary fluctuations.

One caution applies to choosing the dates. A survey that was itself
affected by an earlier event should not sit in the window of a later
placebo date, because it raises or lowers the fitted trend and produces
a spurious estimate at the dates that follow it.

## Placebo adjustment

**What it tests.** Some cohorts may sit persistently above or below the
trend of their neighbours for reasons unrelated to the event. Such a
deviation travels with the cohort from survey to survey, so it appears
in the placebo estimates for that cohort as well as in the main
estimate. The placebo adjustment subtracts it, and the check asks
whether the conclusion survives the correction.

**How to run it.**
[`cdd_adjust()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_adjust.md)
takes the main fit and the placebo output. For each cohort it computes
the mean placebo estimate across the placebo dates at which that cohort
was estimated, subtracts it from the main estimate, and adds the
variance of that mean to the variance of the main estimate.

``` r

adj <- cdd_adjust(main, pl)
adj[adj$age %in% c(25, 35, 45, 55, 65),
    c("age", "cohort", "ate", "se", "delta", "n_p", "ate_adj", "se_adj")]
#>    age cohort   ate     se   delta n_p ate_adj se_adj
#> 6   25   1991 0.220 0.0575 -0.0037   2   0.224 0.0782
#> 16  35   1981 0.187 0.0594 -0.0162   5   0.203 0.0646
#> 26  45   1971 0.130 0.0582  0.0212   5   0.109 0.0633
#> 36  55   1961 0.211 0.0519  0.0164   5   0.194 0.0568
#> 46  65   1951 0.109 0.0628 -0.0031   5   0.112 0.0678
```

`delta` is the mean placebo estimate for the cohort, `n_p` is the number
of placebo dates that contribute to it, `ate_adj` is `ate - delta`, and
`se_adj` is the adjusted standard error, which is never smaller than
`se`. Matching is by birth cohort and not by age, and a cohort that
falls outside the age range at every placebo date has no adjustment and
gets `NA`.

**How to read it.**

``` r

prof <- rbind(
  data.frame(age = adj$age, level = adj$level, ate = adj$ate, lower = adj$lower,
             higher = adj$higher, version = "A. Unadjusted"),
  data.frame(age = adj$age, level = adj$level, ate = adj$ate_adj, lower = adj$lower_adj,
             higher = adj$higher_adj, version = "B. Placebo-adjusted")
)
plot_profile(prof, scale = 100, honest = FALSE, facet = "version", ylab = "Effect (points)")
```

![Unadjusted and placebo-adjusted age profiles, side by
side.](tests_files/figure-html/adjust-plot-1.png)

If the adjusted profile is close to the unadjusted one, persistent
cohort deviations do not explain the estimate. A large change at
particular ages points to cohorts that were already unusual before the
event. The adjusted intervals are wider because the correction is itself
estimated.

## Permutation test

**What it tests.** The sharp null hypothesis says that the event changed
no respondent’s outcome. If it holds, and the fitted cohort trend is
correct, the deviations of the exposed respondents from the extrapolated
trend come from the same distribution as the residuals of the pre-event
respondents. The permutation test compares the two sets of deviations
without relying on a normal approximation, which matters when the number
of exposed respondents in an age band is small or the outcome is rare.

**How to run it.** Set `permutation = TRUE` in
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md);
`R` is the number of random relabellings.

``` r

set.seed(1)
fit_perm <- cdd(d, "natrace", onset = 2015, wave = 2016, H = 5, b = 5, order = 1,
                ages = c(25, 45, 65), levels = 1, permutation = TRUE, R = 2000)
as.data.frame(fit_perm)[, c("age", "ate", "se", "lower", "higher",
                            "p_perm", "lower_perm", "higher_perm")]
#>   age   ate     se   lower higher p_perm lower_perm higher_perm
#> 1  25 0.193 0.0605  0.0744  0.311  0.001     0.1085       0.278
#> 2  45 0.137 0.0600  0.0197  0.255  0.005     0.0421       0.226
#> 3  65 0.102 0.0640 -0.0236  0.227  0.026     0.0117       0.190
```

**How to read it.** `p_perm` is the two-sided permutation p-value, the
share of relabellings in which the weighted mean difference is at least
as large in absolute value as the observed one; with `R` relabellings it
cannot be smaller than one over `R` plus one. The test treats the
extrapolated counterfactual as known and leaves out the uncertainty in
estimating it. For this reason the permutation interval is narrower than
the sampling interval, and the test is best used as a check on the
distributional approximation for the exposed sample, with conclusions
based on the sampling and bias-aware intervals.

## Negative-control outcomes

**What it tests.** A negative-control outcome is an item that the event
should not have moved. If the design finds an effect on it at the date
of the event, something other than the event changed between the
pre-event surveys and the exposed survey, for example the survey
procedures, the composition of the sample, or the general political
climate.

**How to run it.** Run the same specification on the control outcomes.
`gss_ferguson` carries four: spending on the environment (`natenvir`,
from the same battery of spending questions as the outcome), whether
most people can be trusted (`trust`), general happiness (`happy`), and
whether premarital sex is wrong (`premarsx`). The choice of controls is
a substantive judgment and should be made before looking at the results.

``` r

nc <- do.call(rbind, lapply(c("natrace", "natenvir", "trust", "happy", "premarsx"), function(v) {
  dv <- d[!is.na(d[[v]]), ]
  x <- cdd_popavg(dv, v, onset = 2015, waves = 2016, H = 5, order = 1, levels = 1,
                  controls = ctrl, reweight = comp)
  sd0 <- sd(dv[[v]][dv$year %in% 2006:2014] == 1)          # pre-event SD of the plotted response
  for (k in c("ate", "lower", "higher", "honest_lower", "honest_higher")) x[[k]] <- x[[k]] / sd0
  cbind(outcome = v, control = v != "natrace", x)
}))
nc$outcome <- factor(nc$outcome, levels = nc$outcome)
plot_estimates(nc, by = "outcome", open = "control", xlab = "Outcome (open markers: negative controls)",
               ylab = "Estimate in 2016 (pre-event SDs)")
```

![Estimates for the outcome and four negative-control items at the 2016
survey, in standard deviations.](tests_files/figure-html/negative-1.png)

``` r

nc[, c("outcome", "ate", "lower", "higher", "n1")]
#>    outcome       ate   lower higher   n1
#> 1  natrace  0.345551  0.2348 0.4563 1124
#> 2 natenvir  0.132908  0.0218 0.2440 1220
#> 3    trust  0.034153 -0.0535 0.1218 1680
#> 4    happy -0.048157 -0.1252 0.0289 2444
#> 5 premarsx -0.000927 -0.0897 0.0879 1573
```

**How to read it.** Each item is coded as the share giving its first
response and scaled by that share’s standard deviation before the event,
so that the items are comparable. The first row is the outcome of
interest and the open markers are the controls. For each control the
interval should include zero, and one control that misses it narrowly is
not alarming when several are examined. A pattern of nonzero estimates
across controls would be a warning that the exposed survey differs from
its predecessors for reasons other than the event. Here spending on the
environment, the control closest in format to the outcome, is 0.13
standard deviations with an interval that just excludes zero, against
0.35 for the outcome, and the other three controls are close to zero.

## Breakdown curvature

The breakdown curvature is the smallest bound `M` on the curvature of
the cohort trend at which the bias-aware interval includes zero. It is
described in [The estimator and its
inference](https://wenhaojiangsoc.github.io/cohortDD/articles/estimator.md)
and is listed here because it answers a falsification question: how far
from linear would the cohort trend have to be for the estimate to be
explained by extrapolation bias alone?

``` r

brk <- cdd_breakdown(real)
brk[, c("ate", "se", "bb", "curv", "M0")]
#>     ate     se   bb     curv      M0
#> 1 0.167 0.0274 24.7 0.000172 0.00461
```

Compare `M0` with `curv`, the curvature calibrated from the pre-event
surveys. Here `M0` is 27 times `curv`, so the conclusion tolerates far
more curvature than the pre-event period shows. An `M0` of zero would
mean that the sampling interval already includes zero.

## Putting the checks together

No single check establishes the assumption. Each one rules out a
different alternative explanation: placebo dates address ordinary
fluctuations of the design, the placebo adjustment addresses persistent
cohort deviations, negative controls address changes that coincide with
the event, and the breakdown curvature addresses nonlinearity of the
cohort trend. An estimate that passes all of them is harder to attribute
to anything other than the event.
