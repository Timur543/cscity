ALTER TABLE website_launcher_device_policy
  DROP CONSTRAINT website_launcher_device_policy_registration_mode_check,
  ADD CONSTRAINT website_launcher_device_policy_registration_mode_check
    CHECK (registration_mode IN ('invite', 'open', 'site_only'));

ALTER TABLE website_registrations
  ADD COLUMN site_only boolean NOT NULL DEFAULT false;

CREATE OR REPLACE FUNCTION enforce_player_creation_policy() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE
  settings website_launcher_device_policy%ROWTYPE;
BEGIN
  IF TG_OP = 'UPDATE' THEN
    IF NEW.cckey IS NOT DISTINCT FROM OLD.cckey OR NEW.cckey LIKE '!revoked:%' THEN
      RETURN NULL;
    END IF;
  END IF;
  SELECT * INTO settings FROM website_launcher_device_policy WHERE singleton FOR SHARE;
  IF TG_OP = 'INSERT' AND COALESCE(settings.account_creation_locked, true) THEN
    RAISE EXCEPTION 'account_creation_locked' USING ERRCODE = 'P0001';
  END IF;
  IF TG_OP = 'INSERT' AND NEW.cckey LIKE '!revoked:%' THEN
    RETURN NULL;
  END IF;
  IF NOT COALESCE(settings.game_key_issuance_enabled, false) THEN
    RAISE EXCEPTION 'game_key_issuance_disabled' USING ERRCODE = 'P0001';
  END IF;
  RETURN NULL;
END;
$$;
