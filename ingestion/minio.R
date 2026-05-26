library(paws)

minio <- paws::s3(
  config = list(
    credentials = list(
      creds = list(
        access_key_id = "admin",
        secret_access_key = "password"
      )
    ),
    endpoint = "http://localhost:9000",
    region = "us-east-1",
    s3_force_path_style = TRUE
  )
)