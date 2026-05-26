library(data.table)

standardize_detection_schema <- function(dt) {

  required_cols <- list(

    detection_time = as.POSIXct(character()),

    corrected_detection_time = as.POSIXct(character()),

    transmitter_code = character(),

    receiver_serial_number = character(),

    transmitter_sensor_type = character(),

    transmitter_sensor_raw_value = numeric(),

    transmitter_sensor_unit = character(),

    transmitter_sensor_slope = numeric(),

    transmitter_sensor_intercept = numeric(),

    source_format = character()
  )

  for (col in names(required_cols)) {

    if (!col %in% names(dt)) {

      dt[, (col) := required_cols[[col]]]
    }
  }

  setcolorder(
    dt,
    names(required_cols)
  )

  return(dt)
}