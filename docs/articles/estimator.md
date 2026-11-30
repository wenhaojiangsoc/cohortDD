# The estimator and its inference

This article explains what
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
computes at one target age: the two extrapolants, their weights, the
bias of each, the standard error, the bias-aware interval, and the
breakdown curvature. It reproduces the numbers by hand for one age so
that every column of the output can be traced to a formula.

``` r

library(cohortDD)
library(ggplot2)
data(gss_culture)
```

## Setup at one target age

The running example is the 1992-93 shock and the outcome `homosex`,
level 1 (“always wrong”). The George Floyd example of the [get-started
article](https://wenhaojiangsoc.github.io/cohortDD/cohortDD.md) has one
pre-shock survey, which leaves no cohort trend to fit; this article
therefore uses a General Social Survey example with five pre-shock
surveys. The onset is $`t_0 = 1992`$ and the exposed survey is 1993, so
$`k = 1`$. Take the target age 45 with age half-width `b = 5`. The age
band then contains respondents aged 40 to 50 in every survey. In the
1993 survey these respondents were born around $`c = 1993 - 45 = 1948`$.
In an earlier survey the respondents of the same ages were born earlier
by the number of years between the two surveys.

Let $`u`$ be the survey year minus the year of the exposed survey. For
the pre-shock surveys of 1987 to 1991, $`u`$ runs from $`-6`$ to $`-2`$.
At a fixed age, $`u`$ is also the birth-year distance from the target
cohort. Write $`m(u)`$ for the mean outcome that the cohort at distance
$`u`$ has at this age without the shock. The pre-shock surveys estimate
$`m(u)`$ at $`u = -6, \dots, -2`$. The quantity the design needs is
$`m(0)`$, the mean the target cohort would have had without the shock,
and the effect is

``` math
\Delta_c(k) = E[\,Y \mid \text{cohort } c,\ k \text{ years since onset}\,] - m(0).
```

The first term is estimated by the mean of the exposed respondents. The
second term must be extrapolated, because no survey observes the target
cohort at this age without the shock.

The code below computes the survey means in the age band.

``` r

band <- subset(gss_culture, !is.na(homosex) & age >= 40 & age <= 50)
band$y <- as.numeric(band$homosex == 1)

pre <- subset(band, year %in% 1987:1991)
by_survey <- split(pre, pre$year)
cells <- data.frame(
  year = as.numeric(names(by_survey)),
  n    = sapply(by_survey, nrow),
  ybar = sapply(by_survey, function(d) weighted.mean(d$y, d$weight)),
  wsum = sapply(by_survey, function(d) sum(d$weight)),
  row.names = NULL
)
cells$u <- cells$year - 1993

exposed <- subset(band, year == 1993)
ybar_exposed <- weighted.mean(exposed$y, exposed$weight)

cells[, c("year", "u", "n", "ybar")]
#>   year  u   n  ybar
#> 1 1987 -6 310 0.763
#> 2 1988 -5 172 0.752
#> 3 1989 -4 191 0.699
#> 4 1990 -3 167 0.788
#> 5 1991 -2 181 0.767
ybar_exposed
#> [1] 0.633
```

## Two extrapolants

Both extrapolants are weighted combinations of the pre-shock survey
means,

``` math
\hat m(0) = \sum_j \ell_j \bar Y_j, \qquad \hat\Delta_c(k) = \bar Y_{\text{exposed}} - \hat m(0),
```

where $`j`$ indexes pre-shock surveys and the weights $`\ell_j`$ sum to
one. They differ in the weights.

**Kernel mean** (`order = 0`). The estimate of $`m(0)`$ is a weighted
average of the pre-shock means. All weights are positive. It assumes
that the cohort trend is flat over the window, so a trend with a slope
biases it.

**Local-linear fit** (`order = 1`). The estimate of $`m(0)`$ is the
value at $`u = 0`$ of a weighted regression line fitted to the pre-shock
means. It follows a linear cohort trend exactly, and only curvature
biases it. The price is a larger variance, because extrapolating a
fitted line amplifies the noise in the survey means.

### Kernel weights

Each pre-shock survey receives a kernel weight that declines with its
distance from the shock. The kernel is applied to the rank of the survey
and not to its calendar year, because surveys are unevenly spaced.
[`wave_weights()`](https://wenhaojiangsoc.github.io/cohortDD/reference/wave_weights.md)
returns these weights.

``` r

wave_weights(1987:1991, kernel = "triangular")
#>  1991  1990  1989  1988  1987 
#> 0.999 0.799 0.599 0.399 0.199
```

The most recent pre-shock survey has the largest weight and the earliest
of the `H` surveys has the smallest positive weight. Other choices are
`"rectangular"`, `"epanechnikov"`, and `"gaussian"`.

### From kernel weights to the weights $`\ell_j`$

Let $`\omega_j`$ be the kernel weight of survey $`j`$ times the sum of
the survey weights of its respondents in the age band, and let
$`S_r = \sum_j \omega_j u_j^r`$. The weights of the two extrapolants are

``` math
\ell_j^{\text{mean}} = \frac{\omega_j}{S_0}, \qquad
\ell_j^{\text{linear}} = \frac{\omega_j\,(S_2 - S_1 u_j)}{S_0 S_2 - S_1^2}.
```

``` r

kw <- wave_weights(cells$year, "triangular")
cells$omega <- kw[as.character(cells$year)] * cells$wsum

S0 <- sum(cells$omega)
S1 <- sum(cells$omega * cells$u)
S2 <- sum(cells$omega * cells$u^2)

cells$l_mean   <- cells$omega / S0
cells$l_linear <- cells$omega * (S2 - S1 * cells$u) / (S0 * S2 - S1^2)

round(cells[, c("year", "u", "l_mean", "l_linear")], 3)
#>   year  u l_mean l_linear
#> 1 1987 -6  0.108   -0.423
#> 2 1988 -5  0.127   -0.248
#> 3 1989 -4  0.213   -0.005
#> 4 1990 -3  0.233    0.445
#> 5 1991 -2  0.319    1.230
```

``` r

w_long <- rbind(
  data.frame(year = cells$year, weight = cells$l_mean,   extrapolant = "Kernel mean"),
  data.frame(year = cells$year, weight = cells$l_linear, extrapolant = "Local-linear fit")
)
ggplot(w_long, aes(factor(year), weight)) +
  geom_col(fill = "#1B2A41", width = 0.6) +
  geom_hline(yintercept = 0) +
  facet_wrap(~ extrapolant) +
  labs(x = "Pre-shock survey", y = "Weight") +
  theme_cdd()
```

![Bar chart of the weight each pre-shock survey receives under the
kernel mean and under the local-linear
fit.](estimator_files/figure-html/weights-plot-1.png)

The kernel mean spreads positive weights over the window. The
local-linear fit puts a weight above one on the most recent survey and
negative weights on the earliest ones. The negative weights are what
allow it to continue a slope: it adds to the most recent mean the change
that the line implies between the centre of the window and $`u = 0`$.
Two identities hold for the local-linear weights, $`\sum_j \ell_j = 1`$
and $`\sum_j \ell_j u_j = 0`$.

``` r

c(sum_l = sum(cells$l_linear), sum_l_u = sum(cells$l_linear * cells$u))
#>     sum_l   sum_l_u 
#>  1.00e+00 -1.33e-15
```

### The estimates by hand and from `cdd()`

``` r

m0_mean   <- sum(cells$l_mean * cells$ybar)
m0_linear <- sum(cells$l_linear * cells$ybar)

c(kernel_mean = ybar_exposed - m0_mean, local_linear = ybar_exposed - m0_linear)
#>  kernel_mean local_linear 
#>       -0.122       -0.148
```

``` r

fit0 <- cdd(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5, b = 5,
            order = 0, ages = 45, levels = 1)
fit1 <- cdd(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5, b = 5,
            order = 1, ages = 45, levels = 1)

c(kernel_mean = fit0$ate, local_linear = fit1$ate)
#>  kernel_mean local_linear 
#>       -0.122       -0.148
```

The two calculations agree.
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
works with individual respondents and not with survey means, which gives
the same point estimate when there are no covariates and lets it add
covariates and compute standard errors from individual residuals.

The figure shows the two extrapolations.

``` r

line <- coef(lm(ybar ~ u, data = cells, weights = omega))
ggplot(cells, aes(u, 100 * ybar)) +
  geom_segment(aes(x = -6, xend = 0, y = 100 * m0_mean, yend = 100 * m0_mean),
               linetype = "dashed", colour = "grey40") +
  geom_segment(aes(x = -6, xend = 0, y = 100 * (line[1] - 6 * line[2]), yend = 100 * line[1]),
               colour = "#1F5F9E") +
  geom_point(size = 2) +
  annotate("point", x = 0, y = 100 * m0_mean, colour = "grey40", size = 2.4) +
  annotate("point", x = 0, y = 100 * m0_linear, colour = "#1F5F9E", size = 2.4) +
  annotate("point", x = 0, y = 100 * ybar_exposed, shape = 21, fill = "white", size = 2.4) +
  annotate("text", x = 0.15, y = 100 * c(m0_mean, m0_linear, ybar_exposed), hjust = 0, size = 3,
           label = c("kernel mean", "local-linear fit", "observed")) +
  scale_x_continuous(breaks = -6:0, limits = c(-6, 1.3)) +
  labs(x = "u (survey year minus 1993)", y = "Share \"always wrong\" (percent)") +
  theme_cdd()
#> Warning in geom_segment(aes(x = -6, xend = 0, y = 100 * m0_mean, yend = 100 * : All aesthetics have length 1, but the data has 5 rows.
#> ℹ Please consider using `annotate()` or provide this layer with data containing a single row.
#> Warning in geom_segment(aes(x = -6, xend = 0, y = 100 * (line[1] - 6 * line[2]), : All aesthetics have length 1, but the data has 5 rows.
#> ℹ Please consider using `annotate()` or provide this layer with data containing a single row.
```

![Pre-shock survey means at ages 40 to 50, the kernel mean and the
local-linear fit extrapolated to the exposed survey, and the observed
exposed mean.](estimator_files/figure-html/extrapolants-1.png)

Black points are the pre-shock survey means $`\bar Y_j`$. The dashed
line is the kernel mean and the solid line is the local-linear fit, each
carried to $`u = 0`$. The open point is the observed mean of the exposed
respondents. The effect estimate is the vertical distance from the open
point to the extrapolated point.

## Bias

Neither extrapolant recovers $`m(0)`$ exactly unless the cohort trend
has a particular shape. Expanding $`m(u)`$ around $`u = 0`$ shows what
each one misses.

**Kernel mean.** Its leading bias is proportional to the slope of the
cohort trend,

``` math
E[\hat m(0)] - m(0) \approx m'(0)\,\bar u, \qquad \bar u = \sum_j \ell_j u_j .
```

The quantity $`\bar u`$ is the weighted mean distance of the window from
the target, and
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
returns it as `ubar`. It is negative because all pre-shock surveys lie
before the exposed survey. If the outcome was rising across cohorts, the
kernel mean understates $`m(0)`$ and overstates the effect, and the
reverse holds for a falling trend.

**Local-linear fit.** Because $`\sum_j \ell_j u_j = 0`$, the slope term
vanishes and `ubar` is zero. What remains depends on curvature. If the
second derivative of the cohort trend is bounded, $`|m''(u)| \le M`$,
then

``` math
\bigl|E[\hat m(0)] - m(0)\bigr| \le M \times B, \qquad B = \tfrac{1}{2}\sum_j |\ell_j|\,u_j^2 .
```

$`B`$ is the bias factor. It depends only on the weights and the spacing
of the surveys, not on the outcome, and
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
returns it as `bb`.

``` r

c(B_by_hand = 0.5 * sum(abs(cells$l_linear) * cells$u^2), bb = fit1$bb)
#> B_by_hand        bb 
#>      15.2      15.2
c(ubar_by_hand = sum(cells$l_mean * cells$u), ubar = fit0$ubar)
#> ubar_by_hand         ubar 
#>        -3.47        -3.47
```

The bias factor grows quickly with the distance between the window and
the exposed survey and with the length of the window. A longer window
lowers the variance and raises $`B`$, and this is the trade-off behind
the choice of `H` (see [Choosing the extrapolant and the
window](https://wenhaojiangsoc.github.io/cohortDD/articles/bandwidth.md)).

## Standard error

The estimate is a difference between two independent pieces, the mean of
the exposed respondents and the extrapolated counterfactual, so the
variances add:

``` math
\widehat{\operatorname{se}}^2 = \underbrace{\sum_{i \in \text{exposed}} w_i^2\,(e_i - \hat\Delta)^2}_{\text{exposed mean}}
\;+\; \underbrace{\sum_{i \in \text{pre-shock}} \ell_i^2\, r_i^2}_{\text{extrapolated counterfactual}} .
```

Here $`w_i`$ are the survey weights of the exposed respondents scaled to
sum to one, $`e_i`$ is the outcome of exposed respondent $`i`$ minus the
counterfactual predicted for that respondent, $`\ell_i`$ is the weight
that pre-shock respondent $`i`$ receives in the extrapolation, and
$`r_i`$ is that respondent’s residual from the fit. The second term is
larger for the local-linear fit, because its weights are larger in
absolute value. The column `sum_l2` reports $`\sum_i \ell_i^2`$.

``` r

rbind(kernel_mean  = unlist(as.data.frame(fit0)[, c("ate", "se", "lower", "higher", "sum_l2")]),
      local_linear = unlist(as.data.frame(fit1)[, c("ate", "se", "lower", "higher", "sum_l2")]))
#>                 ate     se  lower  higher  sum_l2
#> kernel_mean  -0.122 0.0389 -0.198 -0.0454 0.00154
#> local_linear -0.148 0.0574 -0.261 -0.0356 0.01292
```

`lower` and `higher` are the usual confidence interval, `ate` plus or
minus $`z`$ times `se`, with the level set by `conf`. This interval is
centred correctly only if the extrapolation is unbiased.

[`cdd_bootstrap()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bootstrap.md)
gives an alternative standard error by resampling respondents within
birth cohorts. It is slower, and it is mainly useful when the
composition weights from `reweight` add sampling variability that the
formula above treats as fixed.

## The bias-aware interval

The confidence interval ignores extrapolation bias. The bias-aware
interval adds the bias bound on each side,

``` math
\bigl[\ \hat\Delta - M B - z\,\widehat{\operatorname{se}},\ \ \hat\Delta + M B + z\,\widehat{\operatorname{se}}\ \bigr].
```

If the curvature of the cohort trend is at most $`M`$, this interval
covers the effect with at least the nominal probability, whatever the
shape of the trend within that class.
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
returns it as `honest_lower` and `honest_higher`.

The bound $`M`$ cannot be estimated from the data without further
assumptions, so it is a sensitivity parameter. There are two ways to set
it.

- Leave `M = NULL`.
  [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
  then uses a rule-of-thumb value, reported as `curv`: twice the
  absolute quadratic coefficient of a quadratic in survey year fitted to
  all pre-shock surveys in the age band. This calibrates $`M`$ to the
  curvature seen before the shock.
- Pass a number, for example `M = 0.002`, to state the bound directly.
  The units are outcome units per year squared.

``` r

as.data.frame(fit1)[, c("age", "ate", "se", "lower", "higher", "bb", "curv",
                        "honest_lower", "honest_higher")]
#>   age    ate     se  lower  higher   bb    curv honest_lower honest_higher
#> 1  45 -0.148 0.0574 -0.261 -0.0356 15.2 0.00287       -0.304       0.00807

fit1_M <- cdd(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5, b = 5,
              order = 1, ages = 45, levels = 1, M = 0.001)
as.data.frame(fit1_M)[, c("age", "ate", "honest_lower", "honest_higher")]
#>   age    ate honest_lower honest_higher
#> 1  45 -0.148       -0.276       -0.0204
```

Two cautions apply. First, the rule-of-thumb curvature is itself an
estimate from few surveys and can be noisy at a single age. Second, the
bound $`M \times B`$ covers the curvature bias only. For the kernel mean
the leading bias is the slope term $`m'(0)\,\bar u`$, which the
curvature bound does not limit, so `honest_lower` and `honest_higher`
from an `order = 0` fit do not protect against a sloping cohort trend.

## Breakdown curvature

Instead of choosing $`M`$, one can ask how large $`M`$ would have to be
before the bias-aware interval includes zero. This value is the
breakdown curvature,

``` math
M_0 = \max\!\left(0,\ \frac{|\hat\Delta| - z\,\widehat{\operatorname{se}}}{B}\right).
```

A conclusion that the effect is not zero survives any curvature below
$`M_0`$.
[`cdd_breakdown()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_breakdown.md)
adds $`M_0`$ as the column `M0`.

``` r

fit3 <- cdd(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5, b = 5,
            order = 1, ages = c(25, 45, 65), levels = 1)
as.data.frame(cdd_breakdown(fit3))[, c("age", "ate", "se", "bb", "curv", "M0")]
#>   age     ate     se   bb    curv      M0
#> 1  25 -0.1692 0.0595 15.2 0.00271 0.00345
#> 2  45 -0.1481 0.0574 15.2 0.00287 0.00234
#> 3  65 -0.0353 0.0693 16.1 0.00190 0.00000
```

Compare `M0` with `curv`. When `M0` exceeds the rule-of-thumb curvature,
the bias-aware interval at that curvature excludes zero. When `M0` is
zero, the ordinary confidence interval already includes zero.

## Covariates and composition

Two arguments adjust for differences between the exposed respondents and
the pre-shock respondents other than the shock.

`controls` adds covariates to the fit. The counterfactual is predicted
for each exposed respondent at that respondent’s covariate values, so
the comparison holds the listed covariates at the distribution of the
exposed sample. The weights $`\ell`$ then also reproduce the covariate
means of the exposed sample.

`reweight` addresses changes in the composition of a cohort across
surveys, which arise from differential mortality, migration, and
nonresponse. For each cohort it reweights the respondents observed in
the window so that their distribution of the listed covariates matches
the distribution of the same cohort pooled over the surveys before the
window. Only covariates that do not change over the life course, such as
sex and race, belong here.

``` r

fit_cov <- cdd(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5, b = 5,
               order = 1, ages = c(25, 45, 65), levels = 1,
               controls = c("factor(race)", "factor(sex)", "educ"),
               reweight = c("factor(race)", "factor(sex)"))
as.data.frame(fit_cov)[, c("age", "ate", "se", "bb")]
#>   age     ate     se   bb
#> 1  25 -0.1361 0.0590 15.7
#> 2  45 -0.1569 0.0540 15.5
#> 3  65 -0.0438 0.0696 16.8
```

## Summary of the output columns

| Column | Formula or meaning |
|----|----|
| `ate` | $`\hat\Delta_c(k) = \bar Y_{\text{exposed}} - \sum_j \ell_j \bar Y_j`$ |
| `se` | Square root of the exposed-mean variance plus the variance of the extrapolated counterfactual |
| `lower`, `higher` | `ate` $`\mp\, z \times`$`se` |
| `bb` | Bias factor $`B = \tfrac12 \sum_j \lvert\ell_j\rvert u_j^2`$ |
| `curv` | Rule-of-thumb curvature, used as $`M`$ when `M = NULL` |
| `honest_lower`, `honest_higher` | Bias-aware interval, `ate` $`\mp\, (M B + z \times`$`se`$`)`$ |
| `ubar` | $`\bar u = \sum_j \ell_j u_j`$, zero for the local-linear fit |
| `sum_l2` | $`\sum_i \ell_i^2`$ over pre-shock respondents |
| `slope` | Fitted slope of the local-linear fit, per year |
| `sigma2` | Weighted residual variance of the fit |
| `n1`, `n0` | Numbers of exposed and pre-shock respondents in the age band |
