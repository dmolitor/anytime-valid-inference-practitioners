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
