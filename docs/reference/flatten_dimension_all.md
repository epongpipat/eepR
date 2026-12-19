# flatten_dimension_all

flatten_dimension_all

## Usage

``` r
flatten_dimension_all(data)
```

## Arguments

- data:

  multi-dimensional data to completely flattened/reduced to a single
  dimension

## Value

data that is flattened to a single dimension

## See also

Other dimension flattening helpers:
[`flatten_dimension()`](https://ekarinpongpipat.com/eepR/reference/flatten_dimension.md)

## Examples

``` r
x <- array(1:24, dim = c(2, 3, 4))
flatten_dimension_all(x)
#> # A tibble: 24 × 4
#>        k     j     i  data
#>    <int> <int> <int> <int>
#>  1     1     1     1     1
#>  2     1     1     2     2
#>  3     1     2     1     3
#>  4     1     2     2     4
#>  5     1     3     1     5
#>  6     1     3     2     6
#>  7     2     1     1     7
#>  8     2     1     2     8
#>  9     2     2     1     9
#> 10     2     2     2    10
#> # ℹ 14 more rows
```
