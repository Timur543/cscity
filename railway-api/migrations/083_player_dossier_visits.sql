CREATE TABLE IF NOT EXISTS player_dossier_visits (
  player_id INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  scope TEXT NOT NULL CHECK (scope IN ('map', 'mode')),
  entry TEXT NOT NULL CHECK (octet_length(entry) > 0 AND (scope <> 'mode' OR entry ~ '^[1-9][0-9]{0,8}$')),
  PRIMARY KEY (player_id, scope, entry)
);

-- Join audit entries carry the map and mode as recorded at entry. Current room
-- settings cannot identify a past visit because a room name can be reused.
WITH last_resets AS (
  SELECT player_id, metadata->>'scope' AS scope, MAX(id) AS last_id
  FROM audit_events
  WHERE event_type = 'statistics_reset' AND metadata->>'scope' IN ('map', 'mode')
  GROUP BY player_id, metadata->>'scope'
),
visits AS (
  SELECT a.player_id, v.scope, v.entry
  FROM audit_events AS a
  CROSS JOIN LATERAL (VALUES
    ('map', lower(a.metadata->>'mapName')),
    ('mode', a.metadata->>'mode')
  ) AS v(scope, entry)
  LEFT JOIN last_resets AS r ON r.player_id = a.player_id AND r.scope = v.scope
  WHERE a.event_type = 'battle_join' AND a.source = 'battle_server' AND a.player_id IS NOT NULL
    AND a.id > COALESCE(r.last_id, 0)
    AND v.entry <> '' AND (v.scope <> 'mode' OR v.entry ~ '^[1-9][0-9]{0,8}$')
)
INSERT INTO player_dossier_visits (player_id, scope, entry)
SELECT DISTINCT player_id, scope, entry FROM visits
ON CONFLICT DO NOTHING;
