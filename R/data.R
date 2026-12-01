#' General Social Survey extract for the Ferguson example, 1972-2018
#'
#' A subset of the cumulative General Social Survey (NORC, release 7224 R3) for
#' the worked example of the package: the effect of the killing of Michael
#' Brown in Ferguson, Missouri (August 9, 2014) and the protests that followed
#' on views of what the country owes Black Americans. The extract holds the
#' cross-sectional surveys of 1972 to 2018, all conducted in person or by phone.
#' The surveys of 2016 and 2018 are the exposed ones. Every earlier survey is
#' kept because the curvature bound is calibrated on the whole pre-event series
#' and the composition weights use each cohort's earlier respondents as their
#' reference; the estimates in the documentation use the five surveys of 2006
#' to 2014 as the window. Respondents are aged 18-89 with non-missing age, sex,
#' race, education, and post-stratification weight. Negative GSS codes (don't
#' know, not applicable, no answer) are set to `NA`. A flag marks the interviews
#' of the 2014 survey completed after August 9, which straddle the event and
#' are dropped in the examples.
#'
#' @format A data frame with one row per respondent and the columns
#' \describe{
#'   \item{year}{survey year}
#'   \item{age}{age at interview}
#'   \item{sex}{1 = male, 2 = female}
#'   \item{race}{1 = white, 2 = black, 3 = other}
#'   \item{educ}{years of schooling}
#'   \item{weight}{post-stratification weight `wtssps`}
#'   \item{post_ferguson14}{interview of the 2014 survey after August 9, 2014 (1) or not (0)}
#'   \item{natrace}{spending on improving the conditions of Blacks: 1 too little, 2 about right, 3 too much}
#'   \item{helpblk}{1 government should help Blacks ... 5 no special treatment}
#'   \item{natenvir}{spending on improving and protecting the environment: 1 too little, 2 about right, 3 too much (negative control from the same battery)}
#'   \item{trust}{most people can be trusted (1), can't be too careful (2), depends (3) (negative control)}
#'   \item{happy}{general happiness: 1 very happy, 2 pretty happy, 3 not too happy (negative control)}
#'   \item{premarsx}{premarital sex: 1 always wrong ... 4 not wrong at all (negative control)}
#' }
#' @source NORC, General Social Survey 1972-2024 cumulative file, release 3.
"gss_ferguson"

#' Cooperative Election Study extract on attitudes toward the police, 2016-2022
#'
#' Non-Hispanic White respondents aged 18-84 of the Cooperative Election Study
#' (CES, formerly CCES) common content of 2016, 2018, 2020 and 2022, with
#' non-missing sex, education, party identification and common weight, and an
#' answer to at least one of the two police items. The extract supports the
#' replication article of the package website: the effect of the killing of
#' George Floyd (May 25, 2020) on attitudes toward the police, studied with a
#' difference-in-differences by Keskintürk (2026).
#'
#' @format A data frame with one row per respondent and the columns
#' \describe{
#'   \item{year}{survey year}
#'   \item{age}{survey year minus birth year}
#'   \item{cohort}{birth year}
#'   \item{sex}{1 = male, 2 = female}
#'   \item{educ}{1 no high school, 2 high school graduate, 3 some college, 4 two-year degree, 5 four-year degree, 6 post-graduate}
#'   \item{party}{three-category party identification: Democrat, Republican, Independent (including other and not sure)}
#'   \item{weight}{CES common-content weight, rounded to four significant digits}
#'   \item{unsafe}{"Do the police make you feel safe?", from 0 (mostly safe) to 1 (mostly unsafe) in steps of one third; asked in 2016, 2020 and 2022}
#'   \item{grade_police}{grade given to the local police, from 0 (A) to 1 (F) in steps of one quarter; asked in 2016 and 2018}
#' }
#' @source Cooperative Election Study common content, 2016, 2018, 2020 and
#'   2022, Harvard Dataverse (\url{https://cces.gov.harvard.edu}).
#' @references Keskintürk, T. (2026). Generational imprinting: How political events shape cohorts. \emph{Social Forces}. \doi{10.1093/sf/soag143}
"ces_police"
