library(DBI)

source("ingestion/db.R")
source("ingestion/metadata_hooks.R")

add_receiver_deployment <- function(
    receiver_serial_number,
    deployment_datetime,
    recovery_datetime = NULL
) {

  con <- get_db_connection()

  receiver <- dbGetQuery(con, "

    SELECT receiver_id
    FROM receiver
    WHERE receiver_serial_number = $1

  ", params = list(
    receiver_serial_number
  ))

  if (nrow(receiver) == 0) {

    dbDisconnect(con)

    stop("Receiver not found")
  }

  # ==========================================
  # STANDARDIZE DATETIMES
  # ==========================================

  deployment_datetime <- as.POSIXct(
    deployment_datetime,
    tz = "UTC"
  )

  if (is.null(recovery_datetime)) {

    recovery_datetime <- as.POSIXct(
      NA,
      tz = "UTC"
    )

  } else {

    recovery_datetime <- as.POSIXct(
      recovery_datetime,
      tz = "UTC"
    )
  }

  # ==========================================
  # INSERT DEPLOYMENT
  # ==========================================

  dbExecute(con, "

    INSERT INTO receiver_deployment (

      receiver_deployment_id,
      receiver_id,
      deployment_datetime,
      recovery_datetime

    )

    VALUES (

      gen_random_uuid(),
      $1,
      $2,
      $3

    )

    ON CONFLICT (
      receiver_id,
      deployment_datetime
    )
    DO NOTHING

  ", params = list(

    receiver$receiver_id[1],
    deployment_datetime,
    recovery_datetime
  ))

  dbDisconnect(con)

  # ==========================================
  # TRIGGER RECONCILIATION
  # ==========================================

  trigger_deferred_reprocessing(
    receiver_serial_number =
      receiver_serial_number
  )
}