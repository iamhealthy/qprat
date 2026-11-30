test_that("df-vs-df_align", {
  actual_cell_detections_align <- cell_detections |>
    hist_align_df(
      column_name = `Cell: PD1: Median`,
      first_peak_left = 0,
      first_peak_right = 13,
      bin_width = 0.2,
      ref_image = "img1"
    )
  
  expected_cell_detections_align <- readRDS(
    file = test_path("testdata", "cells_detections_align.rds")
  )

  expect_identical(
    object = actual_cell_detections_align,
    expected = expected_cell_detections_align
  )
})
