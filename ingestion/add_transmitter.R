library(DBI)

source("ingestion/db.R")
source("ingestion/metadata_hooks.R")

add_transmitter <- function(
    transmitter_code
) {

  con <- get_db_connection()

  dbExecute(con, "

    INSERT INTO transmitter (

      transmitter_id,
      transmitter_code

    )

    VALUES (

      gen_random_uuid(),
      $1

    )

    ON CONFLICT DO NOTHING

  ", params = list(
    transmitter_code
  ))

  dbDisconnect(con)

  trigger_deferred_reprocessing()
}