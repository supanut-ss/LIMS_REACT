/* =====================================================================================
   tests/prod/030_outbox.sql - intg.usp_intg_outbox_enqueue (idempotency key, registered event types, JSON payload),
   intg.fn_intg_fg_to_wms_payload (legacy FG -> WMS fields), intg.v_intg_outbox_admin. Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @id1 bigint, @id2 bigint, @c1 bit, @c2 bit, @err int;

BEGIN TRANSACTION;
DECLARE @item int, @wh int, @uom smallint = (SELECT uom_id FROM mst.t_mst_uom WHERE uom_code = 'PACK');
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-OB-1', N'outbox fg', 'FG', N'zt'); SET @item = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-OBWH', N'zt', 'FG', N'zt'); SET @wh = SCOPE_IDENTITY();
DECLARE @r bigint = NEXT VALUE FOR lab.seq_receipt_id;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, lot_number, qty_received, uom_id, mfg_date,
                          receive_date, analysis_status, qmr_status, qmr_by, receipt_status, create_by)
VALUES (@r, N'ZT-OB-1', 'FG', @item, @wh, N'L1', N'OB2604011', 1200, @uom, '2026-04-01', '2026-04-01', 'PASS', 'APPROVE', N'zt_qmr', 'RELEASED', N'zt');

/* ---- payload */
DECLARE @payload nvarchar(max) = (SELECT payload_json FROM intg.fn_intg_fg_to_wms_payload(@r));
IF ISJSON(@payload) <> 1
   OR JSON_VALUE(@payload, '$.item_number') <> N'ZT-OB-1' OR JSON_VALUE(@payload, '$.lot_number') <> N'OB2604011'
   OR JSON_VALUE(@payload, '$.warehouse') <> N'ZT-OBWH' OR JSON_VALUE(@payload, '$.final_conclusion') <> N'APPROVE'
   OR JSON_VALUE(@payload, '$.qty') <> N'1200.0000' OR JSON_VALUE(@payload, '$.unit') <> N'PACK' OR JSON_VALUE(@payload, '$.product_date') <> N'2026-04-01'
    INSERT @fail (msg) VALUES (CONCAT(N'FG_TO_WMS payload wrong: ', LEFT(@payload, 300)));
IF EXISTS (SELECT 1 FROM intg.fn_intg_fg_to_wms_payload(-1)) INSERT @fail (msg) VALUES (N'payload for a missing receipt');

/* ---- idempotent enqueue */
EXEC intg.usp_intg_outbox_enqueue 'FG_TO_WMS', @r, 'FG_TO_WMS:zt:1', @payload, N'zt', @id1 OUTPUT, @c1 OUTPUT;
EXEC intg.usp_intg_outbox_enqueue 'FG_TO_WMS', @r, 'FG_TO_WMS:zt:1', @payload, N'zt', @id2 OUTPUT, @c2 OUTPUT;   -- API retry
IF @id1 IS NULL OR @c1 <> 1 OR @id2 <> @id1 OR @c2 <> 0
    INSERT @fail (msg) VALUES (CONCAT(N'enqueue not idempotent: ', @id1, N'/', @c1, N' then ', @id2, N'/', @c2));
IF (SELECT COUNT(*) FROM intg.t_intg_outbox WHERE idempotency_key = 'FG_TO_WMS:zt:1') <> 1
    INSERT @fail (msg) VALUES (N'two rows for one idempotency key');
EXEC intg.usp_intg_outbox_enqueue 'LOT_RELEASED', @r, 'LOT_RELEASED:zt:1', N'{"receipt_id":1}', N'zt', @id2 OUTPUT, @c2 OUTPUT;
IF @c2 <> 1 OR @id2 = @id1 INSERT @fail (msg) VALUES (N'a second fact of the same lot must be its own row');
IF NOT EXISTS (SELECT 1 FROM intg.t_intg_outbox WHERE outbox_id = @id1 AND outbox_status = 'NEW' AND attempts = 0 AND next_attempt_date <= GETDATE())
    INSERT @fail (msg) VALUES (N'new row not due for the dispatcher');

/* ---- admin view */
IF NOT EXISTS (SELECT 1 FROM intg.v_intg_outbox_admin WHERE outbox_id = @id1 AND lot_number = N'OB2604011' AND item_number = N'ZT-OB-1'
               AND event_type = 'FG_TO_WMS' AND age_minutes >= 0)
    INSERT @fail (msg) VALUES (N'v_intg_outbox_admin does not show the lot of the event');

IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;

/* ---- refusals: each in its own transaction (a refusal is a programming error - XACT_ABORT dooms the caller's work) */
DECLARE @case TABLE (no int, ev varchar(50), k varchar(100), p nvarchar(max), expected int);
INSERT @case VALUES (1, 'NO_SUCH_EVENT', 'zt:x1', N'{}', 50501), (2, 'LOT_RELEASED', 'zt:x2', N'not json', 50502), (3, 'LOT_RELEASED', '  ', N'{}', 50503);
DECLARE @no int, @ev varchar(50), @k varchar(100), @p nvarchar(max), @expected int;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT no, ev, k, p, expected FROM @case ORDER BY no;
OPEN c; FETCH NEXT FROM c INTO @no, @ev, @k, @p, @expected;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @err = NULL;
    BEGIN TRANSACTION;
    BEGIN TRY
        EXEC intg.usp_intg_outbox_enqueue @ev, -1, @k, @p, N'zt';
    END TRY
    BEGIN CATCH
        SET @err = ERROR_NUMBER();
    END CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    IF ISNULL(@err, 0) <> @expected INSERT @fail (msg) VALUES (CONCAT(N'refusal case ', @no, N': expected ', @expected, N', got ', ISNULL(@err, 0)));
    FETCH NEXT FROM c INTO @no, @ev, @k, @p, @expected;
END
CLOSE c; DEALLOCATE c;
IF EXISTS (SELECT 1 FROM intg.t_intg_outbox WHERE idempotency_key LIKE 'zt:%') INSERT @fail (msg) VALUES (N'a refused call left a row');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'prod/030_outbox: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS prod/030_outbox';
