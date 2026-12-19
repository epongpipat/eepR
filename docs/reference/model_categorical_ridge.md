# model_categorical_ridge

model_categorical_ridge

## Usage

``` r
model_categorical_ridge(x, y)
```

## Arguments

- x:

  features/predictors used in prediction of outcome

- y:

  categorical outcome to predict

## Value

Fitted ridge regression model from `glmnet`.

## See also

Other categorical model wrappers:
[`model_categorical_all()`](https://ekarinpongpipat.com/eepR/reference/model_categorical_all.md),
[`model_categorical_elastic_net()`](https://ekarinpongpipat.com/eepR/reference/model_categorical_elastic_net.md),
[`model_categorical_glm()`](https://ekarinpongpipat.com/eepR/reference/model_categorical_glm.md),
[`model_categorical_lasso()`](https://ekarinpongpipat.com/eepR/reference/model_categorical_lasso.md),
[`model_categorical_svm()`](https://ekarinpongpipat.com/eepR/reference/model_categorical_svm.md)

## Examples

``` r
x <- iris[, c("Sepal.Length", "Sepal.Width", "Petal.Length", "Petal.Width")]
y <- iris$Species
model_categorical_ridge(x, y)
#> 
#> Call:  glmnet(x = x, y = y, family = family, alpha = 0) 
#> 
#>     Df  %Dev Lambda
#> 1    4  0.00 435.00
#> 2    4  0.22 396.40
#> 3    4  0.24 361.10
#> 4    4  0.27 329.10
#> 5    4  0.29 299.80
#> 6    4  0.32 273.20
#> 7    4  0.35 248.90
#> 8    4  0.38 226.80
#> 9    4  0.42 206.70
#> 10   4  0.46 188.30
#> 11   4  0.51 171.60
#> 12   4  0.56 156.30
#> 13   4  0.61 142.40
#> 14   4  0.67 129.80
#> 15   4  0.73 118.30
#> 16   4  0.80 107.80
#> 17   4  0.88  98.18
#> 18   4  0.97  89.46
#> 19   4  1.06  81.51
#> 20   4  1.16  74.27
#> 21   4  1.27  67.67
#> 22   4  1.39  61.66
#> 23   4  1.52  56.18
#> 24   4  1.67  51.19
#> 25   4  1.82  46.64
#> 26   4  2.00  42.50
#> 27   4  2.18  38.72
#> 28   4  2.39  35.28
#> 29   4  2.61  32.15
#> 30   4  2.86  29.29
#> 31   4  3.12  26.69
#> 32   4  3.41  24.32
#> 33   4  3.72  22.16
#> 34   4  4.06  20.19
#> 35   4  4.43  18.40
#> 36   4  4.82  16.76
#> 37   4  5.25  15.27
#> 38   4  5.72  13.92
#> 39   4  6.22  12.68
#> 40   4  6.76  11.55
#> 41   4  7.34  10.53
#> 42   4  7.96   9.59
#> 43   4  8.62   8.74
#> 44   4  9.34   7.96
#> 45   4 10.10   7.26
#> 46   4 10.90   6.61
#> 47   4 11.76   6.02
#> 48   4 12.67   5.49
#> 49   4 13.62   5.00
#> 50   4 14.63   4.56
#> 51   4 15.69   4.15
#> 52   4 16.79   3.78
#> 53   4 17.94   3.45
#> 54   4 19.14   3.14
#> 55   4 20.38   2.86
#> 56   4 21.66   2.61
#> 57   4 22.97   2.38
#> 58   4 24.32   2.16
#> 59   4 25.69   1.97
#> 60   4 27.09   1.80
#> 61   4 28.52   1.64
#> 62   4 29.95   1.49
#> 63   4 31.40   1.36
#> 64   4 32.85   1.24
#> 65   4 34.31   1.13
#> 66   4 35.77   1.03
#> 67   4 37.22   0.94
#> 68   4 38.66   0.85
#> 69   4 40.08   0.78
#> 70   4 41.50   0.71
#> 71   4 42.89   0.65
#> 72   4 44.27   0.59
#> 73   4 45.62   0.54
#> 74   4 46.95   0.49
#> 75   4 48.25   0.45
#> 76   4 49.53   0.41
#> 77   4 50.78   0.37
#> 78   4 52.00   0.34
#> 79   4 53.20   0.31
#> 80   4 54.37   0.28
#> 81   4 55.52   0.25
#> 82   4 56.64   0.23
#> 83   4 57.74   0.21
#> 84   4 58.82   0.19
#> 85   4 59.87   0.18
#> 86   4 60.92   0.16
#> 87   4 61.94   0.15
#> 88   4 62.95   0.13
#> 89   4 63.95   0.12
#> 90   4 64.95   0.11
#> 91   4 65.93   0.10
#> 92   4 66.90   0.09
#> 93   4 67.87   0.08
#> 94   4 68.83   0.08
#> 95   4 69.79   0.07
#> 96   4 70.74   0.06
#> 97   4 71.68   0.06
#> 98   4 72.61   0.05
#> 99   4 73.54   0.05
#> 100  4 74.45   0.04
```
