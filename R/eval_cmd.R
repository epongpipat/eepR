#' eval_cmd
#' @concept r_helper
#' @family path helpers
#' @param cmd string expression to evaluate
#' @param out_paths vector or list of output paths
#' @param overwrite flag to overwrite output paths (default: FALSE)
#' @param print flag to print command only (default: FALSE)
#' @param envir environment in which to evaluate \code{cmd} (default: \code{parent.frame()})
#'
#' @return Invisibly returns \code{NULL}; evaluates \code{cmd} for its side effects.
#' @export
#' 
#' @examples
#' out_path <- file.path(tempdir(), "eval-cmd-example.txt")
#' eval_cmd(
#'   "writeLines('hello', out_path)",
#'   out_paths = out_path,
#'   overwrite = TRUE
#' )
eval_cmd <- function(cmd, out_paths, overwrite = FALSE, print = FALSE, envir = parent.frame()) {
  out_paths <- unlist(out_paths)
  existing <- out_paths[file.exists(out_paths)]
  cat(paste0('\n[CMD]\t', cmd))
  if (isTRUE(print)) {
    cat(paste0('\n[WARN]\tprinting command only'))
    return(invisible())
  } else if (length(existing) > 0L && isTRUE(overwrite)) {
    cat(paste0('\n[WARN]\toverwriting, file already exists and overwrite set to TRUE'))
    for (i in seq_along(out_paths)) {
      i0 <- sprintf("%02d", i)
      if (file.exists(out_paths[i])) {
        cat(paste0('\n\t\t', i0, ': ', out_paths[i]))
      } else {
        cat(paste0('\n\t\t', i0, ': ', out_paths[i], ' [missing]'))
      }
    }
    file.remove(existing)
  } else if (length(existing) > 0L && !isTRUE(overwrite)) {
    cat(paste0('\n[WARN]\tskipping, file already exists and overwrite set to FALSE'))
    for (i in seq_along(out_paths)) {
      i0 <- sprintf("%02d", i)
      if (file.exists(out_paths[i])) {
        cat(paste0('\n\t\t', i0, ': ', out_paths[i]))
      } else {
        cat(paste0('\n\t\t', i0, ': ', out_paths[i], ' [missing]'))
      }
    }
    return(invisible())
  }
  eval(parse(text = cmd), envir = envir)
  if (any(!file.exists(out_paths))) {
    cat(paste0('\n[ERROR]\tmissing output file(s)'))
    for (i in seq_along(out_paths)) {
      i0 <- sprintf("%02d", i)
      if (file.exists(out_paths[i])) {
        cat(paste0('\n\t\t', i0, ': ', out_paths[i]))
      } else {
        cat(paste0('\n\t\t', i0, ': ', out_paths[i], ' [missing]'))
      }
    }
  }
  return(invisible())
}
