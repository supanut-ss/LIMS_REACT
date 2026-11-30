/* =====================================================================================
   tests/mst/030_user_location_scope.sql - BR-14 data scope (mst.v_mst_user_location_scope)
   A user sees the mapped locations and their active descendants only, one row per location.
   Builds its own tree inside a transaction and rolls it back.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

BEGIN TRANSACTION;

/* ZT_WH1 > ZT_B1 > (ZT_L1, ZT_L2 inactive > ZT_P2), ZT_B1 > ZT_L3 > ZT_P1 ; ZT_WH2 > ZT_B2 */
DECLARE @wh1 int, @wh2 int, @b1 int, @b2 int, @l1 int, @l2 int, @l3 int, @p1 int, @p2 int;
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT_WH1', N'test', 'BULK', N'test'); SET @wh1 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT_WH2', N'test', 'FG', N'test');   SET @wh2 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (parent_location_id, location_type, location_code, location_name, create_by) VALUES (@wh1, 'BUILDING', N'ZT_B1', N'test', N'test'); SET @b1 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (parent_location_id, location_type, location_code, location_name, create_by) VALUES (@wh2, 'BUILDING', N'ZT_B2', N'test', N'test'); SET @b2 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (parent_location_id, location_type, location_code, location_name, create_by) VALUES (@b1, 'LINE', N'ZT_L1', N'test', N'test'); SET @l1 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (parent_location_id, location_type, location_code, location_name, is_active, create_by) VALUES (@b1, 'LINE', N'ZT_L2', N'test', 0, N'test'); SET @l2 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (parent_location_id, location_type, location_code, location_name, create_by) VALUES (@b1, 'LINE', N'ZT_L3', N'test', N'test'); SET @l3 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (parent_location_id, location_type, location_code, location_name, create_by) VALUES (@l3, 'POINT', N'ZT_P1', N'test', N'test'); SET @p1 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (parent_location_id, location_type, location_code, location_name, create_by) VALUES (@l2, 'POINT', N'ZT_P2', N'test', N'test'); SET @p2 = SCOPE_IDENTITY();

-- zt_user_a: building B1 only; zt_user_b: WH1 and its building B1 (overlap); zt_user_c: nothing
INSERT mst.t_mst_user_location (user_id, location_id, create_by) VALUES
    (N'zt_user_a', @b1, N'test'), (N'zt_user_b', @wh1, N'test'), (N'zt_user_b', @b1, N'test');

DECLARE @expect TABLE (user_id nvarchar(40), location_id int, scope_location_id int, PRIMARY KEY (user_id, location_id));
INSERT @expect VALUES
    (N'zt_user_a', @b1, @b1), (N'zt_user_a', @l1, @b1), (N'zt_user_a', @l3, @b1), (N'zt_user_a', @p1, @b1),
    (N'zt_user_b', @wh1, @wh1), (N'zt_user_b', @b1, @b1), (N'zt_user_b', @l1, @b1), (N'zt_user_b', @l3, @b1), (N'zt_user_b', @p1, @b1);

DECLARE @actual TABLE (user_id nvarchar(40), location_id int, scope_location_id int);
INSERT @actual SELECT user_id, location_id, scope_location_id FROM mst.v_mst_user_location_scope WHERE user_id LIKE N'zt[_]user[_]%';

INSERT @fail (msg)
SELECT CONCAT(N'missing in scope: ', e.user_id, N' -> ', l.location_code)
FROM @expect e JOIN mst.t_mst_location l ON l.location_id = e.location_id
WHERE NOT EXISTS (SELECT 1 FROM @actual a WHERE a.user_id = e.user_id AND a.location_id = e.location_id);
INSERT @fail (msg)
SELECT CONCAT(N'outside scope: ', a.user_id, N' -> ', l.location_code)
FROM @actual a JOIN mst.t_mst_location l ON l.location_id = a.location_id
WHERE NOT EXISTS (SELECT 1 FROM @expect e WHERE e.user_id = a.user_id AND e.location_id = a.location_id);
INSERT @fail (msg)
SELECT CONCAT(N'duplicate scope row: ', user_id, N' / ', location_id) FROM @actual GROUP BY user_id, location_id HAVING COUNT(*) > 1;
INSERT @fail (msg)
SELECT CONCAT(N'scope_location_id not the nearest mapping: ', a.user_id, N' / ', a.location_id)
FROM @actual a JOIN @expect e ON e.user_id = a.user_id AND e.location_id = a.location_id
WHERE a.scope_location_id <> e.scope_location_id;
IF EXISTS (SELECT 1 FROM @actual WHERE user_id = N'zt_user_c')
    INSERT @fail (msg) VALUES (N'unmapped user has a scope');

ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'mst/030_user_location_scope: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS mst/030_user_location_scope';
