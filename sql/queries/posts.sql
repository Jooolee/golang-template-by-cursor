-- name: CreatePost :one
INSERT INTO posts (
    user_id, title, content, status, published_at
) VALUES (
    $1, $2, $3, $4, $5
) RETURNING *;

-- name: GetPost :one
SELECT * FROM posts
WHERE id = $1 LIMIT 1;

-- name: ListPosts :many
SELECT * FROM posts
ORDER BY created_at DESC
LIMIT $1 OFFSET $2;

-- name: ListPostsByUser :many
SELECT * FROM posts
WHERE user_id = $1
ORDER BY created_at DESC
LIMIT $2 OFFSET $3;

-- name: ListPublishedPosts :many
SELECT * FROM posts
WHERE status = 'published'
ORDER BY published_at DESC
LIMIT $1 OFFSET $2;

-- name: UpdatePost :one
UPDATE posts
SET title = $2,
    content = $3,
    status = $4,
    published_at = $5,
    updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: DeletePost :exec
DELETE FROM posts
WHERE id = $1;

-- name: PublishPost :one
UPDATE posts
SET status = 'published',
    published_at = NOW(),
    updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: ArchivePost :one
UPDATE posts
SET status = 'archived',
    updated_at = NOW()
WHERE id = $1
RETURNING *;

-- name: CountPosts :one
SELECT COUNT(*) FROM posts;

-- name: CountPostsByUser :one
SELECT COUNT(*) FROM posts
WHERE user_id = $1;

-- name: CountPublishedPosts :one
SELECT COUNT(*) FROM posts
WHERE status = 'published';
