# Get started with cohortDD

This article walks through one complete analysis and changes one
specification at a time, so that the role of each argument can be seen
on the same estimate. The case is the killing of Michael Brown in
Ferguson, Missouri, on August 9, 2014, and the year of protest that
followed. The outcome is the share of Americans who say the country
spends too little on improving the conditions of Blacks, in the General
Social Survey (GSS). It is the most complete of the applications in the
article that accompanies the package, with five surveys before the
event, two after it, and respondents of every age.

## The design in one paragraph

An event with a date reaches everyone alive at that date, so no
unexposed group exists afterward. The cohort discontinuity design holds
age fixed instead and compares birth cohorts. Respondents aged 30 in the
first survey after the event belong to one cohort, and respondents aged
30 in each earlier survey belong to earlier cohorts who reached that age
before the event. The answers of those earlier cohorts trace a trend at
age 30, the design extends that trend to the exposed cohort, and the
estimate is the difference between what the exposed cohort reports and
what the trend predicts. Repeating the comparison at every age gives the
response of every cohort.

## The question and the data

`gss_ferguson` is the extract of the cumulative GSS for this case, with
one row per respondent. The design needs three columns, the survey year,
the age of the respondent, and a survey weight, whose default names are
`year`, `age`, and `weight`. The item `natrace` is coded 1 for too
little, 2 for about right, and 3 for too much, and the GSS asks it of a
random part of each sample.

``` r

library(cohortDD)
library(patchwork)
data(gss_ferguson)

gss_ferguson[gss_ferguson$year == 2016 & !is.na(gss_ferguson$natrace), ][1:4,
             c("year", "age", "sex", "race", "educ", "weight", "natrace", "helpblk")]
#>       year age sex race educ weight natrace helpblk
#> 59242 2016  47   1    1   16  0.727       1      NA
#> 59243 2016  61   1    1   12  0.338       1       3
#> 59244 2016  72   1    1   16  1.391       2       5
#> 59245 2016  43   2    1   12  1.248       2      NA

# a small helper that gives a panel its lettered title
titled <- function(p, title) p + ggplot2::labs(title = title) +
  ggplot2::theme(plot.title = ggplot2::element_text(face = "bold", size = 10))
```

## The onset and the straddling survey

The 2014 GSS was in the field from March to October, so some of its
interviews took place after August 9. Those respondents are neither
unexposed nor a usable exposed sample, and the column `post_ferguson14`
flags them so that they can be dropped. The remaining 2014 interviews
form the last survey before the event, and 2016 is the first survey
after it. Setting `onset = 2015` tells the package that every survey
before 2015 is a pre-event survey.

``` r

d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
table(d$year[!is.na(d$natrace) & d$year >= 2006 & d$year <= 2018])
#> 
#> 2006 2008 2010 2012 2014 2016 2018 
#> 1313  863  873  864  881 1267 1043
```

[`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md)
draws the comparison for respondents of all ages pooled. Each survey
mean carries its 95 percent interval, the line is the fit through the
five pre-event surveys, and the arrow is the gap between its extension
and the first survey after the event. The darker band around the fit is
its sampling band, and the lighter band adds the largest bias the fit
could have under the calibrated curvature, which is small here because
the series was close to a straight line before 2014. Panel A shows the
spending item and panel B a second item on the same question, a
five-point scale from “government should help Blacks” (1) to “no special
treatment” (5), on which lower values favor help.

``` r

a <- plot_design(d, "natrace", onset = 2015, wave = 2016, H = 5,
                 from = 2000, level = 1, scale = 100) +
  ggplot2::labs(y = "Too little spent on Blacks (%)")
b <- plot_design(d, "helpblk", onset = 2015, wave = 2016, H = 5, from = 2000, digits = 2) +
  ggplot2::labs(y = "Help scale (1 = help, 5 = no special treatment)")
titled(a, "A. Spending on Blacks") | titled(b, "B. Government help for Blacks")
```

![](cohortDD_files/figure-html/design-1.png)

## The basic call

[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
estimates the effect at each target age. Here `wave` is the exposed
survey, `H` the number of pre-event surveys, `order = 1` the
local-linear fit, `b` the age half-width, and `levels = 1` selects the
response too little. Covariates enter through `controls`, and `reweight`
holds each cohort’s composition on characteristics that do not change
over the life course fixed across surveys.

``` r

ctrl <- c("factor(race)", "factor(sex)", "educ")
comp <- c("factor(race)", "factor(sex)")

fit <- cdd(d, "natrace", onset = 2015, wave = 2016, H = 5, order = 1, b = 5,
           ages = c(25, 45, 65), levels = 1, controls = ctrl, reweight = comp)
as.data.frame(fit)[, c("age", "cohort", "ate", "se", "lower", "higher",
                       "honest_lower", "honest_higher", "n1", "n0")]
#>   age cohort   ate     se   lower higher honest_lower honest_higher  n1   n0
#> 1  25   1991 0.220 0.0575  0.1073  0.333       0.0992         0.341 277  831
#> 2  45   1971 0.130 0.0582  0.0163  0.244       0.0103         0.250 206 1033
#> 3  65   1951 0.109 0.0628 -0.0143  0.232      -0.0144         0.232 218  717
```

Each row is one target age. The column `ate` is the estimated effect as
a share, `lower` and `higher` bound the 95 percent sampling interval,
and `honest_lower` and `honest_higher` bound the bias-aware interval,
which adds the largest error the extrapolation could make if the trend
bends by no more than a stated amount. The columns `n1` and `n0` count
the exposed and the comparison respondents.

With about 250 exposed respondents per age band these estimates are
imprecise, so the sections below work mostly with one number, the effect
on everyone aged 20 to 70, which
[`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md)
returns. A small wrapper keeps the settings in one place.

``` r

est <- function(..., wave = 2016, H = 5, order = 1, controls = ctrl, reweight = comp)
  cdd_popavg(d, "natrace", onset = 2015, waves = wave, H = H, order = order,
             controls = controls, reweight = reweight, levels = 1, ...)

main <- est()
main[, c("ate", "se", "lower", "higher", "honest_lower", "honest_higher")]
#>     ate     se lower higher honest_lower honest_higher
#> 1 0.167 0.0274 0.114  0.221        0.109         0.225
```

The share saying too little was 16.7 points above the extrapolated trend
in 2016, with a sampling interval of 11.4 to 22.1 and a bias-aware
interval of 10.9 to 22.5.

## Four specifications at a glance

The next four sections each change one argument and leave the others at
the main specification. Their results are collected here in one figure,
so that the choices can be compared on a common scale.

``` r

spec <- function(panel, label, x) cbind(panel = panel, spec = label, x)
km5 <- est(order = 0); km3 <- est(H = 3, order = 0)
ll  <- do.call(rbind, lapply(3:8, function(h) cbind(H = h, order = 1, est(H = h))))
km  <- do.call(rbind, lapply(3:8, function(h) cbind(H = h, order = 0, est(H = h, order = 0))))
raw <- est(controls = NULL, reweight = NULL); ctl <- est(reweight = NULL)
m5  <- est(M = 5 * main$curv); m10 <- est(M = 10 * main$curv)

grid <- rbind(
  spec("A. Pre-event surveys H", ll$H, ll[, names(main)]),
  spec("B. Extrapolant",  c("Line\nH = 5", "Mean\nH = 5", "Mean\nH = 3"), rbind(main, km5, km3)),
  spec("C. Adjustment",   c("None", "Controls\nonly", "Controls +\ncomposition"), rbind(raw, ctl, main)),
  spec("D. Curvature bound M", c("Calibrated", "5 times", "10 times"), rbind(main, m5, m10)))
plot_estimates(grid, by = "spec", facet = "panel", scale = 100, ref = main,
               xlab = "", ylab = "Effect in 2016 (points)")
```

![](cohortDD_files/figure-html/grid-1.png)

In this and the later figures the thick bar is the 95 percent sampling
interval and the thin bar the bias-aware interval. The dashed line and
the band mark the main estimate and its sampling interval. Every
specification gives an estimate inside that band.

## The number of pre-event surveys: `H`

More surveys make the fitted trend more precise, and they also reach
further into the past, where the trend may have been different. Panel A
shows that the estimate moves between 14.1 and 16.8 points across three
to eight surveys and is least precise with three.

[`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md)
makes the choice from the pre-event surveys alone. For each window and
each extrapolant it estimates the mean squared error, which adds the
squared worst-case bias to the variance, and
[`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md)
lays the result out with the estimates beside it.
[`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md)
adds two checks that use no model of the bias. Leave-one-out drops each
survey of the window in turn and predicts it from the others, which is
interpolation inside the window, whereas forward cross-validation
predicts each pre-event survey from the surveys before it, which is the
extrapolation the estimator performs and therefore the one to rely on.

``` r

bw <- cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016, grid = 3:8, orders = c(0, 1),
                    ages = 20:70, b = 5, levels = 1, controls = ctrl, reweight = comp)
cv <- do.call(rbind, lapply(list(c("loo", 0), c("forward", 0), c("loo", 1), c("forward", 1)), function(v)
  cdd_cv(d, "natrace", onset = 2015, grid = 3:8, type = v[1], order = as.numeric(v[2]),
         ages = seq(20, 70, 5), b = 5, levels = 1, controls = ctrl)))
knitr::kable(cdd_bandwidth_table(bw, estimates = rbind(km, ll), cv = cv, scale = 100),
             align = "llcccccc")
```

| Estimator | Quantity | H = 3 | H = 4 | H = 5 | H = 6 | H = 7 | H = 8 |
|:---|:---|:--:|:--:|:--:|:--:|:--:|:--:|
| Kernel mean | Worst-case bias | 1.9 | 2.3 | 2.9 | 3.5 | 4.0 | 4.6 |
|  | Standard error | 4.6 | 4.5 | 4.4 | 4.3 | 4.3 | 4.2 |
|  | Root mean squared error | **5.0** | 5.1 | 5.3 | 5.6 | 5.9 | 6.2 |
|  | Estimate | 16.4 | 16.0 | 15.8 | 15.5 | 15.5 | 15.4 |
|  | 95% sampling interval | (12.2, 20.6) | (12.0, 20.1) | (11.8, 19.8) | (11.6, 19.5) | (11.6, 19.4) | (11.5, 19.3) |
|  | Leave-one-out error | **4.4** | 5.1 | 5.0 | 4.7 | 4.7 | 4.7 |
|  | Forward cross-validation error | 5.1 | 4.8 | 4.6 | **4.4** | 4.4 | 4.7 |
| Local-linear fit | Worst-case bias | 0.3 | 0.4 | 0.5 | 0.7 | 0.9 | 1.1 |
|  | Standard error | 7.5 | 6.5 | 5.9 | 5.6 | 5.4 | 5.2 |
|  | Root mean squared error | 7.5 | 6.5 | 5.9 | 5.7 | 5.5 | **5.3** |
|  | Estimate | 14.1 | 15.9 | 16.7 | 16.8 | 16.3 | 16.3 |
|  | 95% sampling interval | (7.3, 20.8) | (10.0, 21.8) | (11.4, 22.1) | (11.7, 21.8) | (11.4, 21.2) | (11.5, 21.0) |
|  | Leave-one-out error | 9.2 | 7.7 | 5.7 | 5.0 | 4.8 | **4.4** |
|  | Forward cross-validation error | 8.3 | 7.1 | 6.0 | 5.3 | 5.3 | **5.0** |

All entries are in percentage points. The bias, standard error, and root
mean squared error refer to a single target age, which is why they are
larger than the standard error of the population estimate, and bold
marks the smallest value of each error row within an extrapolant’s
block. The two cross-validation rows are root mean squared prediction
errors, and they include the sampling error of the survey being
predicted. The rows show the trade-off: the kernel mean has the smaller
standard error at every window but a bias that grows as surveys are
added, whereas the local-linear fit has almost no bias and a standard
error that falls with the window. Because the series was nearly flat
before 2014, the rule prefers the kernel mean with three surveys, and
for the local-linear fit it prefers the longest window. For the
local-linear fit the two cross-validation criteria agree with the rule,
as all three are smallest at eight surveys. For the kernel mean the
three rows are nearly flat and do not agree: the estimated error and the
leave-one-out error are smallest at three surveys, whereas the forward
error is smallest at 6, so the data do not single out one window for it.
We nonetheless keep `H = 5` with the local-linear fit as the main
specification, since it was fixed before looking at the exposed survey,
and report the selected one beside it. A local-linear fit applied to a
flat trend remains valid and only has a wider interval, whereas a
specification chosen after seeing the data is not covered by the stated
intervals.

## The extrapolant: `order`

With `order = 0` the counterfactual is a weighted mean of the pre-event
surveys, which is precise but biased when the trend has a slope. With
`order = 1` it is a line through them, which removes the slope bias at
the cost of a larger variance. On the same five surveys the two give
16.7 and 15.8 points, and the kernel mean that the rule selects gives
16.4 (panel B). The kernel mean has the narrower interval in each case,
and the agreement among the three shows that the choice does not drive
the result here.

## The age band: `b`

Each estimate pools respondents within `b` years of the target age, so a
larger `b` trades detail by age for precision. The GSS has few
respondents at each single age, which is why `b = 5` is used here; a
survey with thousands of respondents per age can use `b = 1` or `b = 2`.

``` r

byb <- do.call(rbind, lapply(c(2, 3, 5, 7), function(b)
  cbind(b = b, as.data.frame(cdd(d, "natrace", onset = 2015, wave = 2016, H = 5, order = 1, b = b,
                                 ages = 45, levels = 1, controls = ctrl, reweight = comp)))))
byb[, c("b", "ate", "se", "n1", "n0")]
#>   b    ate     se  n1   n0
#> 1 2 0.0770 0.0793  98  473
#> 2 3 0.0797 0.0737 134  644
#> 3 5 0.1304 0.0582 206 1033
#> 4 7 0.1134 0.0500 290 1400
```

At age 45 the standard error falls from 7.9 points with `b = 2` to 5.0
with `b = 7`, as the number of exposed respondents rises from 98 to 290.
The population estimate does not depend on `b`, because it pools all
ages in one band.

## Covariates and composition: `controls` and `reweight`

Successive surveys differ in who answers them, and cohorts lose members
selectively as they age. `controls` adjusts the comparison for
differences between the exposed and the comparison samples, and
`reweight` rescales each cohort’s respondents toward the cohort’s
long-run composition. The weights are built only from surveys up to the
exposed one, so an estimate for 2016 does not change when later surveys
are added to the data. Without any adjustment the estimate is 15.8
points, with controls 16.0, and with both 16.7 (panel C). The adjustment
moves the estimate by 0.9 points, which is small relative to the
estimate itself, so the shift is not produced by a change in who was
interviewed.

## The curvature bound: `M`

The bias-aware interval depends on how sharply the trend is allowed to
bend, which the package calibrates from the pre-event series unless `M`
is supplied. Panel D raises the bound to five and ten times the
calibrated value: the estimate and its sampling interval do not change,
and only the thin bar lengthens.
[`cdd_breakdown()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_breakdown.md)
reports the curvature at which that bar would first reach zero.

``` r

brk <- cdd_breakdown(main)
brk[, c("ate", "se", "curv", "M0")]
#>     ate     se     curv      M0
#> 1 0.167 0.0274 0.000172 0.00461
```

The breakdown value is 27 times the calibrated curvature. Even at ten
times the calibrated value the bias-aware interval runs from 7.1 to 26.4
points, so the conclusion does not rest on the calibration.

## Placebo dates

The same estimator can be applied to surveys before the event, as if
each had been the first survey after one. If the design is sound, these
estimates should be close to zero, in the manner of a pre-trend test.
Each pair below gives a pretend onset and the survey treated as exposed.

``` r

pl <- do.call(rbind, lapply(list(c(2005, 2006), c(2011, 2012), c(2013, 2014)), function(p)
  cdd_popavg(d, "natrace", onset = p[1], waves = p[2], H = 5, order = 1, levels = 1,
             controls = ctrl, reweight = comp)))
post <- est(wave = c(2016, 2018))
pre_post <- rbind(cbind(placebo = TRUE, pl), cbind(placebo = FALSE, post))
pre_post[, c("placebo", "wave", "ate", "lower", "higher")]
#>   placebo wave    ate   lower higher
#> 1    TRUE 2006 0.0256 -0.0202 0.0714
#> 2    TRUE 2012 0.0137 -0.0425 0.0699
#> 3    TRUE 2014 0.0214 -0.0348 0.0776
#> 4   FALSE 2016 0.1674  0.1137 0.2210
#> 5   FALSE 2018 0.2115  0.1449 0.2781
```

The estimates at 2006, 2012, and 2014 are 2.6, 1.4, 2.1 points, and none
is distinguishable from zero. The estimates at 2016 and 2018 are 16.7
and 21.1.
[`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md)
returns the same placebo estimates age by age. Panel A of the figure in
the next section draws them as open markers beside the two surveys after
the event.

## Cohort groups and the population average

[`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md)
estimates the effect for groups of cohorts defined by their age when the
event began, and follows the same cohorts into later surveys.

``` r

grp <- cdd_groups(d, "natrace", onset = 2015, waves = c(2016, 2018), H = 5, order = 1,
                  levels = 1, controls = ctrl, reweight = comp)
all2 <- est(wave = c(2016, 2018)); all2$group <- "All ages"; all2$align <- "onset"
grp2 <- rbind(all2[, names(grp)], grp)

a <- plot_estimates(pre_post, by = "wave", open = "placebo", scale = 100, vline = 2014.6,
                    xlab = "Survey treated as the first one after an event",
                    ylab = "Estimate (points)") +
  ggplot2::scale_x_continuous(breaks = seq(2006, 2018, 2))
b <- plot_estimates(grp2, by = "group", series = "wave", scale = 100, ref = main,
                    xlab = "Cohort group (age in 2015)", ylab = "Effect (points)")
titled(a, "A. Before and after the event") | titled(b, "B. Cohort groups, 2016 and 2018")
```

![](cohortDD_files/figure-html/groups-1.png)

``` r

grp[grp$wave == 2016, c("group", "ate", "se", "n1", "n0")]
#>   group   ate     se  n1   n0
#> 1 20-30 0.184 0.0584 288  869
#> 2 30-44 0.139 0.0521 309 1369
#> 3 45-59 0.190 0.0468 338 1392
#> 4 60-74 0.149 0.0560 246  856
```

In panel B the filled markers are the 2016 survey and the open ones the
2018 survey, with the population estimate at the left. In 2016 the four
groups moved by 18.4, 13.9, 19.0, 14.9 points from the youngest to the
oldest, all inside the band of the population estimate. Adults in their
sixties responded as much as adults in their twenties, a result that a
comparison of the young with the old would have reported as no effect.

## The age profile

Replacing the four groups with every single age gives the profile.
[`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md)
draws the estimate with the sampling interval as the darker band and the
bias-aware interval as the lighter one, here for the 2016 survey and for
the 2018 survey, each by age in that survey.

``` r

prof <- function(w) cdd(d, "natrace", onset = 2015, wave = w, H = 5, order = 1, b = 5, ages = 20:70,
                        levels = 1, controls = ctrl, reweight = comp)
yl <- ggplot2::coord_cartesian(ylim = c(-25, 60))
a <- plot_profile(prof(2016), scale = 100, ylab = "Effect (points)") + yl
b <- plot_profile(prof(2018), scale = 100, ylab = "Effect (points)") + yl
titled(a, "A. 2016, by age in 2016") | titled(b, "B. 2018, by age in 2018")
```

![](cohortDD_files/figure-html/profile-1.png)

Neighboring estimates share most of their respondents, so the bends in
the line are within what sampling error produces. The figure supports a
statement about the level of the response at every age and not about its
shape.

## Later surveys

The 2018 survey observes the same cohorts three years after the onset;
the group figure above shows it as the lighter series and the profile
figure as panel B. The population estimate is 21.1 points, and the
bias-aware interval is wider than in 2016 because the trend is extended
further.

``` r

post[, c("wave", "k", "ate", "lower", "higher", "honest_lower", "honest_higher")]
#>   wave k   ate lower higher honest_lower honest_higher
#> 1 2016 1 0.167 0.114  0.221        0.109         0.225
#> 2 2018 3 0.211 0.145  0.278        0.134         0.289
```

An estimate at a later survey measures everything that moved the item
since the last pre-event survey, and the 2018 survey also follows the
2016 election, so it is best read as the effect of the period.

## What each specification did here

| Specification | Argument | What changing it did in this case |
|----|----|----|
| Straddling interviews | `post_ferguson14` filter | Makes 2014 a clean pre-event survey. |
| Pre-event surveys | `H` | 14.1 to 16.8 points across 3 to 8 surveys; least precise at 3. |
| Extrapolant | `order` | Kernel mean 15.8, local-linear 16.7 on the same surveys; smaller standard error for the mean. |
| Age band | `b` | No effect on the population estimate; standard error at one age falls from 7.9 to 5.0 points between 2 and 7. |
| Covariates | `controls` | 15.8 without, 16.0 with. |
| Composition weights | `reweight` | 16.0 without, 16.7 with. |
| Curvature bound | `M` | Interval still excludes zero at ten times the calibrated value; breakdown at 27 times. |
| Placebo dates | `onset`, `wave` | 2.6, 1.4, 2.1 points before the event against 16.7 after. |
| Cohort groups | [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md) | 18.4, 13.9, 19.0, 14.9 points; no gradient by age. |
| Later survey | `wave` | 21.1 points in 2018, with a wider bias-aware interval. |

## Where to go next

The other articles take each step further: [the estimator and its
inference](https://wenhaojiangsoc.github.io/cohortDD/articles/estimator.md),
[choosing the extrapolant and the
window](https://wenhaojiangsoc.github.io/cohortDD/articles/bandwidth.md),
[tests and
falsification](https://wenhaojiangsoc.github.io/cohortDD/articles/tests.md),
[visualization](https://wenhaojiangsoc.github.io/cohortDD/articles/visualization.md),
and [groups, trajectories and population
averages](https://wenhaojiangsoc.github.io/cohortDD/articles/groups.md).
A second worked case, with a single pre-event survey, [replicates a
published
difference-in-differences](https://wenhaojiangsoc.github.io/cohortDD/articles/floyd.md)
on attitudes toward the police after the killing of George Floyd.
