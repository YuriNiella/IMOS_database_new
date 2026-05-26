library(DBI)
library(glue)

create_detection_partitions <- function(
    con,
    start_date,
    end_date
) {

  start_date <- as.Date(start_date)
  end_date <- seq(
    as.Date(end_date),
    by = "3 months",
    length.out = 5
  )[5]

  start_year <- as.integer(
    format(start_date, "%Y")
  )

  end_year <- as.integer(
    format(end_date, "%Y")
  )

  quarter_starts <- as.Date(character())

  for (year in start_year:end_year) {

    quarter_starts <- c(

      quarter_starts,

      as.Date(paste0(year, "-01-01")),
      as.Date(paste0(year, "-04-01")),
      as.Date(paste0(year, "-07-01")),
      as.Date(paste0(year, "-10-01"))
    )
  }

  quarter_starts <- quarter_starts[
    quarter_starts <= end_date
  ]

  for (q_start_raw in quarter_starts) {

    q_start <- as.Date(
      q_start_raw,
      origin = "1970-01-01"
    )

    q_month <- as.integer(
      format(q_start, "%m")
    )

    quarter <- ((q_month - 1) %/% 3) + 1

    year <- as.integer(
      format(q_start, "%Y")
    )

    q_end <- seq(
      q_start,
      by = "3 months",
      length.out = 2
    )[2]

    partition_name <- glue(
      "detection_{year}_q{quarter}"
    )

    sql <- glue("

      CREATE TABLE IF NOT EXISTS {partition_name}
      PARTITION OF detection
      FOR VALUES FROM ('{q_start}')
      TO ('{q_end}')

    ")

    dbExecute(con, sql)
  }
}
