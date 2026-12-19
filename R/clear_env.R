clear_env <- function(ask = FALSE) {
  if (isTRUE(ask)) {
    ask_var <- readline(prompt = "Clear global environment? [T/F] ")
    if (!isTRUE(as.logical(ask_var))) {
      stop("environment was not cleared")
    }
  }

  rm(list = ls(envir = .GlobalEnv), envir = .GlobalEnv)
  invisible(TRUE)
}
