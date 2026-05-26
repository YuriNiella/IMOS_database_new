library(plumber)
library(DBI)

source("ingestion/db.R")

pr <- Plumber$new()

# ==========================================
# HEALTH
# ==========================================

pr$handle(

  "GET",

  "/health",

  function() {

    list(
      status = "ok"
    )
  }
)

# ==========================================
# DETECTIONS
# ==========================================

pr$handle(

  "GET",

  "/detections",

  function(

    transmitter = NULL,
    receiver = NULL,

    start = NULL,
    end = NULL,

    limit = 100

  ) {

    tryCatch({

      con <- get_db_connection()

      on.exit(
        dbDisconnect(con)
      )

      query <- "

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

      WHERE TRUE

      "

      params <- list()

      p <- 1

      if (!is.null(transmitter)) {

        query <- paste0(
          query,
          " AND t.transmitter_code=$", p
        )

        params[[p]] <- transmitter

        p <- p + 1
      }

      if (!is.null(receiver)) {

        query <- paste0(
          query,
          " AND r.receiver_serial_number=$", p
        )

        params[[p]] <- receiver

        p <- p + 1
      }

      if (!is.null(start)) {

        query <- paste0(
          query,
          " AND d.detection_time >= $", p
        )

        params[[p]] <- start

        p <- p + 1
      }

      if (!is.null(end)) {

        query <- paste0(
          query,
          " AND d.detection_time <= $", p
        )

        params[[p]] <- end

        p <- p + 1
      }

      query <- paste0(

        query,

        "

        ORDER BY d.detection_time DESC

        LIMIT $", p

      )

      params[[p]] <- as.integer(
        limit
      )

      dbGetQuery(
        con,
        query,
        params = params
      )

    }, error = function(e) {

      list(
        error =
          e$message
      )
    })
  }
)

# ==========================================
# TRANSMITTERS
# ==========================================

pr$handle(

  "GET",

  "/transmitters",

  function(

    code = NULL,

    limit = 100

  ) {

    tryCatch({

      con <- get_db_connection()

      on.exit(
        dbDisconnect(con)
      )

      query <- "

      SELECT

        t.transmitter_code,

        t.transmitter_type,

        t.sensor_type,

        t.created_at,

        COUNT(
          DISTINCT td.transmitter_deployment_id
        ) AS deployments,

        COUNT(
          DISTINCT d.detection_id
        ) AS detections

      FROM transmitter t

      LEFT JOIN transmitter_deployment td
      ON t.transmitter_id =
         td.transmitter_id

      LEFT JOIN detection d
      ON td.transmitter_deployment_id =
         d.transmitter_deployment_id

      WHERE TRUE

      "

      params <- list()

      p <- 1

      if (!is.null(code)) {

        query <- paste0(

          query,

          "

          AND t.transmitter_code=$", p

        )

        params[[p]] <- code

        p <- p + 1
      }

      query <- paste0(

        query,

        "

        GROUP BY

          t.transmitter_code,
          t.transmitter_type,
          t.sensor_type,
          t.created_at

        ORDER BY detections DESC

        LIMIT $", p

      )

      params[[p]] <- as.integer(
        limit
      )

      dbGetQuery(

        con,

        query,

        params = params
      )

    }, error = function(e) {

      list(
        error =
          e$message
      )
    })
  }
)

# ==========================================
# RECEIVERS
# ==========================================

pr$handle(

  "GET",

  "/receivers",

  function(

    serial = NULL,

    limit = 100

  ) {

    tryCatch({

      con <- get_db_connection()

      on.exit(
        dbDisconnect(con)
      )

      query <- "

      SELECT

        r.receiver_serial_number,

        r.created_at,

        MIN(
          rd.deployment_datetime
        ) AS first_deployment,

        MAX(
          rd.recovery_datetime
        ) AS last_recovery,

        COUNT(
          DISTINCT rd.receiver_deployment_id
        ) AS deployments,

        COUNT(
          DISTINCT d.detection_id
        ) AS detections

      FROM receiver r

      LEFT JOIN receiver_deployment rd
      ON r.receiver_id =
         rd.receiver_id

      LEFT JOIN detection d
      ON rd.receiver_deployment_id =
         d.receiver_deployment_id

      WHERE TRUE

      "

      params <- list()

      p <- 1

      if (!is.null(serial)) {

        query <- paste0(

          query,

          "

          AND r.receiver_serial_number=$", p

        )

        params[[p]] <- serial

        p <- p + 1
      }

      query <- paste0(

        query,

        "

        GROUP BY

          r.receiver_serial_number,
          r.created_at

        ORDER BY detections DESC

        LIMIT $", p

      )

      params[[p]] <- as.integer(
        limit
      )

      dbGetQuery(

        con,

        query,

        params = params
      )

    }, error = function(e) {

      list(
        error =
          e$message
      )
    })
  }
)

# ==========================================
# DEFERRED DETECTIONS
# ==========================================

pr$handle(

  "GET",

  "/deferred",

  function(

    resolved = FALSE,

    transmitter = NULL,

    receiver = NULL,

    limit = 100

  ) {

    tryCatch({

      con <- get_db_connection()

      on.exit(
        dbDisconnect(con)
      )

      query <- "

      SELECT

        deferred_id,

        detection_time,

        transmitter_code,

        receiver_serial_number,

        matched_receiver,
        matched_transmitter,

        valid_receiver_window,
        valid_transmitter_window,

        resolved,
        resolved_at,

        retry_count,
        last_retry

      FROM deferred_detection

      WHERE TRUE

      "

      params <- list()

      p <- 1

      if (!is.null(resolved)) {

        query <- paste0(
          query,
          "
          AND resolved=$", p
        )

        params[[p]] <- as.logical(
          resolved
        )

        p <- p + 1
      }

      if (!is.null(transmitter)) {

        query <- paste0(
          query,
          "
          AND transmitter_code=$", p
        )

        params[[p]] <- transmitter

        p <- p + 1
      }

      if (!is.null(receiver)) {

        query <- paste0(
          query,
          "
          AND receiver_serial_number=$", p
        )

        params[[p]] <- receiver

        p <- p + 1
      }

      query <- paste0(

        query,

        "

        ORDER BY

          detection_time DESC

        LIMIT $", p

      )

      params[[p]] <- as.integer(
        limit
      )

      dbGetQuery(

        con,

        query,

        params = params
      )

    }, error = function(e) {

      list(
        error =
          e$message
      )

    })
  }
)

# ==========================================
# UPLOADS
# ==========================================

pr$handle(

  "GET",

  "/uploads",

  function(

    status = NULL,

    limit = 100

  ) {

    tryCatch({

      con <- get_db_connection()

      on.exit(
        dbDisconnect(con)
      )

      query <- "

      SELECT

        ds.staging_id,

        ds.file_name,

        ds.file_type,

        ds.s3_path,

        COALESCE(
          p.project_name,
          'unassigned'
        )
        AS project_name,

        COALESCE(
          u.user_name,
          'unknown'
        )
        AS uploaded_by,

        ds.upload_datetime,

        ds.ingestion_status,

        ds.rows_inserted,

        ds.deferred_rows,

        ds.processing_started_at,

        ds.processing_completed_at,

        ds.processing_duration_seconds,

        ds.failed_at,

        ds.error_message

      FROM detection_staging ds

      LEFT JOIN project p
      ON ds.upload_project_id =
         p.project_id

      LEFT JOIN app_user u
      ON ds.uploaded_by_user_id =
         u.user_id

      WHERE TRUE

      "

      params <- list()

      p <- 1

      if (!is.null(status)) {

        query <- paste0(

          query,

          "

          AND ds.ingestion_status = $", p

        )

        params[[p]] <- status

        p <- p + 1
      }

      query <- paste0(

        query,

        "

        ORDER BY

          ds.upload_datetime DESC

        LIMIT $", p

      )

      params[[p]] <- as.integer(
        limit
      )

      dbGetQuery(

        con,

        query,

        params = params
      )

    }, error = function(e) {

      list(
        error =
          e$message
      )

    })
  }
)


# ==========================================
# START SERVER
# ==========================================

pr$run(

  host = "0.0.0.0",

  port = 8000
)