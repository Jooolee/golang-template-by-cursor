-- name: CreateComment :one
INSERT INTO comments (
    post_id, user_id, content, parent_id, is_approved
) VALUES (
    $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetComment :one
SELECT * FROM comments
WHERE id = $1 LIMIT 1;

-- name: ListCommentsByPost :many
SELECT c.*, u.username, u.first_name, u.last_name
FROM comments c
JOIN users u ON c.user_id = u.id
WHERE c.post_id = $1
ORDER BY c.created_at ASC;

-- name: ListCommentsByUser :many
SELECT * FROM comments
WHERE user_id = $1
ORDER BY created_at DESC
LIMIT $2 OFFSET $3;

-- name: ListApprovedComments :many
SELECT c.*, u.username, u.first_name, u.last_name
FROM comments c
JOIN users u ON c.user_id = u.id
WHERE c.post_id = $1 AND c.is_approved = true
ORDER BY c.created_at ASC;

-- name: UpdateComment :one
UPDATE comments
SET content = $2,
    is_approved = $3,
    updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: DeleteComment :exec
DELETE FROM comments
WHERE id = $1;

-- name: ApproveComment :one
UPDATE comments
SET is_approved = true,
    updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: RejectComment :one
UPDATE comments
SET is_approved = false,
    updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: CountCommentsByPost :one
SELECT COUNT(*) FROM comments
WHERE post_id = $1;

-- name: CountCommentsByUser :one
SELECT COUNT(*) FROM comments
WHERE user_id = $1;
