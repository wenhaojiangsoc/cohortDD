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
data(gss_culture)

ctl <- c("factor(race)", "factor(sex)", "educ")
```

The running example is the 1992-93 shock, outcome `homosex`, level 1
(“always wrong”), onset $`t_0 = 1992`$, first exposed survey 1993.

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

g93 <- cdd_groups(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5,
                  order = 1, levels = 1, align = "interview", controls = ctl)
g93[, c("group", "wave", "age", "cohort", "ate", "se", "lower", "higher", "n1")]
#>   group wave age cohort      ate     se  lower   higher  n1
#> 1 20-30 1993  25   1968 -0.13748 0.0588 -0.253 -0.02214 205
#> 2 30-44 1993  37   1956 -0.08003 0.0444 -0.167  0.00696 340
#> 3 45-59 1993  52   1941 -0.19342 0.0495 -0.290 -0.09645 227
#> 4 60-74 1993  67   1926 -0.00909 0.0544 -0.116  0.09753 158
```

Each row is one group. `age` is the midpoint age, `cohort` is the birth
year of the midpoint, and the remaining columns are as in the output of
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md).

The groups can be overlaid on the single-year profile.

``` r

fit <- cdd(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5, b = 5,
           order = 1, ages = 20:70, levels = 1, controls = ctl)
plot_profile(fit, level = "1", groups = g93, scale = 100,
             ylab = "Effect (percentage points)")
```

![Single-year age profile with the four age-group estimates
overlaid.](groups_files/figure-html/interview-plot-1.png)

### Custom groups

Pass a data frame to `groups` to use other age ranges. The example uses
ten-year groups.

``` r

decades <- data.frame(label = c("20-29", "30-39", "40-49", "50-59", "60-69"),
                      mid   = c(24.5, 34.5, 44.5, 54.5, 64.5),
                      hw    = 4.5)
g_dec <- cdd_groups(gss_culture, "homosex", onset = 1992, wave = 1993, H = 5,
                    order = 1, levels = 1, align = "interview", controls = ctl,
                    groups = decades)
g_dec[, c("group", "ate", "se", "n1")]
#>   group     ate     se  n1
#> 1 20-29 -0.1545 0.0622 182
#> 2 30-39 -0.0578 0.0547 228
#> 3 40-49 -0.1762 0.0556 207
#> 4 50-59 -0.1537 0.0608 132
#> 5 60-69 -0.0145 0.0714 105
```

## Following cohorts across surveys

A group defined by age in the exposed survey contains different people
in each survey: the respondents aged 20 to 30 in 1998 are not the
cohorts who were 20 to 30 in 1993. To follow the same cohorts, define
the groups by age at onset. With `align = "onset"` the labels refer to
age at $`t_0`$, and the target age is advanced by $`k`$ years in the
survey taken $`k`$ years since onset.

``` r

traj <- cdd_groups(gss_culture, "homosex", onset = 1992,
                   waves = c(1993, 1994, 1996, 1998), H = 5, order = 1,
                   levels = 1, align = "onset", controls = ctl)
traj[, c("group", "wave", "k", "age", "cohort", "ate", "se")]
#>    group wave k age cohort      ate     se
#> 1  20-30 1993 1  26   1967 -0.13328 0.0582
#> 2  30-44 1993 1  38   1955 -0.09507 0.0446
#> 3  45-59 1993 1  53   1940 -0.17459 0.0498
#> 4  60-74 1993 1  68   1925  0.00692 0.0535
#> 5  20-30 1994 2  27   1967 -0.13113 0.0597
#> 6  30-44 1994 2  39   1955 -0.04022 0.0472
#> 7  45-59 1994 2  54   1940 -0.12058 0.0514
#> 8  60-74 1994 2  69   1925 -0.02921 0.0546
#> 9  20-30 1996 4  29   1967 -0.22044 0.0775
#> 10 30-44 1996 4  41   1955 -0.13195 0.0632
#> 11 45-59 1996 4  56   1940 -0.14809 0.0703
#> 12 60-74 1996 4  71   1925 -0.07277 0.0709
#> 13 20-30 1998 6  31   1967 -0.25624 0.0933
#> 14 30-44 1998 6  43   1955 -0.15460 0.0826
#> 15 45-59 1998 6  58   1940 -0.09830 0.0900
#> 16 60-74 1998 6  73   1925 -0.11351 0.0885
```

The column `cohort` is constant within a group, which confirms that the
same birth cohorts are followed, and `age` rises with `k`. The sequence
of estimates for one group is the trajectory $`\hat\Delta_c(k)`$ of that
group over $`k`$.

In every row the counterfactual comes from the same pre-shock surveys,
1987 to 1991. What changes with `wave` is the distance of the
extrapolation. The standard error and the bias factor grow with that
distance.

``` r

subset(traj, group == "20-30", select = c(wave, k, ate, se, bb))
#>    wave k    ate     se    bb
#> 1  1993 1 -0.133 0.0582  15.5
#> 5  1994 2 -0.131 0.0597  32.4
#> 9  1996 4 -0.220 0.0775  94.9
#> 13 1998 6 -0.256 0.0933 209.6
```

[`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md)
draws the trajectories.

``` r

plot_dynamics(traj, level = "1", focal = "20-30", scale = 100,
              ylab = "Effect (percentage points)")
```

![Trajectories of the effect by years since onset for four cohort
groups.](groups_files/figure-html/dynamics-1.png)

The black line with confidence bars is the group named in `focal` and
the grey lines are the other groups. A trajectory that moves further
from zero as $`k`$ grows indicates a response that continued after the
shock, and a flat trajectory indicates a shift that was retained without
further change. The wide bars at large $`k`$ are a reminder that long
extrapolations are less certain, and a trajectory should be read
together with the placebo checks in [Tests and
falsification](https://wenhaojiangsoc.github.io/cohortDD/articles/tests.md).

## Population average

[`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md)
pools all respondents aged `lo` to `hi` into one estimate per exposed
survey. It is the number to report when a single summary of the shock is
needed, and it is the natural statistic for placebo comparisons across
dates.

``` r

pa <- cdd_popavg(gss_culture, "homosex", onset = 1992,
                 waves = c(1993, 1994, 1996, 1998), lo = 20, hi = 70,
                 H = 5, order = 1, levels = 1, controls = ctl)
pa[, c("group", "wave", "k", "ate", "se", "lower", "higher", "honest_lower", "honest_higher")]
#>   group wave k    ate     se  lower  higher honest_lower honest_higher
#> 1 20-70 1993 1 -0.119 0.0278 -0.174 -0.0646       -0.189      -0.04968
#> 2 20-70 1994 2 -0.103 0.0286 -0.159 -0.0470       -0.190      -0.01608
#> 3 20-70 1996 4 -0.167 0.0378 -0.241 -0.0935       -0.333      -0.00235
#> 4 20-70 1998 6 -0.205 0.0472 -0.298 -0.1130       -0.499       0.08785
```

The population average is defined by age in the exposed survey, so the
cohorts it covers shift by $`k`$ years from one survey to the next. It
has the smallest standard error of all the summaries because it uses
every respondent in the age range. Its bias-aware interval is often not
much narrower than that of a group, because pooling ages does not reduce
the bias factor, which depends on the spacing of the surveys.

## Everything in one call: `cdd_design()`

[`cdd_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_design.md)
runs the population average, the single-year profile, the age groups,
the cohort groups, and the placebo versions for one outcome, and returns
one data frame.

``` r

des <- cdd_design(gss_culture, "homosex", onset = 1992,
                  waves = c(1993, 1994, 1996),
                  placebos = list(c(1991, 1991)),
                  ages = seq(20, 70, by = 5), b = 5,
                  H = 5, order = 1, levels = 1, controls = ctl)
with(des, table(type, wave))
#>                 wave
#> type             1991 1993 1994 1996
#>   cgroup            0    4    4    4
#>   group             0    4    4    4
#>   main              0   11   11   11
#>   placebo          11    0    0    0
#>   placebo_cgroup    4    0    0    0
#>   placebo_popavg    1    0    0    0
#>   popavg            0    1    1    1
```

The column `type` identifies the rows.

| `type` | Content | Produced by |
|----|----|----|
| `popavg` | Population-average effect per exposed survey | [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md) |
| `main` | Single-year age profile per exposed survey | [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md) with `ages` and `b` |
| `group` | Age groups by age in the exposed survey | `cdd_groups(align = "interview")` |
| `cgroup` | Cohort groups by age at onset | `cdd_groups(align = "onset")` |
| `placebo_popavg`, `placebo`, `placebo_cgroup` | The same quantities at each placebo date | the same functions with the placebo onset |

Each placebo date is a pair `c(onset, wave)`, as in
[`cdd_placebo()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_placebo.md).
Set `profile = FALSE` to skip the single-year profile, which is the
slowest part.

Subsets of the result feed the plotting functions.

``` r

plot_profile(subset(des, type == "main"), level = "1", scale = 100, facet = "wave",
             ylab = "Effect (percentage points)")
```

![Age profiles in 1993, 1994 and 1996 taken from the cdd_design
output.](groups_files/figure-html/design-use-1.png)

``` r

plot_dynamics(subset(des, type == "cgroup"), level = "1", focal = "30-44", scale = 100,
              ylab = "Effect (percentage points)")
```

![Trajectories of the cohort groups taken from the cdd_design
output.](groups_files/figure-html/design-dyn-1.png)

``` r

subset(des, type %in% c("popavg", "placebo_popavg"),
       select = c(type, onset, wave, k, ate, se))
#>              type onset wave k     ate     se
#> 1          popavg  1992 1993 1 -0.1191 0.0278
#> 21         popavg  1992 1994 2 -0.1031 0.0286
#> 41         popavg  1992 1996 4 -0.1675 0.0378
#> 61 placebo_popavg  1991 1991 0  0.0285 0.0223
```

## Which summary to report

- Use the **population average** for the overall size of the shock and
  for comparisons with placebo dates.
- Use **age groups by age in the exposed survey** to describe who
  responded at a given date.
- Use **cohort groups by age at onset** to describe what happened to the
  same people afterwards.
- Use the **single-year profile** as the detailed picture behind the
  group estimates, keeping in mind that neighbouring ages are not
  independent.
