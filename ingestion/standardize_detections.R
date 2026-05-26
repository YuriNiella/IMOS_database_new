standardize_detections <- function(dt) {
  dt <- dt[!is.na(detection_time)]
  dt <- dt[!is.na(transmitter_code)]
  dt[, transmitter_code := trimws(transmitter_code)]
  return(dt)
}