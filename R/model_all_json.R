model_all_json_list <- function(x_path, y_path, model_path, out_path) {
  n_pad <- 3
  stop_if_dne(x_path)
  x <- utils::read.csv(x_path)

  stop_if_dne(y_path)
  y <- utils::read.csv(y_path)

  stop_if_dne(model_path)
  models <- jsonlite::read_json(model_path)

  mkdir_if_dne(out_path)
  saved_paths <- character(length(models))
  for (i in seq_along(models)) {
    models[[i]]$args$x <- x
    models[[i]]$args$y <- y
    fn <- getExportedValue(models[[i]]$pkg, models[[i]]$fun)
    model <- do.call(fn, models[[i]]$args)
    i_pad <- stringr::str_pad(i, width = n_pad, side = "left", pad = "0")
    model_file <- file.path(out_path, paste0("model-", i_pad, ".rds"))
    saveRDS(model, file = model_file)
    saved_paths[i] <- model_file
  }

  invisible(saved_paths)
}
