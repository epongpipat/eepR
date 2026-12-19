#' @title model_continuous_elastic_net
#' @concept model_continuous
#' @family continuous model wrappers
#' @param data data to be analyzed
#' @param y name/string of outcome to be predicted that is within the data
#' @param alpha_list vector of alpha to cross-validate (default: seq(0.1, 0.9, 0.1))
#' @return elastic net results
#' @export
#' @import dplyr
#' @importFrom furrr future_map furrr_options
#' @importFrom future plan
#' @importFrom future availableCores
#' @importFrom glmnet cv.glmnet
#' @importFrom glmnet glmnet
#' @importFrom tibble tibble
#' @importFrom tidyr unnest
#' @examples
#' \dontrun{
#' data <- data.frame(y = mtcars$mpg, wt = mtcars$wt, hp = mtcars$hp)
#' model_continuous_elastic_net(data, "y", alpha_list = c(0.25, 0.5, 0.75))
#' }
model_continuous_elastic_net <- function(data, y, alpha_list = seq(0.1, 0.9, 0.1)) {

  n_workers <- max(1L, as.integer(future::availableCores()) - 1L)
  old_plan <- future::plan(future::multisession, workers = n_workers)
  on.exit(future::plan(old_plan), add = TRUE)

  x <- data |> dplyr::select(-dplyr::all_of(y)) |> as.matrix()
  y_vec <- data |> dplyr::select(dplyr::all_of(y)) |> as.matrix()
  a <- alpha_list

  nfolds <- 10L
  foldid <- sample(rep(seq_len(nfolds), length.out = nrow(x)))

  # perform cv.glmnet for each alpha using shared folds
  func_cv <- function(alpha_val) {
    cv_fit <- glmnet::cv.glmnet(x, y_vec, nfolds = nfolds, foldid = foldid, parallel = FALSE, alpha = alpha_val)
    idx <- which(cv_fit$lambda == cv_fit$lambda.1se)[1]
    tibble::tibble(cvm = cv_fit$cvm[idx], lambda.1se = cv_fit$lambda.1se, alpha = alpha_val, cv_fit = list(cv_fit))
  }

  df_model <- tibble::tibble(a = a) |>
    dplyr::mutate(cv_model = furrr::future_map(a, func_cv, .options = furrr::furrr_options(seed = TRUE))) |>
    tidyr::unnest(cols = cv_model)

  # obtain the lowest cvm (mean cross-validated error) breaking ties deterministically
  cv_elastic_net <- dplyr::slice_min(df_model, order_by = cvm, n = 1, with_ties = FALSE)

  best_fit <- cv_elastic_net$cv_fit[[1]]
  model <- best_fit$glmnet.fit
  model$lambda.1se <- cv_elastic_net$lambda.1se
  model$alpha <- cv_elastic_net$alpha
  model$cv <- dplyr::select(df_model, -cv_fit)
  return(model)
}
