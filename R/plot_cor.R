#' plot_cor
#'
#' @concept visualization
#' @family plotting helpers
#' @param x x variable
#' @param y y variable
#' @param data data that contains the x and y variables
#'
#' @return ggplot2 figure with correlation statistics
#' @export
#' @import ggplot2
#' @importFrom ggtext element_markdown
#' @importFrom rlang .data
#' @examples
#' plot_cor('yrs.service', 'yrs.since.phd', carData::Salaries)
plot_cor <- function(x, y, data) {
  p <- ggplot(data, aes(x = .data[[x]], y = .data[[y]])) +
    geom_point(alpha = 0.05) +
    geom_smooth(method = 'lm', color = 'black') +
    theme_minimal() +
    labs(title = 'Correlation',
         x = x,
         y = y,
         subtitle = cor2apa(stats::cor.test(data[[x]], data[[y]]))) +
    theme(plot.subtitle = ggtext::element_markdown())
  return(p)
}
