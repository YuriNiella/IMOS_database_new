source("ingestion/reprocess_deferred_detections.R")

trigger_deferred_reprocessing <- function(

    transmitter_code = NULL,
    receiver_serial_number = NULL

) {

  message(
    "Triggering deferred detection reconciliation..."
  )

  tryCatch({

    reprocess_deferred_detections(

      transmitter_code =
        transmitter_code,

      receiver_serial_number =
        receiver_serial_number
    )

  }, error = function(e) {

    message(
      paste(
        "Deferred reconciliation failed:",
        e$message
      )
    )
  })
}