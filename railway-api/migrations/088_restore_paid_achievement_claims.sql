-- Restore claims recorded by the reward transaction before a later snapshot could clear them.
WITH awarded AS (
  SELECT player_id,
         CASE WHEN metadata->>'achievementId' ~ '^[0-9]{1,10}$'
              THEN (metadata->>'achievementId')::bigint END AS achievement_id
  FROM audit_events
  WHERE event_type = 'achievement_complete' AND source = 'battle_server' AND player_id IS NOT NULL
)
INSERT INTO player_achievements (player_id, achievement_id, current_value, claimed_value)
SELECT DISTINCT player_id, achievement_id::integer, 0, 1
FROM awarded
WHERE achievement_id BETWEEN 1 AND 2147483647
ON CONFLICT (player_id, achievement_id) DO UPDATE SET claimed_value = 1
WHERE player_achievements.claimed_value = 0;
