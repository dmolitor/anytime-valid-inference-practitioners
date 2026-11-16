#' Guess et al. U.S. Wave 1 experiment
#'
#' Headline-level data from the U.S. Wave 1 experiment in Guess et al. (2020),
#' restricted to the variables and observations needed to estimate the primary
#' intention-to-treat effects on perceived headline accuracy and news
#' discernment. Hyperpartisan headlines are excluded.
#'
#' @format A data frame with 29,436 rows and 6 variables:
#' \describe{
#'   \item{respondent_id}{An anonymized respondent identifier.}
#'   \item{completion_time}{The date and time the respondent completed the survey.}
#'   \item{treatment}{An integer equal to 1 for assignment to the media-literacy intervention and 0 for control.}
#'   \item{headline_id}{An integer identifying the headline.}
#'   \item{news_type}{The headline type: `"false"` or `"mainstream"`.}
#'   \item{perceived_accuracy}{The respondent's perceived-accuracy rating, from 1 (not at all accurate) to 4 (very accurate).}
#' }
#' @source Guess, A. M., et al. (2020). "A digital media literacy intervention
#'   increases discernment between mainstream and false news in the United
#'   States and India." *Proceedings of the National Academy of Sciences*,
#'   117(27), 15536–15545. \doi{10.1073/pnas.1920498117}
"guess_us"

#' Guess et al. India online Wave 1 experiment
#'
#' Headline-level data from the India online Wave 1 experiment in Guess et al.
#' (2020), restricted to the variables and observations needed to estimate the
#' primary intention-to-treat effects on perceived headline accuracy and news
#' discernment.
#'
#' @format A data frame with 34,194 rows and 6 variables:
#' \describe{
#'   \item{respondent_id}{An anonymized respondent identifier.}
#'   \item{completion_time}{The date and time the respondent completed the survey.}
#'   \item{treatment}{An integer equal to 1 for assignment to the media-literacy intervention and 0 for control.}
#'   \item{headline_id}{An integer identifying the headline.}
#'   \item{news_type}{The headline type: `"false"` or `"mainstream"`.}
#'   \item{perceived_accuracy}{The respondent's perceived-accuracy rating, from 1 (not at all accurate) to 4 (very accurate).}
#' }
#' @source Guess, A. M., et al. (2020). "A digital media literacy intervention
#'   increases discernment between mainstream and false news in the United
#'   States and India." *Proceedings of the National Academy of Sciences*,
#'   117(27), 15536–15545. \doi{10.1073/pnas.1920498117}
"guess_india"

#' Campos-Mercade et al. vaccination incentive experiment
#'
#' Participant-level data from the randomized experiment in Campos-Mercade
#' et al. (2021), conducted during Sweden's COVID-19 vaccination rollout. The
#' data contain the experimental assignments, outcomes, and preregistered
#' controls needed to reproduce the point estimates in the three primary
#' figures. The sample excludes participants who had already been vaccinated
#' and participants who did not complete the treatment and primary vaccination
#' intention question.
#'
#' @format A data frame with 8,286 rows and 22 variables:
#' \describe{
#'   \item{survey_day}{An integer identifying the participant's survey day relative to the first observed survey day. Day 1 is the earliest day of participation.}
#'   \item{control}{An integer equal to 1 for assignment to the control condition and 0 otherwise.}
#'   \item{monetary_incentive}{An integer equal to 1 for assignment to the monetary-incentive condition and 0 otherwise.}
#'   \item{social_impact_nudge}{An integer equal to 1 for assignment to the social-impact nudge condition and 0 otherwise.}
#'   \item{argument_nudge}{An integer equal to 1 for assignment to the argument nudge condition and 0 otherwise.}
#'   \item{information_nudge}{An integer equal to 1 for assignment to the information nudge condition and 0 otherwise.}
#'   \item{no_reminders}{An integer equal to 1 for assignment to the no-reminders condition and 0 otherwise.}
#'   \item{pooled_nudge}{An integer equal to 1 for assignment to the social-impact, argument, or information nudge condition and 0 otherwise.}
#'   \item{vaccination_uptake}{A numeric indicator equal to 1 if the participant received a COVID-19 vaccination within 30 days of survey participation and 0 otherwise.}
#'   \item{vaccination_intention}{A numeric indicator equal to 1 if the participant intended to receive a COVID-19 vaccination within 30 days and 0 otherwise.}
#'   \item{appointment_link_click}{A numeric indicator equal to 1 if the participant clicked the appointment-information link and 0 otherwise. It is `NA` for participants in the no-reminders condition, who were not shown the link.}
#'   \item{female}{An integer equal to 1 if the participant is female and 0 otherwise.}
#'   \item{age_group}{A factor identifying the participant's age group.}
#'   \item{region}{A factor identifying the participant's region.}
#'   \item{covid_risk_group}{An integer equal to 1 if the participant reported belonging to a COVID-19 risk group and 0 otherwise.}
#'   \item{civil_status}{A factor identifying the participant's civil status.}
#'   \item{has_children}{An integer equal to 1 if the participant has children and 0 otherwise.}
#'   \item{education}{A factor identifying the participant's highest level of education.}
#'   \item{occupation}{A factor identifying the participant's employment status.}
#'   \item{mother_birth_region}{A factor identifying the participant's mother's region of birth.}
#'   \item{father_birth_region}{A factor identifying the participant's father's region of birth.}
#'   \item{monthly_income_sek}{A factor identifying the participant's monthly income category in Swedish kronor.}
#' }
#' @source Campos-Mercade, P., Meier, A. N., Schneider, F. H., Meier, S.,
#'   Pope, D., & Wengstrom, E. (2021). "Monetary incentives increase COVID-19
#'   vaccinations." *Science*, 374(6569), 879-882.
#'   \doi{10.1126/science.abm0475}. Replication data:
#'   \doi{10.5281/zenodo.5529625}.
"campos_mercade"

#' Voelkel et al. Strengthening Democracy Challenge megastudy
#'
#' Participant-level data from the Strengthening Democracy Challenge reported
#' in Voelkel et al. (2024). Participants were randomized to a null control, an
#' alternative control, or one of 25 interventions intended to reduce partisan
#' animosity and antidemocratic attitudes. The data are restricted to the
#' variables needed to reproduce the treatment-effect estimates in panels A-C
#' of Figure 2 and to order respondents by survey completion time.
#'
#' @format A data frame with 35,252 rows and 15 variables:
#' \describe{
#'   \item{completion_time}{The date and time at which the participant completed the survey, in UTC.}
#'   \item{condition}{A factor identifying the participant's assigned experimental condition. `"Null Control"` is the reference level.}
#'   \item{partisan_animosity}{The participant's partisan-animosity score, scaled from 0 to 1.}
#'   \item{undemocratic_practices}{The participant's support for undemocratic practices, scaled from 0 to 1.}
#'   \item{partisan_violence}{The participant's support for partisan violence, scaled from 0 to 1.}
#'   \item{partisan_animosity_weight}{The inverse-probability weight used for the partisan-animosity analysis.}
#'   \item{undemocratic_practices_weight}{The inverse-probability weight used for the undemocratic-practices analysis.}
#'   \item{partisan_violence_weight}{The inverse-probability weight used for the partisan-violence analysis.}
#'   \item{gender}{A factor identifying the participant's gender.}
#'   \item{age}{The participant's age in years.}
#'   \item{race}{A factor identifying the participant's race or ethnicity.}
#'   \item{education}{A factor identifying the participant's educational attainment.}
#'   \item{party}{A factor identifying whether the participant is a Democrat or Republican.}
#'   \item{partisan_identity}{The participant's pretreatment partisan-identity score, from 0 to 100.}
#'   \item{supplier}{A factor identifying the survey-panel supplier.}
#' }
#' @source Voelkel, J. G., et al. (2024). "Megastudy testing 25 treatments to
#'   reduce antidemocratic attitudes and partisan animosity." *Science*,
#'   386(6719), eadh4764. \doi{10.1126/science.adh4764}. Replication data:
#'   \doi{10.17605/OSF.IO/JZBNT}.
"voelkel"

#' Electoral gender-quota experiment
#'
#' Minimal respondent-level data for the quota-treatment effects on substantive
#' and procedural legitimacy in Clayton et al. (2026).
#'
#' @format A data frame with 13,859 rows and 7 variables: `respondent_id`,
#'   `treatment`, `substantive_legitimacy`, `procedural_legitimacy`, `gender`,
#'   `left_right`, and `country`.
#' @source Clayton et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/D67GRI}
"clayton"

#' Tax-compliance marketing experiment
#'
#' Minimal vendor-level data for the receipt outcome in Martin et al. (2026).
#'
#' @format A data frame with 12,365 rows and 8 variables: respondent, market,
#'   enumerator and block identifiers; three mutually exclusive treatment
#'   indicators; and the recent-receipt outcome.
#' @source Martin et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/O9NYHN}
"martin"

#' Smoke-and-mirrors public experiment
#'
#' Minimal respondent-level data for the three rhetorical treatments and the
#' certainty, outrage, and punishment outcomes in Morse et al. (2026).
#'
#' @format A data frame with 2,936 rows and 5 variables.
#' @source Morse et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/NXB0W0}
"morse"

#' Institutional-recognition desk-officer survey
#'
#' Minimal officer-level data for Tables 1--3 in Kruks-Wisner et al. (2026).
#'
#' @format A data frame with 180 rows and 15 variables, including treatment,
#'   stratification variables, and eleven institutional-capacity outcomes.
#' @source Kruks-Wisner et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/AVXHJI}
"kruks_wisner_survey"

#' Institutional-recognition administrative outcomes
#'
#' Minimal police-station-month data for Figure 3 in Kruks-Wisner et al. (2026).
#'
#' @format A data frame with 1,980 rows and 10 variables.
#' @source Kruks-Wisner et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/AVXHJI}
"kruks_wisner_admin"

#' Jerusalem state-legitimacy conjoint experiment
#'
#' Minimal profile-level data for the conjoint estimates in Bagdanov et al.
#' (2026), including respondent identifiers, legitimacy ratings, randomized
#' profile attributes, and the other profile dimensions.
#'
#' @format A data frame with 7,530 rows and 7 variables.
#' @source Bagdanov et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/CIDZ9H}
"bagdanov"

#' MENA categorization experiments
#'
#' Minimal combined data for selected headline outcomes in the two experiments
#' reported by Durso et al. (2026).
#'
#' @format A data frame with 697 rows and 6 variables: respondent and study
#'   identifiers, categorization-threat assignment, and three outcomes.
#' @source Durso et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/H62FLL}
"durso"

#' Race, democracy, and war experiment
#'
#' Minimal Study 1 data for the democracy and target-race effects reported by
#' Tomz et al. (2026).
#'
#' @format A data frame with 1,626 rows and 9 variables.
#' @source Tomz et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/NHOUXJ}
"tomz"

#' Media-literacy field experiment
#'
#' Minimal student-level data for the seven primary endline indices in Amar et
#' al. (2026), with treatment, library strata, and classroom clusters.
#'
#' @format A data frame with 13,591 rows and 11 variables.
#' @source Amar et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/G2BK1G}
"amar"

#' Demographic-dominance survey experiment
#'
#' Minimal respondent-level data for the authority outcome in Figure 6 of
#' Heinze et al. (2026).
#'
#' @format A data frame with 2,366 rows and 4 variables.
#' @source Heinze et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/QGH7P4}
"heinze"

#' Symbolic climate-policy experiment
#'
#' Minimal Study 3 data for the highway and carbon-tax support models in Tallent
#' et al. (2026), including preregistered controls and survey weights.
#'
#' @format A data frame with 3,300 rows and 15 variables.
#' @source Tallent et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/CFAQUC}
"tallent"

#' Sierra Leone electoral-rules field experiment
#'
#' Minimal respondent-level data for Table 1 in Ahuja and McClendon (2026).
#'
#' @format A data frame with 737 rows and 7 variables.
#' @source Ahuja and McClendon (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/ACMM3W}
"ahuja"

#' Medellin state-building experiment
#'
#' Minimal sector-level data for the six primary legitimacy and governance
#' outcomes in Table 3 of Blattman et al. (2026).
#'
#' @format A data frame with 80 rows and 14 variables.
#' @source Blattman et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/G2QBDY}
"blattman"

#' Election-procedure conjoint experiment
#'
#' Minimal long-form conjoint data for the party-specific attribute effects in
#' Figure 7 of Clinton (2026).
#'
#' @format A data frame with 75,300 rows and 9 variables.
#' @source Clinton (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/FADR69}
"clinton"

#' Korean military-battle experiments
#'
#' Long-form outcome data for the two vignette experiments in Joseph et al.
#' (2026), including partisan-agreement and incumbent-party assignments.
#'
#' @format A data frame with 8,868 rows and 6 variables.
#' @source Joseph et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/R9DWGH}
"joseph"

#' Electoral-reform vignette experiment
#'
#' Minimal respondent-level first-vignette data for the voice and governability
#' panels in Figures 5--6 of Mayne and Singh (2026).
#'
#' @format A data frame with 4,179 rows and 7 variables.
#' @source Mayne and Singh (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/ZQNHB1}
"mayne"
