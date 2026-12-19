#' @title compare_all_models
#' @family model comparison helpers
#'
#' @param model_list list of models
#'
#' @return comparison of models
#' @export
#'
#' @examples
#' data <- carData::Salaries
#' model_1 <- lm(salary ~ yrs.since.phd, data)
#' model_2 <- lm(salary ~ yrs.since.phd * rank, data)
#' model_3 <- lm(salary ~ yrs.since.phd * rank * sex, data)
#' compare_all_models(list(model_1, model_2, model_3))
compare_all_models <- function(model_list) {
  n_models <- length(model_list)
  if (n_models < 2) {
    stop("need more than 1 model for model comparison")
  }

  # Order models by increasing parameter complexity so sequential pairs stay aligned
  model_ranks <- vapply(model_list, function(m) {
    if (!is.null(m$rank)) as.integer(m$rank) else length(stats::coef(m))
  }, integer(1L))
  model_list <- model_list[order(model_ranks)]

  if (n_models == 2) {
    return(compare_models(model_list[[1]], model_list[[2]]))
  }

  df <- NULL
  for (i in seq_len(n_models - 1)) {
    temp_df <- compare_models(model_list[[i]], model_list[[i + 1]])
    if (i > 1) {
      temp_df$model[2] <- i + 1
      temp_df <- temp_df[2, , drop = FALSE]
    }
    df <- rbind(df, temp_df)
  }
  return(df)
}
