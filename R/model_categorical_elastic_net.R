#' @title model_categorical_elastic_net
#' @concept model_categorical
#' @family categorical model wrappers
#' @param y categorical outcome to predict
#' @param x features/predictors used in prediction of outcome
#' @param alpha_list vector of alpha values to cross-validate
#'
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
#' x <- iris[, c("Sepal.Length", "Sepal.Width", "Petal.Length", "Petal.Width")]
#' y <- iris$Species
#' model_categorical_elastic_net(x, y, alpha_list = c(0.25, 0.5, 0.75))
#' }
model_categorical_elastic_net <- function(x, y, alpha_list = seq(0.1, 0.9, 0.1)) {
  x <- as.matrix(x)
  y <- droplevels(as.factor(y))
  n_y <- nlevels(y)

  if (n_y == 2L) {
    family <- "binomial"
  } else if (n_y > 2L) {
    family <- "multinomial"
  } else {
    stop("number of classes of y must be at least 2")
  }

  n_workers <- max(1L, as.integer(future::availableCores()) - 1L)
  old_plan <- future::plan(future::multisession, workers = n_workers)
  on.exit(future::plan(old_plan), add = TRUE)

  nfolds <- 10L
  foldid <- sample(rep(seq_len(nfolds), length.out = nrow(x)))

  func_cv <- function(a) {
    cv_fit <- glmnet::cv.glmnet(x, y, family = family, nfolds = nfolds, foldid = foldid, parallel = FALSE, alpha = a)
    idx <- which(cv_fit$lambda == cv_fit$lambda.1se)[1]
    tibble::tibble(cvm = cv_fit$cvm[idx], lambda.1se = cv_fit$lambda.1se, alpha = a, cv_fit = list(cv_fit))
  }

  df_cv <- tibble::tibble(a = alpha_list) |>
    dplyr::mutate(cv_model = furrr::future_map(a, func_cv, .options = furrr::furrr_options(seed = TRUE))) |>
    tidyr::unnest(cols = cv_model) |>
    dplyr::select(-a)

  best_cv <- dplyr::slice_min(df_cv, order_by = cvm, n = 1, with_ties = FALSE)
  best_fit <- best_cv$cv_fit[[1]]
  model <- best_fit$glmnet.fit
  model$lambda.1se <- best_cv$lambda.1se
  model$alpha <- best_cv$alpha
  model$cv <- dplyr::select(df_cv, -cv_fit)
  return(model)

}
