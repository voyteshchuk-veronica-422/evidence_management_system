CREATE VIEW evidence_info AS
SELECT DISTINCT ON (e.evidence_id)
    e.evidence_id,
    e.title,
    c.case_number,
    cat.category_title,
    e.valid_from
FROM Evidence AS e
JOIN Cases AS c ON e.case_id = c.case_id
JOIN Categories AS cat ON e.category_id = cat.category_id AND e.current_status = TRUE
ORDER BY e.evidence_id, e.valid_from DESC;

CREATE MATERIALIZED VIEW storage_status AS
SELECT
    s.location_id,
    s.room_id,
    s.storage_type,
    COUNT(m.evidence_id) AS current_load,
    s.max_capacity,
    NOW() AS last_update
FROM Storage_locations AS s
LEFT JOIN (
    SELECT DISTINCT ON (evidence_id) *
    FROM Movement_logs
    ORDER BY evidence_id, action_date DESC
) AS m ON s.location_id = m.location_id AND m.action_type IN ('Прием', 'Хранение')
GROUP BY s.location_id, s.room_id, s.storage_type, s.max_capacity;