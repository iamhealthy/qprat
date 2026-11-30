#' Cell detections (e.g., exported by QuPath)
#' @format A data frame.
#' @source Pseudo-data generated using R code.
#' \describe{
#'   \item{Image}{Image name, a factor (fct) column}
#'   \item{`Cell: PD1: Median`}{Median pixel value of cellular PD1}
#' }
#' @examples
#' dplyr::glimpse(cell_detections)
"cell_detections"