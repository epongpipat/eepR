#' glht2apa
#' @description converts \code{glht()} contrast model to APA format string
#' @concept stats
#' @family model2apa
#' @param m model from \code{multcomp::glht()}
#' @param terms specify terms to print in APA format (default: all)
#' @param level specify confidence level (default: 0.95)
#' @param digits specify digit to round statistics (default: 3)
#' @param format specify format (default: html) (options: html, plain)
#' @param test statistical test for \code{glht} models. Options are "t" (default) for t-tests (multiple comparisons/pairwise contrasts) and "F" for joint F-tests.
#' @param n_lines number of lines for output string (default: 1) (options: 1, 2). When 2, splits the text into two lines after the p-value statistic (using \code{<br>} for html and \code{\\n} for plain format).
#'
#' @returns Character string with APA-formatted results.
#' @export
#' @importFrom glue glue
#' @importFrom effectsize F_to_eta2_adj t_to_eta2_adj
glht2apa <- function(m, terms = 'all', level = 0.95, digits = 3, format = 'html', test = c('t', 'F'), n_lines = 1) {
  test <- match.arg(test)

  # Check validation of level and format
  if (!is.numeric(level) || length(level) != 1L || is.na(level) || level <= 0 || level >= 1) {
    stop(glue("invalid level ({level}). must be within > 0 and < 1"))
  }

  format_valid <- c('plain', 'html')
  if (!is.character(format) || length(format) != 1L || !(format %in% format_valid)) {
    stop(glue("not a valid format ({paste(format, collapse = ', ')}). must be either: {paste0(format_valid, collapse = ', ')}"))
  }

  if (!is.numeric(n_lines) || length(n_lines) != 1L || is.na(n_lines) || !(n_lines %in% c(1, 2))) {
    stop(glue("invalid n_lines ({paste(n_lines, collapse = ', ')}). must be 1 or 2"))
  }

  p_sep <- if (n_lines == 2) {
    if (format == 'html') '<br>' else '\n'
  } else {
    ', '
  }

  if (test == 'F') {
    # F-test logic
    if (inherits(m, "summary.glht")) {
      if (is.null(m$test$fstat)) {
        stop("summary.glht object does not contain F-test results; pass a glht object or summary(m, test = multcomp::Ftest())")
      }
      fitcs <- m
    } else if (inherits(m, "glht")) {
      fitcs <- summary(m, test = multcomp::Ftest())
    } else {
      stop("model must be a glht or summary.glht object")
    }

    F_stat <- as.vector(fitcs$test$fstat)[1]
    df1 <- fitcs$test$df[1]
    df2 <- fitcs$test$df[2]
    p <- as.vector(fitcs$test$pvalue)[1]

    underlying_model <- fitcs$model
    if ((is.null(df2) || length(df2) == 0 || is.na(df2) || df2 <= 0) &&
        inherits(underlying_model, c("lmerMod", "lmerModLmerTest")) &&
        requireNamespace("lmerTest", quietly = TRUE)) {
      contest_res <- tryCatch(
        lmerTest::contest(underlying_model, L = fitcs$linfct, joint = TRUE),
        error = function(e) NULL
      )
      if (!is.null(contest_res)) {
        df1 <- contest_res$NumDF[1]
        df2 <- contest_res$DenDF[1]
        F_stat <- contest_res$`F value`[1]
        p <- contest_res$`Pr(>F)`[1]
      }
    }

    F_stat_str <- format_numeric(F_stat, digits = digits, format = format)
    if (format == 'html') {
      F_str <- glue("<i>F</i>({df1}, {df2}) = {F_stat_str}")
    } else if (format == 'plain') {
      F_str <- glue("F({df1}, {df2}) = {F_stat_str}")
    }

    p_formatted <- format_numeric(p, digits = digits, format = format)
    if (format == 'html') {
      p_str <- glue("<i>p</i> = {p_formatted}")
    } else if (format == 'plain') {
      p_str <- glue("p = {p_formatted}")
    }

    rsq_adj <- if (!is.null(df2) && length(df2) == 1L && !is.na(df2) && df2 > 0) {
      tryCatch(F_to_eta2_adj(F_stat, df = df1, df_error = df2)[[1]], error = function(e) NA_real_)
    } else {
      NA_real_
    }
    rsq_adj_val <- format_numeric(rsq_adj, digits = digits, format = format)
    if (format == 'html') {
      rsq_adj_str <- glue("<i>R<sup>2</sup><sub>Adj.</sub></i> = {rsq_adj_val}")
    } else if (format == 'plain') {
      rsq_adj_str <- glue("Adjusted R-Squared = {rsq_adj_val}")
    }

    return(glue("{F_str}, {p_str}{p_sep}{rsq_adj_str}"))

  } else {
    # t-test logic
    if (inherits(m, "summary.glht")) {
      if (is.null(m$test$coefficients) || is.null(m$test$tstat)) {
        stop("summary.glht object does not contain t-test results; pass a glht object or summary(m)")
      }
      fitcs <- m
    } else if (inherits(m, "glht")) {
      fitcs <- summary(m)
    } else {
      stop("model must be a glht or summary.glht object")
    }

    stats_str <- NULL
    coefficients <- fitcs$test$coefficients
    term_names <- names(coefficients)

    # filter terms
    if (length(terms) == 1L && identical(terms, 'all')) {
      indices <- seq_along(coefficients)
    } else {
      indices <- which(term_names %in% terms)
      if (length(indices) == 0) {
        stop("there are no valid terms")
      }
    }

    # degrees of freedom
    df_r <- fitcs$df
    underlying_model <- fitcs$model
    if (is.null(df_r) || length(df_r) == 0 || is.na(df_r) || df_r <= 0) {
      if (inherits(underlying_model, c("lmerMod", "lmerModLmerTest")) &&
          requireNamespace("lmerTest", quietly = TRUE)) {
        df_r <- tryCatch({
          vapply(seq_len(nrow(fitcs$linfct)), function(idx) {
            as.numeric(lmerTest::contest1D(underlying_model, L = fitcs$linfct[idx, ])$df)
          }, numeric(1L))
        }, error = function(e) rep(NA_real_, length(coefficients)))
      } else {
        df_fallback <- tryCatch(underlying_model$df.residual, error = function(e) NULL)
        df_r <- if (is.null(df_fallback) || length(df_fallback) == 0 || df_fallback <= 0) NA_real_ else df_fallback
      }
    }
    if (length(df_r) == 1L) {
      df_r <- rep(df_r, length(coefficients))
    }

    # confidence intervals
    ci_obj <- stats::confint(fitcs, level = level)

    for (i in indices) {
      b <- coefficients[i]
      b_formatted <- format_numeric(b, digits = digits, format = format)
      if (format == 'html') {
        b_str <- glue("<i>b</i> = {b_formatted}")
      } else if (format == 'plain') {
        b_str <- glue("b = {b_formatted}")
      }

      df_i <- df_r[i]
      t_val <- fitcs$test$tstat[i]
      t_formatted <- format_numeric(t_val, digits = digits, format = format)
      if (format == 'html') {
        t_str <- glue("<i>t</i>({df_i}) = {t_formatted}")
      } else if (format == 'plain') {
        t_str <- glue("t({df_i}) = {t_formatted}")
      }

      p <- fitcs$test$pvalues[i]
      p_formatted <- format_numeric(p, digits = digits, format = format)
      if (format == 'html') {
        p_str <- glue("<i>p</i> = {p_formatted}")
      } else if (format == 'plain') {
        p_str <- glue("p = {p_formatted}")
      }

      rsq_adj <- if (!is.na(df_i) && df_i > 0) {
        tryCatch(t_to_eta2_adj(t_val, df_error = df_i)[[1]], error = function(e) NA_real_)
      } else {
        NA_real_
      }
      rsq_adj_val <- format_numeric(rsq_adj, digits = digits, format = format)
      if (format == 'html') {
        rsq_adj_str <- glue("<i>R<sup>2</sup><sub>Adj.</sub></i> = {rsq_adj_val}")
      } else if (format == 'plain') {
        rsq_adj_str <- glue("Adjusted R-Squared = {rsq_adj_val}")
      }

      b_ll <- ci_obj$confint[i, 2]
      b_ul <- ci_obj$confint[i, 3]
      b_ll_str <- format_numeric(b_ll, digits = digits, format = format)
      b_ul_str <- format_numeric(b_ul, digits = digits, format = format)

      ci_str <- glue("{level*100}% CI [{b_ll_str}, {b_ul_str}]")

      tmp_str <- glue("{b_str}, {t_str}, {p_str}{p_sep}{ci_str}, {rsq_adj_str}")
      stats_str <- c(stats_str, tmp_str)
    }

    names(stats_str) <- term_names[indices]
    return(stats_str)
  }
}
