#' cor2apa
#' @description converts \code{cor.test()} model to APA format string
#' @concept stats
#' @family model2apa
#' @param m model from \code{cor.test()}
#' @param level specify confidence level (default: 0.95). note: level should match the confidence level used in \code{cor.test()}. this argument does not actually update the confidence interval range, but only the reported confidence interval level
#' @param digits round statistics to specified digit
#' @param format specify format (default: html) (options: html, plain)
#' @param n_lines number of lines for output string (default: 1) (options: 1, 2). When 2, splits the text into two lines after the p-value statistic (using \code{<br>} for html and \code{\\n} for plain format).
#'
#' @returns Character string with APA-formatted correlation results.
#' @export
#' @examples cor2apa(cor.test(carData::Salaries$yrs.since.phd, carData::Salaries$salary), format = 'plain')
#' @importFrom broom tidy
#' @importFrom glue glue
cor2apa <- function(m, level = 0.95, digits = 3, format = 'html', n_lines = 1) {
  format <- match.arg(format, c('html', 'plain'))
  if (!is.numeric(n_lines) || length(n_lines) != 1L || is.na(n_lines) || !(n_lines %in% c(1, 2))) {
    stop(glue("invalid n_lines ({paste(n_lines, collapse = ', ')}). must be 1 or 2"))
  }

  p_sep <- if (n_lines == 2) {
    if (format == 'html') '<br>' else '\n'
  } else {
    ', '
  }

  cor_tidy <- tidy(m)

  r_formatted <- format_numeric(cor_tidy[['estimate']], digits = digits, format = format)
  method_str <- if (!is.null(m$method)) tolower(m$method) else ""
  sym <- if (grepl("spearman", method_str)) {
    if (format == 'html') "&rho;" else "rho"
  } else if (grepl("kendall", method_str)) {
    if (format == 'html') "&tau;" else "tau"
  } else {
    if (format == 'html') "<i>r</i>" else "r"
  }

  has_df <- "parameter" %in% colnames(cor_tidy) && !is.na(cor_tidy[['parameter']])
  if (has_df) {
    df_r <- cor_tidy[['parameter']]
    r_stat_str <- glue("{sym}({df_r}) = {r_formatted}")
  } else {
    r_stat_str <- glue("{sym} = {r_formatted}")
  }

  p_val <- cor_tidy[['p.value']]
  p_formatted <- format_numeric(p_val, digits = digits, format = format)
  if (format == 'html') {
    p_str <- glue("<i>p</i> = {p_formatted}")
  } else {
    p_str <- glue("p = {p_formatted}")
  }

  has_ci <- all(c("conf.low", "conf.high") %in% colnames(cor_tidy)) &&
    !is.na(cor_tidy[['conf.low']]) && !is.na(cor_tidy[['conf.high']])
  if (has_ci) {
    conf_lvl <- attr(m$conf.int, "conf.level")
    if (is.null(conf_lvl)) conf_lvl <- level
    ci_ll <- format_numeric(cor_tidy[['conf.low']], digits = digits, format = format)
    ci_ul <- format_numeric(cor_tidy[['conf.high']], digits = digits, format = format)
    ci_str <- glue("{conf_lvl*100}% CI [{ci_ll}, {ci_ul}]")
    stat_str <- glue("{r_stat_str}, {p_str}{p_sep}{ci_str}")
  } else {
    stat_str <- glue("{r_stat_str}, {p_str}")
  }

  return(stat_str)

}
