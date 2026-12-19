#' @title initialize_parallel_computing
#' @description initialize parallel computing for different types of parallel computing
#' @param save number of cores to save/exclude from parallel computing (default: 1)
#'
#' @return Invisibly returns the created \code{parallel} cluster object (stop with \code{parallel::stopCluster()}).
#' @export
#' @import doParallel foreach future
initialize_parallel_computing <- function(save = 1) {
  n_workers <- max(1L, as.integer(future::availableCores()) - as.integer(save))
  cl <- parallel::makeCluster(n_workers)
  doParallel::registerDoParallel(cl)
  future::plan(future::multisession, workers = n_workers)
  invisible(cl)
}
