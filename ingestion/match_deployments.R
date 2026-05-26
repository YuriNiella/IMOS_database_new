library(data.table)
library(DBI)

match_deployments <- function(con, dt) {

  dt <- copy(as.data.table(dt))

  # ======================================================
  # RECEIVER DEPLOYMENTS
  # ======================================================

  receiver_deployments <- dbGetQuery(con, "

    SELECT

      rd.receiver_deployment_id,

      r.receiver_serial_number,

      rd.deployment_datetime
        AS receiver_deployment_start,

      rd.recovery_datetime
        AS receiver_deployment_end

    FROM receiver_deployment rd

    JOIN receiver r
      ON rd.receiver_id = r.receiver_id

  ")

  receiver_deployments <- as.data.table(
    receiver_deployments
  )

  # ======================================================
  # TRANSMITTER DEPLOYMENTS
  # ======================================================

  transmitter_deployments <- dbGetQuery(con, "

    SELECT

      td.transmitter_deployment_id,

      t.transmitter_code,

      td.deployment_datetime
        AS transmitter_deployment_start,

      td.recovery_datetime
        AS transmitter_deployment_end

    FROM transmitter_deployment td

    JOIN transmitter t
      ON td.transmitter_id = t.transmitter_id

  ")

  transmitter_deployments <- as.data.table(
    transmitter_deployments
  )

  # ======================================================
  # PRESERVE ROW ID
  # ======================================================

  dt[, match_row_id := .I]

  # ======================================================
  # RECEIVER MATCH
  # ======================================================

  dt <- merge(

    dt,

    receiver_deployments,

    by = "receiver_serial_number",

    all.x = TRUE,

    allow.cartesian = TRUE
  )

  dt[, matched_receiver :=
       !is.na(
         receiver_deployment_id
       )]

  dt[, valid_receiver_window := (

      matched_receiver &

      detection_time >=
        receiver_deployment_start &

      (

        is.na(
          receiver_deployment_end
        ) |

        detection_time <=
          receiver_deployment_end
      )

  )]

  # Keep best receiver deployment:
  # valid deployment first
  # newest deployment second

  setorder(

    dt,

    match_row_id,

    -valid_receiver_window,

    -receiver_deployment_start
  )

  dt <- dt[
    ,
    .SD[1],
    by = match_row_id
  ]

  # ======================================================
  # TRANSMITTER MATCH
  # ======================================================

  dt <- merge(

    dt,

    transmitter_deployments,

    by = "transmitter_code",

    all.x = TRUE,

    allow.cartesian = TRUE
  )

  dt[, matched_transmitter :=
       !is.na(
         transmitter_deployment_id
       )]

  dt[, valid_transmitter_window :=
       matched_transmitter]

  setorder(

    dt,

    match_row_id,

    -matched_transmitter,

    -transmitter_deployment_start
  )

  dt <- dt[
    ,
    .SD[1],
    by = match_row_id
  ]

  # ======================================================
  # FINAL OUTPUT
  # ======================================================

  dt[, matched_receiver_deployment_id :=
       receiver_deployment_id]

  dt[, matched_transmitter_deployment_id :=
       transmitter_deployment_id]

  dt[, match_row_id := NULL]

  print(
    range(
      dt$detection_time
    )
  )

  return(dt)
}