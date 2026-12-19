# model_continuous_lasso

model_continuous_lasso

## Usage

``` r
model_continuous_lasso(data, y)
```

## Arguments

- data:

  data to be analyzed

- y:

  name/string of outcome to be predicted that is within the data

## Value

lasso results

## See also

Other continuous model wrappers:
[`model_continuous_elastic_net()`](https://ekarinpongpipat.com/eepR/reference/model_continuous_elastic_net.md),
[`model_continuous_ridge()`](https://ekarinpongpipat.com/eepR/reference/model_continuous_ridge.md),
[`model_continuous_svm_linear()`](https://ekarinpongpipat.com/eepR/reference/model_continuous_svm_linear.md)

## Examples

``` r
data <- data.frame(y = mtcars$mpg, wt = mtcars$wt, hp = mtcars$hp)
model_continuous_lasso(data, "y")
#> 
#> Call:  glmnet(x = x, y = y_vec, alpha = 1) 
#> 
#>    Df  %Dev Lambda
#> 1   0  0.00 5.1470
#> 2   1 12.78 4.6900
#> 3   1 23.39 4.2730
#> 4   1 32.20 3.8940
#> 5   2 39.56 3.5480
#> 6   2 46.88 3.2320
#> 7   2 52.96 2.9450
#> 8   2 58.00 2.6840
#> 9   2 62.19 2.4450
#> 10  2 65.67 2.2280
#> 11  2 68.56 2.0300
#> 12  2 70.96 1.8500
#> 13  2 72.95 1.6850
#> 14  2 74.60 1.5360
#> 15  2 75.97 1.3990
#> 16  2 77.11 1.2750
#> 17  2 78.06 1.1620
#> 18  2 78.84 1.0580
#> 19  2 79.49 0.9645
#> 20  2 80.03 0.8788
#> 21  2 80.48 0.8007
#> 22  2 80.86 0.7296
#> 23  2 81.16 0.6648
#> 24  2 81.42 0.6057
#> 25  2 81.64 0.5519
#> 26  2 81.81 0.5029
#> 27  2 81.96 0.4582
#> 28  2 82.08 0.4175
#> 29  2 82.18 0.3804
#> 30  2 82.27 0.3466
#> 31  2 82.34 0.3158
#> 32  2 82.40 0.2878
#> 33  2 82.44 0.2622
#> 34  2 82.48 0.2389
#> 35  2 82.52 0.2177
#> 36  2 82.54 0.1983
#> 37  2 82.57 0.1807
#> 38  2 82.59 0.1647
#> 39  2 82.60 0.1500
#> 40  2 82.61 0.1367
#> 41  2 82.63 0.1246
#> 42  2 82.63 0.1135
#> 43  2 82.64 0.1034
#> 44  2 82.65 0.0942
#> 45  2 82.65 0.0859
#> 46  2 82.66 0.0782
#> 47  2 82.66 0.0713
#> 48  2 82.66 0.0649
#> 49  2 82.67 0.0592
#> 50  2 82.67 0.0539
#> 51  2 82.67 0.0491
#> 52  2 82.67 0.0448
#> 53  2 82.67 0.0408
#> 54  2 82.67 0.0372
#> 55  2 82.67 0.0339
```
