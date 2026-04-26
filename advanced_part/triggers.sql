CREATE OR REPLACE FUNCTION fn_delete_active()
RETURNS TRIGGER AS $$
BEGIN
    IF (SELECT case_status FROM Cases WHERE case_id = OLD.case_id) = 'В производстве' THEN
        RAISE EXCEPTION 'active case deletion is forbidden';
    END IF;
    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_delete_active
BEFORE DELETE ON Evidence
FOR EACH ROW EXECUTE FUNCTION fn_delete_active();

CREATE OR REPLACE FUNCTION fn_change_case()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.case_id != NEW.case_id THEN
        RAISE EXCEPTION 'active evidence transfer is forbidden';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER tr_change_case
BEFORE UPDATE ON Evidence
FOR EACH ROW EXECUTE FUNCTION fn_change_case();

