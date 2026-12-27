-- Hazem Saeed | SQL Server portfolio sample
-- Self-contained fictional records. No database objects are created or changed.
-- Scope: one scheduled daytime shift per employee. Multiple punches are
-- flagged for review, never automatically classified as absences.
;WITH Shifts(employee_id, work_date) AS (
    SELECT 101, '2026-05-04'
    UNION ALL SELECT 102, '2026-05-04'
    UNION ALL SELECT 103, '2026-05-04'
    UNION ALL SELECT 104, '2026-05-04'
), Punches(employee_id, work_date, direction, punch_time) AS (
    SELECT 101, '2026-05-04', 'IN',  '08:00'
    UNION ALL SELECT 101, '2026-05-04', 'OUT', '16:00'
    UNION ALL SELECT 102, '2026-05-04', 'IN',  '08:10'
    UNION ALL SELECT 104, '2026-05-04', 'IN',  '08:05'
    UNION ALL SELECT 104, '2026-05-04', 'IN',  '08:05'
    UNION ALL SELECT 104, '2026-05-04', 'OUT', '16:15'
), Daily AS (
    SELECT s.employee_id, s.work_date,
           COUNT(p.employee_id) AS punch_count,
           MIN(CASE WHEN p.direction = 'IN' THEN p.punch_time END) AS first_in,
           MAX(CASE WHEN p.direction = 'OUT' THEN p.punch_time END) AS last_out
    FROM Shifts AS s
    LEFT JOIN Punches AS p
        ON p.employee_id = s.employee_id AND p.work_date = s.work_date
    GROUP BY s.employee_id, s.work_date
)
SELECT employee_id, work_date, first_in, last_out, punch_count,
       CASE WHEN punch_count = 0 THEN 'No punches'
            WHEN first_in IS NULL THEN 'Missing IN'
            WHEN last_out IS NULL THEN 'Missing OUT'
            WHEN punch_count <> 2 OR first_in >= last_out THEN 'Review sequence'
            ELSE 'Paired' END AS review_status
FROM Daily
ORDER BY employee_id;
-- Expected: 101 Paired | 102 Missing OUT | 103 No punches | 104 Review sequence
