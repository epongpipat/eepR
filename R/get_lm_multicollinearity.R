#' get_lm_multicollinearity
#' @concept stats
#' @family model summary helpers
#' @param model fitted model from \code{lm()}
#'
#' @return A data.frame with multicollinearity diagnostics for each model term.
#' @import dplyr
#' @importFrom tibble rownames_to_column
#' @export
#' @examples get_lm_multicollinearity(lm(salary ~ yrs.since.phd + yrs.service, carData::Salaries))
get_lm_multicollinearity <- function(model) {
  X <- stats::model.matrix(model)
  int_col <- which(colnames(X) == "(Intercept)")
  has_intercept <- length(int_col) > 0L
  pred_cols <- setdiff(seq_len(ncol(X)), int_col)

  if (length(pred_cols) < 2L) {
    stop("model must contain at least 2 predictors (excluding the intercept) to assess multicollinearity")
  }

  tolerance <- numeric(length(pred_cols))
  vif <- numeric(length(pred_cols))
  names(tolerance) <- colnames(X)[pred_cols]
  names(vif) <- colnames(X)[pred_cols]

  for (k in seq_along(pred_cols)) {
    i <- pred_cols[k]
    y_i <- X[, i]
    X_other <- X[, -i, drop = FALSE]
    fit_i <- stats::lm.fit(X_other, y_i)
    sst <- if (has_intercept) sum((y_i - mean(y_i))^2) else sum(y_i^2)
    sse <- sum(fit_i$residuals^2)
    r2 <- if (sst == 0) 1 else 1 - sse / sst
    tol_k <- max(0, 1 - r2)
    tolerance[k] <- tol_k
    vif[k] <- if (tol_k == 0) Inf else 1 / tol_k
  }

  df_multicollinearity <- data.frame(
    term = names(tolerance),
    tolerance = unname(tolerance),
    vif = unname(vif),
    stringsAsFactors = FALSE
  )

  return(df_multicollinearity)
}
