library(nucleiRF)

x <- breast_example()
expected <- read.csv(system.file("extdata", "Expected_Output.csv",
                                package = "nucleiRF", mustWork = TRUE),
                     stringsAsFactors = FALSE)
stopifnot(
  identical(dim(x), c(2L, 30L)),
  identical(names(x), breast_features()),
  identical(predict_breast(x), c("M", "B")),
  identical(score_breast(x), expected),
  identical(predict_breast(x[1, , drop = FALSE]), "M"),
  identical(predict_breast(x[c(2, 1, 2), ]), c("B", "M", "B")),
  identical(score_breast(x[rev(names(x))]), expected)
)

raw <- x
names(raw) <- sub("concave.points", "concave points", names(raw), fixed = TRUE)
raw$id <- c("example1", "example2")
raw$diagnosis <- c("B", "M")
stopifnot(identical(score_breast(raw), expected))

expect_error <- function(input, fragment) {
  msg <- tryCatch({ predict_breast(input); NULL }, error = conditionMessage)
  stopifnot(is.character(msg), grepl(fragment, msg, fixed = TRUE))
}
expect_error(as.matrix(x), "data frame")
expect_error(x[0, ], "non-empty")
expect_error(x[, -1], "radius_mean")
raw$concave.points_mean <- raw[["concave points_mean"]]
expect_error(raw, "Duplicate input columns")
for (bad in list(NA_real_, Inf, -Inf, NaN, "19.17", factor("19.17"), FALSE)) {
  invalid <- x
  invalid$radius_mean <- bad
  expect_error(invalid, "radius_mean")
}
