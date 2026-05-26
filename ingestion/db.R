library(DBI)
library(RPostgres)

source("ingestion/config.R")

get_db_connection <- function() {
  dbConnect(
    RPostgres::Postgres(),
    host = DB_HOST,
    port = DB_PORT,
    dbname = DB_NAME,
    user = DB_USER,
    password = DB_PASSWORD
  )
}