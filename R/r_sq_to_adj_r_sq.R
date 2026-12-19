#' @title r_sq_to_adj_r_sq
#' @description Convert r-squared (\eqn{R^2}) to adjusted r-squared (\eqn{R^2_{Adj.}}).
#' @concept stats
#' @family model summary helpers
#' @param r_sq r-squared (\eqn{R^2}) value
#' @param n number of subjects/rows
#' @param n_p total number of model parameters (including the intercept, i.e., \eqn{p + 1})
#'
#' @return adjusted r-squared (\eqn{R^2_{Adj.}}) value
#' @export
#'
#' @examples
#' r_sq_to_adj_r_sq(.5, 100, 5)
r_sq_to_adj_r_sq <- function(r_sq, n, n_p) {
  if (any(n <= n_p, na.rm = TRUE)) {
    stop("n must be greater than n_p")
  }
  adj_r_sq <- 1 - (1 - r_sq) * ((n - 1) / (n - n_p))
  return(adj_r_sq)
}
