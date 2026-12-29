-- ════════════════════════════════════════════════════════════════
-- ORACLE — Gate the demo-user RLS bypass behind explicit config
-- Previously oracle_feed.demo_user_id() always returned the demo UUID,
-- which let any anon/authenticated caller read and write demo-user rows.
-- The bypass now only applies when app.demo_mode = 'on' is set.
-- ════════════════════════════════════════════════════════════════

CREATE OR REPLACE FUNCTION oracle_feed.demo_user_id()
RETURNS uuid
LANGUAGE sql
STABLE
SECURITY DEFINER SET search_path = public
AS $$
    SELECT CASE
        WHEN current_setting('app.demo_mode', true) = 'on' THEN
            COALESCE(
                NULLIF(current_setting('app.demo_user_id', true), '')::uuid,
                '00000000-0000-0000-0000-000000000001'::uuid
            )
        ELSE NULL
    END
$$;

COMMENT ON FUNCTION oracle_feed.demo_user_id() IS
    'Returns the demo user UUID only when app.demo_mode = on; otherwise NULL so RLS requires auth.uid().';
