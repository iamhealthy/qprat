# Cell detections (e.g., exported by QuPath)

Cell detections (e.g., exported by QuPath)

## Usage

``` r
cell_detections
```

## Format

A data frame.

## Source

Pseudo-data generated using R code.

- Image:

  Image name, a factor (fct) column

- `Cell: PD1: Median`:

  Median pixel value of cellular PD1

## Examples

``` r
dplyr::glimpse(cell_detections)
#> Rows: 13,000
#> Columns: 2
#> $ Image               <fct> img1, img1, img1, img1, img1, img1, img1, img1, im…
#> $ `Cell: PD1: Median` <dbl> 3.048657, 3.455634, 5.729833, 4.722418, 3.343716, …
```
