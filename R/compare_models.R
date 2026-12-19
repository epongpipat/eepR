#' @title compare_models
#' @family model comparison helpers
#'
#' @param model_1 a model to compare
#' @param model_2 the other model to compare
#'
#' @return comparison of the two models
#' @importFrom tibble tibble
#' @importFrom broom tidy
#' @export
#' @examples
#' data <- carData::Salaries
#' model_1 <- lm(salary ~ yrs.since.phd * rank, data)
#' model_2 <- lm(salary ~ yrs.since.phd * rank * sex, data)
#' compare_models(model_1, model_2)
compare_models <- function(model_1, model_2) {

  # ensure sample and response match
  n_1 <- length(model_1$residuals)
  n_2 <- length(model_2$residuals)
  if (n_1 != n_2) {
    stop("samples sizes do not match. n1 = ", n_1, ", n2 = ", n_2)
  }
  y_1 <- stats::model.response(stats::model.frame(model_1))
  y_2 <- stats::model.response(stats::model.frame(model_2))
  if (!isTRUE(all.equal(unname(y_1), unname(y_2)))) {
    stop("models do not have the same response values")
  }

  # swap order to ensure 1 is the reduced model
  n_terms_1 <- length(tidy(model_1)$term)
  n_terms_2 <- length(tidy(model_2)$term)
  if (n_terms_1 > n_terms_2) {
    model_1_orig <- model_1
    model_1 <- model_2
    model_2 <- model_1_orig
  }

  # ensure models are nested
  terms_1 <- tidy(model_1)$term
  terms_2 <- tidy(model_2)$term
  n_terms_1 <- length(terms_1)
  n_terms_2 <- length(terms_2)
  n_terms_check <- length(terms_1[terms_1 %in% terms_2])
  if (n_terms_1 != n_terms_check) {
    stop("models are not nested")
  } else if (n_terms_1 == n_terms_2) {
    stop("models have the same number of terms")
  }

  formula_1 <- deparse1(stats::formula(model_1))
  formula_2 <- deparse1(stats::formula(model_2))
  n <- n_1
  sse_1 <- sum(model_1$residuals^2)
  sse_2 <- sum(model_2$residuals^2)
  n_p_1 <- model_1$rank
  n_p_2 <- model_2$rank
  df_r <- n_p_2 - n_p_1
  df_res_1 <- model_1$df.residual
  df_res_2 <- model_2$df.residual
  ssr <- sse_1 - sse_2
  r_sq <- ssr / sse_1
  adj_r_sq <- 1 - (1 - r_sq) * (df_res_1 / df_res_2)
  f <- (ssr / df_r) / (sse_2 / df_res_2)
  p <- stats::pf(f, df_r, df_res_2, lower.tail = FALSE)

  tibble(model = c(1, 2),
         formula = c(formula_1, formula_2),
         n,
         n_p = c(n_p_1, n_p_2),
         sse = c(sse_1, sse_2),
         ssr = c(NA, ssr),
         df_r = c(NA, df_r),
         df_residual = c(df_res_1, df_res_2),
         f_statistic = c(NA, f),
         r_squared = c(NA, r_sq),
         adj_r_squared = c(NA, adj_r_sq),
         p.value = c(NA, p)
  )
}
