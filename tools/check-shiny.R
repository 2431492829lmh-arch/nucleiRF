# Run after installing nucleiRF. Supply the folder containing app.R as an argument.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L) stop("Usage: Rscript tools/check-shiny.R path/to/BIO215_Shiny")
app <- normalizePath(args[[1]], mustWork = TRUE)
assets <- c("Final_RF_Model.rds", "Final_Features.rds", "Classification_Threshold.rds")
pkg_files <- system.file("models", assets, package = "nucleiRF", mustWork = TRUE)
app_files <- file.path(app, "models", assets)
stopifnot(length(pkg_files) == 3L,
          identical(unname(tools::md5sum(pkg_files)), unname(tools::md5sum(app_files))))
ref <- new.env()
sys.source(file.path(app, "Predict.R"), envir = ref)
raw <- read.csv(file.path(app, "data.csv"), check.names = FALSE)
out <- nucleiRF::score_breast(raw)
stopifnot(identical(out, ref$score_breast(raw, model_dir = file.path(app, "models"))),
          identical(nucleiRF::predict_breast(raw), out$Predicted),
          identical(nucleiRF::score_breast(nucleiRF::breast_example()),
                    read.csv(file.path(app, "Expected_Output.csv"))))
cat(sprintf("All %d rows match the Shiny prediction script exactly.\n", nrow(raw)))

# Recover the held-out rows only for this archived fit and original row order.
fit <- readRDS(app_files[1])
train <- as.integer(names(fit$y))
stopifnot(nrow(raw) == 569L, length(train) == 456L, !anyDuplicated(train),
          all(train %in% seq_len(nrow(raw))),
          all(as.character(fit$y) == raw$diagnosis[train]))
test <- raw[-train, , drop = FALSE]
names(test) <- make.names(names(test))
stopifnot(isTRUE(all.equal(test[c(1, 5), nucleiRF::breast_features()],
                           nucleiRF::breast_example(), check.attributes = FALSE)))
predicted <- out$Predicted[-train]
counts <- table(Recorded = test$diagnosis, Predicted = predicted)
print(counts)
stopifnot(identical(as.integer(counts), c(69L, 0L, 2L, 42L)))
cat(sprintf("Held-out accuracy: %d/%d.\n", sum(diag(counts)), sum(counts)))
