# Placebo dates

Applies
[`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md) to
pretend onsets at dates when nothing relevant happened, with the same
settings as the main estimate, and returns the stacked pseudo-effects.
Each element of `dates` is a pair `c(onset, wave)`.

## Usage

``` r
cdd_placebo(data, outcome, dates, ...)
```

## Arguments

- data:

  A data frame of repeated cross-sections.

- outcome:

  Name of the outcome column. Categorical outcomes are expanded into one
  linear probability equation per level unless `continuous = TRUE`.

- dates:

  A list of `c(onset, wave)` pairs.

- ...:

  Further arguments passed to
  [`cdd()`](https://wenhaojiangsoc.github.io/cohortDD/reference/cdd.md).

## Value

A data frame with the columns of a `cdd` object plus `onset` and `wave`.

## Examples

``` r
data(gss_ferguson)
d <- subset(gss_ferguson, age <= 84 & post_ferguson14 == 0)
pl <- cdd_placebo(d, "natrace", dates = list(c(2011, 2012), c(2013, 2014)),
                  H = 5, ages = c(30, 50), levels = 1)
pl[, c("onset", "wave", "age", "ate", "se")]
#>   onset wave age         ate         se
#> 1  2011 2012  30 -0.03978430 0.06529565
#> 2  2011 2012  50 -0.05443144 0.06245347
#> 3  2013 2014  30  0.02018821 0.06308402
#> 4  2013 2014  50  0.07781907 0.06228716
```
