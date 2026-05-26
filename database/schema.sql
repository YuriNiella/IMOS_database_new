-- =====================================================
-- EXTENSIONS
-- =====================================================

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =====================================================
-- ORGANISATIONS / PROJECTS
-- =====================================================

CREATE TABLE organisation (

    org_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    name TEXT
    NOT NULL
);

CREATE TABLE project (

    project_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    org_id UUID
    REFERENCES organisation(org_id),

    project_name TEXT
    NOT NULL,

    status TEXT,

    approved BOOLEAN
    DEFAULT FALSE
);

-- =====================================================
-- USERS
-- =====================================================

CREATE TABLE app_user (

    user_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    username TEXT
    NOT NULL
    UNIQUE,

    email TEXT
    UNIQUE,

    role TEXT
);

CREATE TABLE project_user (

    project_id UUID
    NOT NULL

    REFERENCES project(project_id),

    user_id UUID
    NOT NULL

    REFERENCES app_user(user_id),

    role TEXT
    DEFAULT 'member',

    PRIMARY KEY (
        project_id,
        user_id
    )
);

-- =====================================================
-- SPATIAL STRUCTURE
-- =====================================================

CREATE TABLE installation (

    installation_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    org_id UUID
    REFERENCES organisation(org_id),

    name TEXT
);

CREATE TABLE station (

    station_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    installation_id UUID
    REFERENCES installation(installation_id),

    name TEXT,

    location GEOGRAPHY(
        POINT,
        4326
    )
);

-- =====================================================
-- DEVICES
-- =====================================================

CREATE TABLE receiver (

    receiver_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    device_project_id UUID
    REFERENCES project(project_id),

    receiver_serial_number TEXT
    UNIQUE,

    created_at TIMESTAMP
    DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE transmitter (

    transmitter_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    transmitter_code TEXT
    UNIQUE,

    transmitter_type TEXT,

    sensor_type TEXT,

    estimated_battery_life INTEGER,

    dual_sensor BOOLEAN
    DEFAULT FALSE,

    device_project_id UUID
    REFERENCES project(project_id),

    created_at TIMESTAMP
    DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- DEPLOYMENTS
-- =====================================================

CREATE TABLE receiver_deployment (

    receiver_deployment_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    receiver_id UUID
    REFERENCES receiver(receiver_id),

    project_id UUID
    REFERENCES project(project_id),

    station_id UUID
    REFERENCES station(station_id),

    deployment_datetime TIMESTAMP,

    recovery_datetime TIMESTAMP,

    location GEOGRAPHY(
        POINT,
        4326
    ),

    CONSTRAINT receiver_deployment_unique

    UNIQUE (
        receiver_id,
        deployment_datetime
    )
);

CREATE TABLE transmitter_deployment (

    transmitter_deployment_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    transmitter_id UUID
    REFERENCES transmitter(transmitter_id),

    project_id UUID
    REFERENCES project(project_id),

    deployment_datetime TIMESTAMP,

    recovery_datetime TIMESTAMP,

    CONSTRAINT transmitter_deployment_unique

    UNIQUE (
        transmitter_id,
        deployment_datetime
    )
);

-- =====================================================
-- EMBARGO
-- =====================================================

CREATE TABLE embargo (

    embargo_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    transmitter_deployment_id UUID
    REFERENCES transmitter_deployment(
        transmitter_deployment_id
    ),

    start_date DATE,

    expiry_date DATE,

    approved BOOLEAN
    DEFAULT FALSE
);

-- =====================================================
-- DETECTIONS
-- =====================================================

CREATE TABLE detection (

    detection_id BIGSERIAL,

    transmitter_deployment_id UUID
    REFERENCES transmitter_deployment(
        transmitter_deployment_id
    ),

    receiver_deployment_id UUID
    REFERENCES receiver_deployment(
        receiver_deployment_id
    ),

    detection_time TIMESTAMP
    NOT NULL,

    signal_strength REAL,

    PRIMARY KEY (
        detection_id,
        detection_time
    )

)
PARTITION BY RANGE (
    detection_time
);

-- =====================================================
-- DEFERRED DETECTIONS
-- =====================================================

CREATE TABLE deferred_detection (

    deferred_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    detection_time TIMESTAMP,

    transmitter_code TEXT,

    receiver_serial_number TEXT,

    matched_receiver BOOLEAN
    DEFAULT FALSE,

    matched_transmitter BOOLEAN
    DEFAULT FALSE,

    valid_receiver_window BOOLEAN
    DEFAULT FALSE,

    valid_transmitter_window BOOLEAN
    DEFAULT FALSE,

    resolved BOOLEAN
    DEFAULT FALSE,

    resolved_at TIMESTAMP,

    retry_count INTEGER
    DEFAULT 0,

    last_retry TIMESTAMP
);

CREATE INDEX idx_deferred_transmitter
ON deferred_detection(
    transmitter_code
);

CREATE INDEX idx_deferred_receiver
ON deferred_detection(
    receiver_serial_number
);

CREATE INDEX idx_deferred_resolved
ON deferred_detection(
    resolved
);

-- =====================================================
-- STAGING / INGESTION
-- =====================================================

CREATE TABLE detection_staging (

    staging_id UUID
    PRIMARY KEY

    DEFAULT gen_random_uuid(),

    file_name TEXT,

    file_type TEXT,

    s3_path TEXT,

    upload_project_id UUID
    REFERENCES project(project_id),

    uploaded_by_user_id UUID
    REFERENCES app_user(user_id),

    upload_datetime TIMESTAMP
    DEFAULT CURRENT_TIMESTAMP,

    ingestion_status TEXT
    DEFAULT 'pending',

    file_checksum TEXT,

    processing_started_at TIMESTAMP,

    processing_completed_at TIMESTAMP,

    processing_duration_seconds DOUBLE PRECISION,

    rows_inserted INTEGER,

    deferred_rows INTEGER,

    failed_at TIMESTAMP,

    error_message TEXT
);