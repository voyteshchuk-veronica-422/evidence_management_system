SELECT 
    e.title, 
    c.case_number, 
    cat.category_title, 
    e.valid_from
FROM Evidence e
JOIN Cases c ON e.case_id = c.case_id
JOIN Categories cat ON e.category_id = cat.category_id
WHERE c.case_status = 'В производстве' 
  AND e.current_status = TRUE
ORDER BY e.valid_from DESC;

SELECT 
    l.storage_type,
    COUNT(DISTINCT l.location_id) AS total_rooms,
    SUM(l.max_capacity) AS total_capacity,
    COUNT(DISTINCT m.evidence_id) AS total_items,
    ROUND((COUNT(DISTINCT m.evidence_id)::numeric / NULLIF(SUM(l.max_capacity), 0)) * 100, 2) AS total_load_percent
FROM Storage_locations l
LEFT JOIN Movement_logs m ON l.location_id = m.location_id
GROUP BY l.storage_type
ORDER BY total_load_percent DESC;

SELECT 
    s.full_name,
    s.rank,
    COUNT(m.movement_id) AS total_operations,
    MAX(m.action_date) AS last_activity
FROM Staff s
JOIN Movement_logs m ON s.staff_id = m.staff_id
GROUP BY s.staff_id, s.full_name, s.rank
ORDER BY total_operations DESC;

SELECT 
    m.action_date,
    m.action_type,
    s.full_name,
    l.room_id,
    e.title
FROM Movement_logs m
JOIN Staff s ON m.staff_id = s.staff_id
JOIN Storage_locations l ON m.location_id = l.location_id
JOIN (SELECT DISTINCT evidence_id, title FROM Evidence) e ON m.evidence_id = e.evidence_id
WHERE e.title = 'Пистолет ПМ'
ORDER BY m.action_date ASC;

SELECT 
    cat.category_title,
    COUNT(e.version_id) AS total_versions,
    COUNT(DISTINCT e.evidence_id) AS unique_items
FROM Categories cat
LEFT JOIN Evidence e ON cat.category_id = e.category_id
GROUP BY cat.category_id, cat.category_title
ORDER BY unique_items DESC;

SELECT 
    e.evidence_id, 
    e.title, 
    e.valid_from 
FROM Evidence e
LEFT JOIN Movement_logs m ON e.evidence_id = m.evidence_id
WHERE m.movement_id IS NULL;

SELECT 
    m.action_date, 
    s.full_name, 
    m.action_type, 
    e.title
FROM Movement_logs m
JOIN Staff s ON m.staff_id = s.staff_id
JOIN Evidence e ON m.evidence_id = e.evidence_id
WHERE m.action_date >= NOW() - INTERVAL '1 day'
ORDER BY m.action_date DESC;

SELECT 
    l.room_id, 
    l.storage_type, 
    l.max_capacity
FROM Storage_locations l
WHERE l.max_capacity > (SELECT AVG(max_capacity) FROM Storage_locations)
ORDER BY l.max_capacity DESC;

SELECT 
    e.title, 
    c.case_number, 
    AGE(NOW(), e.valid_from) AS storage_duration
FROM Evidence e
JOIN Cases c ON e.case_id = c.case_id
WHERE e.current_status = TRUE 
  AND e.valid_from < NOW() - INTERVAL '30 days';

SELECT 
    l.room_id,
    COUNT(DISTINCT m.evidence_id) AS items_count,
    l.max_capacity,
    CASE 
        WHEN l.max_capacity = 0 OR l.max_capacity IS NULL THEN 'Не указана capacity'
        WHEN COUNT(DISTINCT m.evidence_id) = 0 THEN 'Пусто'
        WHEN (COUNT(DISTINCT m.evidence_id)::numeric / l.max_capacity) <= 0.3 THEN 'Мало загруженный'
        WHEN (COUNT(DISTINCT m.evidence_id)::numeric / l.max_capacity) <= 0.7 THEN 'Средне загруженный'
        ELSE 'Сильно загруженный'
    END AS load_status
FROM Storage_locations l
LEFT JOIN Movement_logs m ON l.location_id = m.location_id
GROUP BY l.location_id, l.room_id, l.max_capacity;
