library(uuid)
library(DBI)
library(digest)

source("ingestion/db.R")
source("ingestion/minio.R")

upload_detection_file <- function(
    file_path,
    file_type,
    upload_project_id,
    uploaded_by_user_id
) {

  con <- get_db_connection()

  on.exit(
    dbDisconnect(con),
    add = TRUE
  )

  # ==========================================
  # FILE INFO
  # ==========================================

  file_name <- basename(
    file_path
  )

  file_checksum <- digest(

    file = file_path,

    algo = "sha256"
  )

  # ==========================================
  # DUPLICATE FILE CHECK
  # ==========================================

  existing <- dbGetQuery(
    con,

    "

    SELECT COUNT(*) AS n

    FROM detection_staging

    WHERE file_checksum = $1

    ",

    params = list(
      file_checksum
    )
  )

  if (existing$n[1] > 0) {

    message(
      "File already uploaded."
    )

    return(
      invisible(NULL)
    )
  }

  # ==========================================
  # VALIDATE PROJECT
  # ==========================================

  project_exists <- dbGetQuery(

    con,

    "

    SELECT 1

    FROM project

    WHERE project_id=$1

    ",

    params = list(
      upload_project_id
    )
  )

  if (nrow(project_exists) == 0) {

    stop(
      "Project not found"
    )
  }

  # ==========================================
  # VALIDATE USER
  # ==========================================

  user_exists <- dbGetQuery(

    con,

    "

    SELECT 1

    FROM app_user

    WHERE user_id=$1

    ",

    params = list(
      uploaded_by_user_id
    )
  )

  if (nrow(user_exists) == 0) {

    stop(
      "User not found"
    )
  }

  # ==========================================
  # VALIDATE USER ACCESS
  # ==========================================

  access <- dbGetQuery(

    con,

    "

    SELECT 1

    FROM project_user

    WHERE

      project_id=$1

      AND user_id=$2

    ",

    params = list(

      upload_project_id,

      uploaded_by_user_id
    )
  )

  if (nrow(access) == 0) {

    stop(
      "User does not belong to project"
    )
  }

  # ==========================================
  # GENERATE OBJECT NAME
  # ==========================================

  object_name <- paste0(

    UUIDgenerate(),

    "_",

    file_name
  )

  # ==========================================
  # UPLOAD TO MINIO
  # ==========================================

  minio$put_object(

    Bucket = "detections",

    Key = object_name,

    Body = file_path
  )

  # ==========================================
  # STORE STAGING RECORD
  # ==========================================

  dbExecute(

    con,

    "

    INSERT INTO detection_staging (

        file_name,

        file_type,

        s3_path,

        upload_project_id,

        uploaded_by_user_id,

        ingestion_status,

        file_checksum

    )

    VALUES (

        $1,
        $2,
        $3,
        $4,
        $5,

        'pending',

        $6

    )

    ",

    params = list(

      file_name,

      file_type,

      object_name,

      upload_project_id,

      uploaded_by_user_id,

      file_checksum
    )
  )

  message(
    "Upload complete."
  )

  invisible(
    object_name
  )
}