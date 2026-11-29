DROP TABLE practice_submissions;

DELETE FROM practices
WHERE slug IN ('grounding-5-4-3-2-1', 'muscle-relaxation', 'breathing-4-7-8', 'safe-place-visualization', 'warm-blanket', 'three-good-events')
  AND published_at = TIMESTAMPTZ '2026-11-29T00:00:00Z'
  AND created_at = updated_at;

UPDATE practices p SET status = 'published'
FROM (VALUES
    ('long-exhale', TIMESTAMPTZ '2026-10-23T10:00:00Z'),
    ('even-breathing', TIMESTAMPTZ '2026-10-22T10:00:00Z'),
    ('five-four-three-two-one', TIMESTAMPTZ '2026-10-21T10:00:00Z'),
    ('feet-support', TIMESTAMPTZ '2026-10-20T10:00:00Z'),
    ('two-minute-pause', TIMESTAMPTZ '2026-10-19T10:00:00Z'),
    ('unload-next-hour', TIMESTAMPTZ '2026-10-18T10:00:00Z'),
    ('three-minutes-attention', TIMESTAMPTZ '2026-10-17T10:00:00Z'),
    ('notice-and-name', TIMESTAMPTZ '2026-10-16T10:00:00Z'),
    ('exam-checklist', TIMESTAMPTZ '2026-10-15T10:00:00Z'),
    ('overload-checklist', TIMESTAMPTZ '2026-10-14T10:00:00Z')
) AS seed(slug, published_at)
WHERE p.slug = seed.slug
  AND p.published_at = seed.published_at
  AND p.created_at = p.updated_at
  AND p.status = 'draft';

ALTER TABLE practices
    DROP COLUMN important,
    DROP COLUMN before_start,
    DROP COLUMN duration_estimated;
-- Keep the widened summary column so a rollback preserves authored text.
