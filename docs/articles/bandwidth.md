# Choosing the extrapolant and the window

Two choices must be made before running
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md):
which extrapolant to use (`order`) and how many pre-event surveys to use
(`H`). This article explains the trade-off, shows how
[`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md)
scores each combination by its estimated mean squared error, and shows
how forward cross-validation with
[`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md)
checks the choice against held-out pre-event surveys.

``` r

library(cohortDD)
library(ggplot2)
library(patchwork)
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)

ctl <- c("factor(race)", "factor(sex)", "educ")
```

The example is the case of the [Get
started](https://wenhaojiangsoc.github.io/cohortDD/articles/cohortDD.md)
article: Ferguson in the General Social Survey, outcome `natrace`, level
1 (“too little”), with onset 2015 and exposed survey 2016. The choice
exists only when there are several pre-event surveys; the George Floyd
example of the [replication
article](https://wenhaojiangsoc.github.io/cohortDD/articles/floyd.md)
has one and leaves nothing to choose.

## The trade-off

The error of the estimate has a bias part and a variance part, and the
two choices move them in opposite directions.

- A larger `H` averages over more pre-event surveys, which lowers the
  variance. It also reaches further back in time, where the cohort trend
  may differ from its value at the target, which raises the bias.
- The kernel mean has a small variance and is biased by the slope of the
  cohort trend. The local-linear fit removes the slope bias and is
  biased only by curvature, and it has a larger variance.

When the cohort trend is close to flat, the kernel mean is the better
estimator because its slope bias is small and its variance is low. When
the cohort trend has a clear slope, the local-linear fit is better. The
mean squared error (MSE), the squared bias plus the variance, puts the
two on one scale.

## Estimated mean squared error

The MSE is unknown because the bias depends on the unknown cohort trend.
[`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md)
replaces the bias by an estimate built from quantities introduced in
[The estimator and its
inference](https://wenhaojiangsoc.github.io/cohortDD/articles/estimator.md).

For the local-linear fit the bias is at most the curvature bound `M`
times the bias factor `bb`, so its estimated MSE is the square of that
bound plus the squared standard error.

For the kernel mean the leading bias is the slope of the cohort trend
times the mean distance `ubar` of the window from the target. Its
estimated MSE is the square of that slope bias plus the curvature bound,
plus the squared standard error.

The slope is a pilot estimate. It is the slope, at the exposed survey,
of a quadratic in survey year fitted to all pre-event surveys in the age
band. The same quadratic supplies the rule-of-thumb curvature used for
`M` when `M = NULL`. The pilot values do not depend on `H`, so the
comparison across windows is driven by the bias factor, the mean
distance, and the standard error. The derivations are in the article
that accompanies the package.

## Running `cdd_bandwidth()`

The function runs
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
for every `H` in `grid` and both extrapolants, and averages the
estimated MSE over the target ages. The grid cannot exceed the number of
pre-event surveys in the data. In the running example the grid runs from
three to eight surveys, the longest of which reaches back to 2000.

``` r

bw <- cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016,
                    grid = 3:8, orders = c(0, 1),
                    ages = seq(25, 65, by = 5), b = 5, levels = 1, controls = ctl)
bw
#> Estimated mean squared error by number of pre-event surveys H (averaged over ages; column `risk`)
#>   local-linear fit (order 1): worst-case curvature bias (M B)^2 + variance
#>   kernel mean (order 0): (|slope| |ubar| + M B)^2 + variance; slope = slope at the target of a quadratic fitted to the pre-event series
#>  H order level     bias2      var     risk
#>  3     0     1 4.128e-04 0.002108 0.002521
#>  4     0     1 6.078e-04 0.001981 0.002589
#>  5     0     1 9.355e-04 0.001871 0.002806
#>  6     0     1 1.359e-03 0.001795 0.003154
#>  7     0     1 1.851e-03 0.001745 0.003596
#>  8     0     1 2.408e-03 0.001709 0.004117
#>  3     1     1 9.440e-06 0.005126 0.005136
#>  4     1     1 1.942e-05 0.003964 0.003983
#>  5     1     1 3.495e-05 0.003267 0.003302
#>  6     1     1 5.907e-05 0.002935 0.002994
#>  7     1     1 9.201e-05 0.002718 0.002810
#>  8     1     1 1.319e-04 0.002558 0.002690
#> 
#> Selected:
#>  H order level     bias2      var     risk  best
#>  3     0     1 0.0004128 0.002108 0.002521  TRUE
#>  8     1     1 0.0001319 0.002558 0.002690 FALSE
```

The first table has one row per window and extrapolant. The column
`order` is 0 for the kernel mean and 1 for the local-linear fit, `bias2`
is the squared estimated bias, `var` is the squared standard error, and
`risk` is their sum, the estimated MSE. All three are averaged over the
target ages.

The second table, also stored as `bw$selected`, gives the window with
the smallest estimated MSE for each extrapolant. The row with
`best = TRUE` is the extrapolant whose minimized estimated MSE is
smaller.

``` r

bw$selected
#>   H order level    bias2     var    risk  best
#> 1 3     0     1 0.000413 0.00211 0.00252  TRUE
#> 2 8     1     1 0.000132 0.00256 0.00269 FALSE
```

Here the estimated MSE of the kernel mean is smallest at `H =` 3, that
of the local-linear fit is smallest at `H =` 8, and the smaller of the
two belongs to the kernel mean.

[`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md)
lays the same numbers out for reporting, with one column per window and
one block per extrapolant, in percentage points here. Bold marks the
smallest root mean squared error in each block, and likewise the
smallest value of each cross-validation row when those rows are added.
Its arguments `estimates` and `cv` add the estimates at each window and
the forward cross-validation error as further rows, as in the [Get
started](https://wenhaojiangsoc.github.io/cohortDD/articles/cohortDD.md)
article.

``` r

knitr::kable(cdd_bandwidth_table(bw, scale = 100), align = "llcccccc")
```

| Estimator | Quantity | H = 3 | H = 4 | H = 5 | H = 6 | H = 7 | H = 8 |
|:---|:---|:--:|:--:|:--:|:--:|:--:|:--:|
| Kernel mean | Worst-case bias | 2.0 | 2.5 | 3.1 | 3.7 | 4.3 | 4.9 |
|  | Standard error | 4.6 | 4.5 | 4.3 | 4.2 | 4.2 | 4.1 |
|  | Root mean squared error | **5.0** | 5.1 | 5.3 | 5.6 | 6.0 | 6.4 |
| Local-linear fit | Worst-case bias | 0.3 | 0.4 | 0.6 | 0.8 | 1.0 | 1.1 |
|  | Standard error | 7.2 | 6.3 | 5.7 | 5.4 | 5.2 | 5.1 |
|  | Root mean squared error | 7.2 | 6.3 | 5.7 | 5.5 | 5.3 | **5.2** |

[`plot_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_bandwidth.md)
draws the first table; it is shown below as panel A of the figure in the
section on forward cross-validation, beside the cross-validation error.
In that panel each line is one extrapolant, the vertical axis is the
square root of the estimated MSE, and the open circle marks the
minimizing window of each line. For the kernel mean the variance is
small at every `H`, and the estimated MSE rises with `H` because a
longer window lies further from the target on average and so carries
more slope bias. For the local-linear fit the estimated MSE is high at
small `H`, where a line through three survey means is noisy, and falls
as surveys are added. In a series with more curvature it would turn up
again at large `H`, where the bias factor grows; here the series was
close to a straight line before 2014, so the curve keeps falling over
this grid.

### How to read the result

The selection is a guide and not a rule that must be followed
mechanically. Three points help in using it.

1.  The ranking of the two extrapolants depends on the pilot slope. If
    the pre-event trend is flat, as it is here, the kernel mean is
    selected. If one has substantive reasons to expect a sloping cohort
    trend, the local-linear fit is the safer choice even when its
    estimated MSE is somewhat larger, because its bias bound does not
    depend on the slope.
2.  A flat stretch of the curve means that neighbouring windows are
    about equally good. Prefer a window in the flat stretch over one at
    the edge of the grid.
3.  Report the estimate under both extrapolants at their selected
    windows. Agreement between them is evidence that the choice does not
    drive the conclusion.

The estimates under the two selected combinations can be compared
directly.

``` r

ages <- seq(25, 65, by = 10)
f_mean <- cdd(d, "natrace", onset = 2015, wave = 2016, H = h0, b = 5,
              order = 0, ages = ages, levels = 1, controls = ctl)
f_lin  <- cdd(d, "natrace", onset = 2015, wave = 2016, H = h1, b = 5,
              order = 1, ages = ages, levels = 1, controls = ctl)

data.frame(age = ages,
           kernel_mean = f_mean$ate, se_mean = f_mean$se,
           local_linear = f_lin$ate, se_linear = f_lin$se)
#>   age kernel_mean se_mean local_linear se_linear
#> 1  25      0.1949  0.0440       0.2232    0.0496
#> 2  35      0.1772  0.0454       0.1827    0.0503
#> 3  45      0.0932  0.0448       0.0909    0.0505
#> 4  55      0.1681  0.0462       0.1727    0.0491
#> 5  65      0.1246  0.0484       0.0969    0.0542
```

### Results by age

The element `bw$risk` holds the components at each target age before
averaging, which shows whether the selection is the same across the age
range.

``` r

by_age <- subset(bw$risk, age %in% c(25, 45, 65) & H %in% c(3, 5),
                 select = c(age, H, order, bias2, var, risk))
by_age[order(by_age$age, by_age$order, by_age$H), ]
#>    age H order    bias2     var    risk
#> 1   25 3     0 9.14e-04 0.00193 0.00285
#> 37  25 5     0 2.02e-03 0.00167 0.00369
#> 10  25 3     1 1.55e-05 0.00577 0.00579
#> 46  25 5     1 5.97e-05 0.00327 0.00333
#> 5   45 3     0 3.69e-04 0.00200 0.00237
#> 41  45 5     0 9.14e-04 0.00184 0.00275
#> 14  45 3     1 1.19e-05 0.00482 0.00484
#> 50  45 5     1 4.60e-05 0.00308 0.00312
#> 9   65 3     0 6.73e-07 0.00234 0.00234
#> 45  65 5     0 1.45e-06 0.00211 0.00211
#> 18  65 3     1 5.18e-08 0.00572 0.00572
#> 54  65 5     1 1.62e-07 0.00377 0.00378
```

### Setting the curvature bound

With `M = NULL` the curvature is the rule-of-thumb value at each age.
Passing a number fixes the bound for all ages. A larger `M` penalizes
long windows more heavily and moves the selected `H` down.

``` r

bw_M <- cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016,
                      grid = 3:8, M = 0.005,
                      ages = seq(25, 65, by = 5), b = 5, levels = 1, controls = ctl)
bw_M$selected
#>   H order level   bias2     var    risk  best
#> 1 3     0     1 0.00261 0.00211 0.00472  TRUE
#> 2 3     1     1 0.00422 0.00513 0.00935 FALSE
```

## Forward cross-validation

The estimated MSE relies on pilot values for the slope and the
curvature. Forward cross-validation checks the choice of `H` without
them, by doing on the pre-event surveys what the design does at the
event.

For each candidate `H` and each pre-event survey that has at least `H`
surveys before it,
[`cdd_cv()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_cv.md)
treats that survey as if it were an exposed survey, extrapolates to it
from the `H` surveys that precede it, and records the squared difference
between the observed mean and the extrapolation. No event occurred at
these dates, so the difference is extrapolation error plus sampling
noise. The criterion is the average of the squared differences.

``` r

cv1 <- cdd_cv(d, "natrace", onset = 2015, grid = 3:8, type = "forward",
              order = 1, ages = seq(20, 70, by = 5), b = 5, levels = 1, controls = ctl)
cv0 <- cdd_cv(d, "natrace", onset = 2015, grid = 3:8, type = "forward",
              order = 0, ages = seq(20, 70, by = 5), b = 5, levels = 1, controls = ctl)

head(cv1)
#>   H    type order level age holdout k     mse
#> 1 3 forward     1     1  20    1991 1 0.04155
#> 2 3 forward     1     1  25    1991 1 0.00140
#> 3 3 forward     1     1  30    1991 1 0.00863
#> 4 3 forward     1     1  35    1991 1 0.00684
#> 5 3 forward     1     1  40    1991 1 0.01314
#> 6 3 forward     1     1  45    1991 1 0.00678
```

Each row is one held-out survey (`holdout`), target age, and window, and
`mse` is the squared prediction error. The attribute `"summary"`
averages over ages and held-out surveys.

``` r

cv <- rbind(cbind(extrapolant = "Local-linear fit", attr(cv1, "summary")),
            cbind(extrapolant = "Kernel mean", attr(cv0, "summary")))
cv
#>         extrapolant H    type level     mse
#> 1  Local-linear fit 3 forward     1 0.00685
#> 2  Local-linear fit 4 forward     1 0.00509
#> 3  Local-linear fit 5 forward     1 0.00359
#> 4  Local-linear fit 6 forward     1 0.00283
#> 5  Local-linear fit 7 forward     1 0.00277
#> 6  Local-linear fit 8 forward     1 0.00254
#> 7       Kernel mean 3 forward     1 0.00258
#> 8       Kernel mean 4 forward     1 0.00226
#> 9       Kernel mean 5 forward     1 0.00213
#> 10      Kernel mean 6 forward     1 0.00195
#> 11      Kernel mean 7 forward     1 0.00197
#> 12      Kernel mean 8 forward     1 0.00217
```

``` r

ttl <- theme(plot.title = element_text(face = "bold", size = 10))
a <- plot_bandwidth(bw, scale = 100) +
  labs(y = "Root estimated MSE (points)", title = "A. Estimated mean squared error") + ttl
b <- ggplot(cv, aes(H, 100 * sqrt(mse), linetype = extrapolant)) +
  geom_line(colour = "#00539B") + geom_point(colour = "#00539B", size = 1.6) +
  scale_linetype_manual(values = c("Kernel mean" = "solid", "Local-linear fit" = "dashed")) +
  labs(x = "Number of pre-event surveys H", y = "Root forward prediction error (points)",
       linetype = NULL, title = "B. Forward cross-validation") +
  theme_cdd() + ttl
a | b
```

![Two panels. A: root estimated mean squared error by number of
pre-event surveys for both extrapolants. B: root mean squared forward
prediction error for both.](bandwidth_files/figure-html/cv-plot-1.png)

Read panel B in the same way as the estimated MSE in panel A: a lower
value means that this combination predicted held-out pre-event surveys
better. Three features of the criterion matter when reading it.

- Every squared error contains the sampling variance of the held-out
  survey mean, which is the same for all `H`. Differences between
  windows are therefore informative, and the level is not.
- A larger `H` leaves fewer surveys that can be held out, so the
  criterion for long windows averages over fewer dates and is noisier.

``` r

with(cv1, table(H, holdout))
#>    holdout
#> H   1991 1993 1994 1996 1998 2000 2002 2004 2006 2008 2010 2012 2014
#>   3   11   11   11   11   11   11   11   11   11   11   11   11   11
#>   4    0   11   11   11   11   11   11   11   11   11   11   11   11
#>   5    0    0   11   11   11   11   11   11   11   11   11   11   11
#>   6    0    0    0   11   11   11   11   11   11   11   11   11   11
#>   7    0    0    0    0   11   11   11   11   11   11   11   11   11
#>   8    0    0    0    0    0   11   11   11   11   11   11   11   11
```

- The argument `gap` sets how far ahead the prediction is made, counted
  in surveys. The default `gap = 1` predicts the next survey, which
  matches an exposed survey that is the first one after the event. The
  argument `max_pre` limits the exercise to the most recent pre-event
  surveys so that the criterion describes the period near the event.

## Leave-one-out

`cdd_cv(type = "loo")` is a different criterion. It drops each survey of
the window in turn, fits the extrapolant through the others with the
kernel weights of the window, and compares the dropped survey’s mean
with the fitted value. This is interpolation inside the window, whereas
forward cross-validation extrapolates beyond it, which is what the
estimator does; curvature that would throw off an extrapolation is
largely absorbed when the fit has surveys on both sides, so
leave-one-out tends to favor long windows and the forward criterion is
the one to rely on.
[`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md)
shows both, as two rows in each extrapolant’s block.

``` r

lo1 <- cdd_cv(d, "natrace", onset = 2015, grid = 3:8, type = "loo",
              order = 1, ages = seq(20, 70, by = 5), b = 5, levels = 1, controls = ctl)
lo0 <- cdd_cv(d, "natrace", onset = 2015, grid = 3:8, type = "loo",
              order = 0, ages = seq(20, 70, by = 5), b = 5, levels = 1, controls = ctl)
knitr::kable(cdd_bandwidth_table(bw, cv = rbind(lo0, cv0, lo1, cv1), scale = 100), align = "llcccccc")
```

| Estimator | Quantity | H = 3 | H = 4 | H = 5 | H = 6 | H = 7 | H = 8 |
|:---|:---|:--:|:--:|:--:|:--:|:--:|:--:|
| Kernel mean | Worst-case bias | 2.0 | 2.5 | 3.1 | 3.7 | 4.3 | 4.9 |
|  | Standard error | 4.6 | 4.5 | 4.3 | 4.2 | 4.2 | 4.1 |
|  | Root mean squared error | **5.0** | 5.1 | 5.3 | 5.6 | 6.0 | 6.4 |
|  | Leave-one-out error | **4.4** | 5.1 | 5.0 | 4.7 | 4.7 | 4.7 |
|  | Forward cross-validation error | 5.1 | 4.8 | 4.6 | **4.4** | 4.4 | 4.7 |
| Local-linear fit | Worst-case bias | 0.3 | 0.4 | 0.6 | 0.8 | 1.0 | 1.1 |
|  | Standard error | 7.2 | 6.3 | 5.7 | 5.4 | 5.2 | 5.1 |
|  | Root mean squared error | 7.2 | 6.3 | 5.7 | 5.5 | 5.3 | **5.2** |
|  | Leave-one-out error | 9.2 | 7.7 | 5.7 | 5.0 | 4.8 | **4.4** |
|  | Forward cross-validation error | 8.3 | 7.1 | 6.0 | 5.3 | 5.3 | **5.0** |

For the local-linear fit the three criteria agree, each being smallest
at eight surveys. For the kernel mean they do not: the estimated error
and the leave-one-out error are smallest at three surveys, whereas the
forward error is smallest at 6, and all three rows are nearly flat, so
the choice of window for the kernel mean is not pinned down by the data
here.

## The comparison in an idealized design

[`cdd_risk_ideal()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_risk_ideal.md)
evaluates the MSE of both extrapolants in closed form for an idealized
design with evenly spaced cohorts, equal variances, and a rectangular
kernel. It is useful for seeing how the best window responds to the
slope `beta`, the curvature bound `M`, the error variance `sigma2`, the
number of observations per cohort-year `rho`, and the extrapolation
distance `k`.

``` r

r <- cdd_risk_ideal(h = seq(2, 20, by = 0.5), k = 1, beta = 0.005, M = 0.002,
                    sigma2 = 0.2, rho = 50)
attr(r, "h_star")
#> order0 order1 
#>    3.5   10.5

ideal <- rbind(data.frame(h = r$h, rmse = sqrt(r$risk0), extrapolant = "Kernel mean"),
               data.frame(h = r$h, rmse = sqrt(r$risk1), extrapolant = "Local-linear fit"))
ggplot(ideal, aes(h, rmse, colour = extrapolant)) +
  geom_line() +
  scale_colour_manual(values = c("Kernel mean" = "#7FA3CC", "Local-linear fit" = "#00539B")) +
  labs(x = "Window length h (years)", y = "Root MSE", colour = NULL) +
  theme_cdd() +
  theme(legend.position = "bottom", panel.grid.major.y = element_line(colour = "grey93", linewidth = 0.3))
```

![Closed-form root mean squared error of the kernel mean and the
local-linear fit against window length in the idealized
design.](bandwidth_files/figure-html/ideal-1.png)

The attribute `"h_star"` gives the minimizing window length for each
extrapolant. The local-linear fit prefers a longer window than the
kernel mean, because its bias grows with curvature and not with the
slope. Raising `beta` makes the kernel mean worse at every window and
leaves the local-linear fit unchanged.
