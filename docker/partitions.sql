-- =====================================================
-- 2023 PARTITIONS
-- =====================================================

CREATE TABLE detection_2023_q1
PARTITION OF detection
FOR VALUES FROM ('2023-01-01') TO ('2023-04-01');

CREATE TABLE detection_2023_q2
PARTITION OF detection
FOR VALUES FROM ('2023-04-01') TO ('2023-07-01');

CREATE TABLE detection_2023_q3
PARTITION OF detection
FOR VALUES FROM ('2023-07-01') TO ('2023-10-01');

CREATE TABLE detection_2023_q4
PARTITION OF detection
FOR VALUES FROM ('2023-10-01') TO ('2024-01-01');

-- =====================================================
-- 2024 PARTITIONS
-- =====================================================

CREATE TABLE detection_2024_q1
PARTITION OF detection
FOR VALUES FROM ('2024-01-01') TO ('2024-04-01');

CREATE TABLE detection_2024_q2
PARTITION OF detection
FOR VALUES FROM ('2024-04-01') TO ('2024-07-01');

CREATE TABLE detection_2024_q3
PARTITION OF detection
FOR VALUES FROM ('2024-07-01') TO ('2024-10-01');

CREATE TABLE detection_2024_q4
PARTITION OF detection
FOR VALUES FROM ('2024-10-01') TO ('2025-01-01');

-- =====================================================
-- 2025 PARTITIONS
-- =====================================================

CREATE TABLE detection_2025_q1
PARTITION OF detection
FOR VALUES FROM ('2025-01-01') TO ('2025-04-01');

CREATE TABLE detection_2025_q2
PARTITION OF detection
FOR VALUES FROM ('2025-04-01') TO ('2025-07-01');

CREATE TABLE detection_2025_q3
PARTITION OF detection
FOR VALUES FROM ('2025-07-01') TO ('2025-10-01');

CREATE TABLE detection_2025_q4
PARTITION OF detection
FOR VALUES FROM ('2025-10-01') TO ('2026-01-01');

-- =====================================================
-- 2026 PARTITIONS
-- =====================================================

CREATE TABLE detection_2026_q1
PARTITION OF detection
FOR VALUES FROM ('2026-01-01') TO ('2026-04-01');

CREATE TABLE detection_2026_q2
PARTITION OF detection
FOR VALUES FROM ('2026-04-01') TO ('2026-07-01');

CREATE TABLE detection_2026_q3
PARTITION OF detection
FOR VALUES FROM ('2026-07-01') TO ('2026-10-01');

CREATE TABLE detection_2026_q4
PARTITION OF detection
FOR VALUES FROM ('2026-10-01') TO ('2027-01-01');