library(data.table)

source("ingestion/standardize_detection_schema.R")

parse_fathom <- function(file_path) {

  lines <- readLines(file_path)

  # ==========================================
  # FIND DET_DESC
  # ==========================================

  det_desc_idx <- grep("^DET_DESC", lines)

  if (length(det_desc_idx) == 0) {

    stop("DET_DESC row not found")
  }

  # ==========================================
  # EXTRACT HEADERS
  # ==========================================

  header_line <- lines[det_desc_idx]

  headers <- strsplit(
    header_line,
    ","
  )[[1]]

  headers <- trimws(headers)

  headers <- headers[-1]


  # ==========================================
  # FIND DET ROWS
  # ==========================================

  det_idx <- grep("^DET,", lines)

  if (length(det_idx) == 0) {

    stop("No DET rows found")
  }

  det_lines <- lines[det_idx]

  # ==========================================
  # REMOVE DET PREFIX
  # ==========================================

  det_lines <- sub("^DET,", "", det_lines)

  # ==========================================
  # READ DET TABLE
  # ==========================================

  det_text <- paste(
    c(
      paste(headers, collapse = ","),
      det_lines
    ),
    collapse = "\n"
  )

  det_rows <- fread(
    text = det_text
  )

  # ==========================================
  # STANDARDIZE
  # ==========================================

  standardized <- data.table(

    detection_time =
      as.POSIXct(
        det_rows$Time,
        tz = "UTC"
      ),

    corrected_detection_time =
      as.POSIXct(NA),

    transmitter_code =
      det_rows$`Full ID`,

    receiver_serial_number = paste0(
      gsub(
        "-69$",
        "",
        det_rows$Model
      ),
      "-",
      as.character(
        det_rows$`Serial Number`
      )
    ),

    transmitter_sensor_type =
      NA_character_,

    transmitter_sensor_raw_value =
      NA_real_,

    transmitter_sensor_unit =
      NA_character_,

    transmitter_sensor_slope =
      NA_real_,

    transmitter_sensor_intercept =
      NA_real_,

    source_format =
      "FATHOM"
  )

  standardized <-
    standardize_detection_schema(
      standardized
    )

  return(standardized)
}