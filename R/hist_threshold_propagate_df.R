#' A df containing raw image-specific thresholds
#'
#' @param df Data frame/tibble returned by `hist_align_df()` function.
#' @param column_name Column (name) used for histogram, e.g., 
#'   `column_name = !!rlang::sym("Cell: PD1: Median")` or 
#'   `` `Cell: PD1: Median` ``.
#' @param ref_image_threshold (Expert-)determined threshold. It must be a single non-missing numeric value greater than 0.
#'
#' @returns Generate a df containing raw image-specific thresholds, which could be used by QuPath for classification.
#' 
#' @examples
#' library(tidyplots)
#' 
#' bin_width <- 0.2 # tailored
#' column_name <- "Cell: PD1: Median" # your column of interest
#' 
#' # Plot histograms with full range
#' p_full <- cell_detections |> 
#'   tidyplot(x = !!rlang::sym(column_name), color = Image) |> 
#'   add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
#'   add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |> 
#'   adjust_size(width = NA) |> 
#'   add_title(title = "misaligned left peaks")
#' p_full
#'
#' # Zoom in (i.e. setting x axis limits)
#' first_peak_left <- 0 # tailored
#' first_peak_right <- 13 # tailored
#' 
#' # Align left peaks to img1 which has a threshold for "Cell: PD1: Median" of 14
#' image_names <- cell_detections |> 
#'   dplyr::pull(Image) |> 
#'   levels()
#' image_names
#' 
#' ref_image <- image_names[1]
#' ref_image
#' 
#' # Generate a new df with left peak-aligned histogram
#' cell_detections_align <- cell_detections |>
#'   hist_align_df(
#'     column_name = !!rlang::sym(column_name),
#'     first_peak_left = first_peak_left,
#'     first_peak_right = first_peak_right,
#'     bin_width = bin_width,
#'     ref_image = ref_image
#'   )
#' # Two new columns added:
#' # mean_bin_center_of_fist_peak: mean bin_center of the first/left peak of a histogram
#' # column_name_align: aligned/adjusted column_name with the same mean_bin_center of ref_image
#' 
#' # Threshold propagation (image-specifc)
#' ref_image_threshold <- 14 # of img1, e.g., determined by experts
#' 
#' thresholds <- cell_detections_align |>
#'   hist_threshold_propagate_df(
#'     column_name = !!rlang::sym(column_name),
#'     ref_image_threshold = ref_image_threshold
#'   )
#' thresholds # it could be used by QuPath for classification
#' # You may notice the threshold of img1 is 13.9 rather than 14.
#' # This is because the hist_threshold_propagate() function 
#' # retrieves the row of the cell_detections_align df
#' # whose value in the column_name_align column (which may not be exactly 14) is closest to 14, 
#' # and then extracts the corresponding value from column_name column (i.e., original value). 
#' 
#' @export
hist_threshold_propagate_df <- function(df, column_name, ref_image_threshold) {
  if (!(rlang::as_name(rlang::enquo(column_name)) %in% names(df))) {
    stop("`column_name` must be a column name of `df`!")
  }

  if (
    !is.numeric(ref_image_threshold) || 
    length(ref_image_threshold) != 1 ||
    ref_image_threshold <= 0 ||
    is.na(ref_image_threshold)) {
    stop("`ref_image_threshold` must be a single non-missing numeric value greater than 0.")
  }
  
  column_name_align <- paste0(
    rlang::as_name(rlang::enquo(column_name)),
    "_align"
  )

  new_column_name <- paste0(
    rlang::as_name(rlang::enquo(column_name)),
    "_threshold"
  )

  threshold_propagate <- df |>
    dplyr::mutate(subtracted = abs(!!rlang::sym(column_name_align) - ref_image_threshold)) |>
    dplyr::slice_min(
      order_by = subtracted,
      n = 1,
      by = Image,
      with_ties = FALSE
    ) |>
    dplyr::select(
      Image,
      {{ column_name }}
    ) |>
    dplyr::rename(!!new_column_name := {{ column_name }})

  return(threshold_propagate)
}