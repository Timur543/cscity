ALTER TABLE player_reports
  ADD COLUMN IF NOT EXISTS spectated_by_player_id INTEGER REFERENCES players(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS spectated_at TIMESTAMPTZ,
  ADD COLUMN IF NOT EXISTS room_instance_id UUID;
