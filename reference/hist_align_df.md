# A df corresponding to the aligned histograms

A df corresponding to the aligned histograms

## Usage

``` r
hist_align_df(
  df,
  column_name,
  first_peak_left,
  first_peak_right,
  bin_width,
  bin_proportion = 0.33,
  ref_image
)
```

## Arguments

- df:

  Dataframe/tibble containing cellular measurements or pixel intensity
  (exported by QuPath) of multiple images.

- column_name:

  Column (name) used for histogram, e.g.,
  `column_name = !!rlang::sym("Cell: PD1: Median")` or
  `` `Cell: PD1: Median` ``.

- first_peak_left:

  Left boundary of the first/left peak. It must be a single non-missing
  numeric value not less than 0.

- first_peak_right:

  Right boundary of the first/left peak. It must be a single non-missing
  numeric value greater than 0, and larger than `first_peak_left`.

- bin_width:

  Bin width of histogram. It must be a single non-missing numeric value
  greater than 0

- bin_proportion:

  The proportion (0 - 1) of bins (ceiling(first_peak_right -
  first_peak_left) / bin_width \* bin_proportion), 0.33 in default.

- ref_image:

  The image used to set a threshold for a channel/stain/marker.

## Value

A new df with two more columns: mean_bin_center of the first/left peak
of a histogram, column_name_align: aligned/adjusted column_name with the
same mean_bin_center to ref_image. This new df is then used as input by
hist_threshold_propagate() function.

## Examples

``` r
library(tidyplots)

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


if (rlang::is_installed("patchwork")) {
  patchwork::wrap_plots(p_zoom_in, p_zoom_in_align, ncol = 2)
} 


p_full_align <- cell_detections_align |> 
  tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |> 
  add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
  add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
  adjust_size(width = NA) |> 
  add_title(title = "aligned left peaks")
p_full_align

```
