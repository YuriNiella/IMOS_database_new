library(DBI)
library(data.table)

source("ingestion/create_detection_partitions.R")

insert_detections <- function(con, dt) {

  dt <- dt[
    matched_receiver == TRUE &
    matched_transmitter == TRUE &
    valid_receiver_window == TRUE &
    valid_transmitter_window == TRUE
  ]

  if (nrow(dt) == 0) {

    message("No valid detections to insert.")

    return(invisible(NULL))
  }

  insert_dt <- dt[, .(

    detection_time,

    corrected_detection_time,

    transmitter_deployment_id,

    receiver_deployment_id,

    transmitter_sensor_type,

    transmitter_sensor_raw_value,

    transmitter_sensor_unit,

    transmitter_sensor_slope,

    transmitter_sensor_intercept,

    source_format
  )]

  partition_start <- as.Date(
    min(insert_dt$detection_time)
  )

  partition_end <- as.Date(
    max(insert_dt$detection_time)
  )

  create_detection_partitions(
    con,
    partition_start,
    partition_end
  )

  dbWriteTable(
    con,
    "tmp_detection_insert",
    insert_dt,
    temporary = TRUE,
    overwrite = TRUE,
    row.names = FALSE
  )

  dbExecute(con, "

    INSERT INTO detection (

        detection_time,
        corrected_detection_time,
        transmitter_deployment_id,
        receiver_deployment_id,
        transmitter_sensor_type,
        transmitter_sensor_raw_value,
        transmitter_sensor_unit,
        transmitter_sensor_slope,
        transmitter_sensor_intercept,
        source_format

    )

    SELECT

        detection_time,
        corrected_detection_time,

        transmitter_deployment_id::uuid,

        receiver_deployment_id::uuid,

        transmitter_sensor_type,
        transmitter_sensor_raw_value,
        transmitter_sensor_unit,
        transmitter_sensor_slope,
        transmitter_sensor_intercept,
        source_format

    FROM tmp_detection_insert

    ON CONFLICT DO NOTHING

  ")

  message(
    paste(
      "Inserted",
      nrow(insert_dt),
      "detections"
    )
  )
}