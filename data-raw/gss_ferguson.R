## Build data/gss_ferguson.rda, the General Social Survey extract for the Ferguson example, from the project analysis file
## (Dropbox/CDD/data/gss_culture.rds, written by Dropbox/CDD/R/gss/prep_GSS_culture.R from the cumulative GSS 1972-2024, release 3).
## Surveys 1972-2018: 2016 and 2018 are the exposed surveys; all earlier surveys are kept because the curvature bound is calibrated on
## the whole pre-event series and the composition weights use each cohort's earlier respondents as the reference.
suppressMessages(library(dplyr))
gss <- readRDS("../../data/gss_culture.rds")
gss_ferguson <- gss %>% filter(cyear <= 2018, age >= 18, age <= 89, !is.na(educ)) %>%
  transmute(year = as.integer(cyear), age = as.integer(age), sex = as.integer(sex), race = as.integer(race), educ = as.integer(educ),
            weight = as.numeric(weight),
            post_ferguson14 = as.integer(cyear == 2014 & !is.na(dateintv) & dateintv > 809),   # 2014 interviews after August 9
            natrace = as.integer(natrace), helpblk = as.integer(helpblk),
            ## items the event had no reason to move, for negative-control checks
            natenvir = as.integer(natenvir), trust = as.integer(trust), happy = as.integer(happy), premarsx = as.integer(premarsx))
gss_ferguson <- as.data.frame(gss_ferguson)
save(gss_ferguson, file = "data/gss_ferguson.rda", compress = "xz")
cat("rows", nrow(gss_ferguson), "size", file.size("data/gss_ferguson.rda"), "\n"); print(table(gss_ferguson$year))
