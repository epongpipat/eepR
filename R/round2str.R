round2str <- function(x, digits = 0) {
  format(round(x, digits), nsmall = digits, trim = TRUE)
}
