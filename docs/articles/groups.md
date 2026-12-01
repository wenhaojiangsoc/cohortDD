# Groups, trajectories and population averages

The single-year profile from
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
has one estimate per age, each with a wide interval. Three wrappers
summarize the same design at a coarser level.

- [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md)
  estimates the effect for age groups, either by age in the exposed
  survey or by age at onset.
- [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md)
  estimates one effect for the whole age range.
- [`cdd_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_design.md)
  runs all of these, with placebo dates, in one call.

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
1). The onset is 2015, the exposed surveys are 2016 and 2018, one and
three years after it, and every call uses the local-linear fit through
the five surveys of 2006 to 2014.

## How a group estimate is computed

A group estimate is one call to
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md) in
which the target age is the midpoint of the group and the age half-width
is half the width of the group. The group aged 30 to 44 has midpoint 37
and half-width 7, so all respondents aged 30 to 44 enter one comparison.
The estimate is the effect averaged over the cohorts in the group,
weighted by their numbers in the exposed survey.

Groups are described by a data frame with the columns `label`, `mid`,
and `hw`. The default has four groups.

``` r

data.frame(label = c("20-30", "30-44", "45-59", "60-74"),
           mid   = c(25, 37, 52, 67),
           hw    = c(5, 7, 7, 7))
#>   label mid hw
#> 1 20-30  25  5
#> 2 30-44  37  7
#> 3 45-59  52  7
#> 4 60-74  67  7
```

Because each group sets its own age band,
[`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md)
and
[`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md)
ignore the arguments `b` and `ages`. All other arguments of
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md),
such as `H`, `order`, `levels`, `controls`, and `reweight`, are passed
through.

## Age groups in one exposed survey

With `align = "interview"`, groups are defined by age in the exposed
survey. This is the grouped version of the age profile.

``` r

g16 <- cdd_groups(d, "natrace", onset = 2015, wave = 2016, H = 5, order = 1, levels = 1,
                  align = "interview", controls = ctrl, reweight = comp)
g16[, c("group", "wave", "age", "cohort", "ate", "se", "lower", "higher", "n1")]
#>   group wave age cohort   ate     se  lower higher  n1
#> 1 20-30 2016  25   1991 0.220 0.0575 0.1073  0.333 277
#> 2 30-44 2016  37   1979 0.165 0.0512 0.0645  0.265 325
#> 3 45-59 2016  52   1964 0.176 0.0473 0.0838  0.269 331
#> 4 60-74 2016  67   1949 0.145 0.0546 0.0382  0.252 258
```

Each row is one group. `age` is the midpoint age, `cohort` is the birth
year of the midpoint, and the remaining columns are as in the output of
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md).
The four groups moved by 22.0, 16.5, 17.6, 14.5 points from the youngest
to the oldest, with no gradient by age.

### Custom groups

Pass a data frame to `groups` to use other age ranges. The example uses
two groups, respondents under 45 and those 45 and over, which is the
kind of contrast a difference-in-differences between age groups reports.

``` r

two <- data.frame(label = c("20-44", "45-74"), mid = c(32, 59.5), hw = c(12, 14.5))
g_two <- cdd_groups(d, "natrace", onset = 2015, wave = 2016, H = 5, order = 1, levels = 1,
                    align = "interview", controls = ctrl, reweight = comp, groups = two)
g_two[, c("group", "ate", "se", "n1")]
#>   group   ate     se  n1
#> 1 20-44 0.178 0.0391 575
#> 2 45-74 0.165 0.0357 589
diff(rev(g_two$ate))   # younger minus older
#> [1] 0.0131
```

The difference between the two group estimates is 1.3 points, close to
zero. A comparison of age groups would report that number alone, and it
is the same number it would report had nobody moved; the group estimates
show that both halves of the age range moved by about 17 points.

## Following cohorts across surveys

A group defined by age in the exposed survey contains different people
in each survey: the respondents aged 20 to 30 in 2018 are not the
cohorts who were 20 to 30 in 2016. To follow the same cohorts, define
the groups by age at onset. With `align = "onset"` the labels refer to
age at the onset, and the target age is advanced in each later survey by
the number of years since onset, which the output reports as `k`.

``` r

traj <- cdd_groups(d, "natrace", onset = 2015, waves = c(2016, 2018), H = 5, order = 1,
                   levels = 1, align = "onset", controls = ctrl, reweight = comp)
traj[, c("group", "wave", "k", "age", "cohort", "ate", "se", "bb")]
#>   group wave k age cohort    ate     se   bb
#> 1 20-30 2016 1  26   1990 0.1840 0.0584 26.7
#> 2 30-44 2016 1  38   1978 0.1392 0.0521 25.4
#> 3 45-59 2016 1  53   1963 0.1897 0.0468 24.1
#> 4 60-74 2016 1  68   1948 0.1490 0.0560 24.4
#> 5 20-30 2018 3  28   1990 0.2410 0.0681 66.8
#> 6 30-44 2018 3  40   1978 0.2627 0.0632 64.0
#> 7 45-59 2018 3  55   1963 0.1873 0.0574 62.7
#> 8 60-74 2018 3  70   1948 0.0847 0.0739 63.1
```

The column `cohort` is constant within a group, which confirms that the
same birth cohorts are followed, and `age` rises with `k`. In every row
the counterfactual comes from the same five pre-event surveys. What
changes with `wave` is the distance of the extrapolation, and the bias
factor `bb` grows with it, so the bias-aware interval widens faster than
the sampling interval.

The figure shows the two views of the same estimates. Panel A sets the
groups side by side for each survey, with the population estimate for
2016 as the reference band. Panel B draws the trajectories with
[`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md),
with one group highlighted.

``` r

pa <- cdd_popavg(d, "natrace", onset = 2015, waves = c(2016, 2018), lo = 20, hi = 70,
                 H = 5, order = 1, levels = 1, controls = ctrl, reweight = comp)
a <- plot_estimates(traj, by = "group", series = "wave", scale = 100, ref = pa[1, ],
                    xlab = "Cohort group (age in 2015)", ylab = "Effect (points)")
b <- plot_dynamics(traj, focal = "20-30", scale = 100, ylab = "Effect (points)")
titled(a, "A. Groups in each survey") | titled(b, "B. Trajectories")
```

![Two panels. A: cohort-group estimates in 2016 and 2018 with both
intervals. B: trajectories of the four cohort groups by years since
onset.](groups_files/figure-html/dynamics-1.png)

A trajectory that moves further from zero indicates a response that
continued after the event, a flat one a shift that was retained, and one
that returns toward zero a response that faded. Here every group is
still above zero in 2018. The two groups under 45 stand somewhat higher
than in 2016 and the oldest group somewhat lower, but the intervals for
2018 are wide, and that survey also follows the 2016 election, so the
later estimates are best read as the effect of the period.

## Population average

[`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md)
pools all respondents aged `lo` to `hi` into one estimate per exposed
survey. It is the number to report when a single summary of the event is
needed, and it is the natural statistic for placebo comparisons across
dates.

``` r

pa[, c("group", "wave", "k", "ate", "se", "lower", "higher", "honest_lower", "honest_higher")]
#>   group wave k   ate     se lower higher honest_lower honest_higher
#> 1 20-70 2016 1 0.167 0.0274 0.114  0.221        0.109         0.225
#> 2 20-70 2018 3 0.211 0.0340 0.145  0.278        0.134         0.289
```

The population average is defined by age in the exposed survey, so the
cohorts it covers shift from one survey to the next. It has the smallest
standard error of all the summaries because it uses every respondent in
the age range. Pooling ages does not reduce the bias factor, which
depends on the spacing of the surveys, so the population average is no
less exposed to extrapolation bias than a group estimate. Here it is
16.7 points in 2016 and 21.1 in 2018.

## Everything in one call: `cdd_design()`

[`cdd_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_design.md)
runs the population average, the single-year profile, the age groups,
the cohort groups, and the placebo versions for one outcome, and returns
one data frame.

``` r

des <- cdd_design(d, "natrace", onset = 2015, waves = c(2016, 2018),
                  placebos = list(c(2011, 2012), c(2013, 2014)),
                  ages = seq(20, 70, by = 5), b = 5, H = 5, order = 1, levels = 1,
                  controls = ctrl, reweight = comp)
with(des, table(type, wave))
#>                 wave
#> type             2012 2014 2016 2018
#>   cgroup            0    0    4    4
#>   group             0    0    4    4
#>   main              0    0   11   11
#>   placebo          11   11    0    0
#>   placebo_cgroup    4    4    0    0
#>   placebo_popavg    1    1    0    0
#>   popavg            0    0    1    1
```

The column `type` identifies the rows.

| `type` | Content | Produced by |
|----|----|----|
| `popavg` | Population-average effect per exposed survey | [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md) |
| `main` | Single-year age profile per exposed survey | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md) with `ages` and `b` |
| `group` | Age groups by age in the exposed survey | `cdd_groups(align = "interview")` |
| `cgroup` | Cohort groups by age at onset | `cdd_groups(align = "onset")` |
| `placebo_popavg`, `placebo`, `placebo_cgroup` | The same quantities at each placebo date | the same functions with the placebo onset |

Placebo dates are given in the argument `placebos`, a list of pairs
`c(onset, wave)` as in
[`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md).
Set `profile = FALSE` to skip the single-year profile, which is the
slowest part. Subsets of the result feed the plotting functions.

``` r

pp <- subset(des, type %in% c("popavg", "placebo_popavg"))
pp$placebo <- pp$type == "placebo_popavg"
a <- plot_estimates(pp, by = "wave", open = "placebo", scale = 100, vline = 2014.6,
                    xlab = "Survey treated as the first one after an event", ylab = "Estimate (points)") +
  scale_x_continuous(breaks = seq(2012, 2018, 2))
b <- plot_estimates(subset(des, type == "cgroup"), by = "group", series = "wave", scale = 100,
                    xlab = "Cohort group (age in 2015)", ylab = "Effect (points)")
titled(a, "A. Population average and placebo dates") | titled(b, "B. Cohort groups")
```

![Two panels drawn from the cdd_design output. A: population estimates
at placebo dates and exposed surveys. B: cohort-group
estimates.](groups_files/figure-html/design-use-1.png)

## Which summary to report

- Use the **population average** for the overall size of the response
  and for comparisons with placebo dates.
- Use **age groups by age in the exposed survey** to describe who
  responded at a given date.
- Use **cohort groups by age at onset** to describe what happened to the
  same cohorts afterwards.
- Use the **single-year profile** as the detailed picture behind the
  group estimates, keeping in mind that neighbouring ages are not
  independent.

The [replication
article](https://wenhaojiangsoc.github.io/cohortDD/articles/floyd.md)
applies the same summaries to a case with a single pre-event survey,
where the group estimates recover a published difference-in-differences.
