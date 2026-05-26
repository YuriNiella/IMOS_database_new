library(DBI)
library(data.table)

source("ingestion/db.R")
source("ingestion/parse_vue.R")
source("ingestion/parse_fathom.R")
source("ingestion/standardize_detections.R")
source("ingestion/match_deployments.R")
source("ingestion/insert_detections.R")
source("ingestion/upload_to_minio.R")
source("ingestion/minio.R")
source("ingestion/write_deferred_detections.R")

process_file <- function(con, file_path, file_type) {

  message(paste("Processing:", file_path))

  # ==============================
  # PARSE
  # ==============================

  if (file_type == "VUE") {

    dt <- parse_vue(file_path)

  } else if (file_type == "FATHOM") {

    dt <- parse_fathom(file_path)

  } else {

    stop("Unknown file type")
  }

  # ==============================
  # STANDARDIZE
  # ==============================

  dt <- standardize_detections(dt)

  print(range(dt$detection_time))

  # ==========================================
  # MATCH DEPLOYMENTS
  # ==========================================

  dt <- match_deployments(
    con,
    dt
  )

  # ==========================================
  # SPLIT VALID / DEFERRED
  # ==========================================

  matched_dt <- dt[
    matched_receiver == TRUE &
    matched_transmitter == TRUE &
    valid_receiver_window == TRUE &
    valid_transmitter_window == TRUE
  ]

  deferred_dt <- dt[
    !(

      matched_receiver == TRUE &
      matched_transmitter == TRUE &
      valid_receiver_window == TRUE &
      valid_transmitter_window == TRUE

    )
  ]

  message(
    paste(
      "Matched detections:",
      nrow(matched_dt)
    )
  )

  message(
    paste(
      "Deferred detections:",
      nrow(deferred_dt)
    )
  )

  # ==========================================
  # WRITE DEFERRED DETECTIONS
  # ==========================================

  write_deferred_detections(
    con,
    deferred_dt,
    basename(file_path)
  )

  # ==========================================
  # INSERT VALID DETECTIONS
  # ==========================================

  insert_detections(
    con,
    matched_dt
  )

  # ==========================================
  # RETURN METRICS
  # ==========================================

  return(list(

    rows_inserted = nrow(matched_dt),

    deferred_rows = nrow(deferred_dt)
  ))
}

run_worker_once <- function() {

  con <- get_db_connection()

  staging <- dbGetQuery(con, "

    SELECT *
    FROM detection_staging
    WHERE ingestion_status = 'pending'
    ORDER BY upload_datetime
    LIMIT 1

  ")

  if (nrow(staging) == 0) {

    message("No pending files.")

    dbDisconnect(con)

    return(invisible(NULL))
  }

  row <- staging[1, ]

  # ==========================================
  # START PROCESSING AUDIT
  # ==========================================

  start_time <- Sys.time()

  dbExecute(con, "

    UPDATE detection_staging

    SET

      ingestion_status = 'processing',

      processing_started_at = $1,

      error_message = NULL

    WHERE staging_id = $2

  ", params = list(

    start_time,
    row$staging_id
  ))

  tryCatch({

    # ==========================================
    # DOWNLOAD FROM MINIO
    # ==========================================

    temp_file <- tempfile(fileext = ".csv")

    obj <- minio$get_object(
      Bucket = "detections",
      Key = row$s3_path
    )

    raw_data <- obj$Body

    if (inherits(raw_data, "rawConnection")) {

      raw_data <- readBin(
        raw_data,
        "raw",
        n = 1e8
      )
    }

    writeBin(raw_data, temp_file)

    message(
      paste(
        "Downloaded object:",
        row$s3_path
      )
    )

    message(
      paste(
        "Temp file:",
        temp_file
      )
    )

    message(
      paste(
        "File size:",
        file.info(temp_file)$size
      )
    )

    # ==========================================
    # PROCESS FILE
    # ==========================================

    result <- process_file(
      con,
      file_path = temp_file,
      file_type = row$file_type
    )

    # ==========================================
    # SUCCESS AUDIT
    # ==========================================

    end_time <- Sys.time()

    duration_seconds <-
      as.numeric(
        difftime(
          end_time,
          start_time,
          units = "secs"
        )
      )

    dbExecute(con, "

      UPDATE detection_staging

      SET

        ingestion_status = 'completed',

        processing_completed_at = $1,

        processing_duration_seconds = $2,

        rows_inserted = $3,

        deferred_rows = $4,

        error_message = NULL

      WHERE staging_id = $5

    ", params = list(

      end_time,
      duration_seconds,
      result$rows_inserted,
      result$deferred_rows,
      row$staging_id
    ))

  }, error = function(e) {

    # ==========================================
    # FAILURE AUDIT
    # ==========================================

    end_time <- Sys.time()

    duration_seconds <-
      as.numeric(
        difftime(
          end_time,
          start_time,
          units = "secs"
        )
      )

    message("Error:")
    message(conditionMessage(e))

    dbExecute(con, "

      UPDATE detection_staging

      SET

        ingestion_status = 'failed',

        failed_at = $1,

        processing_duration_seconds = $2,

        error_message = $3

      WHERE staging_id = $4

    ", params = list(

      end_time,
      duration_seconds,
      as.character(e$message),
      row$staging_id
    ))
  })

  dbDisconnect(con)
}