#' A df corresponding to the aligned histograms
#'
#' @param df Dataframe/tibble containing cellular measurements or pixel intensity (exported by QuPath) of multiple images.
#' @param column_name Column (name) used for histogram, e.g., 
#'   `column_name = !!rlang::sym("Cell: PD1: Median")` or 
#'   `` `Cell: PD1: Median` ``.
#' @param first_peak_left Left boundary of the first/left peak. It must be a single non-missing numeric value not less than 0.
#' @param first_peak_right Right boundary of the first/left peak. It must be a single non-missing numeric value greater than 0, and larger than `first_peak_left`.
#' @param bin_width Bin width of histogram. It must be a single non-missing numeric value greater than 0
#' @param bin_proportion The proportion (0 - 1) of bins (ceiling(first_peak_right - first_peak_left) / bin_width * bin_proportion), 0.33 in default.
#' @param ref_image The image used to set a threshold for a channel/stain/marker.
#'
#' @returns A new df with two more columns: mean_bin_center of the first/left peak of a histogram, column_name_align: aligned/adjusted column_name with the same mean_bin_center to ref_image. This new df is then used as input by hist_threshold_propagate() function.
#' 
#' @examples
#' library(tidyplots)
#' 
#' # View cell_detections
#' # Note that Image column is fct (factor)
#' cell_detections |> dplyr::slice(c(1:3, 6001:6003))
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
#' # Left peaks misaligned
#' p_zoom_in <- cell_detections |> 
#'   tidyplot(x = !!rlang::sym(column_name), color = Image) |> 
#'   add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
#'   add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
#'   adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
#'   add_title(title = "misaligned left peaks")
#' p_zoom_in
#' 
#' # Align left peaks to img1 which has a threshold for "Cell: PD1: Median" of 14
#' cell_detections |> 
#'   dplyr::pull(Image) |> 
#'   levels()
#' 
#' ref_image <- "img1"
#' ref_image
#' 
#' # Generate a new df with left peak-aligned histogram
#' # It does not matter if negative values might be generated at this moment
#' cell_detections_align <- cell_detections |>
#'   hist_align_df(
#'     column_name = !!rlang::sym(column_name),
#'     first_peak_left = first_peak_left,
#'     first_peak_right = first_peak_right,
#'     bin_width = bin_width,
#'     ref_image = ref_image
#'   )
#' 
#' cell_detections_align |> names()
#' # Two new columns added:
#' # mean_bin_center_of_fist_peak: mean bin_center of the first/left peak of a histogram
#' # column_name_align: aligned/adjusted column_name with the same mean_bin_center of ref_image
#' 
#' # Left peaks aligned
#' p_zoom_in_align <- cell_detections_align |> 
#'   tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |> 
#'   add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
#'   add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
#'   adjust_x_axis(limits = c(first_peak_left, first_peak_right)) |> 
#'   add_title(title = "aligned left peaks")
#' p_zoom_in_align
#' 
#' if (rlang::is_installed("patchwork")) {
#'   patchwork::wrap_plots(p_zoom_in, p_zoom_in_align, ncol = 2)
#' } 
#' 
#' p_full_align <- cell_detections_align |> 
#'   tidyplot(x = !!rlang::sym(paste0(column_name, "_align")), color = Image) |> 
#'   add_histogram(binwidth = bin_width, position = "identity", alpha = 0.2) |> 
#'   add(ggplot2::geom_freqpoly(binwidth = bin_width, linewidth = 0.25)) |>
#'   adjust_size(width = NA) |> 
#'   add_title(title = "aligned left peaks")
#' p_full_align
#' 
#' @export
hist_align_df <- function(
  df, column_name, first_peak_left, first_peak_right,
  bin_width, bin_proportion = 0.33, ref_image
) {
  if (!is.factor(df$Image)) {
    df <- df |> 
      dplyr::mutate(
        Image = factor(Image)
      )
    message("The column 'Image' is changed to factor.")
  }

  if (!(rlang::as_name(rlang::enquo(column_name)) %in% names(df))) {
    stop("`column_name` must be a column name of `df`!")
  }

  if (!is.numeric(first_peak_left) || 
    length(first_peak_left) != 1 ||
    first_peak_left < 0 ||
    is.na(first_peak_left)) {
    stop("`first_peak_left` must be a single non-missing numeric value not less than 0.")
  }

  if (!is.numeric(first_peak_right) || 
    length(first_peak_right) != 1 ||
    first_peak_right <= 0 ||
    is.na(first_peak_right)) {
    stop("`first_peak_right` must be a single non-missing numeric greater than 0.")
  }

  if (first_peak_left >= first_peak_right) {
    stop("`first_peak_left` should be less than `first_peak_right`")
  }

  if (!is.numeric(bin_width) ||
    length(bin_width) != 1 ||
    bin_width <= 0 ||
    is.na(bin_width)) {
    stop("`bin_width` must be a single non-missing numeric value greater than 0.")
  }

  if (!is.character(ref_image) ||
    length(ref_image) != 1 ||
    is.na(ref_image) ||
    !nzchar(ref_image) ||
    !(ref_image %in% levels(df$Image))) {
    stop("`ref_image` must be a single non-missing character string exists in the `Image` column of df.")
  }

  num_of_bins_selected <- ceiling(
    (first_peak_right - first_peak_left) / bin_width * bin_proportion
  )

  plot <- df |>
    tidyplots::tidyplot(
      x = {{ column_name }},
      color = Image
    ) |>
    tidyplots::add_histogram(
      binwidth = bin_width,
      position = "identity",
      alpha = 0.2
    ) |>
    tidyplots::adjust_x_axis(
      limits = c(
        first_peak_left,
        first_peak_right
      )
    )
  
  image_names <- df |> 
    dplyr::pull(Image) |> 
    levels()

  Mean_bin_center_of_first_peak <- plot |>
    ggplot2::get_layer_data(
      i = 1L
    ) |>
    dplyr::filter(
      x >= first_peak_left & x <= first_peak_right,
      .by = group
    ) |>
    dplyr::slice_max(
      order_by = count,
      by = group,
      n = num_of_bins_selected
    ) |>
    dplyr::summarise(
      mean_bin_center_of_first_peak = mean(x),
      .by = group
    ) |>
    dplyr::mutate(
      group = image_names
    ) |>
    dplyr::rename(
      Image = group
    )

  # The image with expert-determined threshold
  ref_image_mean_bin_center <- Mean_bin_center_of_first_peak |>
    dplyr::filter(
      Image == ref_image
    ) |>
    dplyr::pull(
      mean_bin_center_of_first_peak
    )

  new_column_name <- paste0(
    rlang::as_name(rlang::enquo(column_name)),
    "_align"
  )

  df_align <- dplyr::left_join(
    x = df,
    y = Mean_bin_center_of_first_peak,
    by = "Image"
  ) |>
    dplyr::mutate(
      !!new_column_name := {{ column_name }} + (ref_image_mean_bin_center - mean_bin_center_of_first_peak)
    )

  return(df_align)
}