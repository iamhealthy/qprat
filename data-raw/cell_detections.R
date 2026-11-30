## code to prepare `cell_detections` dataset goes here ####

set.seed(888)
img1 <- tibble::tibble(
  Image = rep("img1", 6000),
  `Cell: PD1: Median` = c(
    rnorm(3000, mean = 5), 
    rnorm(3000, mean = 20, sd = 2)
  )
)

set.seed(888)
img2 <- tibble::tibble(
  Image = rep("img2", 7000),
  `Cell: PD1: Median` = c(
    rnorm(3500, mean = 5.5, sd = 1.5), 
    rnorm(3500, mean = 23.5, sd = 2)
  ) + 2
)

cell_detections <- list(img1, img2) |> 
  dplyr::bind_rows() |> 
  dplyr::mutate(
    Image = factor(Image),
    `Cell: PD1: Median` = ifelse(
      test = `Cell: PD1: Median` < 0, 
      yes = 0, 
      no = `Cell: PD1: Median`
    )
  )

usethis::use_data(cell_detections, overwrite = TRUE)

## cell_detections_align for tests ####

bin_width <- 0.2 # tailored
column_name <- "Cell: PD1: Median" # your column of interest

# Zoom in (i.e. setting x axis limits)
first_peak_left <- 0 # tailored
first_peak_right <- 13 # tailored

# Align left peaks to img1 which has a threshold for "Cell: PD1: Median" of 14
ref_image <- "img1"

# Generate a new df with left peak-aligned histogram
# It does not matter if negative values might be generated at this moment
cell_detections_align <- cell_detections |>
  qprat::hist_align_df(
    column_name = !!rlang::sym(column_name),
    first_peak_left = first_peak_left,
    first_peak_right = first_peak_right,
    bin_width = bin_width,
    ref_image = ref_image
  )

cell_detections_align |> names()
# Two new columns added:
# mean_bin_center_of_fist_peak: mean bin_center of the first/left peak of a histogram
# column_name_align: aligned/adjusted column_name with the same mean_bin_center of ref_image

path_to_save <- "tests/testthat/testdata/"
if (!fs::dir_exists(path_to_save)) {
  fs::dir_create(path_to_save)
}

cell_detections_align |> 
  saveRDS(file = stringr::str_glue("{path_to_save}cells_detections_align.rds"))

## cell_detections_align_threshold_propagate for tests ####
# it follows the section of "cell_detections_align for tests"

# Threshold propagation (image-specifc)
ref_image_threshold <- 14 # e.g., determined by experts

thresholds <- cell_detections_align |>
  hist_threshold_propagate_df(
    column_name = !!rlang::sym(column_name),
    ref_image_threshold = ref_image_threshold
  )
thresholds # it could be used by QuPath for classification

path_to_save <- "tests/testthat/testdata/"
if (!fs::dir_exists(path_to_save)) {
  fs::dir_create(path_to_save)
}

thresholds |> 
  saveRDS(file = stringr::str_glue("{path_to_save}cells_detections_align_threshold_propagate.rds"))
