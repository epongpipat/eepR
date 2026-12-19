#' @title model_categorical_lasso
#' @concept model_categorical
#' @family categorical model wrappers
#' @param y categorical outcome to predict
#' @param x features/predictors used in prediction of outcome
#'
#' @return lasso results
#' @export
#' @import glmnet dplyr
#' @importFrom glmnet cv.glmnet
#' @importFrom glmnet glmnet
#' @examples
#' x <- iris[, c("Sepal.Length", "Sepal.Width", "Petal.Length", "Petal.Width")]
#' y <- iris$Species
#' model_categorical_lasso(x, y)
model_categorical_lasso <- function(x, y) {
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
  cv <- cv.glmnet(x, y, family = family, alpha = 1)
  model <- cv$glmnet.fit
  model$lambda.min <- cv$lambda.min
  model$cv <- cv
  return(model)
}
