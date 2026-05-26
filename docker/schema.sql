CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- =========================================================
-- ORGANISATIONS
-- =========================================================

CREATE TABLE organisation (
    organisation_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_name TEXT NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- USERS
-- =========================================================

CREATE TABLE app_user (
    user_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    is_admin BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- PROJECTS
-- =========================================================

CREATE TABLE project (
    project_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    organisation_id UUID REFERENCES organisation(organisation_id),

    project_name TEXT NOT NULL,
    project_description TEXT,

    approved BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE project_user (
    project_id UUID REFERENCES project(project_id),
    user_id UUID REFERENCES app_user(user_id),

    project_role TEXT,

    PRIMARY KEY (project_id, user_id)
);

-- =========================================================
-- SPECIES
-- =========================================================

CREATE TABLE species (

    species_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    common_name TEXT,
    scientific_name TEXT NOT NULL,

    caab_species_id TEXT,
    worms_aphia_id TEXT,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- INSTALLATIONS + STATIONS
-- =========================================================

CREATE TABLE installation (

    installation_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    project_id UUID REFERENCES project(project_id),

    installation_name TEXT NOT NULL,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE station (

    station_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    installation_id UUID REFERENCES installation(installation_id),

    station_name TEXT NOT NULL,

    location GEOGRAPHY(POINT, 4326),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- RECEIVERS
-- =========================================================

CREATE TABLE receiver (

    receiver_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    receiver_name TEXT,
    receiver_serial_number TEXT UNIQUE NOT NULL,

    receiver_transmitter_id TEXT,

    device_project_id UUID REFERENCES project(project_id),

    receiver_status TEXT,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- RECEIVER DEPLOYMENTS
-- =========================================================

CREATE TABLE receiver_deployment (

    receiver_deployment_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    receiver_id UUID REFERENCES receiver(receiver_id),

    deployment_project_id UUID REFERENCES project(project_id),

    station_id UUID REFERENCES station(station_id),

    deployment_datetime TIMESTAMP NOT NULL,
    recovery_datetime TIMESTAMP,

    active BOOLEAN DEFAULT TRUE,

    depth_below_surface REAL,

    location GEOGRAPHY(POINT, 4326),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- TRANSMITTERS
-- =========================================================

CREATE TABLE transmitter (

    transmitter_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    transmitter_code TEXT UNIQUE NOT NULL,

    transmitter_type TEXT,

    transmitter_serial_number TEXT,

    estimated_battery_life INTEGER,

    dual_sensor BOOLEAN DEFAULT FALSE,

    sensor_type TEXT,

    device_project_id UUID REFERENCES project(project_id),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- TRANSMITTER DEPLOYMENTS
-- =========================================================

CREATE TABLE transmitter_deployment (

    transmitter_deployment_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    transmitter_id UUID REFERENCES transmitter(transmitter_id),

    deployment_project_id UUID REFERENCES project(project_id),

    species_id UUID REFERENCES species(species_id),

    animal_sex TEXT,

    deployment_datetime TIMESTAMP NOT NULL,
    recovery_datetime TIMESTAMP,

    location GEOGRAPHY(POINT, 4326),

    transmitter_status TEXT,

    embargo_active BOOLEAN DEFAULT FALSE,
    embargo_expiry_date DATE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- DETECTIONS
-- =========================================================

CREATE TABLE detection (

    detection_id BIGSERIAL,

    detection_time TIMESTAMP NOT NULL,
    corrected_detection_time TIMESTAMP,

    transmitter_deployment_id UUID
        REFERENCES transmitter_deployment(transmitter_deployment_id),

    receiver_deployment_id UUID
        REFERENCES receiver_deployment(receiver_deployment_id),

    transmitter_sensor_type TEXT,
    transmitter_sensor_raw_value REAL,
    transmitter_sensor_unit TEXT,
    transmitter_sensor_slope REAL,
    transmitter_sensor_intercept REAL,

    source_format TEXT,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (detection_id, detection_time)

) PARTITION BY RANGE (detection_time);

-- =========================================================
-- INGESTION STAGING
-- =========================================================

CREATE TABLE detection_staging (

    staging_id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    file_name TEXT,
    file_type TEXT,

    s3_path TEXT,

    upload_project_id UUID REFERENCES project(project_id),

    upload_datetime TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    ingestion_status TEXT DEFAULT 'pending',

    error_message TEXT
);
