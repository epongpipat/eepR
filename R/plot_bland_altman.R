#' plot_bland_altman
#' @concept visualization
#' @family plotting helpers
#' @param a first variable in comparison
#' @param b second variable in comparison
#' @param data data of the variables
#' @param ci confidence interval (default: 0.95)
#' @param txt_offset text offset for labels (default: 0.25)
#'
#' @return ggplot2 Bland-Altman plot.
#' @export
#' @import ggplot2
#' @importFrom ggtext element_markdown
#' @examples
#' # note: not the best example, since it should be conceptually similar metrics
#' plot_bland_altman('yrs.since.phd', 'yrs.service', carData::Salaries)
plot_bland_altman <- function(a, b, data, ci = 0.95, txt_offset = 0.25) {
  z_thr <- abs(stats::qnorm((1 - ci) / 2))
  data <- as.data.frame(data)
  data$diff <- data[[b]] - data[[a]]
  data$mean <- (data[[a]] + data[[b]]) / 2
  mean_diff <- mean(data$diff, na.rm = TRUE)
  sd_diff <- stats::sd(data$diff, na.rm = TRUE)
  loa_upper <- mean_diff + z_thr * sd_diff
  loa_lower <- mean_diff - z_thr * sd_diff
  txt_x <- max(data$mean, na.rm = TRUE) - txt_offset * stats::sd(data$mean, na.rm = TRUE)
  p <- ggplot(data, aes(mean, diff)) +
    geom_point(alpha = 0.05) +
    geom_hline(yintercept = 0) +
    geom_hline(yintercept = c(loa_lower, loa_upper), linetype = 'dashed', color = 'red') +
    geom_hline(yintercept = mean_diff, linetype = 'dashed') +
    annotate("text", y = (mean_diff + txt_offset * sd_diff), x = txt_x, label = "Mean") +
    annotate("text", y = (loa_upper + txt_offset * sd_diff), x = txt_x, label = sprintf("+%sSD", round(z_thr, 2))) +
    annotate("text", y = (loa_lower + txt_offset * sd_diff), x = txt_x, label = sprintf("-%sSD", round(z_thr, 2))) +
    labs(title = 'Bland-Altman',
         x = 'Mean',
         y = 'Difference (B - A)',
         subtitle = lm2apa(stats::lm(diff ~ 1, data), level = ci)) +
    theme_minimal() +
    theme(plot.subtitle = element_markdown())
  return(p)
}
