library(DBI)
library(RPostgres)

#* Get detections
#* @get /detections
function(limit = 10) {

  con <- dbConnect(

    RPostgres::Postgres(),

    host = "localhost",
    port = 5432,

    dbname = "telemetry",

    user = "telemetry_user"
  )

  on.exit(
    dbDisconnect(con)
  )

  out <- dbGetQuery(con, paste0("

    SELECT

      d.detection_time,

      t.transmitter_code,

      r.receiver_serial_number

    FROM detection d

    JOIN transmitter_deployment td
      ON d.transmitter_deployment_id =
         td.transmitter_deployment_id

    JOIN transmitter t
      ON td.transmitter_id =
         t.transmitter_id

    JOIN receiver_deployment rd
      ON d.receiver_deployment_id =
         rd.receiver_deployment_id

    JOIN receiver r
      ON rd.receiver_id =
         r.receiver_id

    ORDER BY d.detection_time DESC

    LIMIT ", as.integer(limit)

  ))

  out
}