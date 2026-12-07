# Print a `pft_result`

Prints each patient row of a
[`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md)
result as a compact clinical-style block: demographics, a per-measure
table (predicted, measured, z-score, severity), and the interpretation
(pattern, PRISm, bronchodilator response). Like a tibble, only the first
`n` rows are printed, so printing a large cohort is quick.

## Usage

``` r
# S3 method for class 'pft_result'
print(x, n = 10, ...)
```

## Arguments

- x:

  A `pft_result`, as returned by
  [`pft_interpret()`](https://overdodactyl.github.io/pft/reference/pft_interpret.md).

- n:

  Maximum number of rows to print. Defaults to 10. Use `n = Inf` to
  print every row.

- ...:

  Passed on to the default tibble print method when `x` no longer has
  any reference-value columns.

## Value

`x`, invisibly.

## Examples

``` r
cohort <- data.frame(
  sex = rep(c("M", "F"), 10), age = 40 + 1:20, height = 170,
  fev1_measured = 2.8, fvc_measured = 3.6
)
res <- pft_interpret(cohort)
res                 # first 10 rows
#> <pft_result> showing 10 of 20 rows
#> 
#> --- Row 1 ---
#> Patient: 41 yo, M, 170 cm 
#> 
#>  Measure         Pred   Measured Z     Severity
#>  FEV1 (2022)      3.55   2.8     -1.48 normal  
#>  FVC (2022)       4.32   3.6     -1.19 normal  
#>  FEV1/FVC (2022)  0.818 -        -     -       
#>  FRC              2.95  -        -     -       
#>  TLC              6.47  -        -     -       
#>  RV               1.47  -        -     -       
#>  RV/TLC           22.5  -        -     -       
#>  ERV              1.35  -        -     -       
#>  IC               3.51  -        -     -       
#>  VC               5.01  -        -     -       
#>  DLCO             28.3  -        -     -       
#>  KCO (tr)         4.77  -        -     -       
#>  VA               5.98  -        -     -       
#> 
#> --- Row 2 ---
#> Patient: 42 yo, F, 170 cm 
#> 
#>  Measure         Pred   Measured Z      Severity
#>  FEV1 (2022)      3.14   2.8     -0.731 normal  
#>  FVC (2022)       3.83   3.6     -0.401 normal  
#>  FEV1/FVC (2022)  0.819 -        -      -       
#>  FRC              2.96  -        -      -       
#>  TLC              5.78  -        -      -       
#>  RV               1.47  -        -      -       
#>  RV/TLC           25.3  -        -      -       
#>  ERV              1.36  -        -      -       
#>  IC               2.83  -        -      -       
#>  VC               4.29  -        -      -       
#>  DLCO             22.9  -        -      -       
#>  KCO (tr)         4.29  -        -      -       
#>  VA               5.37  -        -      -       
#> 
#> --- Row 3 ---
#> Patient: 43 yo, M, 170 cm 
#> 
#>  Measure         Pred   Measured Z     Severity
#>  FEV1 (2022)      3.5    2.8     -1.4  normal  
#>  FVC (2022)       4.28   3.6     -1.12 normal  
#>  FEV1/FVC (2022)  0.814 -        -     -       
#>  FRC              2.96  -        -     -       
#>  TLC              6.48  -        -     -       
#>  RV               1.5   -        -     -       
#>  RV/TLC            23   -        -     -       
#>  ERV              1.33  -        -     -       
#>  IC               3.51  -        -     -       
#>  VC               4.98  -        -     -       
#>  DLCO              28   -        -     -       
#>  KCO (tr)         4.71  -        -     -       
#>  VA               5.97  -        -     -       
#> 
#> --- Row 4 ---
#> Patient: 44 yo, F, 170 cm 
#> 
#>  Measure         Pred   Measured Z      Severity
#>  FEV1 (2022)      3.09   2.8     -0.629 normal  
#>  FVC (2022)       3.78   3.6     -0.323 normal  
#>  FEV1/FVC (2022)  0.815 -        -      -       
#>  FRC              2.97  -        -      -       
#>  TLC              5.77  -        -      -       
#>  RV               1.51  -        -      -       
#>  RV/TLC            26   -        -      -       
#>  ERV              1.32  -        -      -       
#>  IC               2.82  -        -      -       
#>  VC               4.25  -        -      -       
#>  DLCO             22.7  -        -      -       
#>  KCO (tr)         4.26  -        -      -       
#>  VA               5.36  -        -      -       
#> 
#> --- Row 5 ---
#> Patient: 45 yo, M, 170 cm 
#> 
#>  Measure         Pred   Measured Z     Severity
#>  FEV1 (2022)      3.46   2.8     -1.31 normal  
#>  FVC (2022)       4.24   3.6     -1.05 normal  
#>  FEV1/FVC (2022)  0.811 -        -     -       
#>  FRC              2.99  -        -     -       
#>  TLC              6.48  -        -     -       
#>  RV               1.55  -        -     -       
#>  RV/TLC           23.6  -        -     -       
#>  ERV              1.3   -        -     -       
#>  IC               3.5   -        -     -       
#>  VC               4.95  -        -     -       
#>  DLCO             27.6  -        -     -       
#>  KCO (tr)         4.66  -        -     -       
#>  VA               5.97  -        -     -       
#> 
#> --- Row 6 ---
#> Patient: 46 yo, F, 170 cm 
#> 
#>  Measure         Pred   Measured Z      Severity
#>  FEV1 (2022)      3.04   2.8     -0.52  normal  
#>  FVC (2022)       3.73   3.6     -0.238 normal  
#>  FEV1/FVC (2022)  0.811 -        -      -       
#>  FRC              2.98  -        -      -       
#>  TLC              5.77  -        -      -       
#>  RV               1.56  -        -      -       
#>  RV/TLC           26.8  -        -      -       
#>  ERV              1.27  -        -      -       
#>  IC               2.81  -        -      -       
#>  VC               4.2   -        -      -       
#>  DLCO             22.6  -        -      -       
#>  KCO (tr)         4.24  -        -      -       
#>  VA               5.34  -        -      -       
#> 
#> --- Row 7 ---
#> Patient: 47 yo, M, 170 cm 
#> 
#>  Measure         Pred   Measured Z      Severity
#>  FEV1 (2022)      3.41   2.8     -1.22  normal  
#>  FVC (2022)       4.19   3.6     -0.981 normal  
#>  FEV1/FVC (2022)  0.807 -        -      -       
#>  FRC              3.01  -        -      -       
#>  TLC              6.49  -        -      -       
#>  RV               1.6   -        -      -       
#>  RV/TLC           24.4  -        -      -       
#>  ERV              1.28  -        -      -       
#>  IC               3.49  -        -      -       
#>  VC               4.91  -        -      -       
#>  DLCO             27.3  -        -      -       
#>  KCO (tr)         4.62  -        -      -       
#>  VA               5.96  -        -      -       
#> 
#> --- Row 8 ---
#> Patient: 48 yo, F, 170 cm 
#> 
#>  Measure         Pred   Measured Z      Severity
#>  FEV1 (2022)      2.99   2.8     -0.406 normal  
#>  FVC (2022)       3.68   3.6     -0.148 normal  
#>  FEV1/FVC (2022)  0.808 -        -      -       
#>  FRC              2.98  -        -      -       
#>  TLC              5.76  -        -      -       
#>  RV               1.61  -        -      -       
#>  RV/TLC           27.6  -        -      -       
#>  ERV              1.23  -        -      -       
#>  IC               2.81  -        -      -       
#>  VC               4.14  -        -      -       
#>  DLCO             22.4  -        -      -       
#>  KCO (tr)         4.22  -        -      -       
#>  VA               5.32  -        -      -       
#> 
#> --- Row 9 ---
#> Patient: 49 yo, M, 170 cm 
#> 
#>  Measure         Pred   Measured Z      Severity
#>  FEV1 (2022)      3.35   2.8     -1.12  normal  
#>  FVC (2022)       4.14   3.6     -0.904 normal  
#>  FEV1/FVC (2022)  0.804 -        -      -       
#>  FRC              3.04  -        -      -       
#>  TLC              6.5   -        -      -       
#>  RV               1.65  -        -      -       
#>  RV/TLC           25.1  -        -      -       
#>  ERV              1.26  -        -      -       
#>  IC               3.48  -        -      -       
#>  VC               4.87  -        -      -       
#>  DLCO              27   -        -      -       
#>  KCO (tr)         4.57  -        -      -       
#>  VA               5.95  -        -      -       
#> 
#> --- Row 10 ---
#> Patient: 50 yo, F, 170 cm 
#> 
#>  Measure         Pred   Measured Z       Severity
#>  FEV1 (2022)      2.93   2.8     -0.287  normal  
#>  FVC (2022)       3.63   3.6     -0.0545 normal  
#>  FEV1/FVC (2022)  0.805 -        -       -       
#>  FRC              2.99  -        -       -       
#>  TLC              5.75  -        -       -       
#>  RV               1.66  -        -       -       
#>  RV/TLC           28.5  -        -       -       
#>  ERV              1.18  -        -       -       
#>  IC               2.8   -        -       -       
#>  VC               4.08  -        -       -       
#>  DLCO             22.2  -        -       -       
#>  KCO (tr)         4.19  -        -       -       
#>  VA               5.3   -        -       -       
#> 
#> # ... with 10 more row(s). Use `print(x, n = Inf)` to print all rows.
#> 
#> Use `as_tibble(x)` or `as.data.frame(x)` for the full output (50 columns).
print(res, n = 2)   # first 2 rows
#> <pft_result> showing 2 of 20 rows
#> 
#> --- Row 1 ---
#> Patient: 41 yo, M, 170 cm 
#> 
#>  Measure         Pred   Measured Z     Severity
#>  FEV1 (2022)      3.55   2.8     -1.48 normal  
#>  FVC (2022)       4.32   3.6     -1.19 normal  
#>  FEV1/FVC (2022)  0.818 -        -     -       
#>  FRC              2.95  -        -     -       
#>  TLC              6.47  -        -     -       
#>  RV               1.47  -        -     -       
#>  RV/TLC           22.5  -        -     -       
#>  ERV              1.35  -        -     -       
#>  IC               3.51  -        -     -       
#>  VC               5.01  -        -     -       
#>  DLCO             28.3  -        -     -       
#>  KCO (tr)         4.77  -        -     -       
#>  VA               5.98  -        -     -       
#> 
#> --- Row 2 ---
#> Patient: 42 yo, F, 170 cm 
#> 
#>  Measure         Pred   Measured Z      Severity
#>  FEV1 (2022)      3.14   2.8     -0.731 normal  
#>  FVC (2022)       3.83   3.6     -0.401 normal  
#>  FEV1/FVC (2022)  0.819 -        -      -       
#>  FRC              2.96  -        -      -       
#>  TLC              5.78  -        -      -       
#>  RV               1.47  -        -      -       
#>  RV/TLC           25.3  -        -      -       
#>  ERV              1.36  -        -      -       
#>  IC               2.83  -        -      -       
#>  VC               4.29  -        -      -       
#>  DLCO             22.9  -        -      -       
#>  KCO (tr)         4.29  -        -      -       
#>  VA               5.37  -        -      -       
#> 
#> # ... with 18 more row(s). Use `print(x, n = Inf)` to print all rows.
#> 
#> Use `as_tibble(x)` or `as.data.frame(x)` for the full output (50 columns).
```
