CREATE OR REPLACE PROCEDURE pr_transfer(ev_id INT, from_l INT, to_l INT, st_id INT) 
AS $$
DECLARE
    act_l INT;
    free INT;
BEGIN
    SELECT location_id INTO act_l
    FROM Movement_logs
    WHERE evidence_id = ev_id
    ORDER BY action_date DESC
    LIMIT 1;
    IF act_l != from_l OR act_l IS NULL THEN
        RAISE EXCEPTION 'evidence was not found where listed';
    END IF;
    SELECT (max_capacity - current_load) INTO free
    FROM storage_status
    WHERE location_id = to_l;
    IF free < 1 THEN
        RAISE EXCEPTION 'no free space';
    END IF;
    INSERT INTO Movement_logs (evidence_id, staff_id, location_id, action_date, action_type)
    VALUES (ev_id, st_id, to_l, NOW(), 'Хранение');
    RAISE NOTICE 'success';
END;
$$ LANGUAGE plpgsql;
