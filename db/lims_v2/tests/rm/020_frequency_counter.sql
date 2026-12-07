/* =====================================================================================
   tests/rm/020_frequency_counter.sql - the counter data BR-01 / BR-02 / BR-03 read (design section 6.2)
   first lot per period Y / M / W / S / D incl. the same-day tie-break on lot number, "first" frozen once QC-received,
   seq_in_year, scopes (supplier / location + line), BR-03 guard data, unregister, idempotency. Rolled back.
   Concurrency: 021_frequency_concurrency.ps1.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

BEGIN TRANSACTION;

DECLARE @item int, @item2 int, @sup1 int, @sup2 int, @wh int, @bld int, @uom smallint;
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-FQ-RM', N'freq rm', 'RM', N'zt'); SET @item = SCOPE_IDENTITY();
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-FQ-BK', N'freq bulk', 'BULK', N'zt'); SET @item2 = SCOPE_IDENTITY();
INSERT mst.t_mst_partner (partner_type, partner_code, partner_name, create_by) VALUES ('SUPPLIER', N'ZT-FQ-S1', N'zt', N'zt'); SET @sup1 = SCOPE_IDENTITY();
INSERT mst.t_mst_partner (partner_type, partner_code, partner_name, create_by) VALUES ('SUPPLIER', N'ZT-FQ-S2', N'zt', N'zt'); SET @sup2 = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-FQ-WH', N'zt', 'RM', N'zt'); SET @wh = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-FQ-BL', N'zt', 'BULK', N'zt'); SET @bld = SCOPE_IDENTITY();

/* receipts are created in this order (create_date given: the create day decides "first") */
DECLARE @r TABLE (tag varchar(4) PRIMARY KEY, receipt_id bigint);
DECLARE @spec TABLE (tag varchar(4), stage varchar(10), item int, partner int NULL, location int, line nvarchar(20) NULL, lot nvarchar(50),
                     receive date, mfg date NULL, created datetime);
INSERT @spec VALUES
    ('A',  'RM',   @item,  @sup1, @wh,  NULL,   N'L002', '2026-03-02', NULL, '2026-03-02T08:00:00'),   -- Mon, week 10
    ('B',  'RM',   @item,  @sup1, @wh,  NULL,   N'L001', '2026-03-02', NULL, '2026-03-02T09:00:00'),   -- same day, lower lot -> first
    ('C',  'RM',   @item,  @sup1, @wh,  NULL,   N'L000', '2026-03-02', NULL, '2026-03-02T15:00:00'),   -- after B is received -> not first
    ('D',  'RM',   @item,  @sup1, @wh,  NULL,   N'M005', '2026-03-09', NULL, '2026-03-09T08:00:00'),   -- next week -> first of W only
    ('E',  'RM',   @item,  @sup1, @wh,  NULL,   N'X01',  '2026-03-09', NULL, '2026-03-09T09:00:00'),   -- ends 01 -> first of S
    ('F',  'RM',   @item,  @sup1, @wh,  NULL,   N'Y01',  '2026-03-09', NULL, '2026-03-09T10:00:00'),   -- later 01 lot, higher number
    ('G',  'RM',   @item,  @sup2, @wh,  NULL,   N'L009', '2026-03-02', NULL, '2026-03-02T10:00:00'),   -- other supplier = other scope
    ('H',  'RM',   @item,  @sup2, @wh,  NULL,   N'L010', '2026-03-03', NULL, '2026-03-03T08:00:00'),   -- refers to G (not received)
    ('P1', 'BULK', @item2, NULL,  @bld, N'L1',  N'B100', '2026-03-02', '2026-03-01', '2026-03-02T08:00:00'),
    ('P2', 'BULK', @item2, NULL,  @bld, N'L1',  N'B101', '2026-03-02', '2026-03-01', '2026-03-02T09:00:00'),  -- same mfg date
    ('P3', 'BULK', @item2, NULL,  @bld, N'L2',  N'B102', '2026-03-02', '2026-03-01', '2026-03-02T09:30:00'); -- other line

DECLARE @tag varchar(4), @id bigint, @n int = 0;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT tag FROM @spec ORDER BY created;
OPEN c; FETCH NEXT FROM c INTO @tag;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @n += 1;
    SET @id = NEXT VALUE FOR lab.seq_receipt_id;
    INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, partner_id, location_id, line_code, lot_number,
                              receive_date, mfg_date, create_by, create_date)
    SELECT @id, CONCAT(N'ZT-FQ-', @n), stage, item, partner, location, line, lot, receive, mfg, N'zt', created FROM @spec WHERE tag = @tag;
    INSERT @r VALUES (@tag, @id);
    EXEC lab.usp_lab_frequency_register @id;
    IF @tag = 'B'   -- B is QC-received before C arrives (freezes "first")
    BEGIN
        INSERT lab.t_lab_sample (receipt_id, sample_number, create_by) VALUES (@id, N'ZT-FQ-SB', N'zt');
        EXEC lab.usp_lab_frequency_mark_received @id;
    END
    FETCH NEXT FROM c INTO @tag;
END
CLOSE c; DEALLOCATE c;

DECLARE @st TABLE (tag varchar(4), period_type char(1), period_key varchar(10), first_tag varchar(4) NULL, is_first bit,
                   first_received bit NULL, lot_count int NULL);
INSERT @st
SELECT x.tag, s.period_type, s.period_key, f.tag, s.is_first, s.first_received, s.lot_count
FROM @r x CROSS APPLY lab.fn_lab_frequency_state(x.receipt_id) s LEFT JOIN @r f ON f.receipt_id = s.first_receipt_id;

DECLARE @exp TABLE (tag varchar(4), period_type char(1), first_tag varchar(4), first_received bit, lot_count int);
INSERT @exp VALUES
    ('A', 'Y', 'B', 1, 6), ('A', 'M', 'B', 1, 6), ('A', 'W', 'B', 1, 3),     -- counts are final values (state is read at the end)
    ('B', 'Y', 'B', 1, 6), ('B', 'W', 'B', 1, 3),
    ('C', 'Y', 'B', 1, 6), ('C', 'W', 'B', 1, 3),                            -- C (L000) did not take over: B was received
    ('D', 'Y', 'B', 1, 6), ('D', 'W', 'D', 0, 3),                            -- new week
    ('E', 'S', 'E', 0, 2), ('F', 'S', 'E', 0, 2),                            -- first lot ending 01 of 2026-03-09
    ('B', 'S', 'B', 1, 1),                                                   -- B = L001 also ends with 01 (2026-03-02)
    ('G', 'Y', 'G', 0, 2), ('H', 'Y', 'G', 0, 2),                            -- supplier 2 scope
    ('P1', 'D', 'P1', 0, 2), ('P2', 'D', 'P1', 0, 2), ('P3', 'D', 'P3', 0, 1),  -- mfg date per line
    ('P1', 'Y', 'P1', 0, 2), ('P3', 'Y', 'P3', 0, 1);
INSERT @fail (msg)
SELECT CONCAT(N'counter ', e.tag, N'/', e.period_type, N': expected first ', e.first_tag, N' received ', e.first_received, N' count ', e.lot_count,
              N', got ', ISNULL(s.first_tag, N'-'), N' ', ISNULL(CAST(s.first_received AS varchar(1)), N'-'), N' ', ISNULL(CAST(s.lot_count AS varchar(5)), N'-'))
FROM @exp e
LEFT JOIN @st s ON s.tag = e.tag AND s.period_type = e.period_type
WHERE s.tag IS NULL OR ISNULL(s.first_tag, '') <> e.first_tag OR s.first_received <> e.first_received OR s.lot_count <> e.lot_count;

-- lots not ending 01 are not in the S counter; RM has no D counter; BULK has no S counter for B100..
INSERT @fail (msg)
SELECT CONCAT(N'receipt counted in a period it does not belong to: ', tag, N'/', period_type, N' ', period_key)
FROM @st WHERE (tag IN ('A', 'C', 'D', 'G', 'H') AND period_type IN ('S', 'D'))
            OR (tag IN ('B', 'E', 'F') AND period_type = 'D')
            OR (tag IN ('P1', 'P3') AND period_type = 'S');            -- P2 = B101 ends with 01, so it is in S
IF NOT EXISTS (SELECT 1 FROM @st WHERE tag = 'P2' AND period_type = 'S' AND first_tag = 'P2' AND lot_count = 1)
    INSERT @fail (msg) VALUES (N'P2 (lot ending 01) missing in its S counter');

-- seq_in_year = position of the lot in the year of its scope
INSERT @fail (msg)
SELECT CONCAT(N'seq_in_year ', x.tag, N': expected ', e.seq, N', got ', r.seq_in_year)
FROM (VALUES ('A', 1), ('B', 2), ('C', 3), ('D', 4), ('E', 5), ('F', 6), ('G', 1), ('H', 2), ('P1', 1), ('P2', 2), ('P3', 1)) e (tag, seq)
JOIN @r x ON x.tag = e.tag
JOIN lab.t_lab_receipt r ON r.receipt_id = x.receipt_id
WHERE ISNULL(r.seq_in_year, -1) <> e.seq;

-- BR-03 guard data: H is not first of its year and its first lot G is not QC-received -> blocked; D is not blocked
IF NOT EXISTS (SELECT 1 FROM @st WHERE tag = 'H' AND period_type = 'Y' AND is_first = 0 AND first_received = 0)
    INSERT @fail (msg) VALUES (N'BR-03: H should be blocked by the unreceived first lot G');
IF EXISTS (SELECT 1 FROM @st WHERE tag = 'D' AND period_type = 'Y' AND is_first = 0 AND first_received = 0)
    INSERT @fail (msg) VALUES (N'BR-03: D should not be blocked (first lot B received)');

-- idempotent register
DECLARE @a bigint = (SELECT receipt_id FROM @r WHERE tag = 'A');
EXEC lab.usp_lab_frequency_register @a;
IF (SELECT lot_count FROM lab.fn_lab_frequency_state(@a) WHERE period_type = 'Y') <> 6
    INSERT @fail (msg) VALUES (N'second register of the same receipt counted it again');

/* ---- unregister: delete G (first of supplier 2, not received) -> H becomes first; delete H -> counter removed */
DECLARE @g bigint = (SELECT receipt_id FROM @r WHERE tag = 'G'), @h bigint = (SELECT receipt_id FROM @r WHERE tag = 'H');
UPDATE lab.t_lab_receipt SET receipt_status = 'DELETED' WHERE receipt_id = @g;
EXEC lab.usp_lab_frequency_unregister @g;
IF NOT EXISTS (SELECT 1 FROM lab.fn_lab_frequency_state(@h) WHERE period_type = 'Y' AND is_first = 1 AND lot_count = 1 AND first_received = 0)
    INSERT @fail (msg) VALUES (N'unregister of the first lot: H should become first with count 1');
IF (SELECT seq_in_year FROM lab.t_lab_receipt WHERE receipt_id = @g) IS NOT NULL
    INSERT @fail (msg) VALUES (N'unregistered receipt keeps seq_in_year');
EXEC lab.usp_lab_frequency_unregister @g;   -- idempotent
UPDATE lab.t_lab_receipt SET receipt_status = 'DELETED' WHERE receipt_id = @h;
EXEC lab.usp_lab_frequency_unregister @h;
IF EXISTS (SELECT 1 FROM lab.t_lab_frequency_counter WHERE scope_key = CONCAT('P:', @item, ':', @sup2))
    INSERT @fail (msg) VALUES (N'counters of an empty scope / period not removed');
-- deleting a received first lot: the next first follows its own received state
DECLARE @b bigint = (SELECT receipt_id FROM @r WHERE tag = 'B');
UPDATE lab.t_lab_receipt SET receipt_status = 'DELETED' WHERE receipt_id = @b;
EXEC lab.usp_lab_frequency_unregister @b;
IF NOT EXISTS (SELECT 1 FROM lab.fn_lab_frequency_state(@a) s JOIN @r f ON f.receipt_id = s.first_receipt_id
               WHERE s.period_type = 'Y' AND f.tag = 'C' AND s.first_received = 0 AND s.lot_count = 5)
    INSERT @fail (msg) VALUES (N'after deleting B the first lot of the year should be C (L000, same day), not received, count 5');

ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM lab.t_lab_receipt WHERE receipt_number LIKE N'ZT-FQ-%')
    INSERT @fail (msg) VALUES (N'test data left behind');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'rm/020_frequency_counter: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS rm/020_frequency_counter';
