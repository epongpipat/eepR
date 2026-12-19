#' @title model_categorical_all
#' @concept model_uber
#' @family categorical model wrappers
#' @param x features used in prediction
#' @param y outcome to predict
#' @param alpha_list vector of alpha values passed to \code{model_categorical_elastic_net()}
#'
#' @return A tibble with model names and fitted categorical models.
#' @export
#' @import tibble
#' @examples
#' \dontrun{
#' x <- iris[, c("Sepal.Length", "Sepal.Width", "Petal.Length", "Petal.Width")]
#' y <- iris$Species
#' model_categorical_all(x, y, alpha_list = c(0.25, 0.5, 0.75))
#' }
model_categorical_all <- function(x, y, alpha_list = seq(0.1, 0.9, 0.1)) {
  tribble(~model_name, ~model,
          "glm", model_categorical_glm(x, y),
          "ridge", model_categorical_ridge(x, y),
          "lasso", model_categorical_lasso(x, y),
          "elastic_net", model_categorical_elastic_net(x, y, alpha_list = alpha_list),
          "svm", model_categorical_svm(x, y))
}
