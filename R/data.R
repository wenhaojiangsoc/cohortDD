#' General Social Survey extract for cultural attitudes, 1972-2024
#'
#' A subset of the cumulative General Social Survey (NORC, release 7224 R3):
#' the cross-sectional surveys of 1972 to 2018, all conducted in person or by
#' phone, and the in-person and phone interviews of 2022 and 2024 (the 2021
#' survey, conducted on the web, is excluded). Respondents are aged 18-89 with
#' non-missing age, sex, race, education, and post-stratification weight.
#' Negative GSS codes (don't know, not applicable, no answer) are set to `NA`.
#' Two flags mark interviews that straddle an event: those completed after
#' November 8, 2016, and those of the 2014 survey completed after August 9,
#' 2014, the day Michael Brown was killed in Ferguson, Missouri. The extract
#' reproduces the Ferguson application of the article that accompanies the
#' package (see the Get started article).
#'
#' @format A data frame with one row per respondent and the columns
#' \describe{
#'   \item{year}{survey year}
#'   \item{age}{age at interview}
#'   \item{sex}{1 = male, 2 = female}
#'   \item{race}{1 = white, 2 = black, 3 = other}
#'   \item{educ}{years of schooling}
#'   \item{weight}{post-stratification weight `wtssps`}
#'   \item{post_election16}{interview after November 8, 2016}
#'   \item{post_ferguson14}{interview of the 2014 survey after August 9, 2014 (1) or not (0)}
#'   \item{homosex}{sexual relations between adults of the same sex: 1 always wrong ... 4 not wrong at all}
#'   \item{premarsx}{premarital sex: 1 always wrong ... 4 not wrong at all}
#'   \item{spkhomo, colhomo, libhomo}{civil liberties for a homosexual man: allow to speak (1 yes), teach (4 allowed), keep book in library (2 not remove)}
#'   \item{grass}{marijuana should be legal (1) or not (2)}
#'   \item{letin1a}{immigration should be: 1 increased a lot ... 5 reduced a lot}
#'   \item{conpress}{confidence in the press: 1 a great deal, 2 only some, 3 hardly any}
#'   \item{fefam}{better for man to work, woman tend home: 1 strongly agree ... 4 strongly disagree}
#'   \item{fepol}{women not suited for politics: 1 agree, 2 disagree}
#'   \item{wrkwayup}{Blacks should overcome prejudice without favors: 1 strongly agree ... 5 strongly disagree}
#'   \item{racdif1}{differences due to discrimination: 1 yes, 2 no}
#'   \item{natrace}{spending on improving the conditions of Blacks: 1 too little, 2 about right, 3 too much}
#'   \item{helpblk}{1 government should help Blacks ... 5 no special treatment}
#'   \item{abany}{abortion for any reason: 1 yes, 2 no}
#'   \item{polviews}{1 extremely liberal ... 7 extremely conservative}
#'   \item{trust}{most people can be trusted (1), can't be too careful (2), depends (3)}
#' }
#' @source NORC, General Social Survey 1972-2024 cumulative file, release 3.
"gss_culture"

#' Cooperative Election Study extract on attitudes toward the police, 2016-2022
#'
#' Non-Hispanic White respondents aged 18-84 of the Cooperative Election Study
#' (CES, formerly CCES) common content of 2016, 2018, 2020 and 2022, with
#' non-missing sex, education, party identification and common weight, and an
#' answer to at least one of the two police items. The extract supports the
#' running example of the package website: the effect of the killing of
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
