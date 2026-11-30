/* 031_sec_menu_mst.sql - phase 2 screens under the 'Master Data' header (idempotent).
   One menu per BSDataGrid page; process = React route (natural key platform + process).
   Runs before 040_sec_user_group_menu.sql, which grants header rights to every screen of the group.
   Child data is edited inside the parent page (bsChildGrids):
     /master/item          t_mst_item (+ t_mst_item_qc_profile, t_mst_item_partner, t_mst_item_relation)
     /master/user_profile  t_mst_user_profile (+ t_mst_user_location) */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
DECLARE @header_id int = (SELECT menu_id FROM sec.t_com_menu
                          WHERE app_id = @app_id AND platform = 'WEB' AND menu_group = N'Master Data' AND parent_menu_id IS NULL);
IF @header_id IS NULL BEGIN RAISERROR(N'Master Data header missing - run 030_sec_menu.sql first', 16, 1); RETURN; END
DECLARE @group_seq int = (SELECT menu_group_sequence FROM sec.t_com_menu WHERE menu_id = @header_id);

MERGE sec.t_com_menu AS t
USING (VALUES
    (N'Items',              N'/master/item',         1),
    (N'Partners',           N'/master/partner',      2),
    (N'Units of Measure',   N'/master/uom',          3),
    (N'Locations',          N'/master/location',     4),
    (N'Equipment',          N'/master/equipment',    5),
    (N'User Profiles',      N'/master/user_profile', 6),
    (N'Settings',           N'/master/config',       7)
) AS s (menu_name, process, seq)
   ON t.platform = 'WEB' AND t.process = s.process AND t.app_id = @app_id
WHEN MATCHED AND (ISNULL(t.menu_name, N'') <> s.menu_name OR t.menu_sequence <> s.seq OR ISNULL(t.parent_menu_id, 0) <> @header_id
                  OR t.menu_group <> N'Master Data' OR t.is_active = 0) THEN
    UPDATE SET menu_name = s.menu_name, menu_sequence = s.seq, parent_menu_id = @header_id, menu_group = N'Master Data',
               menu_group_sequence = @group_seq, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, menu_group, menu_group_sequence, parent_menu_id, menu_name, menu_sequence, process, menu_type, is_active, create_by)
    VALUES (@app_id, 'WEB', N'Master Data', @group_seq, @header_id, s.menu_name, s.seq, s.process, 'MENU', 1, N'seed');
