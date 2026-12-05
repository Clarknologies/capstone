-- name: GetAllEvents :many
SELECT *
FROM events e
WHERE e.time_start > NOW()
ORDER BY e.event_id
OFFSET sqlc.arg('offset')::INT LIMIT sqlc.arg('limit')::INT;

-- name: GetEventById :one
SELECT e.event_id, e.name, e.description, e.hosted_by_user, e.hosted_by_club, e.source
FROM events e
WHERE event_id = $1;
