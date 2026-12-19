#' renamed_tidy
#' @description Minor modification of the \code{tidy()} function that renames the columns to be more intuitive and adds the left-hand and operator columns for lm objects
#' @concept stats
#' @family model summary helpers
#' @param model model fit from \code{lm()}
#'
#' @return data.frame
#' @export
#' @importFrom broom tidy
#' @importFrom glue glue
#' @importFrom dplyr rename mutate select
#'
#' @examples renamed_tidy(lm(mpg ~ wt, data = mtcars))
renamed_tidy <- function(model) {
  df_tidy <- tidy(model)
  if (inherits(model, 'lm') && !inherits(model, 'glm')) {
    df_tidy <- df_tidy |>
      dplyr::rename(rh = term,
                    b = estimate,
                    se = std.error,
                    t = statistic,
                    p = p.value) |>
      dplyr::mutate(lh = deparse1(model[["terms"]][[2]]),
                    op = deparse1(model[["terms"]][[1]])) |>
      dplyr::select(lh, op, rh, b, se, t, p)
  } else if (inherits(model, 'htest')) {
    is_chisq <- !is.null(model$method) && grepl("chi-squared|pearson's chi", model$method, ignore.case = TRUE)
    if (is_chisq && "statistic" %in% colnames(df_tidy)) {
      df_tidy <- dplyr::rename(df_tidy, chisq = statistic)
    }
    if ("parameter" %in% colnames(df_tidy)) {
      df_tidy <- dplyr::rename(df_tidy, df = parameter)
    }
    if ("p.value" %in% colnames(df_tidy)) {
      df_tidy <- dplyr::rename(df_tidy, p = p.value)
    }
  } else {
    stop(glue("not yet coded to work with the current class attribute ({paste(class(model), collapse = ', ')})"))
  }
  return(df_tidy)
}
