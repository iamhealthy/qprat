
<!-- README.md is generated from README.Rmd. Please edit that file -->

# qprat <a href="https://iamhealthy.github.io/qprat/"><img src="man/figures/logo.svg" align="right" height="139" alt="tidyplots website" /></a>

<!-- badges: start -->

[![R-CMD-check](https://github.com/iamhealthy/qprat/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/iamhealthy/qprat/actions/workflows/R-CMD-check.yaml)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

The goal of `qprat` is to account for technical inter-image intensity
variations in multiplexed tissue imaging (MTI) and calculate raw
image-specific thresholds that can be used by QuPath for cellular and
pixel classifications.

## Installation

You can install the development version of qprat from
[GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("iamhealthy/qprat")
```

## Example

For a QuPath project, cellular features (e.g., Cell: PD1: Median,
representing the median pixel value of cells in the PD1 channel/marker)
can be
[exported](https://qupath.readthedocs.io/en/stable/docs/tutorials/exporting_measurements.html),
as can pixel values within an annotation (e.g., an annotation depicting
a tissue region) using the integrated
[ImageJ](https://qupath.readthedocs.io/en/stable/docs/advanced/imagej.html#imagej).
These exported files could be read into a single file (e.g., using the
[`purrr::map()`
function](https://r4ds.hadley.nz/iteration.html#reading-multiple-files))
in R.

Suppose the exported files are read into `cell_detections` (a putative
df of `qprat`).

``` r
library(qprat)
library(tidyplots)
#> tidyplots 0.4.0.9000
#> In publications, please cite: https://doi.org/10.1002/imt2.70018

# View cell_detections
# Note that Image column is fct (factor)
cell_detections |> dplyr::slice(c(1:3, 6001:6003))
#> # A tibble: 6 × 2
#>   Image `Cell: PD1: Median`
#>   <fct>               <dbl>
#> 1 img1                 3.05
#> 2 img1                 3.46
#> 3 img1                 5.73
#> 4 img2                 4.57
#> 5 img2                 5.18
#> 6 img2                 8.59
```

View the distributions/histograms of `Cell: PD1: Median` across images.

``` r
bin_width <- 0.2 # tailored
column_name <- "Cell: PD1: Median" # your column of interest

# Plot histograms with full range
p_full <- cell_detections |> 
  tidyplot(x = !!rlang::sym(column_name), color = Image) |> 
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |> 
  adjust_size(width = NA) |> 
  add_title(title = "misaligned left peaks")
p_full
```

<img src="man/figures/README-unnamed-chunk-3-1.png" alt="" style="display: block; margin: auto;" />

The plot `p_full` indicates the presence of technical inter-image
intensity variations.

Then the histograms are aligned based on the hypothesis that the
leftmost peaks represent negative cell populations and should be aligned
(to img1 here) using the function `hist_align_df()`.

``` r
# Zoom in (i.e. setting x axis limits)
first_peak_left <- 0 # tailored
first_peak_right <- 13 # tailored

# Left peaks misaligned
p_zoom_in <- cell_detections |> 
  tidyplot(x = !!rlang::sym(column_name), color = Image) |> 
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
  add_title(title = "misaligned left peaks")
p_zoom_in
```

<img src="man/figures/README-unnamed-chunk-4-1.png" alt="" style="display: block; margin: auto;" />

``` r

# Align left peaks to img1 which has a threshold for "Cell: PD1: Median" of 14
cell_detections |> 
  dplyr::pull(Image) |> 
  levels()
#> [1] "img1" "img2"

ref_image <- "img1"
ref_image
#> [1] "img1"

# Generate a new df with left peak-aligned histogram
# It does not matter if negative values might be generated at this moment
cell_detections_align <- cell_detections |>
  hist_align_df(
    column_name = !!rlang::sym(column_name),
    first_peak_left = first_peak_left,
    first_peak_right = first_peak_right,
    bin_width = bin_width,
    ref_image = ref_image
  )

cell_detections_align |> names()
#> [1] "Image"                         "Cell: PD1: Median"            
#> [3] "mean_bin_center_of_first_peak" "Cell: PD1: Median_align"
# Two new columns added:
# mean_bin_center_of_fist_peak: mean bin_center of the first/left peak of a histogram
# column_name_align: aligned/adjusted column_name with the same mean_bin_center of ref_image

# Left peaks aligned
p_zoom_in_align <- cell_detections_align |> 
  tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |> 
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
  add_title(title = "aligned left peaks")
p_zoom_in_align
```

<img src="man/figures/README-unnamed-chunk-4-2.png" alt="" style="display: block; margin: auto;" />

``` r
if (rlang::is_installed("patchwork")) {
  patchwork::wrap_plots(p_zoom_in, p_zoom_in_align, ncol = 2)
} 
```

<img src="man/figures/README-unnamed-chunk-6-1.png" alt="" style="display: block; margin: auto;" />

``` r

p_full_align <- cell_detections_align |> 
  tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |> 
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_size(width = NA) |> 
  add_title(title = "aligned left peaks")
p_full_align
```

<img src="man/figures/README-unnamed-chunk-6-2.png" alt="" style="display: block; margin: auto;" />

``` r
if (rlang::is_installed("patchwork")) {
  patchwork::wrap_plots(p_full, p_full_align, ncol = 1)
}
```

<img src="man/figures/README-unnamed-chunk-8-1.png" alt="" style="display: block; margin: auto;" />

Then raw image-specific thresholds can be propagated using the function
`hist_threshold_propagate_df()`.

``` r
ref_image_threshold <- 14 # of img1, e.g., determined by experts

thresholds <- cell_detections_align |>
  hist_threshold_propagate_df(
    column_name = !!rlang::sym(column_name),
    ref_image_threshold = ref_image_threshold
  )
thresholds # it could be used by QuPath for classification
#> # A tibble: 2 × 2
#>   Image `Cell: PD1: Median_threshold`
#>   <chr>                         <dbl>
#> 1 img1                           13.9
#> 2 img2                           18.4
# You may notice the threshold of img1 is 13.9 rather than 14.
# This is because the hist_threshold_propagate() function 
# retrieves the row of the cell_detections_align df
# whose value in the column_name_align column (which may not be exactly 14) is closest to 14, 
# and then extracts the corresponding value from column_name column (i.e., original value). 
```

The raw image-specific thresholds in `thresholds` could be used by
QuPath for cellular classification.

Similar procedure could be used for pixel classification (e.g., for
stroma annotation).
