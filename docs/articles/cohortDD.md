# Get started with cohortDD

This article walks through one complete analysis, from the raw surveys
to a plot of the effect by age. The example is the gay-rights
controversy of 1992-93 and its effect on attitudes toward same-sex
relations in the General Social Survey.

## The design in one paragraph

A period shock is an event with a date, and it reaches everyone alive at
that date. Because nobody is unexposed after the shock, a comparison of
people within the same survey cannot identify its effect. The cohort
discontinuity design (CDD) instead holds age fixed and compares birth
cohorts. Fix an age, say 30. The respondents aged 30 in the first survey
after the shock belong to one cohort, and the respondents aged 30 in
each earlier survey belong to earlier cohorts who reached that age
before the shock. The outcomes of those earlier cohorts trace a cohort
trend at age 30. The design extrapolates that trend to the exposed
cohort and takes the difference between what the exposed cohort reports
and what the trend predicts.

The notation used throughout the site is the following.

| Symbol | Meaning |
|----|----|
| $`t_0`$ | Onset of the shock. |
| $`k`$ | Years since onset at which the exposed cohort is observed. The exposed survey is taken in year $`t_0 + k`$. |
| $`c`$ | Birth cohort. A respondent aged $`a`$ in the exposed survey belongs to cohort $`c = t_0 + k - a`$. |
| $`\Delta_c(k)`$ | Effect of the shock on cohort $`c`$, $`k`$ years since onset. This is the estimand. |
| $`u`$ | Survey year minus the year of the exposed survey. It is negative for pre-shock surveys. At a fixed age it is also the birth-year distance from the target cohort. |
| $`m(u)`$ | Cohort trend at the fixed age: the mean outcome, without the shock, of the cohort born $`u`$ years from the target cohort. |
| $`m(0)`$ | The counterfactual: the mean outcome the target cohort would have had without the shock. |

The estimate is the observed mean of the exposed cohort minus an
estimate of $`m(0)`$ obtained by extrapolating $`m(u)`$ from the
pre-shock surveys.

## The data

`gss_culture` is an extract of the cumulative General Social Survey with
one row per respondent. The design needs three columns, which are the
survey year, the age of the respondent, and a survey weight. Their
default names are `year`, `age`, and `weight`, and the arguments `year`,
`age`, and `weight` of
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
accept other names.

``` r

library(cohortDD)
data(gss_culture)

gss_culture[1:5, c("year", "age", "sex", "race", "educ", "weight", "homosex")]
#>   year age sex race educ weight homosex
#> 1 1985  33   1    1   16  0.847       3
#> 2 1985  49   1    1   19  0.632       3
#> 3 1985  23   2    1   16  3.344       4
#> 4 1985  26   2    1   20  0.687       4
#> 5 1985  24   2    1   17  0.685       4
```

The outcome is `homosex`, the item on sexual relations between two
adults of the same sex. It has four answers, from 1 (“always wrong”) to
4 (“not wrong at all”). The item was not asked in every survey, and
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
drops respondents with a missing outcome before it counts surveys.

``` r

with(subset(gss_culture, !is.na(homosex) & year <= 1998), table(year))
#> year
#> 1985 1987 1988 1989 1990 1991 1993 1994 1996 1998 
#> 1477 1736  934  972  872  922 1005 1881 1777 1744
```

The shock onset is $`t_0 = 1992`$. The first exposed survey is 1993, so
$`k = 1`$. The pre-shock surveys are those taken before 1992.

## Look at the aggregate series first

[`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md)
draws the design for all ages pooled, which is a useful first check that
the pre-shock trend is close to a line.

``` r

plot_design(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5,
            lo = 20, hi = 70, from = 1985, level = 1, scale = 100) +
  ggplot2::labs(y = "Share answering \"always wrong\" (percent)")
```

![Share answering always wrong by survey year, with the local-linear fit
through 1987 to 1991 extrapolated to
1993.](cohortDD_files/figure-html/design-1.png)

Filled points are survey means of the share answering “always wrong”
among respondents aged 20 to 70. The shaded region marks the five
pre-shock surveys used in the fit, 1987 to 1991. The solid line is the
local-linear fit through those surveys and the dotted segment is its
extrapolation to 1993. The grey point is the extrapolated
counterfactual, the open points are the observed means after the shock,
and the arrow is the gap between the observed 1993 mean and the
counterfactual.

## Estimate the effect by age

[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
repeats this comparison at each target age.

``` r

fit <- cdd(gss_culture, outcome = "homosex",
           onset = 1992,       # shock onset t0
           wave  = 1993,       # exposed survey
           H     = 5,          # number of pre-shock surveys
           b     = 5,          # age half-width: pool ages a - 5 to a + 5
           order = 1,          # 1 = local-linear fit, 0 = kernel mean
           ages  = 20:70,      # target ages in the exposed survey
           levels = 1,         # outcome level: 1 = "always wrong"
           controls = c("factor(race)", "factor(sex)", "educ"),
           reweight = c("factor(race)", "factor(sex)"))
```

The arguments have the following roles.

- `onset` and `wave` give $`t_0`$ and the year of the exposed survey.
  Surveys taken before `onset` are pre-shock surveys.
- `H` is the number of pre-shock surveys used, counted back from the
  most recent one. Here these are the surveys of 1987, 1988, 1989, 1990,
  and 1991.
- `b` is the age half-width. For target age 30 and `b = 5` the estimate
  uses respondents aged 25 to 35 in every survey. A wider band lowers
  the variance and averages the effect over more cohorts.
- `order` selects the extrapolant. `order = 1` is the local-linear fit,
  a weighted regression line through the pre-shock surveys evaluated at
  the exposed survey. `order = 0` is the kernel mean, a weighted average
  of the pre-shock surveys.
- `levels` selects levels of a categorical outcome. Each level is
  analysed as a 0/1 indicator, so the effect is a change in the
  probability of that answer. Leaving `levels` at its default estimates
  every level. Set `continuous = TRUE` for a numeric outcome.
- `controls` lists covariates that enter the fit additively. The
  counterfactual is then evaluated at the covariate values of the
  exposed respondents.
- `reweight` lists time-invariant covariates used to hold the
  composition of each cohort fixed across surveys by inverse-probability
  weighting.

## Read the output

The result is a data frame with one row per target age and outcome
level.

``` r

fit
#> Cohort Discontinuity estimates: homosex, onset 1992, exposed survey 1993 (k = 1), H = 5 pre-shock surveys (1987/1988/1989/1990/1991), b = 5, local-linear fit, triangular kernel
#>  age cohort level      ate      se   lower    higher    bb      curv  n1
#>   20   1973     1 -0.17522 0.07469 -0.3216 -0.028834 15.97 2.886e-03 110
#>   21   1972     1 -0.17510 0.07225 -0.3167 -0.033493 15.61 1.968e-03 125
#>   22   1971     1 -0.20531 0.06711 -0.3368 -0.073779 15.59 3.163e-03 144
#>   23   1970     1 -0.17422 0.06266 -0.2970 -0.051407 15.59 3.588e-03 174
#>   24   1969     1 -0.13955 0.05973 -0.2566 -0.022486 15.70 4.749e-04 193
#>   25   1968     1 -0.13607 0.05895 -0.2516 -0.020525 15.69 2.527e-03 205
#>   26   1967     1 -0.13257 0.05821 -0.2467 -0.018473 15.59 2.243e-03 215
#>   27   1966     1 -0.10671 0.05732 -0.2191  0.005637 15.93 1.639e-03 218
#>   28   1965     1 -0.08539 0.05614 -0.1954  0.024633 16.08 4.373e-04 228
#>   29   1964     1 -0.08133 0.05574 -0.1906  0.027913 15.93 1.171e-03 227
#>   30   1963     1 -0.10980 0.05432 -0.2163 -0.003338 15.78 1.348e-04 235
#>   31   1962     1 -0.12942 0.05444 -0.2361 -0.022718 15.94 7.747e-04 237
#>   32   1961     1 -0.08465 0.05274 -0.1880  0.018713 16.23 3.859e-03 245
#>   33   1960     1 -0.05543 0.05215 -0.1576  0.046783 16.29 7.131e-03 249
#>   34   1959     1 -0.05998 0.05261 -0.1631  0.043137 16.12 9.806e-03 250
#>   35   1958     1 -0.06339 0.05209 -0.1655  0.038715 16.01 8.438e-03 252
#>   36   1957     1 -0.05930 0.05143 -0.1601  0.041501 15.81 1.246e-02 256
#>   37   1956     1 -0.03790 0.05129 -0.1384  0.062633 15.78 1.416e-02 250
#>   38   1955     1 -0.08976 0.05120 -0.1901  0.010596 15.52 8.153e-03 256
#>   39   1954     1 -0.09406 0.05175 -0.1955  0.007369 15.32 6.076e-03 255
#>   40   1953     1 -0.09748 0.05239 -0.2002  0.005204 15.45 3.720e-03 259
#>   41   1952     1 -0.08550 0.05383 -0.1910  0.020012 15.70 5.589e-03 257
#>   42   1951     1 -0.08202 0.05445 -0.1887  0.024700 15.64 3.679e-03 252
#>   43   1950     1 -0.13681 0.05363 -0.2419 -0.031702 15.47 6.146e-05 242
#>   44   1949     1 -0.14028 0.05427 -0.2466 -0.033909 15.40 2.982e-03 238
#>   45   1948     1 -0.15688 0.05396 -0.2626 -0.051132 15.49 3.192e-03 221
#>   46   1947     1 -0.17952 0.05517 -0.2877 -0.071383 15.76 1.857e-03 213
#>   47   1946     1 -0.20543 0.05508 -0.3134 -0.097478 15.89 3.209e-03 199
#>   48   1945     1 -0.22275 0.05598 -0.3325 -0.113032 15.98 2.425e-03 193
#>   49   1944     1 -0.17228 0.05674 -0.2835 -0.061076 16.13 3.757e-03 183
#>   50   1943     1 -0.16621 0.05768 -0.2793 -0.053160 16.32 5.721e-04 179
#>   51   1942     1 -0.18596 0.05752 -0.2987 -0.073215 15.79 5.991e-03 168
#>   52   1941     1 -0.19513 0.05676 -0.3064 -0.083879 15.29 2.785e-05 160
#>   53   1940     1 -0.18002 0.05631 -0.2904 -0.069650 15.37 5.534e-04 155
#>   54   1939     1 -0.16030 0.05784 -0.2737 -0.046934 15.53 9.136e-04 151
#>   55   1938     1 -0.14081 0.05932 -0.2571 -0.024539 15.66 3.217e-03 144
#>   56   1937     1 -0.11293 0.06112 -0.2327  0.006861 15.93 5.998e-03 139
#>   57   1936     1 -0.06622 0.06076 -0.1853  0.052878 15.68 5.969e-03 137
#>   58   1935     1 -0.06417 0.06428 -0.1902  0.061819 15.57 1.519e-03 134
#>   59   1934     1 -0.06226 0.06512 -0.1899  0.065370 15.67 1.258e-03 131
#>   60   1933     1 -0.10038 0.06532 -0.2284  0.027651 16.18 1.004e-03 127
#>   61   1932     1 -0.10540 0.06940 -0.2414  0.030632 16.37 8.632e-04 126
#>   62   1931     1 -0.08589 0.06840 -0.2200  0.048174 16.21 5.992e-03 121
#>   63   1930     1 -0.01967 0.06924 -0.1554  0.116041 16.30 1.520e-03 119
#>   64   1929     1 -0.01441 0.06949 -0.1506  0.121787 16.54 5.556e-04 114
#>   65   1928     1 -0.04379 0.06960 -0.1802  0.092614 16.76 3.408e-03 110
#>   66   1927     1 -0.01845 0.06726 -0.1503  0.113385 16.60 1.197e-03 111
#>   67   1926     1 -0.04602 0.06603 -0.1754  0.083400 16.09 2.572e-03 114
#>   68   1925     1 -0.02375 0.06802 -0.1571  0.109563 15.86 1.478e-03 113
#>   69   1924     1 -0.05262 0.06577 -0.1815  0.076293 15.96 4.421e-03 113
#>   70   1923     1 -0.03235 0.06310 -0.1560  0.091311 15.87 6.005e-03 120
```

The header repeats the settings. The columns are these.

| Column | Meaning |
|----|----|
| `age`, `cohort` | Target age in the exposed survey and the birth cohort, `wave - age`. |
| `ate` | Estimated effect $`\hat\Delta_c(k)`$. For a categorical outcome it is on the probability scale, so `-0.15` is a fall of 15 percentage points. |
| `se` | Standard error. It combines the sampling variance of the exposed mean and the variance of the extrapolated counterfactual. |
| `lower`, `higher` | 95 percent confidence interval, `ate` plus or minus 1.96 `se`. |
| `bb` | Bias factor $`B`$. Multiplying it by a bound $`M`$ on the curvature of the cohort trend gives the largest possible bias of the local-linear fit. |
| `curv` | A rule-of-thumb value of $`M`$ estimated from the pre-shock surveys. |
| `n1` | Number of exposed respondents in the age band. |

Further columns are stored and can be reached after converting to a
plain data frame, for example `as.data.frame(fit)$honest_lower`. The
article on [the estimator and its
inference](https://wenhaojiangsoc.github.io/cohortDD/articles/estimator.md)
explains each of them.

[`summary()`](https://rdrr.io/r/base/summary.html) condenses the
profile.

``` r

summary(fit)
#>   level ages mean_ate share_signif mean_bb mean_n1
#> 1     1   51   -0.109        0.431    15.9     184
```

`mean_ate` is the average effect across the target ages and
`share_signif` is the share of ages whose confidence interval excludes
zero.

## Plot the age profile

``` r

plot_profile(fit, level = "1", scale = 100, ylab = "Effect (percentage points)")
```

![Estimated effect by age in 1993 with the confidence interval and the
bias-aware interval.](cohortDD_files/figure-html/profile-1.png)

The line is the estimated effect at each age in 1993, in percentage
points. The dark band is the 95 percent confidence interval. The light
band is the bias-aware interval, which widens the confidence interval by
$`M \times B`$ on each side to allow for curvature in the cohort trend.
In this example the share answering “always wrong” fell among cohorts
younger than about 60 in 1993, and the estimates for older cohorts are
close to zero. Neighbouring ages share most of their respondents because
the age bands overlap, so the profile should be read as a smooth curve
and not as 51 independent estimates.

## Next steps

- [The estimator and its
  inference](https://wenhaojiangsoc.github.io/cohortDD/articles/estimator.md)
  explains the weights, the bias factor, the standard error, and the two
  intervals.
- [Choosing the extrapolant and the
  window](https://wenhaojiangsoc.github.io/cohortDD/articles/bandwidth.md)
  shows how to choose between the kernel mean and the local-linear fit
  and how many pre-shock surveys to use.
- [Tests and
  falsification](https://wenhaojiangsoc.github.io/cohortDD/articles/tests.md)
  covers placebo shocks, the permutation test, negative-control
  outcomes, and covariate checks.
- [Visualization](https://wenhaojiangsoc.github.io/cohortDD/articles/visualization.md)
  shows every plotting function.
- [Groups, trajectories and population
  averages](https://wenhaojiangsoc.github.io/cohortDD/articles/groups.md)
  summarizes the profile by age group and follows cohorts across later
  surveys.
