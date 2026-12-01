# Cooperative Election Study extract on attitudes toward the police, 2016-2022

Non-Hispanic White respondents aged 18-84 of the Cooperative Election
Study (CES, formerly CCES) common content of 2016, 2018, 2020 and 2022,
with non-missing sex, education, party identification and common weight,
and an answer to at least one of the two police items. The extract
supports the replication article of the package website: the effect of
the killing of George Floyd (May 25, 2020) on attitudes toward the
police, studied with a difference-in-differences by Keskintürk (2026).

## Usage

``` r
ces_police
```

## Format

A data frame with one row per respondent and the columns

- year:

  survey year

- age:

  survey year minus birth year

- cohort:

  birth year

- sex:

  1 = male, 2 = female

- educ:

  1 no high school, 2 high school graduate, 3 some college, 4 two-year
  degree, 5 four-year degree, 6 post-graduate

- party:

  three-category party identification: Democrat, Republican, Independent
  (including other and not sure)

- weight:

  CES common-content weight, rounded to four significant digits

- unsafe:

  "Do the police make you feel safe?", from 0 (mostly safe) to 1 (mostly
  unsafe) in steps of one third; asked in 2016, 2020 and 2022

- grade_police:

  grade given to the local police, from 0 (A) to 1 (F) in steps of one
  quarter; asked in 2016 and 2018

## Source

Cooperative Election Study common content, 2016, 2018, 2020 and 2022,
Harvard Dataverse (<https://cces.gov.harvard.edu>).

## References

Keskintürk, T. (2026). Generational imprinting: How political events
shape cohorts. *Social Forces*.
[doi:10.1093/sf/soag143](https://doi.org/10.1093/sf/soag143)
