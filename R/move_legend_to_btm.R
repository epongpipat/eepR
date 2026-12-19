#' move_legend_to_btm
#' @concept visualization
#' @family plotting helpers
#' @param learn logical, whether to print the equivalent ggplot2 theme code
#' @returns ggplot2 theme object
#' @export
#' @importFrom ggplot2 theme element_text
#'
#' @examples
#' plot_cor("wt", "mpg", mtcars) + move_legend_to_btm()
move_legend_to_btm <- function(learn = FALSE) {
  cmd <- 'theme(
    legend.position = "bottom",
    legend.title.position = "top",
    legend.title = element_text(hjust = 0.5)
  )'
  if (learn) {
    cat(cmd, '\n')
  }
  theme(
    legend.position = "bottom",
    legend.title.position = "top",
    legend.title = element_text(hjust = 0.5)
  )
}

