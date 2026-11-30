test_that("thresholds-vs-df_align_threshold_propagate", {
  expected_cell_detections_align <- readRDS(
    file = test_path("testdata", "cells_detections_align.rds")
  )
  
  column_name <- "Cell: PD1: Median" # your column of interest
  ref_image_threshold <- 14 # of "img1"

  actual_cell_detections_align_threshold_propagate <- expected_cell_detections_align |> 
    hist_threshold_propagate_df(
    column_name = !!rlang::sym(column_name),
    ref_image_threshold = ref_image_threshold
  )

  expected_cell_detections_align_threshold_propagate <- readRDS(
    file = test_path("testdata", "cells_detections_align_threshold_propagate.rds")
  )

  expect_identical(
    object = actual_cell_detections_align_threshold_propagate,
    expected = expected_cell_detections_align_threshold_propagate
  )
})
