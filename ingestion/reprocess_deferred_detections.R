library(DBI)
library(data.table)

source("ingestion/db.R")
source("ingestion/match_deployments.R")
source("ingestion/insert_detections.R")

reprocess_deferred_detections <- function(
    transmitter_code = NULL,
    receiver_serial_number = NULL
) {

  con <- get_db_connection()

  on.exit(
    dbDisconnect(con),
    add = TRUE
  )

  # ==========================================
  # BUILD QUERY
  # ==========================================

  query <- "

    SELECT *
    FROM deferred_detection
    WHERE resolved = FALSE

  "

  params <- list()

  if (!is.null(transmitter_code)) {

    query <- paste0(
      query,
      " AND transmitter_code = $1"
    )

    params <- list(transmitter_code)
  }

  if (
    !is.null(receiver_serial_number) &&
    is.null(transmitter_code)
  ) {

    query <- paste0(
      query,
      " AND receiver_serial_number = $1"
    )

    params <- list(receiver_serial_number)
  }

  deferred <- dbGetQuery(
    con,
    query,
    params = params
  )

  if (nrow(deferred) == 0) {

    message("No deferred detections.")

    return(invisible(NULL))
  }

  deferred <- as.data.table(
    deferred
  )

  message(
    paste(
      "Loaded",
      nrow(deferred),
      "deferred detections"
    )
  )

  # ==========================================
  # REMATCH
  # ==========================================

  rematched <- match_deployments(
    con,
    deferred
  )

  # ==========================================
  # BULK UPDATE MATCH STATE
  # ==========================================

  update_dt <- rematched[, .(

    deferred_id =
      as.character(deferred_id),

    matched_receiver,

    matched_transmitter,

    valid_receiver_window,

    valid_transmitter_window
  )]

  dbWriteTable(
    con,
    "tmp_deferred_update",
    update_dt,
    temporary = TRUE,
    overwrite = TRUE,
    row.names = FALSE
  )

  dbExecute(con, "

    UPDATE deferred_detection d

    SET

      matched_receiver =
        u.matched_receiver,

      matched_transmitter =
        u.matched_transmitter,

      valid_receiver_window =
        u.valid_receiver_window,

      valid_transmitter_window =
        u.valid_transmitter_window,

      retry_count =
        COALESCE(
          d.retry_count,
          0
        ) + 1,

      last_retry =
        CURRENT_TIMESTAMP

    FROM tmp_deferred_update u

    WHERE
      d.deferred_id =
      u.deferred_id::uuid

  ")

  # ==========================================
  # RESOLVED
  # ==========================================

  resolved_rows <- rematched[

    matched_receiver &
    matched_transmitter &
    valid_receiver_window &
    valid_transmitter_window
  ]

  message(
    paste(
      "Resolved candidates:",
      nrow(resolved_rows)
    )
  )

  if (nrow(resolved_rows) > 0) {

    insert_detections(
      con,
      resolved_rows
    )

    resolved_ids <- paste0(
      "'",
      resolved_rows$deferred_id,
      "'",
      collapse = ","
    )

    sql <- paste0("

      UPDATE deferred_detection

      SET

          resolved = TRUE,

          resolved_at =
            CURRENT_TIMESTAMP

      WHERE deferred_id IN (",

      resolved_ids,

      ")

    ")

    dbExecute(
      con,
      sql
    )

    message(
      paste(
        "Resolved",
        nrow(resolved_rows),
        "detections"
      )
    )
  }

  invisible(NULL)
}