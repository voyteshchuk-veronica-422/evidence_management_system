CREATE TABLE Categories (
    category_id SERIAL PRIMARY KEY,
    category_title VARCHAR(50) NOT NULL
);

CREATE TABLE Staff (
    staff_id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    rank VARCHAR(50),
    role VARCHAR(50)
);

CREATE TABLE Storage_locations (
    location_id SERIAL PRIMARY KEY,
    room_id VARCHAR(50) NOT NULL,
    storage_type VARCHAR(50),
    max_capacity INT
);

CREATE TABLE Cases (
    case_id SERIAL PRIMARY KEY,
    case_number VARCHAR(50) UNIQUE NOT NULL,
    filing_date DATE NOT NULL,
    case_status VARCHAR(50) NOT NULL
);

CREATE TABLE Evidence (
    version_id SERIAL PRIMARY KEY,
    evidence_id INT NOT NULL,
    case_id INT NOT NULL REFERENCES Cases(case_id),
    category_id INT REFERENCES Categories(category_id),
    title VARCHAR(255) NOT NULL,
    description TEXT,
    valid_from TIMESTAMP NOT NULL DEFAULT NOW(),
    valid_to TIMESTAMP,
    current_status BOOL DEFAULT TRUE,
    CONSTRAINT check_dates CHECK (valid_to IS NULL OR valid_to > valid_from)
);

CREATE TABLE Movement_logs (
    movement_id SERIAL PRIMARY KEY,
    evidence_id INT NOT NULL,
    staff_id INT NOT NULL REFERENCES Staff(staff_id),
    location_id INT NOT NULL REFERENCES Storage_locations(location_id),
    action_date TIMESTAMP NOT NULL DEFAULT NOW(),
    action_type VARCHAR(50) NOT NULL
);
