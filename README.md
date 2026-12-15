
# nucleiRF

**Breast tumour classification from cell nuclear morphology**

Use the BIO215 random forest to classify a breast fine needle aspirate
as benign (`B`) or malignant (`M`). The package contains the same 500
trees, 30 feature names and decision threshold as the companion Shiny
app. All predictions run locally in R. This teaching model has no
clinical validation.

## Install from GitHub

Use R 4.0 or later. The only dependency beyond the standard R
installation is `randomForest`, which `remotes` installs as needed.

``` r
if (!requireNamespace("remotes", quietly = TRUE)) {
  install.packages("remotes")
}
remotes::install_github("2431492829lmh-arch/nucleiRF", upgrade = "never")
```

## Try two samples

``` r
library(nucleiRF)
samples <- breast_example()
samples[, c("radius_mean", "texture_mean", "area_worst")]
#>   radius_mean texture_mean area_worst
#> 1      19.170        24.80     1332.0
#> 2       9.504        12.44      314.9
predict_breast(samples)
#> [1] "M" "B"
```

`predict_breast()` returns one character label per row, in the same
order as the input. The first example is classified as malignant and the
second as benign. To inspect the underlying votes, use the following
call.

``` r
score_breast(samples)
#>   Predicted Malignant_Probability
#> 1         M                 0.938
#> 2         B                 0.002
```

The Shiny export calls the vote fraction `Malignant_Probability`. A
value of 0.938 means that 469 of 500 trees voted for `M`. The model
assigns `M` at 250 votes or more. These vote fractions are uncalibrated
and should not be used to estimate individual disease risk.

## Classify a CSV file

Start with the [two-row CSV template](inst/extdata/Example_Input.csv).
Keep one sample per row and the original measurement scale.

``` r
measurements <- read.csv("my_samples.csv", check.names = FALSE)
measurements$Predicted <- predict_breast(measurements)
write.csv(measurements, "classified_samples.csv", row.names = FALSE)
```

Each row needs ten measurements for each of three summaries. Run
`breast_features()` for the exact column names.

| Suffix   | Summary                          |
|:---------|:---------------------------------|
| `_mean`  | Mean across nuclei               |
| `_se`    | Standard error                   |
| `_worst` | Mean of the three largest values |

The measurements are radius, texture, perimeter, area, smoothness,
compactness, concavity, concave points, symmetry and fractal dimension.
Columns can be reordered. The package accepts both `concave points_mean`
and `concave.points_mean` and ignores extra fields such as `id` and
`diagnosis`. Missing columns, duplicate names after normalisation,
non-numeric values, missing values and infinite values produce an error.

## Model performance

The fitted random forest uses seven candidate features per split. The
training set contained 456 samples and the held-out set contained 113.
On that split, the model classified 111 samples correctly. The positive
class is malignant.

| Recorded class | Predicted benign | Predicted malignant |
|:---------------|-----------------:|--------------------:|
| Benign         |               69 |                   2 |
| Malignant      |                0 |                  42 |

| Test metric         |  Value |
|:--------------------|-------:|
| Accuracy            | 0.9823 |
| Precision           | 0.9545 |
| Recall              | 1.0000 |
| Specificity         | 0.9718 |
| F1-score            | 0.9767 |
| False Positive Rate | 0.0282 |
| False Negative Rate | 0.0000 |
| Balanced Accuracy   | 0.9859 |
| MCC                 | 0.9631 |
| AUROC               | 0.9987 |
| AUPRC               | 0.9978 |

These [metrics](inst/extdata/Complete_Model_Performance.csv) come from
the BIO215 modelling team’s test split. All 42 malignant samples were
detected on this split. A larger independent cohort would be needed to
assess how well this result generalises.

## Verification

Run `?predict_breast` for the function reference and compare the example
with the [expected output](inst/extdata/Expected_Output.csv). To check
the installed package against the original Shiny source, run the
optional script from a checkout of this repository. Replace the last
argument with the folder containing `app.R` and `Predict.R`.

``` sh
Rscript tools/check-shiny.R path/to/BIO215_Shiny
```

This compares both predicted labels and vote fractions on all 569 rows.
Only the held-out 113 rows are used for the confusion matrix.

## Authors

| Author       | Contribution                           |
|:-------------|:---------------------------------------|
| Ziyi Qiu     | Random forest modelling and evaluation |
| Qianyun Zheng | Shiny application                      |
| Muhan Li     | R package development and maintenance  |

## Data and licence

[Wisconsin Diagnostic Breast Cancer](https://doi.org/10.24432/C5DW2B),
UCI Machine Learning Repository, distributed through
[Kaggle](https://www.kaggle.com/datasets/uciml/breast-cancer-wisconsin-data).
The package includes two example rows with identifiers and diagnoses
removed. See the [data notice](inst/NOTICE) for attribution and CC
BY-NC-SA 4.0 terms. The R interface is available under the [MIT
licence](LICENSE.md).
