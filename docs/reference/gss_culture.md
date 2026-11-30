# General Social Survey extract for cultural attitudes, 1985-2018

A subset of the cumulative General Social Survey (NORC, release 7224 R3)
restricted to in-person cross-sectional waves 1985-2018, respondents
aged 18-89 with non-missing age, sex, race, education, and
post-stratification weight. Negative GSS codes (don't know, not
applicable, no answer) are set to `NA`. Interviews completed after
November 8, 2016 are flagged.

## Usage

``` r
gss_culture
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

- post_election16:

  interview after November 8, 2016

- homosex:

  sexual relations between adults of the same sex: 1 always wrong ... 4
  not wrong at all

- premarsx:

  premarital sex: 1 always wrong ... 4 not wrong at all

- spkhomo, colhomo, libhomo:

  civil liberties for a homosexual man: allow to speak (1 yes), teach (4
  allowed), keep book in library (2 not remove)

- grass:

  marijuana should be legal (1) or not (2)

- letin1a:

  immigration should be: 1 increased a lot ... 5 reduced a lot

- conpress:

  confidence in the press: 1 a great deal, 2 only some, 3 hardly any

- fefam:

  better for man to work, woman tend home: 1 strongly agree ... 4
  strongly disagree

- fepol:

  women not suited for politics: 1 agree, 2 disagree

- wrkwayup:

  Blacks should overcome prejudice without favors: 1 strongly agree ...
  5 strongly disagree

- racdif1:

  differences due to discrimination: 1 yes, 2 no

- abany:

  abortion for any reason: 1 yes, 2 no

- polviews:

  1 extremely liberal ... 7 extremely conservative

- trust:

  most people can be trusted (1), can't be too careful (2), depends (3)

## Source

NORC, General Social Survey 1972-2024 cumulative file, release 3.
