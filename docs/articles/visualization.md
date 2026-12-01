# Visualization

The package has five plotting functions and one theme. Each function
returns a `ggplot` object, so labels, scales, and themes can be changed
by adding ggplot2 layers, and panels can be combined with a package such
as patchwork.

| Function | Input | Shows |
|----|----|----|
| [`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md) | the survey data | The design for all ages pooled: survey means, the fit through the pre-event surveys with its bands, the extrapolated counterfactual, and the gap |
| [`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md) | output of [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md) | The age profile: effect by age in the exposed survey with its two intervals |
| [`plot_estimates()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_estimates.md) | output of [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md), [`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md), or [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md) | A set of estimates by group, date, or specification, each with its two intervals |
| [`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md) | output of [`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md) | Trajectories: effect by years since onset for cohort groups |
| [`plot_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_bandwidth.md) | output of [`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md) | Estimated mean squared error by number of pre-event surveys |
| [`theme_cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/theme_cdd.md) | none | The plain theme used by all five |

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

All examples use the case of the [Get
started](https://wenhaojiangsoc.github.io/cohortDD/articles/cohortDD.md)
article: Ferguson in the General Social Survey, the share saying too
little is spent on improving the conditions of Blacks (`natrace`, level
1), with onset 2015 and exposed surveys 2016 and 2018. Two conventions
hold across the figures. Where an estimate has two intervals, the
sampling interval is the thick bar or the darker band and the bias-aware
interval is the thin bar or the lighter band. And the helper `titled()`
above gives a panel its lettered title when two figures are placed side
by side.

## `plot_design()`: the design in one picture

[`plot_design()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_design.md)
works on the raw data and needs no fitted object. It pools respondents
aged `lo` to `hi`, computes the weighted mean of the outcome in each
survey, fits the extrapolant through the `H` pre-event surveys, and
extends it to the exposed survey. Pointing `wave` at a later survey
shows the extrapolation over a longer distance.

``` r

a <- plot_design(d, "natrace", onset = 2015, wave = 2016, H = 5,
                 lo = 20, hi = 70, from = 2000, level = 1, scale = 100) +
  labs(y = "Too little spent on Blacks (%)")
b <- plot_design(d, "natrace", onset = 2015, wave = 2018, H = 5,
                 lo = 20, hi = 70, from = 2000, level = 1, scale = 100) +
  labs(y = "Too little spent on Blacks (%)")
titled(a, "A. Extended to 2016") | titled(b, "B. Extended to 2018")
```

![Two panels of the design figure, with the fit extended to the 2016
survey and to the 2018
survey.](visualization_files/figure-html/design-1.png)

How to read the figure:

- Filled points are survey means before the event and white-filled
  points are survey means after it, each with its 95 percent interval.
- The shaded region covers the `H` pre-event surveys used in the fit,
  and the vertical dashed line marks the onset.
- The solid line is the kernel-weighted fit and the dashed segment its
  extension to the exposed survey. The darker band around it is its
  sampling band, and the lighter band adds the largest bias the fit
  could have under the curvature bound, which widens along the
  extension.
- The blue point is the extrapolated counterfactual, the estimate of
  what the exposed cohorts would have reported without the event.
- The arrow is the gap between the observed mean and the counterfactual,
  labelled with its value.

Useful arguments are `from` (the first survey shown), `level` (the level
of a categorical outcome to plot as a share, or `NULL` for a numeric
outcome), `scale` (use 100 for percent), `order` (0 for the kernel
mean), `bands` and `M` (the bands and the curvature bound), `digits`
(digits in the gap label), and the colours `col_fit`, `col_window`,
`col_cf`, and `col_point`. The figure is descriptive: it uses no
covariates and pools all ages, so its gap need not equal an estimate
from
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
with controls.

## `plot_profile()`: the age profile

[`plot_profile()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_profile.md)
draws the estimates from
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
against age in the exposed survey. `facet` splits the plot by a column
of the input, which is how to compare profiles across exposed surveys,
outcomes, or specifications: stack the fits in one data frame with a
column that identifies them.

``` r

fit <- function(w) cdd(d, "natrace", onset = 2015, wave = w, H = 5, b = 5, order = 1,
                       ages = 20:70, levels = 1, controls = ctrl, reweight = comp)
fit16 <- fit(2016); fit18 <- fit(2018)
two <- rbind(cbind(as.data.frame(fit16), survey = "A. 2016, by age in 2016"),
             cbind(as.data.frame(fit18), survey = "B. 2018, by age in 2018"))
plot_profile(two, scale = 100, facet = "survey", ylab = "Effect (points)")
```

![Age profiles of the effect in the 2016 and 2018 surveys, with sampling
and bias-aware bands.](visualization_files/figure-html/profile-1.png)

How to read the figure:

- The line is the estimated effect for the cohort that has the age on
  the horizontal axis in the exposed survey. Younger cohorts are on the
  left.
- The darker band is the 95 percent sampling interval (`lower`,
  `higher`).
- The lighter band is the bias-aware interval (`honest_lower`,
  `honest_higher`), which also allows for curvature in the cohort trend.

Estimates at neighbouring ages use overlapping age bands and are
strongly correlated, so short wiggles in the line are not evidence of
differences between adjacent cohorts. In panel B the horizontal axis is
age in 2018, so a given cohort appears two years further to the right
than in panel A, and the lighter band is wider because the trend is
extended over a longer distance.

Other arguments: `honest = FALSE` drops the bias-aware band, `level`
selects the outcome level when the fit contains several, `col_band` and
`col_line` set the colours, and `groups` overlays estimates for age
groups from
[`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md).

## `plot_estimates()`: estimates with both intervals

[`plot_estimates()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_estimates.md)
draws a set of estimates that differ by group, date, or specification.
Each estimate is a point with two vertical bars, a thick one for the 95
percent sampling interval and a thin one for the bias-aware interval.
Its input is any stack of rows returned by
[`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md),
[`cdd_popavg()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_popavg.md),
or
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md),
and `by` names the column on the horizontal axis.

``` r

pop <- function(p) cdd_popavg(d, "natrace", onset = p[1], waves = p[2], H = 5, order = 1,
                              levels = 1, controls = ctrl, reweight = comp)
pre  <- do.call(rbind, lapply(list(c(2005, 2006), c(2011, 2012), c(2013, 2014)), pop))
post <- rbind(pop(c(2015, 2016)), pop(c(2015, 2018)))
grp  <- cdd_groups(d, "natrace", onset = 2015, waves = c(2016, 2018), H = 5, order = 1,
                   levels = 1, controls = ctrl, reweight = comp)

a <- plot_estimates(rbind(cbind(placebo = TRUE, pre), cbind(placebo = FALSE, post)),
                    by = "wave", open = "placebo", scale = 100, vline = 2014.6,
                    xlab = "Survey treated as the first one after an event", ylab = "Estimate (points)") +
  scale_x_continuous(breaks = seq(2006, 2018, 2))
b <- plot_estimates(grp, by = "group", series = "wave", scale = 100, ref = post[1, ],
                    xlab = "Cohort group (age in 2015)", ylab = "Effect (points)")
titled(a, "A. By survey") | titled(b, "B. By cohort group")
```

![Two panels. A: population estimates at placebo dates and at the two
surveys after the event. B: cohort-group estimates in 2016 and
2018.](visualization_files/figure-html/estimates-1.png)

The argument `open` marks estimates to be drawn with open grey markers,
such as placebo dates, and `vline` adds a vertical line (panel A).
`series` splits the estimates into series drawn side by side in shades
of one colour, and `ref` adds a reference estimate as a dashed line with
a band for its sampling interval (panel B, where the reference is the
population estimate for 2016). `facet` puts subsets in panels on a
common scale, and `n` prints sample sizes under the axis labels.

## `plot_dynamics()`: trajectories of cohort groups

[`plot_dynamics()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_dynamics.md)
shows how the effect on the same cohorts evolves with time since onset.
Its input is the output of
[`cdd_groups()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_groups.md)
with `align = "onset"` over several exposed surveys. With this alignment
each group is defined by age at onset, and the target age advances with
the survey so that the same birth cohorts are followed.

``` r

a <- plot_dynamics(grp, focal = "20-30", scale = 100, ylab = "Effect (points)")
b <- plot_dynamics(grp, focal = "60-74", scale = 100, ylab = "Effect (points)")
titled(a, "A. Aged 20 to 30 in 2015 highlighted") | titled(b, "B. Aged 60 to 74 in 2015 highlighted")
```

![Effect by years since onset for four cohort groups, with the youngest
and then the oldest group
highlighted.](visualization_files/figure-html/dynamics-1.png)

How to read the figure:

- The horizontal axis is the number of years since onset. The exposed
  surveys of 2016 and 2018 are at 1 and 3.
- Each line is one cohort group, labelled at its right end by its age
  range at onset.
- The group named in `focal` is drawn in the main colour with the two
  interval bars. The other groups are drawn in a lighter shade without
  bars.
- A line that stays level indicates an effect that persists. A line that
  moves away from zero indicates an effect that keeps growing, and a
  line that returns to zero indicates one that fades.

The bars lengthen with time since onset because the counterfactual is
extrapolated further from the same pre-event surveys, and the thin bar
lengthens faster than the thick one.

## `plot_bandwidth()`: estimated mean squared error by window

[`plot_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/plot_bandwidth.md)
displays the output of
[`cdd_bandwidth()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth.md).
[`cdd_bandwidth_table()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd_bandwidth_table.md)
gives the same numbers as a table, which is usually the better way to
report them; see [Choosing the extrapolant and the
window](https://wenhaojiangsoc.github.io/cohortDD/articles/bandwidth.md).

``` r

bw <- cdd_bandwidth(d, "natrace", onset = 2015, wave = 2016, grid = 3:8,
                    ages = seq(25, 65, by = 5), b = 5, levels = 1, controls = ctrl)
plot_bandwidth(bw, scale = 100) +
  labs(y = "Root estimated mean squared error (points)")
```

![Root estimated mean squared error against the number of pre-event
surveys for both
extrapolants.](visualization_files/figure-html/bandwidth-1.png)

How to read the figure:

- The horizontal axis is `H`, the number of pre-event surveys.
- The vertical axis is the square root of the estimated mean squared
  error, averaged over the target ages, here in percentage points.
- There is one line per extrapolant, and the open circle on each line
  marks the `H` with the smallest estimated mean squared error for that
  extrapolant.

## `theme_cdd()` and customization

All five functions end with
[`theme_cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/theme_cdd.md),
a plain theme that can be used for other figures built from the package
output. Because the functions return `ggplot` objects, the usual ggplot2
tools apply. For a figure that the package does not provide, plot the
output directly: the output of
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md)
and of the group functions is a data frame with the columns `ate`,
`lower`, `higher`, `honest_lower`, and `honest_higher`.

``` r

a <- plot_profile(fit16, scale = 100, ylab = "Effect (points)") +
  scale_x_continuous(breaks = seq(20, 70, by = 10)) +
  labs(title = "A. Customized: breaks, title, font size") +
  theme_cdd(base_size = 11) + theme(plot.title = element_text(face = "bold", size = 10))

g16 <- subset(grp, wave == 2016)
b <- ggplot(g16, aes(group, 100 * ate)) +
  geom_hline(yintercept = 0, colour = "grey55", linewidth = 0.35) +
  geom_linerange(aes(ymin = 100 * honest_lower, ymax = 100 * honest_higher), colour = "#00539B", linewidth = 0.35) +
  geom_linerange(aes(ymin = 100 * lower, ymax = 100 * higher), colour = "#00539B", linewidth = 1.1) +
  geom_point(colour = "#00539B", size = 2.2) +
  labs(x = "Cohort group (age in 2015)", y = "Effect (points)") +
  theme_cdd()
a | titled(b, "B. Drawn directly from the output")
```

![Two panels. A: the 2016 age profile with a title, custom axis breaks
and a larger font. B: age-group estimates drawn directly with
ggplot2.](visualization_files/figure-html/custom-1.png)

To save a figure, use
[`ggplot2::ggsave()`](https://ggplot2.tidyverse.org/reference/ggsave.html),
for example `ggsave("profile.pdf", width = 6, height = 3.5)`.
