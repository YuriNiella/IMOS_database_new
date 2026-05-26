# Detection indexes
CREATE INDEX idx_detection_tx ON detection(transmitter_deployment_id);
CREATE INDEX idx_detection_rx ON detection(receiver_deployment_id);
CREATE INDEX idx_detection_time ON detection(detection_time);

# Deployment indexes
CREATE INDEX idx_tx_project ON transmitter_deployment(project_id);
CREATE INDEX idx_rx_project ON receiver_deployment(project_id);
CREATE INDEX idx_rx_station ON receiver_deployment(station_id);

# Embargo lookup
CREATE INDEX idx_embargo_tx ON embargo(transmitter_deployment_id);
CREATE INDEX idx_embargo_expiry ON embargo(expiry_date);

# Spatial indexes
CREATE INDEX idx_station_geom ON station USING GIST(location);
CREATE INDEX idx_rx_geom ON receiver_deployment USING GIST(location);
