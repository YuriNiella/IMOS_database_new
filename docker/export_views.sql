CREATE OR REPLACE VIEW vw_detection_export_raw AS

SELECT

    -- =====================================================
    -- DETECTION
    -- =====================================================

    d.detection_time AS detection_datetime,

    d.corrected_detection_time
        AS detection_corrected_datetime,

    -- =====================================================
    -- TRANSMITTER
    -- =====================================================

    t.transmitter_id,

    t.transmitter_code AS tag_id,

    td.transmitter_deployment_id,

    -- =====================================================
    -- PROJECTS
    -- =====================================================

    transmitter_device_project.project_name
        AS tag_device_project_name,

    transmitter_deployment_project.project_name
        AS tag_deployment_project_name,

    -- =====================================================
    -- SPECIES
    -- =====================================================

    s.common_name
        AS species_common_name,

    s.scientific_name
        AS species_scientific_name,

    s.caab_species_id
        AS CAAB_species_id,

    s.worms_aphia_id
        AS WORMS_species_aphia_id,

    td.animal_sex,

    -- =====================================================
    -- RECEIVER PROJECT
    -- =====================================================

    receiver_deployment_project.project_name
        AS receiver_project_name,

    -- =====================================================
    -- INSTALLATION + STATION
    -- =====================================================

    i.installation_name,

    st.station_name,

    -- =====================================================
    -- RECEIVER
    -- =====================================================

    r.receiver_id,

    r.receiver_name,

    rd.receiver_deployment_id,

    ST_X(rd.location::geometry)
        AS receiver_deployment_longitude,

    ST_Y(rd.location::geometry)
        AS receiver_deployment_latitude,

    -- =====================================================
    -- SENSOR
    -- =====================================================

    d.transmitter_sensor_type,

    d.transmitter_sensor_raw_value,

    d.transmitter_sensor_unit,

    d.transmitter_sensor_slope,

    d.transmitter_sensor_intercept,

    -- =====================================================
    -- TRANSMITTER METADATA
    -- =====================================================

    t.transmitter_type,

    t.transmitter_serial_number,

    t.estimated_battery_life
        AS transmitter_estimated_battery_life,

    td.transmitter_status,

    ST_X(td.location::geometry)
        AS transmitter_deployment_longitude,

    ST_Y(td.location::geometry)
        AS transmitter_deployment_latitude,

    td.deployment_datetime
        AS transmitter_deployment_datetime,

    t.dual_sensor
        AS transmitter_dual_sensor,

    -- =====================================================
    -- EMBARGO
    -- =====================================================

    td.embargo_expiry_date
        AS embargo_date,

    -- =====================================================
    -- INTERNAL PERMISSION FIELDS
    -- =====================================================

    td.embargo_active,

    td.deployment_project_id

FROM detection d

LEFT JOIN transmitter_deployment td
    ON d.transmitter_deployment_id =
       td.transmitter_deployment_id

LEFT JOIN transmitter t
    ON td.transmitter_id =
       t.transmitter_id

LEFT JOIN species s
    ON td.species_id =
       s.species_id

LEFT JOIN receiver_deployment rd
    ON d.receiver_deployment_id =
       rd.receiver_deployment_id

LEFT JOIN receiver r
    ON rd.receiver_id =
       r.receiver_id

LEFT JOIN station st
    ON rd.station_id =
       st.station_id

LEFT JOIN installation i
    ON st.installation_id =
       i.installation_id

LEFT JOIN project transmitter_device_project
    ON t.device_project_id =
       transmitter_device_project.project_id

LEFT JOIN project transmitter_deployment_project
    ON td.deployment_project_id =
       transmitter_deployment_project.project_id

LEFT JOIN project receiver_deployment_project
    ON rd.deployment_project_id =
       receiver_deployment_project.project_id;