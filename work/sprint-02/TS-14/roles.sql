DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 's2_reader') THEN
        CREATE ROLE s2_reader NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 's2_editor') THEN
        CREATE ROLE s2_editor NOLOGIN;
    END IF;
END$$;

REVOKE ALL PRIVILEGES ON SCHEMA s2_ts FROM s2_reader, s2_editor;
REVOKE ALL PRIVILEGES ON s2_ts.inventory FROM s2_reader, s2_editor;

GRANT USAGE ON SCHEMA s2_ts TO s2_reader, s2_editor;
GRANT SELECT ON s2_ts.inventory TO s2_reader;
GRANT SELECT, INSERT, UPDATE ON s2_ts.inventory TO s2_editor;