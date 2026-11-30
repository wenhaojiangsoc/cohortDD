#' cohortDD: Cohort Discontinuity Design
#'
#' Estimate the causal effect of a dated period shock on each birth cohort from
#' repeated cross-sectional surveys. The main function is [cdd()]; the other
#' functions wrap it for groups ([cdd_groups()], [cdd_popavg()], [cdd_design()]),
#' placebo shocks and adjustment ([cdd_placebo()], [cdd_adjust()]), bandwidth
#' selection ([cdd_bandwidth()], [cdd_cv()], [cdd_risk_ideal()]), and plots
#' ([plot_profile()], [plot_dynamics()], [plot_design()], [plot_bandwidth()]).
#'
#' @keywords internal
#' @importFrom rlang .data
"_PACKAGE"
