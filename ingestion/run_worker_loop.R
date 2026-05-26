source("ingestion/worker.R")

repeat {

  message("Checking for new files...")

  tryCatch({

    run_worker_once()

  }, error = function(e) {

    message("Worker loop error:")
    message(e$message)

  })

  Sys.sleep(10)
}