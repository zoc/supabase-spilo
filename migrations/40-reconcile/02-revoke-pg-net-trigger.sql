-- pg_net grants ALL on its tables to PUBLIC, TRIGGER included, and its worker
-- runs as postgres -- a superuser on Spilo. A trigger on the queue therefore
-- lets any role that can create a function run code as superuser.
--
-- Upstream's 20261106000000_pg_net_grants_as_postgres.sql revokes the same
-- three privileges, but returns early when postgres is a superuser, so here it
-- never gets that far.
--
-- shortcut: re-creating pg_net restores the grants until the next promotion or
-- migrate.sh run; use an event trigger if that window ever matters.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_extension WHERE extname = 'pg_net') THEN
    REVOKE TRIGGER, REFERENCES, TRUNCATE ON ALL TABLES IN SCHEMA net FROM PUBLIC;
  END IF;
END $$;
