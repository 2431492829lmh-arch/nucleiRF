#' Classify breast tumours from nuclear measurements
#'
#' `predict_breast()` returns one class per row. `score_breast()` also
#' returns the fraction of the 500 trees voting for malignancy. Both
#' use the fitted BIO215 forest and the threshold bundled with the Shiny app.
#'
#' @param newdata A non-empty data frame with one row per sample and the 30
#'   numeric columns listed by [breast_features()]. Use the original scale.
#'   Each measurement must be finite. Column order is arbitrary. Extra
#'   columns, including `id` and `diagnosis`, are ignored. Names must be
#'   unique after [make.names()] converts spaces to periods.
#'
#' @details Samples with at least 250 of 500 votes for malignancy are
#'   classified as `"M"`, including exact ties. Scores are uncalibrated
#'   vote fractions. Use for coursework only.
#'
#' @return `predict_breast()` returns a character vector in input row order
#'   containing `"B"` (benign) or `"M"` (malignant). `score_breast()` returns
#'   a data frame in the same order with character column `Predicted` and
#'   numeric column `Malignant_Probability` ranging from 0 to 1.
#'   The column name matches the Shiny CSV export.
#'
#' @examples
#' x <- breast_example()
#' predict_breast(x)
#' predict_breast(x[1, , drop = FALSE])
#' score_breast(x)
#' @export
predict_breast <- function(newdata) {
  score_breast(newdata)$Predicted
}

#' @rdname predict_breast
#' @importFrom randomForest randomForest
#' @export
score_breast <- function(newdata) {
  x <- prepare_features(newdata)
  model <- model_asset("Final_RF_Model.rds")
  threshold <- model_asset("Classification_Threshold.rds")
  votes <- stats::predict(model, newdata = x, type = "prob")[, "M"]
  votes <- as.numeric(votes)
  data.frame(
    Predicted = ifelse(votes >= threshold, "M", "B"),
    Malignant_Probability = votes,
    stringsAsFactors = FALSE
  )
}

model_asset <- function(filename) {
  readRDS(system.file("models", filename, package = "nucleiRF", mustWork = TRUE))
}

prepare_features <- function(newdata) {
  if (!is.data.frame(newdata) || nrow(newdata) == 0L) {
    stop("Supply a non-empty data frame.", call. = FALSE)
  }
  headers <- make.names(names(newdata), unique = FALSE)
  if (anyDuplicated(headers)) {
    duplicate <- unique(headers[duplicated(headers)])
    stop("Duplicate input columns: ", paste(duplicate, collapse = ", "), call. = FALSE)
  }
  features <- breast_features()
  missing <- setdiff(features, headers)
  if (length(missing)) {
    stop("Missing features: ", paste(missing, collapse = ", "), call. = FALSE)
  }
  x <- as.data.frame(newdata)[, match(features, headers), drop = FALSE]
  names(x) <- features
  valid <- vapply(x, function(column) {
    is.numeric(column) && is.null(dim(column)) && all(is.finite(column))
  }, logical(1))
  if (!all(valid)) {
    stop("Expected finite numeric values in: ",
         paste(features[!valid], collapse = ", "), call. = FALSE)
  }
  x
}
