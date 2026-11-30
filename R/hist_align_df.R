hist_align_df <- function(
  df, column_name, first_peak_left, first_peak_right,
  bin_width, bin_proportion = 0.33, ref_image, image_names
) {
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