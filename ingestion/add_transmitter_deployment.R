library(DBI)

source("ingestion/db.R")
source("ingestion/metadata_hooks.R")

add_transmitter_deployment <- function(
    transmitter_code,
    deployment_datetime,
    recovery_datetime = NULL
) {

  con <- get_db_connection()

  transmitter <- dbGetQuery(con, "

    SELECT transmitter_id
    FROM transmitter
    WHERE transmitter_code = $1

  ", params = list(
    transmitter_code
  ))

  if (nrow(transmitter) == 0) {

    stop("Transmitter not found")
  }

  deployment_datetime <- as.POSIXct(
    deployment_datetime,
    tz = "UTC"
  )

  if (is.null(recovery_datetime)) {

    recovery_datetime <- NA

  } else {

    recovery_datetime <- as.POSIXct(
      recovery_datetime,
      tz = "UTC"
    )
  }

  dbExecute(con, "

    INSERT INTO transmitter_deployment (

      transmitter_deployment_id,
      transmitter_id,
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
      transmitter_id,
      deployment_datetime
    )
    DO NOTHING

  ", params = list(

    transmitter$transmitter_id[1],
    deployment_datetime,
    recovery_datetime
  ))

  dbDisconnect(con)

  trigger_deferred_reprocessing(
    transmitter_code = transmitter_code
  )
}
