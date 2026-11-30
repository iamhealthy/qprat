threshold_propagate_df <- function(df, column_name, ref_image_threshold) {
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