# General Social Survey extract for the Ferguson example, 1972-2018

A subset of the cumulative General Social Survey (NORC, release 7224 R3)
for the worked example of the package: the effect of the killing of
Michael Brown in Ferguson, Missouri (August 9, 2014) and the protests
that followed on views of what the country owes Black Americans. The
extract holds the cross-sectional surveys of 1972 to 2018, all conducted
in person or by phone. The surveys of 2016 and 2018 are the exposed
ones. Every earlier survey is kept because the curvature bound is
calibrated on the whole pre-event series and the composition weights use
each cohort's earlier respondents as their reference; the estimates in
the documentation use the five surveys of 2006 to 2014 as the window.
Respondents are aged 18-89 with non-missing age, sex, race, education,
and post-stratification weight. Negative GSS codes (don't know, not
applicable, no answer) are set to `NA`. A flag marks the interviews of
the 2014 survey completed after August 9, which straddle the event and
are dropped in the examples.

## Usage

``` r
gss_ferguson
```

## Format

A data frame with one row per respondent and the columns

- year:

  survey year

- age:

  age at interview

- sex:

  1 = male, 2 = female

- race:

  1 = white, 2 = black, 3 = other

- educ:

  years of schooling

- weight:

  post-stratification weight `wtssps`

- post_ferguson14:

  interview of the 2014 survey after August 9, 2014 (1) or not (0)

- natrace:

  spending on improving the conditions of Blacks: 1 too little, 2 about
  right, 3 too much

- helpblk:

  1 government should help Blacks ... 5 no special treatment

- natenvir:

  spending on improving and protecting the environment: 1 too little, 2
  about right, 3 too much (negative control from the same battery)

- trust:

  most people can be trusted (1), can't be too careful (2), depends (3)
  (negative control)

- happy:

  general happiness: 1 very happy, 2 pretty happy, 3 not too happy
  (negative control)

- premarsx:

  premarital sex: 1 always wrong ... 4 not wrong at all (negative
  control)

## Source

NORC, General Social Survey 1972-2024 cumulative file, release 3.
