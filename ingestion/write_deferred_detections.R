library(DBI)
library(data.table)

write_deferred_detections <- function(
  con,
  dt,
  original_file_name
) {

  deferred <- dt[
    matched_receiver == FALSE |
    matched_transmitter == FALSE
  ]

  if (nrow(deferred) == 0) {
    return(invisible(NULL))
  }

  deferred_insert <- deferred[, .(

    detection_time,

    transmitter_code,

    receiver_serial_number,

    source_format,

    failure_reason = fifelse(
      matched_receiver == FALSE &
      matched_transmitter == FALSE,
      "missing_receiver_and_transmitter",

      fifelse(
        matched_receiver == FALSE,
        "missing_receiver",

        "missing_transmitter"
      )
    ),

    matched_transmitter,

    matched_receiver,

    valid_receiver_window,
    
    valid_transmitter_window,

    transmitter_sensor_raw_value,

    transmitter_sensor_type,

    transmitter_sensor_unit,

    transmitter_sensor_slope,

    transmitter_sensor_intercept,

    original_file_name
  )]

  dbWriteTable(
    con,
    "deferred_detection",
    deferred_insert,
    append = TRUE,
    row.names = FALSE
  )

  message(
    paste(
      "Deferred",
      nrow(deferred_insert),
      "detections"
    )
  )
}