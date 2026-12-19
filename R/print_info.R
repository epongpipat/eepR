#' print_header
#' @family console messaging helpers
#'
#' @return time
#' @export
#'
#' @examples
#' start_time <- print_header()
print_header <- function() {
  start_datetime <- Sys.time()
  sys_info <- Sys.info()
  .print_kv(list(
    date = start_datetime,
    hostname = sys_info[["nodename"]],
    user = sys_info[["user"]]
  ))
  return(start_datetime)
}

#' print_footer
#' @family console messaging helpers
#'
#' @param start_datetime start time from `print_header()`
#'
#' @return Invisibly returns \code{NULL}; prints elapsed time.
#' @export
#'
#' @examples
#' start_time <- Sys.time()
#' print_footer(start_time)
print_footer <- function(start_datetime) {
  end_datetime <- Sys.time()
  sys_info <- Sys.info()
  duration <- end_datetime - start_datetime
  duration <- as.numeric(duration, units = "secs")
  days <- floor(duration / 86400)
  duration <- duration %% 86400
  hours <- floor(duration / 3600)
  duration <- duration %% 3600
  minutes <- floor(duration / 60)
  seconds <- duration %% 60
  .print_kv(list(
    date = end_datetime,
    hostname = sys_info[["nodename"]],
    user = sys_info[["user"]],
    duration = sprintf("%02d:%02d:%02d:%06.3f", days, hours, minutes, seconds)
  ))
  invisible(NULL)
}

.print_kv <- function(kv) {
  labels <- paste0(names(kv), ":")
  values <- vapply(
    kv,
    function(x) if (length(x) == 0L) "" else paste(as.character(x), collapse = " "),
    character(1),
    USE.NAMES = FALSE
  )
  width <- max(nchar(labels, type = "width"))
  lines <- sprintf("%-*s %s", width, labels, values)
  cat("\n", paste(lines, collapse = "\n"), "\n\n", sep = "")
}

#' error_msg
#' @family console messaging helpers
#'
#' @param msg error message to print
#'
#' @return Does not return; signals an error with a formatted message.
#' @importFrom crayon red
#' @importFrom glue glue
#' @export
#'
#' @examples
#' try(error_msg("example error"))
error_msg <- function(msg) {
  stop(glue("{.console_msg_datetime()} {red('[ERROR]')}\t{msg}"), '\n')
}

#' warning_msg
#' @family console messaging helpers
#'
#' @param msg warning message to print
#'
#' @return Invisibly returns the warning message string after signaling a warning.
#' @importFrom crayon yellow
#' @importFrom glue glue
#' @export
#'
#' @examples
#' warning_msg("example warning")
warning_msg <- function(msg) {
  warning(glue("{.console_msg_datetime()} {yellow('[WARN]')}\t{msg}"), '\n')
}

#' info_msg
#' @family console messaging helpers
#'
#' @param msg info message to print
#'
#' @return Invisibly returns \code{NULL}; prints a formatted info message.
#' @importFrom glue glue
#' @export
#'
#' @examples
#' info_msg("example info")
info_msg <- function(msg) {
  cat(glue("{.console_msg_datetime()} [INFO]\t{msg}"), '\n')
  invisible(NULL)
}

.console_msg_datetime <- function() {
  glue("[{format(Sys.time(), '%Y-%m-%d %H:%M:%S')}]")
}
