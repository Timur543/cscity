CREATE TABLE IF NOT EXISTS player_report_result_notices (
  report_id BIGINT PRIMARY KEY REFERENCES player_reports(id) ON DELETE CASCADE,
  player_id INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  report_status TEXT NOT NULL CHECK (report_status IN ('reviewed', 'dismissed', 'actioned')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  seen_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS player_report_result_notices_pending_idx
  ON player_report_result_notices (player_id, created_at, report_id) WHERE seen_at IS NULL;
