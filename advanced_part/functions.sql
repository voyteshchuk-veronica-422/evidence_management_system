CREATE OR REPLACE FUNCTION fn_where(id INT)
RETURNS TEXT AS $$ 
DECLARE 
    info TEXT;
BEGIN
    SELECT s.room_id
    INTO info
    FROM Movement_logs AS m
    JOIN Storage_locations AS s ON m.location_id = s.location_id
    WHERE m.evidence_id = id
    ORDER BY m.action_date DESC
    LIMIT 1;
    IF info IS NULL THEN
        RETURN 'not found';
    END IF;
    RETURN info;
END;
$$ LANGUAGE plpgsql;
    
CREATE OR REPLACE FUNCTION fn_strange_act(bcoef FLOAT DEFAULT 2.0)
RETURNS TABLE (
    eid INT,
    etitle VARCHAR(255),
    moves BIGINT,
    avg_moves NUMERIC,
    coeff NUMERIC
) AS $$
BEGIN
    RETURN QUERY
    WITH stat AS (
        SELECT
            e.evidence_id,
            e.title,
            e.category_id,
            COUNT(m.movement_id) as curr,
            AVG(COUNT(m.movement_id)) OVER(PARTITION BY e.category_id) as cavg
        FROM Evidence as e
        LEFT JOIN Movement_logs as m ON e.evidence_id = m.evidence_id
        GROUP BY e.evidence_id, e.title, e.category_id
    )
    SELECT
        s.evidence_id,
        s.title,
        s.curr,
        s.cavg,
        s.curr / NULLIF(s.cavg, 0) as coeff
    FROM stat AS s
    WHERE s.curr > s.cavg * bcoef AND s.curr > 7
    ORDER BY coeff DESC;
END;
$$ LANGUAGE plpgsql;