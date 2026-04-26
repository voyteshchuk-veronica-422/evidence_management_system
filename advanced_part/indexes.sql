CREATE INDEX act_case
ON Cases (case_id) 
WHERE case_status = 'В производстве';

CREATE INDEX mov_chrono
ON Movement_logs (evidence_id, action_date DESC);