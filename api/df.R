library(DBI)

get_api_connection <- function() {

  dbConnect(

    RPostgres::Postgres(),

    host="localhost",

    port=5432,

    dbname="telemetry",

    user="telemetry_user",

    password=Sys.getenv(
      "POSTGRES_PASSWORD"
    )
  )
}