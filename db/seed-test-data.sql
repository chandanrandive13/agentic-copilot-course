DELETE FROM tasks;
DELETE FROM users;

WITH RECURSIVE user_rows(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM user_rows WHERE n < 100
)
INSERT INTO users (id, email, password_hash, display_name)
SELECT
    n,
    printf('test-user-%03d@example.test', n),
    printf('synthetic-password-hash-%03d', n),
    CASE
        WHEN n BETWEEN 91 AND 95 THEN 'Usuaria sintética ' || printf('%03d', n)
        WHEN n BETWEEN 96 AND 100 THEN 'Δοκιμαστικός χρήστης ' || printf('%03d', n)
        ELSE printf('Synthetic User %03d', n)
    END
FROM user_rows;

WITH RECURSIVE task_rows(n) AS (
    SELECT 1
    UNION ALL
    SELECT n + 1 FROM task_rows WHERE n < 900
)
INSERT INTO tasks (id, title, description, due_date, priority, status, user_id)
SELECT
    n,
    CASE
        WHEN n BETWEEN 1 AND 25 THEN replace(hex(zeroblob(100)), '00', 'xx')
        WHEN n BETWEEN 26 AND 50 THEN printf('Synthetic description boundary %03d', n)
        WHEN n BETWEEN 51 AND 75 THEN
            'Synthetic near-duplicate task '
            || printf('%02d', (n - 51) / 5)
            || CASE n % 5
                WHEN 0 THEN ''
                WHEN 1 THEN '!'
                WHEN 2 THEN ' - revised'
                WHEN 3 THEN ' (copy)'
                ELSE ' v2'
            END
        WHEN n BETWEEN 76 AND 90 THEN printf('Nullable field check %03d', n)
        ELSE printf('Synthetic task %03d', n)
    END,
    CASE
        WHEN n BETWEEN 26 AND 50 THEN replace(hex(zeroblob(1000)), '00', 'xx')
        WHEN n BETWEEN 76 AND 90 THEN NULL
        ELSE printf('Synthetic task description for record %03d.', n)
    END,
    CASE
        WHEN n BETWEEN 76 AND 90 THEN NULL
        ELSE date('2027-01-01', printf('+%d days', n % 365))
    END,
    CASE n % 3
        WHEN 0 THEN 'low'
        WHEN 1 THEN 'medium'
        ELSE 'high'
    END,
    CASE n % 4
        WHEN 0 THEN 'active'
        WHEN 1 THEN 'completed'
        WHEN 2 THEN 'overdue'
        ELSE 'archived'
    END,
    CASE
        WHEN n BETWEEN 76 AND 90 THEN NULL
        ELSE ((n - 1) % 100) + 1
    END
FROM task_rows;
