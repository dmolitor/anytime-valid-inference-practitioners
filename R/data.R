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
#' Minimal respondent-level data for the council-composition treatment effects
#' on substantive and procedural legitimacy in Clayton et al. (2026).
#'
#' @format A data frame with 13,859 rows and 6 variables:
#' \describe{
#'   \item{respondent_id}{A unique respondent identifier.}
#'   \item{issue}{The vignette issue: sexual harassment or animal mistreatment.}
#'   \item{treatment}{The randomized council composition: all-male,
#'     gender-balanced, or quota-elected gender-balanced.}
#'   \item{substantive_legitimacy}{The substantive-legitimacy outcome,
#'     standardized within country.}
#'   \item{procedural_legitimacy}{The procedural-legitimacy outcome,
#'     standardized within country.}
#'   \item{country}{The respondent's country.}
#' }
#' @source Clayton, O'Brien, and Piscopo (2026), *American Political Science
#'   Review*. \doi{10.1017/S0003055425000176}. Replication data:
#'   \doi{10.7910/DVN/D67GRI}.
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
#' Minimal respondent-level data for Appendix Tables A5-A6 of Morse et al.
#' (2026), including the expanded rhetorical treatment, certainty, outrage,
#' principal-components punishment index, regime type, and compliance history.
#'
#' @format A data frame with 5,573 rows and 7 variables.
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
#' Minimal combined data for all Study 1 outcomes reported in Appendix Tables
#' C.16-C.23 and selected Study 2 outcomes reported by Durso et al. (2026).
#'
#' @format A data frame with 697 rows and 34 variables: respondent and study
#'   identifiers; the three-arm Study 1 condition; categorization-threat
#'   assignment; 28 Study 1 foreign-policy, participation, issue-importance,
#'   and efficacy outcomes; and two additional Study 2 outcomes.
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

#' Demographic-dominance survey experiment
#'
#' Minimal respondent-level data for the covariate-adjusted authority,
#' pliability, and backlash estimates in Appendix Table F.4 of Heinze et al.
#' (2026).
#'
#' @format A data frame with 2,366 rows and 15 variables: a respondent
#'   identifier; male-leader and dominant-caste treatment indicators; three
#'   outcomes; and the nine pre-specified adjustment variables.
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
#' Minimal long-form outcome data for the two pooled experimental models in
#' Table 1 of Joseph et al. (2026).
#'
#' @format A data frame with 8,868 rows and 6 variables: respondent and study
#'   identifiers; partisan-agreement and incumbent-party assignments; outcome
#'   name; and outcome value.
#' @source Joseph et al. (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/R9DWGH}
"joseph"

#' Electoral-reform conjoint experiment
#'
#' Minimal long-form data for the AMCEs in Figures 1--4 and Appendix Tables
#' SM2, SM4, SM6, and SM8 of Mayne and Singh (2026).
#'
#' @format A data frame with 12,842 rows and 12 variables: respondent, task,
#'   and profile identifiers; the five randomized electoral-system attributes;
#'   and binary voice, governability, responsiveness, and overall-preference
#'   outcomes.
#' @source Mayne and Singh (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/ZQNHB1}
"mayne_conjoint"

#' Electoral-reform vignette experiment
#'
#' Minimal long-form data for the between- and within-subject ITTs in Figures
#' 5--8 and Appendix Tables SM10, SM12, SM14, and SM16 of Mayne and Singh
#' (2026).
#'
#' @format A data frame with 19,182 rows and 10 variables: respondent and
#'   condition identifiers; randomized vignette order; gender, age, and
#'   education controls; and voice, governability, responsiveness, and overall-
#'   preference outcomes.
#' @source Mayne and Singh (2026), *American Political Science Review*.
#'   \doi{10.7910/DVN/ZQNHB1}
"mayne"

#' Political-survey selection experiment
#'
#' Minimal Study 3 respondent-level data for the survey-participation models in
#' Groenendyk et al. (2025), treating "None of the Above" responses as
#' nonparticipation.
#' @format A data frame with 594 rows and 4 variables.
#' @source Groenendyk et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/EMAJMQ}
"groenendyk"

#' Liar's-dividend survey experiment
#'
#' Minimal harmonized data for the Study 1--5 experimental estimates in Figure
#' 4 and Tables 2--3 of Schiff et al. (2025).
#' @format A data frame with 17,805 rows and 18 variables: respondent, study,
#'   experiment, media-format, attentiveness, and treatment identifiers; the
#'   support, belief, and trust outcomes; and nine pre-specified covariates.
#' @source Schiff et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/MNO06W}
"schiff"

#' Movement-politics socialization experiment
#'
#' Minimal white-respondent sample for the diverse-book outcome in Anoll et al.
#' (2025).
#' @format A data frame with 1,264 rows and 4 variables.
#' @source Anoll et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/WYUGQ9}
"anoll"

#' Gender and national-security messaging experiment
#'
#' Minimal Study 2 data for the unadjusted treatment effects underlying Figures
#' 4--7 of Caverley and Krupnikov (2025).
#' @format A data frame with 1,854 rows and 6 variables: a respondent identifier;
#'   randomized candidate-gender, combat-veteran, and statement indicators; and
#'   leadership and policy-support outcomes.
#' @source Caverley and Krupnikov (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/OEHBYH}
"caverley"

#' Coercive-state-power conjoint experiment
#'
#' Minimal profile-level data for the principal outcomes and randomized profile
#' attributes in Blankshain et al. (2025).
#' @format A data frame with 3,723 rows and 11 variables.
#' @source Blankshain et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/UY2GRM}
"blankshain"

#' World Bank gender-mainstreaming conjoint experiment
#'
#' Minimal profile-level data for the approval and impact outcomes in Heinzel et
#' al. (2025).
#' @format A data frame with 2,492 rows and 12 variables.
#' @source Heinzel et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/U090WG}
"heinzel"

#' Moral-values conjoint experiment
#'
#' Minimal profile-level TESS data for every AMCE in Figure 3 and Supplementary
#' Table D7 of Jung and Clifford (2025).
#' @format A data frame with 5,178 rows and 11 variables: respondent identifier;
#'   profile-evaluation outcome; and randomized value-disagreement,
#'   partisanship, gender, age, ethnicity, career, religion, education, and
#'   hobby attributes.
#' @source Jung and Clifford (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/MLJQQN}
"jung"

#' Democracy and target-race experiment
#'
#' Minimal Qualtrics and Prolific survey data for all estimates plotted in
#' Figures 2 and 3 of Rathbun et al. (2025).
#' @format A data frame with 4,285 rows and 6 variables: survey sample;
#'   respondent identifier; support for a nuclear strike; randomized target
#'   regime; randomized target-race description; and an indicator for scoring
#'   above the survey-specific ethnocentrism median.
#' @source Rathbun et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/9JWDKK}
"rathbun"

#' Noncitizen voting-rights experiments
#'
#' Minimal pooled and study-specific data for Figure 2 and Supplemental Tables
#' D.1--D.3 in Alarian and Zonszein (2025).
#' @format A data frame with 15,896 rows and 8 variables.
#' @source Alarian and Zonszein (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/9PWJ3Y}
"alarian"

#' Tailored counter-attitudinal argument experiment
#'
#' Minimal analysis data for the primary treatment contrasts in all five
#' experiments and Figures 1--5 of Velez and Liu (2025).
#' @format A named list of five respondent-level data frames. `study1` and
#'   `study2` contain argument-mixture and motivation-prime assignments,
#'   baseline attitudes, and the two primary outcomes. `study3` contains the
#'   counterargument assignment, two primary outcomes, and adjustment
#'   covariates. `study4` and `study5` contain high- and lower-valence argument
#'   assignments, attitude-extremity and attitude-defense outcomes, and the
#'   pre-specified adjustment covariates.
#' @source Velez and Liu (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/SNG5BW}
"velez"

#' Misinformation and vigilantism experiments
#'
#' Minimal repeated-vignette data for the principal India and Pakistan outcomes
#' in Badrinathan et al. (2025).
#' @format A data frame with 10,008 rows and 10 variables.
#' @source Badrinathan et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/P1TL97}
"badrinathan"

#' Promise fulfillment and accountability experiment
#'
#' Minimal Study 1 respondent-level data for Figure 1 in Bonilla (2025).
#' @format A data frame with 446 rows and 5 variables:
#' \describe{
#'   \item{respondent_id}{Qualtrics respondent identifier.}
#'   \item{promise}{Randomly assigned promise outcome: broken, partial, or kept.}
#'   \item{copartisan}{Whether the randomly assigned candidate was an out-party
#'     or in-party candidate for the respondent.}
#'   \item{approval}{Candidate approval index, scaled from 0 to 1.}
#'   \item{accountability}{Perceived accountability index, scaled from 0 to 1.}
#' }
#' @source Bonilla (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/FW87Y1}
"bonilla"

#' Internally displaced persons hosting experiment
#'
#' Minimal household-level experimental data for Peisakhin et al. (2025).
#' @format A data frame with 1,504 rows and 11 variables.
#' @source Peisakhin et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/IESQYC}
"peisakhin"

#' Party-legitimation experiment
#'
#' Minimal German and Swedish survey-experiment data for the treatment effects
#' in Figures 3 and 4 of Daur (2025).
#' @format A data frame with 4,108 rows and 8 variables:
#' \describe{
#'   \item{respondent_id}{Country-prefixed respondent identifier.}
#'   \item{country}{Experiment country: Germany or Sweden.}
#'   \item{treatment}{Randomly assigned party-message condition.}
#'   \item{party_affiliation}{Swedish respondent's closest party, used as the
#'     paper's pre-specified adjustment variable; missing for Germany.}
#'   \item{perceived_legitimacy}{Perceived legitimacy index, scaled 0--1.}
#'   \item{tolerance}{Political tolerance index, scaled 0--1.}
#'   \item{against_boycott}{German opposition to boycotting the AfD, scaled
#'     0--1.}
#'   \item{minister_acceptance}{Swedish support for giving the Sweden Democrats
#'     ministerial posts, scaled 0--1.}
#' }
#' @source Daur (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/9PXU5U}
"daur"

#' Empowered-minipublic conjoint experiments
#'
#' Minimal combined profile-level data from Finland, Ireland, and the United
#' States for Goldberg et al. (2025).
#' @format A data frame with 60,570 rows and 11 variables.
#' @source Goldberg et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/ZU4FMC}
"goldberg"

#' Gendered political-toxicity paired-conjoint experiments
#'
#' Minimal politician and citizen profile-level data for the primary paired
#' conjoint experiments in Eady and Rasmussen (2025).
#' @format A data frame with 72,642 rows and 9 variables.
#' @source Eady and Rasmussen (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/B3UBXR}
"eady"

#' Armed-group governance conjoint experiment
#'
#' Minimal profile-level data for Figure 2 in De Bruin et al. (2025).
#' @format A data frame with 23,970 rows and 8 variables.
#' @source De Bruin et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/NKPW79}
"debruin"

#' Pan-ethnic identity-recognition experiment
#'
#' Minimal Latino and Asian American experiment data for Tables 4 and 5 in
#' Perez et al. (2025).
#' @format A data frame with 3,384 rows and 6 variables.
#' @source Perez et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/E8SFJP}
"perez"

#' Community-policing officer experiment
#'
#' Minimal officer-level panel data for the six principal outcomes in Haim et
#' al. (2025).
#' @format A data frame with 888 rows and 17 variables.
#' @source Haim et al. (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/2LHT5U}
"haim"

#' Trade-fairness survey experiment
#'
#' Minimal respondent-level data for the experimental fairness model in Lobo
#' and Brutger (2025).
#' @format A data frame with 2,674 rows and 5 variables.
#' @source Lobo and Brutger (2025), *American Political Science Review*.
#'   \doi{10.7910/DVN/2M3NCJ}
"lobo"

#' Colombia conflict-victim audit experiment
#'
#' Municipality-level audit-experiment data for the three outcomes in Figure 3 of Barceló and Vela Barón (2024).
#'
#' @format A data frame with 1,098 rows and 4 variables: `victim`, `response`, `friendliness`, and `substantive_response`.
#' @source Barceló and Vela Barón (2024), *American Political Science Review*. \doi{10.1017/S0003055422001277}
"barcelo"

#' Spanish-language candidate-appeal experiments
#'
#' Respondent-level data from the two Hispanic samples analyzed by Zárate, Quezada-Llanes, and Armenta (2024).
#'
#' @format A data frame containing respondent and study identifiers, candidate race, appeal language, and the candidate-evaluation index.
#' @source Zárate, Quezada-Llanes, and Armenta (2024), *American Political Science Review*. \doi{10.1017/S0003055423000084}
"zarate"

#' Female-representation and legitimacy experiments
#'
#' Pooled respondent-level experimental data from Jordan, Morocco, and Tunisia used in the main figures of Kao et al. (2024).
#'
#' @format A data frame containing the two randomized treatments, three standardized legitimacy outcomes, pretreatment controls, and country.
#' @source Kao et al. (2024), *American Political Science Review*. \doi{10.1017/S0003055423000357}
"kao"

#' Law-enforcement caste-class conjoint
#'
#' Profile-level conjoint data for the personal and institutional investigation choices in Boittin, Fisher, and Mo (2024).
#'
#' @format A data frame with four profiles per officer, two choice outcomes, and six randomized profile attributes.
#' @source Boittin, Fisher, and Mo (2024), *American Political Science Review*. \doi{10.1017/S0003055422001496}
"boittin"

#' Algeria gender-quota experiment
#'
#' Respondent-level Algeria survey-experiment data for the quota-support estimates in Noh, Grewal, and Kilavuz (2024).
#'
#' @format A data frame containing treatment assignment, quota support, and the pretreatment controls in Table 2.
#' @source Noh, Grewal, and Kilavuz (2024), *American Political Science Review*. \doi{10.1017/S000305542300059X}
"noh"

#' International rewards conjoint experiment
#'
#' Profile-level expert conjoint data used for Figures 1 and 2 in Bush, Donno, and Zetterberg (2024).
#'
#' @format A data frame containing respondent identifiers, two outcomes, and six randomized country attributes.
#' @source Bush, Donno, and Zetterberg (2024), *American Political Science Review*. \doi{10.1017/S0003055423001016}
"bush"

#' Brazil bloc-voting conjoint experiment
#'
#' Profile-level household conjoint data for the bloc-voting AMCEs in Cooperman (2024).
#'
#' @format A data frame containing respondent identifiers, bloc voting, and five randomized association attributes.
#' @source Cooperman (2024), *American Political Science Review*. \doi{10.1017/S0003055423000989}
"cooperman"

#' Homonationalism survey experiments
#'
#' Respondent-level UK and Spain experiment data for the subgroup effects in Turnbull-Dugarte et al. (2024).
#'
#' @format A data frame containing country, treatment, support, immigration-attitude subgroup, and survey weight.
#' @source Turnbull-Dugarte et al. (2024), *American Political Science Review*. \doi{10.1017/S0003055423000849}
"turnbull_dugarte"

#' Partisan echo-chamber experiment
#'
#' Respondent-level discussion experiment data for the main polarization outcomes in Hobolt, Lawall, and Tilley (2024).
#'
#' @format A data frame containing respondent and session identifiers, randomized composition and affect conditions, and five change outcomes.
#' @source Hobolt, Lawall, and Tilley (2024), *American Political Science Review*. \doi{10.1017/S0003055423001211}
"hobolt"

#' ANES feeling-thermometer survey experiment
#'
#' Respondent-level experiment data for the experimental estimates in Tyler and Iyengar (2024).
#'
#' @format A data frame containing respondent identifier, weight, treatment, strong-partisan status, and affective polarization.
#' @source Tyler and Iyengar (2024), *American Political Science Review*. \doi{10.1017/S0003055423001302}
"tyler"

#' Racial group consciousness experiments
#'
#' Long-form data from the contribution and time experiments in Smith et al. (2024).
#'
#' @format A data frame containing experiment, organization treatment, racial group consciousness, platform, support, and behavioral outcome.
#' @source Smith et al. (2024), *American Political Science Review*. \doi{10.1017/S0003055423000370}
"smith"

#' Historical revisionism experiment
#'
#' Respondent-level experiment data for willingness-to-lead effects in Haas and Lindstam (2024).
#'
#' @format A data frame containing respondent identifier, religion, treatment, and willingness to lead.
#' @source Haas and Lindstam (2024), *American Political Science Review*. \doi{10.1017/S000305542300117X}
"haas"

#' National-interest survey experiment
#'
#' Respondent-level first-survey experiment data for Figure 2 in Lee (2024).
#'
#' @format A data frame containing respondent identifier, two randomized treatment dimensions, and six outcomes.
#' @source Lee (2024), *American Political Science Review*. \doi{10.1017/S0003055423001284}
"lee"

#' Civilian-victim information experiments
#'
#' Respondent-level Studies 1 and 2 data for Figures 2 and 3 in Kreft and Agerberg (2024).
#'
#' @format A data frame with study, treatment, vignette-control, and three outcome variables.
#' @source Kreft and Agerberg (2024), *American Political Science Review*. \doi{10.7910/DVN/NX0QGA}
"kreft"

#' Algerian military priming experiment
#'
#' Minimal respondent-level data for the Figure 4 OLS specification in Grewal (2024).
#'
#' @format A data frame containing restraint, ten target predictors, and the published model controls.
#' @source Grewal (2024), *American Political Science Review*. \doi{10.7910/DVN/OIJ5ZD}
"grewal"

#' Workplace-governance conjoint experiment
#'
#' Profile-level data for the corporate-governance AMCEs in Figure 3 of Mazumder and Yan (2024).
#'
#' @format A data frame containing respondent identifiers, four outcomes, and nineteen randomized attributes.
#' @source Mazumder and Yan (2024), *American Political Science Review*. \doi{10.7910/DVN/LOBC53}
"mazumder"

#' Russian authoritarian-support experiments
#'
#' Framing and list-experiment data used in Table 1 of Buckley et al. (2024).
#'
#' @format A data frame containing the survey sample, randomized frame, direct
#'   support outcome, list count, and list assignment.
#' @source Buckley et al. (2024), *American Political Science Review*. \doi{10.7910/DVN/NVXQ0G}
"buckley"

#' Refugee-network field experiment
#'
#' Group-level data for dialogue and resource-access outcomes in Masterson (2024).
#'
#' @format A data frame with 56 groups and four variables: group identifier, treatment, dialogue, and unique resources.
#' @source Masterson (2024), *American Political Science Review*. \doi{10.7910/DVN/IZWS10}
"masterson"

#' Municipal immigration-office survey experiments
#'
#' Respondent-level experimental data for Figures 1 and 4 in Jiménez and Vargas Nuñez (2024).
#'
#' @format A data frame containing party, race, two treatment factors, and two favorability outcomes.
#' @source Jiménez and Vargas Nuñez (2024), *American Political Science Review*. \doi{10.7910/DVN/UXB857}
"jimenez"

#' Candidate-masculinity profile experiments
#'
#' CCES respondent-level data for the OLS trait comparisons in Karpowitz et al. (2024).
#'
#' @format A data frame containing respondent, profile, year, party-primary, and two trait-difference outcomes.
#' @source Karpowitz et al. (2024), *American Political Science Review*. \doi{10.7910/DVN/Z0IGLS}
"karpowitz"

#' Malawi property-rights conjoint experiment
#'
#' Respondent-level data for the Table 4 AMCEs in Ferree et al. (2023).
#'
#' @format A data frame containing respondent identifiers, six randomized property-rights attributes, and three land-taking outcomes.
#' @source Ferree et al. (2023), *American Political Science Review*. \doi{10.1017/S0003055422000417}
"ferree"

#' Latino identity-position experiment
#'
#' Study 4 respondent-level data for Pérez, Robertson, and Vicuña (2023).
#'
#' @format A data frame containing two randomized identity-position treatments, ideology, racial resentment, and Black-policy support.
#' @source Pérez, Robertson, and Vicuña (2023), *American Political Science Review*. \doi{10.1017/S0003055422000545}
"perez_2023"

#' Redistribution profile experiment
#'
#' Sample 3 data for the experimental estimates in Hansen (2023).
#'
#' @format A data frame containing randomized effort and prosocial profiles and six redistribution outcomes.
#' @source Hansen (2023), *American Political Science Review*. \doi{10.1017/S0003055422000582}
"hansen"

#' Democratic-behavior profile experiment
#'
#' Profile-level data for Figure 1 in Krishnarajan (2023).
#'
#' @format A data frame containing respondent identifiers, three profile indicators, respondent ideology, and democratic perception.
#' @source Krishnarajan (2023), *American Political Science Review*. \doi{10.1017/S0003055422000806}
"krishnarajan"

#' Vietnamese delegate responsiveness experiment
#'
#' Delegate-level data for Table 3 in Malesky, Todd, and Tran (2023).
#'
#' @format A data frame containing four randomized message indicators, delegate controls, saturation controls, and floor-speech response.
#' @source Malesky, Todd, and Tran (2023), *American Political Science Review*. \doi{10.1017/S0003055422000879}
"malesky"

#' International-reputation conjoint experiment
#'
#' Respondent-profile data for Figure 2 in Goldfien, Joseph, and McManus (2023).
#'
#' @format A data frame containing five randomized leader attributes and six-point and binary resolve outcomes.
#' @source Goldfien, Joseph, and McManus (2023), *American Political Science Review*. \doi{10.1017/S0003055422000855}
"goldfien"

#' Puerto Rico language and skin-tone experiment
#'
#' Respondent-level data for Tables 6 and 7 in Rivera-Burgos (2023).
#'
#' @format A data frame containing two randomized profile attributes, four
#'   political-attitude outcomes, and the pretreatment covariates used to
#'   residualize those outcomes in the published Tables 6 and 7.
#' @source Rivera-Burgos (2023), *American Political Science Review*. \doi{10.1017/S0003055422000971}
"rivera_burgos"

#' Distributive-fairness experiments
#'
#' Long-form Study 1 data for Findor et al. (2023).
#'
#' @format A data frame containing respondent identifier, experiment, randomized treatment, and outcome.
#' @source Findor et al. (2023), *American Political Science Review*. \doi{10.1017/S0003055422001046}
"findor"

#' Refugee-policy correction experiment
#'
#' Respondent-level data for the main coefficient plot in Thorson and Abdelaaty (2023).
#'
#' @format A data frame containing treatment indicators, two support outcomes, and the published covariates.
#' @source Thorson and Abdelaaty (2023), *American Political Science Review*. \doi{10.1017/S0003055422000910}
"thorson"

#' Chinese list experiments
#'
#' Respondent-level data for Tables 1 and 2 in Nicholson and Huang (2023).
#'
#' @format A data frame containing list counts, treatment indicators, term-limit neutrality, and poststratification weight.
#' @source Nicholson and Huang (2023), *American Political Science Review*. \doi{10.1017/S0003055422000946}
"nicholson"

#' Kenya participatory-budgeting survey experiment
#'
#' Nairobi respondent-level data for Table V in Touchton and Wampler (2023).
#'
#' @format A data frame containing two treatments, opposition interactions, controls, and eight policy-priority outcomes.
#' @source Touchton and Wampler (2023), *American Political Science Review*. \doi{10.1017/S0003055422001484}
"touchton"

#' Legislator ultimatum-game experiment
#'
#' Politician-level bargaining data for Table 3 in Sheffer et al. (2023).
#'
#' @format A data frame containing randomized counterpart traits, proposal and demand outcomes, sequence, and country.
#' @source Sheffer et al. (2023), *American Political Science Review*. \doi{10.1017/S0003055422001459}
"sheffer"

#' Women's political-ambition experiment
#'
#' Women-respondent data for Tables 1 and 3 in Clayton, O'Brien, and Piscopo (2023).
#'
#' @format A data frame containing two randomized vignette dimensions, baseline ambition, and four political-ambition outcomes.
#' @source Clayton, O'Brien, and Piscopo (2023), *American Political Science Review*. \doi{10.1017/S0003055422001344}
"clayton_2023"

#' Ethnic identity and perceived protest violence experiments
#'
#' Respondent-level US and Israeli data for the randomized protester-identity
#' estimates in Figure 3 of Manekin and Mitts (2022).
#'
#' @format A data frame containing respondent identifiers, country, survey
#' weights, tactic and protester-identity assignments, and three standardized
#' outcomes.
#' @source Manekin and Mitts (2022), *American Political Science Review*. \doi{10.1017/S0003055421000940}
"manekin"

#' Protest-identity, goal, and nonviolence experiment
#'
#' Respondent-level US and Israeli data for the randomized Study 2 treatment
#' effects reported in Table 2 of Manekin and Mitts (2022).
#'
#' @format A data frame containing respondent identifiers, country, randomized
#' protester identity, protest goal, commitment-to-nonviolence assignments, and
#' three outcomes.
#' @source Manekin and Mitts (2022), *American Political Science Review*. \doi{10.1017/S0003055421000940}
"manekin2"

#' Judicial noncompliance survey experiments
#'
#' Respondent-level data for the primary experimental estimates in Tables 2,
#' 4, and 5 of Carlin et al. (2022).
#'
#' @format A data frame containing experiment and respondent identifiers; two
#' Studies 1--2 outcomes; five Study 1 treatment indicators; the Study 2
#' information treatment and prior-belief indicator; and the Study 3 learning
#' treatment and outcome.
#' @source Carlin et al. (2022), *American Political Science Review*. \doi{10.1017/S0003055421000903}
"carlin"

#' European human-rights court survey experiments
#'
#' Long-form respondent-level data for Figures 2 and 4 of Madsen et al. (2022).
#'
#' @format A data frame containing respondent and randomization-stratum
#' identifiers, vignette and outcome labels, two court-action indicators, the
#' applicant-favorable outcome treatment, and the binary response.
#' @source Madsen et al. (2022), *American Political Science Review*. \doi{10.1017/S0003055421001143}
"madsen"

#' Expert-information experiment with policy makers
#'
#' Respondent-level data for Figure 2 of Lee (2022).
#'
#' @format A data frame containing respondent identifiers, policy issue,
#' expert-information assignment, expert-accuracy beliefs, and policy
#' congruence.
#' @source Lee (2022), *American Political Science Review*. \doi{10.1017/S0003055421000800}
"lee_2022"

#' Protest-turnout information field experiments
#'
#' Respondent-level data for Tables 2 and 3 of Hager et al. (2022).
#'
#' @format A data frame containing sample and location indicators, two
#' randomized turnout-information indicators, protest intention and sent-photo
#' outcomes, and the published controls.
#' @source Hager et al. (2022), *American Political Science Review*. \doi{10.1017/S0003055421001131}
"hager"

#' ComunPaz field experiment
#'
#' Respondent-level data for Table 1 of Blair et al. (2022).
#'
#' @format A data frame containing respondent, community, and randomization
#' block identifiers, treatment, inverse-probability weight, leader status,
#' unresolved- and violent-dispute outcomes, and prespecified controls.
#' @source Blair et al. (2022), *American Political Science Review*. \doi{10.1017/S0003055422000284}
"blair"

#' Political-oversight field experiment
#'
#' Analysis data for the primary estimates in Tables 1--4 of Raffler (2022).
#'
#' @format A named list with two data frames: `oversight`, for the knowledge and
#' political-oversight outcomes in Tables 1--3, and `service_quality`, for the
#' satisfaction and observed-quality outcomes in Table 4. Each contains
#' treatment and alignment indicators, cluster and fixed-effect identifiers,
#' and the prespecified controls.
#' @source Raffler (2022), *American Political Science Review*. \doi{10.1017/S0003055422000181}
"raffler"

#' Political communication-chain experiments
#'
#' Respondent-level data for the four primary treatment comparisons in Figure
#' 1 of Bøggild, Aarøe, and Petersen (2021).
#'
#' @format A data frame containing respondent identifiers, experiment and
#' transmission-round labels, the randomized self-interest frame, and the
#' quantity or frequency outcome.
#' @source Bøggild, Aarøe, and Petersen (2021), *American Political Science
#' Review*. \doi{10.1017/S0003055420000805}
"boggild"

#' Constituent-email field experiments
#'
#' Legislator-level data for the randomized minority-name and vote-cue
#' experiments in Tables 1 and 2 of Dinesen, Dahl, and Schiøler (2021).
#'
#' @format A data frame containing sample and legislator identifiers, the
#' response outcome, two randomized treatment indicators, and politician
#' characteristics used in the primary specifications.
#' @source Dinesen, Dahl, and Schiøler (2021), *American Political Science
#' Review*. \doi{10.1017/S0003055420001070}
"dinesen"

#' Austerity-package conjoint experiment
#'
#' Profile-level Italy and Spain data for the no-party conjoint estimates in
#' Figure 4 of Bansak, Bechtel, and Margalit (2021).
#'
#' @format A data frame containing respondent identifiers, country, binary
#' package support, eight randomized fiscal-policy attributes, and survey
#' weights.
#' @source Bansak, Bechtel, and Margalit (2021), *American Political Science
#' Review*. \doi{10.1017/S0003055420001136}
"bansak"

#' Partisan-media exposure experiments
#'
#' Long-form respondent-level data for the primary experimental estimates in
#' Tables 2, 3, and 6 of Peterson and Kagalwala (2021).
#'
#' @format A data frame containing experiment and respondent identifiers,
#' randomized exposure condition, partisanship, prior outlet bias, outcome
#' label, and outcome value.
#' @source Peterson and Kagalwala (2021), *American Political Science Review*.
#' \doi{10.1017/S0003055420001124}
"peterson"

#' Family-history and immigration-attitudes experiments
#'
#' Pooled respondent-level data for the primary family-history treatment
#' comparisons in Williamson et al. (2021).
#'
#' @format A data frame containing respondent and experiment identifiers, the
#' randomized family-history treatment, an immigrant feeling thermometer, and
#' support for less restrictive immigration.
#' @source Williamson et al. (2021), *American Political Science Review*.
#' \doi{10.1017/S0003055420001057}
"williamson"

#' Costly-signaling experiments
#'
#' Respondent-level data for the four primary signaling experiments in Quek
#' (2021).
#'
#' @format A data frame containing respondent identifiers, signaling
#' mechanism, randomized cost level, and perceived credibility.
#' @source Quek (2021), *American Political Science Review*.
#' \doi{10.1017/S0003055420001094}
"quek"

#' Public-meeting style experiment
#'
#' Respondent-level data for the trust and attendance-intention estimates in
#' Figures 6 and 8 of Collins (2021).
#'
#' @format A data frame containing respondent identifiers, randomized meeting
#' style, two primary outcomes, and the published pretreatment covariates.
#' @source Collins (2021), *American Political Science Review*.
#' \doi{10.1017/S0003055421000320}
"collins"

#' Migrant political-inclusion field experiments
#'
#' Long-form data for the registration-assistance and political-outreach
#' experiments in Gaikwad and Nellis (2021).
#'
#' @format A data frame containing study, respondent, cluster, and block
#' identifiers; treatment and weight variables; primary political outcomes;
#' baseline outcomes; and the published covariates.
#' @source Gaikwad and Nellis (2021), *American Political Science Review*.
#' \doi{10.1017/S0003055421000435}
"gaikwad"

#' Information and self-awareness experiment with representatives
#'
#' Long-form representative-level data for Figures 6 and 7 of Pereira (2021).
#'
#' @format A data frame containing representative identifiers, policy topic,
#' randomized information and self-awareness conditions, perceived-majority
#' accuracy, predicted public support, and the representative's own support.
#' @source Pereira (2021), *American Political Science Review*.
#' \doi{10.1017/S000305542100037X}
"pereira"

#' Media-literacy field experiment
#'
#' Respondent-level data for Tables 3--5 of Badrinathan (2021).
#'
#' @format A data frame containing respondent identifiers, pooled and separate
#' media-literacy treatment assignments, BJP support, and three misinformation
#' accuracy outcomes.
#' @source Badrinathan (2021), *American Political Science Review*.
#' \doi{10.1017/S0003055421000459}
"badrinathan_2021"

#' Personality political-context experiments
#'
#' Long-form individual-level data for the preregistered interaction estimates
#' in Figures 5 and 6 of Bakker, Lelkes, and Malka (2021).
#'
#' @format A data frame containing respondent and study identifiers, randomized
#' political-context condition, personality and political-preference measures,
#' measure dimensions, demographics, and prior-study participation.
#' @source Bakker, Lelkes, and Malka (2021), *American Political Science
#' Review*. \doi{10.1017/S0003055421000605}
"bakker"

#' Explicit and implicit attitude experiments
#'
#' Long-form respondent-level data for Figures 3, 5, and 6 of Ryan and
#' Krupnikov (2021).
#'
#' @format A data frame containing study and respondent identifiers, randomized
#' familiarity, advertisement, and scandal conditions; uncertainty; outcome
#' label; and explicit or implicit outcome value.
#' @source Ryan and Krupnikov (2021), *American Political Science Review*.
#' \doi{10.1017/S0003055421000538}
"ryan"

#' Empathy and partisan-event experiment
#'
#' Respondent-level data for the randomized second study in Tables 2 and 3 of
#' Simas, Clifford, and Kirkland (2020).
#'
#' @format A data frame containing respondent identifiers, out-party-speaker
#' assignment, empathic concern, perspective taking, censorship, and punishment.
#' @source Simas, Clifford, and Kirkland (2020), *American Political Science
#' Review*. \doi{10.1017/S0003055419000534}
"simas"

#' Candidate democracy-position experiment
#'
#' Candidate-profile data for the complete conjoint regression in Figure 7 of
#' Graham and Svolik (2020).
#'
#' @format A data frame containing respondent identifiers, candidate choice,
#' survey weights, and candidate-pair differences for every non-reference
#' attribute estimated in Figure 7. Positive values indicate that the focal
#' candidate rather than the opposing candidate has the named attribute. The
#' party and policy differences are oriented to match the signs displayed in
#' Figure 7.
#' @source Graham and Svolik (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055420000052}
"graham"

#' Immigration-canvassing field experiment
#'
#' Experiment 1 data for the pooled, covariate-adjusted treatment effects in
#' Online Appendix Tables OA9--OA11 of Kalla and Broockman (2020).
#'
#' @format A data frame containing respondent and household identifiers; full,
#' abbreviated, and placebo assignments; pooled overall, prejudice, and policy
#' indices; and the prespecified baseline and voter-file covariates.
#' @source Kalla and Broockman (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055419000923}
"kalla"

#' Affluent-American motive-prime experiment
#'
#' Respondent-level data for Test 2 and Table 4 of Thal (2020).
#'
#' @format A data frame containing respondent identifiers, randomized motive
#' condition, and economic-conservatism outcome.
#' @source Thal (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055419000893}
"thal"

#' Police relational-state-building field experiment
#'
#' Long-form respondent data for Table 2 of Karim (2020).
#'
#' @format A data frame containing respondent and neighborhood identifiers,
#' male-police, female-police, or control assignment, published controls, and
#' the security, abusiveness, and effectiveness police-attitude indices.
#' @source Karim (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055419000716}
"karim"

#' Trust-in-government survey experiments
#'
#' Long-form pooled data for Figure 3 and Supplementary Table S21 of Peyton
#' (2020).
#'
#' @format A data frame containing respondent, study-group, and experiment
#' identifiers; randomized corruption signal; survey weights; published
#' controls; outcome label; and standardized outcome value.
#' @source Peyton (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055420000076}
"peyton"

#' Counter-sectarianism field and survey experiments
#'
#' Long-form primary outcome data for Figures 2 and 6 of Siegel and Badaan
#' (2020).
#'
#' @format A data frame containing experiment and respondent identifiers,
#' randomized counter-speech condition, outcome panel, and anti-sectarian
#' outcome value.
#' @source Siegel and Badaan (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055420000283}
"siegel"

#' Foreign electoral-intervention experiment
#'
#' Long-form respondent-level data for the treatment effects in Appendix
#' Figure A8 of Tomz and Weeks (2020).
#'
#' @format A data frame containing respondent identifiers, randomized foreign-
#' intervention mode, democratic-attitude outcome, and binary outcome value in
#' percentage points.
#' @source Tomz and Weeks (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055420000064}
"tomz_2020"

#' Black Lives Matter identity-frame experiment
#'
#' Long-form respondent-level data for all four outcomes in Figure 2A and all
#' four outcomes in Figure 4A of Bonilla and Tillery (2020).
#'
#' @format A data frame containing respondent identifiers, randomized identity
#' frame, outcome label, and outcome value. Figure 2A outcomes are BLM support,
#' perceived effectiveness, perceived goals, and the BLM support index. Figure
#' 4A outcomes are willingness to write a message, asking for support, mentioning
#' racial disparities, and mentioning police.
#' @source Bonilla and Tillery (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055420000544}
"bonilla_2020"

#' Policy-carveout survey experiments
#'
#' Pooled respondent-level data for the Medicare and student-debt experiments
#' in Haselswerdt (2020).
#'
#' @format A data frame containing study and respondent identifiers, randomized
#' carveout, affected-cohort indicator, and policy approval.
#' @source Haselswerdt (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055420000465}
"haselswerdt"

#' Trade-benefit allocation experiment
#'
#' Respondent-level United States and Canada data for Figures 1 and 2 of Mutz
#' and Lee (2020).
#'
#' @format A data frame containing respondent identifiers, country, randomized
#' benefit allocation and amount, baseline trade preference, and trade support.
#' @source Mutz and Lee (2020), *American Political Science Review*.
#' \doi{10.1017/S0003055420000623}
"mutz"

#' Consumer-finance disclosure experiments
#'
#' Respondent-level data for the five experimental treatment effects in Table
#' 2 of SoRelle (2023).
#'
#' @format Two data frames. `sorelle` contains respondent
#' identifiers, narrow and expansive disclosure indicators, and intended CFPB
#' and lender contact. `sorelle2` contains respondent identifiers,
#' the expansive-visualization treatment, and the market-minus-government blame
#' gap.
#' @source SoRelle (2023), *American Political Science Review*.
#' \doi{10.1017/S0003055422001071}
"sorelle"

#' @rdname sorelle
"sorelle2"

#' Local-news infrastructure-investment experiment
#'
#' Complete-case respondent data for the treatment-effect estimates displayed
#' in Figure 1 of Mullin and Hansen (2023).
#'
#' @format A data frame containing respondent identifiers, infrastructure-
#' investment support, randomized news coverage, electoral competition,
#' ambition, partisanship, education, population, and county status.
#' @source Mullin and Hansen (2023), *American Political Science Review*.
#' \doi{10.1017/S0003055422001083}
"mullin"

#' Online-versus-offline political-context experiment
#'
#' Long-form respondent data for Study 5 and Appendix Table E1 of Bor and
#' Petersen (2022).
#'
#' @format A data frame containing respondent identifiers, randomized online
#' and public context indicators, message, and offensiveness,
#' inappropriateness, and rarity ratings.
#' @source Bor and Petersen (2022), *American Political Science Review*.
#' \doi{10.1017/S0003055421000885}
"bor"

#' Candidate competence and democracy conjoint experiment
#'
#' Candidate-profile data for Figure 1 and Appendix Table A2 of Frederiksen
#' (2022).
#'
#' @format A data frame containing respondent identifiers, country, candidate
#' support, randomized undemocratic behavior, and randomized competence.
#' @source Frederiksen (2022), *American Political Science Review*.
#' \doi{10.1017/S0003055422000119}
"frederiksen"
