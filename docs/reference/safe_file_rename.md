# safe_file_rename

safe_file_rename

## Usage

``` r
safe_file_rename(
  df,
  in_var = "in_path",
  out_var = "out_path",
  overwrite = FALSE,
  print = FALSE
)
```

## Arguments

- df:

  data.frame of files to rename with at least two columns with the names
  specificed in in_var and out_var

- in_var:

  column name for input files to be renamed (default: in_path)

- out_var:

  column name for renamed files (default: out_path)

- overwrite:

  flag to overwrite output file if exists (default: FALSE)

- print:

  flag to print only - dry run (default: FALSE)
