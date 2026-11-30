## Builds data/ces_police.rda from the project's prepared CES file (see R/ces/prep_CES_police.R in the
## replication archive, which reads the CES common content files from the Harvard Dataverse).
ces <- readRDS("../../data/ces_police.rds")
ces <- ces[ces$white_nh == 1 & !is.na(ces$white_nh) & !is.na(ces$sex) & !is.na(ces$educ) & !is.na(ces$party) &
           (!is.na(ces$unsafe) | !is.na(ces$grade_police)), ]
ces_police <- data.frame(year = as.integer(ces$year), age = as.integer(ces$age), cohort = as.integer(ces$cohort),
                         sex = as.integer(ces$sex), educ = as.integer(ces$educ), party = ces$party,
                         weight = signif(ces$weight, 4), unsafe = ces$unsafe, grade_police = ces$grade_police,
                         stringsAsFactors = FALSE)
rownames(ces_police) <- NULL
save(ces_police, file = "data/ces_police.rda", compress = "xz")
