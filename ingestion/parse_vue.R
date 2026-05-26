library(data.table)
library(lubridate)

source("ingestion/standardize_detection_schema.R")

parse_vue <- function(file_path) {

  dt <- fread(
    file_path,
    sep = ",",
    header = TRUE,
    fill = TRUE,
    quote = "\"",
    encoding = "UTF-8"
  )

  standardized <- data.table(

    detection_time =
      as.POSIXct(
        dt$`Date and Time (UTC)`,
        tz = "UTC"
      ),

    corrected_detection_time =
      as.POSIXct(NA),

    transmitter_code =
      dt$Transmitter,

    receiver_serial_number =
      dt$Receiver,

    transmitter_sensor_type =
      NA_character_,

    transmitter_sensor_raw_value =
      as.numeric(dt$`Sensor Value`),

    transmitter_sensor_unit =
      dt$`Sensor Unit`,

    transmitter_sensor_slope =
      NA_real_,

    transmitter_sensor_intercept =
      NA_real_,

    source_format =
      "VUE"
  )

  standardized <-
    standardize_detection_schema(
      standardized
    )

  return(standardized)

}