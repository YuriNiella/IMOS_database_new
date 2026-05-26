CREATE TABLE deferred_detection (

    deferred_id BIGSERIAL PRIMARY KEY,

    detection_time TIMESTAMP,

    transmitter_code TEXT,
    receiver_serial_number TEXT,

    source_format TEXT,

    failure_reason TEXT,

    matched_transmitter BOOLEAN DEFAULT FALSE,
    matched_receiver BOOLEAN DEFAULT FALSE,

    original_file_name TEXT,

    retry_count INTEGER DEFAULT 0,

    first_seen TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    last_retry TIMESTAMP,

    resolved BOOLEAN DEFAULT FALSE,

    resolved_at TIMESTAMP
);


