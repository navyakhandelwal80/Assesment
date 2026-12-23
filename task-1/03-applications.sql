
-- Task 1: Placement Portal Applications
-- Database: PostgreSQL

-- 1. Create applications table

CREATE TABLE IF NOT EXISTS applications (
    student_id VARCHAR(50) NOT NULL,
    job_id VARCHAR(50) NOT NULL,

    status VARCHAR(20) NOT NULL
        DEFAULT 'SUBMITTED',

    submitted_at TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT valid_application_status
        CHECK (
            status IN (
                'PENDING',
                'SUBMITTED',
                'REJECTED',
                'WITHDRAWN'
            )
        ),

    -- One application per student per job
    CONSTRAINT unique_student_job
        UNIQUE (student_id, job_id)
);


-- 2. Safe application insertion

-- $1 = student_id
-- $2 = job_id

INSERT INTO applications (
    student_id,
    job_id,
    status
)
VALUES (
    $1,
    $2,
    'SUBMITTED'
)
ON CONFLICT (student_id, job_id)
DO NOTHING
RETURNING
    student_id,
    job_id,
    status,
    submitted_at;


-- 3. Retrieve latest 20 applications for one job

-- $1 = job_id

SELECT
    student_id,
    job_id,
    status,
    submitted_at
FROM applications
WHERE job_id = $1
ORDER BY
    submitted_at DESC,
    student_id DESC
LIMIT 20;


-- 4. Index to support latest-20 query

CREATE INDEX IF NOT EXISTS
    idx_applications_job_latest
ON applications (
    job_id,
    submitted_at DESC,
    student_id DESC
)
INCLUDE (status);


-- 5. Check the application records

SELECT COUNT(*)
FROM applications;

-- 6. Verify duplicates do not exist

SELECT
    student_id,
    job_id,
    COUNT(*)
FROM applications
GROUP BY student_id, job_id
HAVING COUNT(*) > 1;
