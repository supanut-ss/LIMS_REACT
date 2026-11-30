/* =====================================================================================
   tests/mst/040_temporal_and_crud.sql - master tables behave as BS-API-Core DynamicCrudService expects
   - INSERT/UPDATE ... OUTPUT INSERTED.* (the statements the service builds) work on the system-versioned
     tables and do not return the hidden period columns (so grids never send them back)
   - an update keeps the previous version in <table>_history
   - v_mst_item shows profile defaults for an item without a profile
   Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

BEGIN TRANSACTION;

DECLARE @out TABLE (item_id int, item_number nvarchar(50));
DECLARE @uom smallint = (SELECT uom_id FROM mst.t_mst_uom WHERE uom_code = 'KG');

-- same shape as DynamicCrudService.CreateAsync (payload columns + audit columns)
INSERT INTO [mst].[t_mst_item] ([item_number], [item_name], [item_type], [base_uom_id], [create_by], [create_date], [update_by], [update_date])
OUTPUT INSERTED.item_id, INSERTED.item_number INTO @out
VALUES (N'ZT-ITEM-1', N'test item', 'RM', @uom, N'zt_user', GETDATE(), N'zt_user', GETDATE());
DECLARE @item int = (SELECT item_id FROM @out);
IF @item IS NULL INSERT @fail (msg) VALUES (N'insert into t_mst_item returned no identity');

-- hidden period columns are not part of SELECT * / OUTPUT INSERTED.*
IF EXISTS (SELECT 1 FROM sys.dm_exec_describe_first_result_set(N'SELECT * FROM mst.t_mst_item', NULL, 0) WHERE name IN (N'valid_from', N'valid_to'))
    INSERT @fail (msg) VALUES (N'valid_from / valid_to visible in SELECT * of t_mst_item');
IF EXISTS (SELECT 1 FROM sys.dm_exec_describe_first_result_set(N'SELECT * FROM mst.t_mst_location', NULL, 0) WHERE name IN (N'valid_from', N'valid_to'))
    INSERT @fail (msg) VALUES (N'valid_from / valid_to visible in SELECT * of t_mst_location');

-- view defaults without a profile row
IF NOT EXISTS (SELECT 1 FROM mst.v_mst_item WHERE item_id = @item AND has_qc_profile = 0 AND requires_analysis = 1
               AND requires_bulk_link = 1 AND risk_level = 'NORMAL' AND base_uom_code = 'KG')
    INSERT @fail (msg) VALUES (N'v_mst_item: defaults for an item without profile are wrong');

INSERT mst.t_mst_item_qc_profile (item_id, is_fresh_food, requires_bulk_link, create_by) VALUES (@item, 1, 0, N'zt_user');
IF NOT EXISTS (SELECT 1 FROM mst.v_mst_item WHERE item_id = @item AND has_qc_profile = 1 AND is_fresh_food = 1 AND requires_bulk_link = 0)
    INSERT @fail (msg) VALUES (N'v_mst_item: profile values not shown');

-- same shape as DynamicCrudService.UpdateAsync
UPDATE [mst].[t_mst_item] SET [item_name] = N'test item v2', [update_by] = N'zt_user2', [update_date] = GETDATE()
OUTPUT INSERTED.item_id, INSERTED.item_number INTO @out
WHERE [item_id] = @item;
IF NOT EXISTS (SELECT 1 FROM mst.t_mst_item_history WHERE item_id = @item AND item_name = N'test item')
    INSERT @fail (msg) VALUES (N'previous version of the item not in t_mst_item_history');
IF NOT EXISTS (SELECT 1 FROM mst.t_mst_item WHERE item_id = @item AND item_name = N'test item v2' AND update_by = N'zt_user2')
    INSERT @fail (msg) VALUES (N'item update not applied');

DELETE mst.t_mst_item_qc_profile WHERE item_id = @item;
IF NOT EXISTS (SELECT 1 FROM mst.t_mst_item_qc_profile_history WHERE item_id = @item AND is_fresh_food = 1)
    INSERT @fail (msg) VALUES (N'deleted profile not kept in t_mst_item_qc_profile_history');

-- history tables are read-only
BEGIN TRY
    SAVE TRANSACTION before_history_write;
    -- dynamic SQL: the refusal can be a compile-time error, which TRY/CATCH only catches one scope down
    EXEC (N'INSERT mst.t_mst_item_history (item_id, item_number, item_name, item_type, is_active, create_by, create_date, rowversion, valid_from, valid_to)
            VALUES (-1, N''x'', N''x'', ''RM'', 1, N''x'', GETDATE(), 0x0, SYSUTCDATETIME(), SYSUTCDATETIME());');
    INSERT @fail (msg) VALUES (N'history table accepted a direct insert');
END TRY
BEGIN CATCH
    IF XACT_STATE() = 1 ROLLBACK TRANSACTION before_history_write;
END CATCH

-- CHECK on flow_code
BEGIN TRY
    SAVE TRANSACTION before_bad_flow;
    INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT_BAD', N'x', 'XX', N'zt');
    INSERT @fail (msg) VALUES (N'flow_code accepted a value outside the CHECK list');
END TRY
BEGIN CATCH
    IF XACT_STATE() = 1 ROLLBACK TRANSACTION before_bad_flow;
END CATCH

IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM mst.t_mst_item WHERE item_number LIKE N'ZT-%')
    INSERT @fail (msg) VALUES (N'test rows left behind');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'mst/040_temporal_and_crud: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS mst/040_temporal_and_crud';
