#' Get the required columns and two example samples
#'
#' Obtain the input schema or load the same two samples as the companion
#' Shiny app. The measurements summarise cell nuclei from digitised breast
#' fine needle aspirates in the Wisconsin Diagnostic Breast Cancer dataset.
#'
#' @details The ten measurements are radius, texture, perimeter, area,
#'   smoothness, compactness, concavity, concave points, symmetry and fractal
#'   dimension. Each is summarised by its mean (`_mean`), standard error
#'   (`_se`) and mean of the three largest values (`_worst`).
#'   The Kaggle spelling `concave points_mean`, for example, maps to
#'   `concave.points_mean`. See [predict_breast()] for the prediction rules.
#'
#' @return `breast_features()` returns a character vector of 30 names in
#'   model order. `breast_example()` returns a data frame with two rows and
#'   those 30 numeric columns. Its expected classes are `"M"` and `"B"`.
#' @source [Wisconsin Diagnostic Breast Cancer data on Kaggle](https://www.kaggle.com/datasets/uciml/breast-cancer-wisconsin-data).
#' @examples
#' breast_features()
#' x <- breast_example()
#' x[, c("radius_mean", "texture_mean", "area_worst")]
#' predict_breast(x)
#' @export
breast_features <- function() {
  model_asset("Final_Features.rds")
}

#' @rdname breast_features
#' @export
breast_example <- function() {
  path <- system.file("extdata", "Example_Input.csv", package = "nucleiRF",
                      mustWork = TRUE)
  utils::read.csv(path, check.names = FALSE)
}
