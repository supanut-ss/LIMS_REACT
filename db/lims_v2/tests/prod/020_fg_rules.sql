/* =====================================================================================
   tests/prod/020_fg_rules.sql - FG duplicate rule (BR-08, UX_t_lab_receipt_fg_duplicate: lot + warehouse + item +
   machine + shift in the same year), bulk link data (lab.fn_lab_fg_bulk_lot), production counters (scope item +
   location + line, seq_in_year for 1/5L, 1/10L, 1/30L), BR-09 data check view. Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

BEGIN TRANSACTION;
DECLARE @fg int, @fg2 int, @bulk int, @whFg int, @whJp int, @m1 int, @m2 int;
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-FG-1', N'zt fg', 'FG', N'zt'); SET @fg = SCOPE_IDENTITY();
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-FG-2', N'zt fg no bulk', 'FG', N'zt'); SET @fg2 = SCOPE_IDENTITY();
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-BK-1', N'zt bulk', 'BULK', N'zt'); SET @bulk = SCOPE_IDENTITY();
INSERT mst.t_mst_item_qc_profile (item_id, requires_bulk_link, create_by) VALUES (@fg, 1, N'zt'), (@fg2, 0, N'zt');
INSERT mst.t_mst_item_relation (parent_item_id, child_item_id, relation_type, create_by) VALUES (@bulk, @fg, 'BULK_FG', N'zt');
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-FGWH', N'zt', 'FG', N'zt'); SET @whFg = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-JPFG', N'zt', 'JP(FG)', N'zt'); SET @whJp = SCOPE_IDENTITY();
INSERT mst.t_mst_equipment (equipment_code, equipment_name, equipment_type, create_by) VALUES (N'ZT-PK1', N'zt', 'PACKING_MACHINE', N'zt'); SET @m1 = SCOPE_IDENTITY();
INSERT mst.t_mst_equipment (equipment_code, equipment_name, equipment_type, create_by) VALUES (N'ZT-PK2', N'zt', 'PACKING_MACHINE', N'zt'); SET @m2 = SCOPE_IDENTITY();

/* ---- FG duplicate rule */
INSERT lab.t_lab_receipt (receipt_number, stage_code, item_id, location_id, equipment_id, shift_code, lot_number, receive_date, create_by)
VALUES (N'ZT-FGD-1', 'FG', @fg, @whFg, @m1, '1', N'FGL001', '2026-03-01', N'zt');
DECLARE @dup TABLE (no int, label nvarchar(100), machine int, shift varchar(10), receive date, expect_ok bit);
INSERT @dup VALUES
    (1, N'same lot / wh / item / machine / shift, other day same year', @m1, '1', '2026-11-30', 0),
    (2, N'same, next year',                                              @m1, '1', '2027-01-02', 1),
    (3, N'other machine',                                                @m2, '1', '2026-03-01', 1),
    (4, N'other shift',                                                  @m1, '2', '2026-03-01', 1);
DECLARE @no int, @label nvarchar(100), @mc int, @sh varchar(10), @rd date, @ok bit, @got bit;
DECLARE d CURSOR LOCAL FAST_FORWARD FOR SELECT no, label, machine, shift, receive, expect_ok FROM @dup ORDER BY no;
OPEN d; FETCH NEXT FROM d INTO @no, @label, @mc, @sh, @rd, @ok;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @got = 1;
    BEGIN TRY
        SAVE TRANSACTION dup_case;
        INSERT lab.t_lab_receipt (receipt_number, stage_code, item_id, location_id, equipment_id, shift_code, lot_number, receive_date, create_by)
        VALUES (CONCAT(N'ZT-FGD-X', @no), 'FG', @fg, @whFg, @mc, @sh, N'FGL001', @rd, N'zt');
        ROLLBACK TRANSACTION dup_case;
    END TRY
    BEGIN CATCH
        SET @got = 0;
        IF XACT_STATE() = 1 ROLLBACK TRANSACTION dup_case;
    END CATCH
    IF @got <> @ok INSERT @fail (msg) VALUES (CONCAT(N'FG duplicate case ', @no, N' (', @label, N'): expected ', IIF(@ok = 1, N'accepted', N'refused')));
    FETCH NEXT FROM d INTO @no, @label, @mc, @sh, @rd, @ok;
END
CLOSE d; DEALLOCATE d;
-- a deleted FG receipt does not block the lot again
UPDATE lab.t_lab_receipt SET receipt_status = 'DELETED' WHERE receipt_number = N'ZT-FGD-1';
BEGIN TRY
    INSERT lab.t_lab_receipt (receipt_number, stage_code, item_id, location_id, equipment_id, shift_code, lot_number, receive_date, create_by)
    VALUES (N'ZT-FGD-2', 'FG', @fg, @whFg, @m1, '1', N'FGL001', '2026-03-01', N'zt');
END TRY
BEGIN CATCH
    INSERT @fail (msg) VALUES (N'a deleted FG receipt still blocks its lot');
END CATCH

/* ---- bulk link (BR-08 data) */
INSERT lab.t_lab_receipt (receipt_number, stage_code, item_id, location_id, lot_number, receive_date, create_by)
VALUES (N'ZT-BKL-1', 'BULK', @bulk, @whFg, N'BKL01', '2026-02-27', N'zt');
DECLARE @bl TABLE (no int, item int, wh int, lot nvarchar(50), req bit, found bit);
INSERT @bl VALUES (1, @fg, @whFg, N'BKL01', 1, 1),     -- linked bulk item, lot exists
                  (2, @fg, @whFg, N'BKL99', 1, 0),     -- lot does not exist
                  (3, @fg2, @whFg, NULL, 0, 0),        -- item profile: no bulk link needed
                  (4, @fg, @whJp, N'BKL99', 0, 0);     -- JP(FG) warehouse: not checked (legacy)
INSERT @fail (msg)
SELECT CONCAT(N'bulk link case ', b.no, N': expected required ', b.req, N' found ', b.found, N', got ', f.bulk_required, N' ', f.bulk_found)
FROM @bl b CROSS APPLY lab.fn_lab_fg_bulk_lot(b.item, b.wh, b.lot) f
WHERE f.bulk_required <> b.req OR f.bulk_found <> b.found;
UPDATE lab.t_lab_receipt SET receipt_status = 'DELETED' WHERE receipt_number = N'ZT-BKL-1';
IF EXISTS (SELECT 1 FROM lab.fn_lab_fg_bulk_lot(@fg, @whFg, N'BKL01') WHERE bulk_found = 1)
    INSERT @fail (msg) VALUES (N'a deleted bulk lot is still found');

/* ---- production counters: scope = item + location + line; seq_in_year drives 1/5L, 1/10L, 1/30L */
DECLARE @i int = 1, @id bigint;
WHILE @i <= 31
BEGIN
    SET @id = NEXT VALUE FOR lab.seq_receipt_id;
    INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, equipment_id, shift_code, lot_number,
                              mfg_date, receive_date, create_by, create_date)
    VALUES (@id, CONCAT(N'ZT-SEQ-', @i), 'FG', @fg, @whFg, CASE WHEN @i % 10 = 0 THEN N'L2' ELSE N'L1' END, @m1, '1', CONCAT(N'SEQ', RIGHT(CONCAT('00', @i), 3)),
            DATEADD(day, @i, '2026-04-01'), DATEADD(day, @i, '2026-04-01'), N'zt', DATEADD(day, @i, '2026-04-01'));
    EXEC lab.usp_lab_frequency_register @id;
    SET @i += 1;
END
-- line L1 has 28 lots (seq 1..28), line L2 has 3 (seq 1..3)
INSERT @fail (msg)
SELECT CONCAT(N'seq_in_year line ', line_code, N': ', COUNT(*), N' lots, distinct ', COUNT(DISTINCT seq_in_year), N', max ', MAX(seq_in_year))
FROM lab.t_lab_receipt WHERE receipt_number LIKE N'ZT-SEQ-%'
GROUP BY line_code
HAVING COUNT(DISTINCT seq_in_year) <> COUNT(*) OR MAX(seq_in_year) <> COUNT(*) OR MIN(seq_in_year) <> 1;
IF (SELECT COUNT(*) FROM lab.t_lab_receipt WHERE receipt_number LIKE N'ZT-SEQ-%' AND line_code = N'L1' AND (seq_in_year % 5 = 0 OR seq_in_year = 1)) <> 6
    INSERT @fail (msg) VALUES (N'1/5L on line L1 (28 lots): expected lots 1, 5, 10, 15, 20, 25');
-- D counter: one first lot per mfg date and line
IF EXISTS (SELECT 1 FROM lab.t_lab_receipt r CROSS APPLY lab.fn_lab_frequency_state(r.receipt_id) s
           WHERE r.receipt_number LIKE N'ZT-SEQ-%' AND s.period_type = 'D' AND s.is_first = 0)
    INSERT @fail (msg) VALUES (N'every lot has its own mfg date here, so each must be the first of its D period');

/* ---- BR-09 data check view */
INSERT mst.t_mst_item_qc_profile (item_id, has_process_control, create_by) VALUES (@bulk, 1, N'zt');
IF NOT EXISTS (SELECT 1 FROM lab.v_lab_pc_spec_missing WHERE item_id = @bulk AND stage_code = 'PC_BULK')
    INSERT @fail (msg) VALUES (N'v_lab_pc_spec_missing: flagged bulk item without PC spec not listed');
INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_PC', N'zt pc', 'PROCESS', 'TEXT', N'zt');
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, effective_from, create_by) VALUES (@bulk, SCOPE_IDENTITY(), 'PC_BULK', '2026-01-01', N'zt');
IF EXISTS (SELECT 1 FROM lab.v_lab_pc_spec_missing WHERE item_id = @bulk)
    INSERT @fail (msg) VALUES (N'v_lab_pc_spec_missing: item still listed after its PC spec was added');

ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'prod/020_fg_rules: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS prod/020_fg_rules';
