#' Discordance measure calculated from the additive approach
#'
#' Calculates the Hosking and Wallis (1997) discordance measure (`discord`) of
#' each site using the additive approach proposed in Martins et al. (2022)
#' <doi:10.1590/1678-4499.20220061>, in which the L-CV is replaced by the L-scale.
#'
#' @param dataset A numeric matrix or data frame with extreme air temperature
#'   data from multiple sites. The first column must contain the years, and the
#'   remaining columns the data of each site (at least five sites).
#'
#' @returns A `data.frame` with one row per site and 8 columns:
#' \describe{
#'     \item{Local}{Site identifier.}
#'     \item{SampleSize}{Number of observations of the site.}
#'     \item{l_1}{First L-moment (mean).}
#'     \item{l_2}{Second L-moment (L-scale).}
#'     \item{t_3}{L-skewness ratio.}
#'     \item{t_4}{L-kurtosis ratio.}
#'     \item{t_5}{Fifth-order L-moment ratio.}
#'     \item{discord}{Discordance statistic of the site, computed from l_2, t_3 and t_4.}
#' }
#'
#' @details The statistic identifies sites that are potentially discordant
#'   within the group. It uses the covariance matrix of three variables
#'   (l_2, t_3 and t_4), so at least four sites are required for it to be
#'   invertible. With fewer than five sites no site can exceed the critical
#'   value, and the measure is only informative for groups of about seven or more
#'   sites (Hosking and Wallis, 1997); a warning is issued for fewer than seven sites.
#'
#' @export
#' @importFrom lmomRFA regsamlmu
#' @importFrom rrcov getDistance Cov
#'
#' @examples
#' Add_Discord(TmaxCPC_SP)

Add_Discord <- function(dataset) {
  dataset <- as.data.frame(dataset)

  if (ncol(dataset) < 6) {
    stop(
      "The dataset must contain a year column and at least five sites.",
      call. = FALSE
    )
  }

  if (anyNA(dataset[, 1])) {
    stop("Column 'Years' cannot have missing data.", call. = FALSE)
  }

  dataset.year <- dataset[, -1, drop = FALSE]
  n_sites <- ncol(dataset.year)

  if (n_sites < 7) {
    warning(
      "Add-d is only informative for groups with at least seven sites.",
      call. = FALSE
    )
  }

  if (min(colSums(!is.na(dataset.year))) < 10) {
    stop("All sites must have at least 10 years of records.", call. = FALSE)
  }

  d <- as.data.frame(matrix(NA_real_, n_sites, 8))
  d[, 1:7] <- regsamlmu(dataset.year, lcv = FALSE)
  #d[, 8] <- sqrt(getDistance(Cov(d[, 4:6])))
  d[, 8] <- n_sites * getDistance(Cov(d[, 4:6])) / (3 * (n_sites - 1))

  colnames(d) <- c("Local", "SampleSize", "l_1", "l_2", "t_3", "t_4", "t_5", "discord")

  d
}
