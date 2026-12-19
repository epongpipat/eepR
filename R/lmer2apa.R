#' @title lmer2apa
#' @description converts \code{lmer()} model to APA format string
#' @concept stats
#' @family model2apa
#' @param m model from \code{lmer()}
#' @param terms specify terms to print in APA format (default: all)
#' @param level specify confidence level (default: 0.95)
#' @param digits specify digit to round statistics (default: 3)
#' @param format specify format (default: html) (options: html, plain)
#' @param n_lines number of lines for output string (default: 1) (options: 1, 2). When 2, splits the text into two lines after the p-value statistic (using \code{<br>} for html and \code{\\n} for plain format).

#' @returns Character string with APA-formatted mixed-effects model results.
#' @export
#' @examples
#' lmer2apa(lmerTest::lmer(Reaction ~ 1 + Days + (1 + Days | Subject), lme4::sleepstudy), format = 'plain')
#' @importFrom glue glue
#' @importFrom dplyr filter
lmer2apa <- function(m, terms = 'all', level = 0.95, digits = 3, format = 'html', n_lines = 1) {

  # checks
  valid_class <- c('lmerModLmerTest')
  if (!inherits(m, valid_class)) {
    stop(glue("invalid class ({paste(class(m), collapse = ', ')}). must be {paste(valid_class, collapse = ', ')}"))
  }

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

  model_tidy <- as.data.frame(tidy_es(m, ci = level))
  stat_str <- as.character()

  if (!(length(terms) == 1L && identical(terms, 'all'))) {
    model_tidy <- dplyr::filter(model_tidy, rh %in% terms)
  }

  if (nrow(model_tidy) == 0) {
    stop('there are no valid terms')
  }

  for (i in seq_len(nrow(model_tidy))) {
    tmp <- list()

    tmp$b <- model_tidy[[i, 'b']]
    tmp$b_formatted <- format_numeric(tmp$b, digits = digits, format = format)
    if (format == 'html') {
      tmp$b_str <- glue("<i>b</i> = {tmp$b_formatted}")
    } else if (format == 'plain') {
      tmp$b_str <- glue("b = {tmp$b_formatted}")
    }

    tmp$df <- format_numeric(model_tidy[[i, 'df']], digits = digits, format = format)
    tmp$t <- model_tidy[[i, 't']]
    tmp$t_formatted <- format_numeric(tmp$t, digits = digits, format = format)
    if (format == 'html') {
      tmp$t_str <- glue("<i>t</i>({tmp$df}) = {tmp$t_formatted}")
    } else if (format == 'plain') {
      tmp$t_str <- glue("t({tmp$df}) = {tmp$t_formatted}")
    }

    tmp$p <- model_tidy[[i, 'p']]
    tmp$p_formatted <- format_numeric(tmp$p, digits = digits, format = format)
    if (format == 'html') {
      tmp$p_str <- glue("<i>p</i> = {tmp$p_formatted}")
    } else if (format == 'plain') {
      tmp$p_str <- glue("p = {tmp$p_formatted}")
    }

    tmp$ci_ll <- format_numeric(model_tidy[[i, 'b_ci_ll']], digits = digits, format = format)
    tmp$ci_ul <- format_numeric(model_tidy[[i, 'b_ci_ul']], digits = digits, format = format)

    tmp$ci_str <- glue("{level*100}% CI [{tmp$ci_ll}, {tmp$ci_ul}]")

    tmp$r_sq_adj <- format_numeric(model_tidy[[i, 'r_sq_adj']], digits = digits, format = format)
    if (format == 'html') {
      tmp$r_sq_adj_str <- glue('<i>R<sup>2</sup><sub>Adj.</sub></i> = {tmp$r_sq_adj}')
    } else if (format == 'plain') {
      tmp$r_sq_adj_str <- glue('Adjusted R-Squared = {tmp$r_sq_adj}')
    }

    tmp$stat_str <- glue("{tmp$b_str}, {tmp$t_str}, {tmp$p_str}{p_sep}{tmp$ci_str}, {tmp$r_sq_adj_str}")
    names(tmp$stat_str) <- model_tidy[[i, 'rh']]
    stat_str <- c(stat_str, tmp$stat_str)

  }

  return(stat_str)
}
