clear_console <- function(ask = FALSE) {
  if (isTRUE(ask)) {
    ask_var <- readline(prompt = "Clear console? [T/F] ")
    if (!isTRUE(as.logical(ask_var))) {
      stop("console was not cleared")
    }
  }

  cat("\014")
  invisible(TRUE)
}
