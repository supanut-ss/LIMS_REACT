/* =====================================================================================
   tests/rm/040_queues.sql - queue views return only open work of their step; lab.usp_lab_queue_get applies the location
   scope (BR-14): mapped user = own locations, ADMIN = all, unmapped = nothing; refusals. Rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @n int, @msg nvarchar(4000), @err int;

BEGIN TRANSACTION;

DECLARE @st TABLE (code varchar(60) PRIMARY KEY, step_id int);
INSERT @st SELECT CONCAT(w.workflow_code, '.', s.step_code), s.step_id
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id;

DECLARE @item int, @spec int, @locA int, @locB int;
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-Q-1', N'queue', 'RM', N'zt'); SET @item = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-Q-A', N'zt', 'RM', N'zt'); SET @locA = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-Q-B', N'zt', 'JP', N'zt'); SET @locB = SCOPE_IDENTITY();
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, effective_from, create_by)
SELECT @item, test_method_id, 'RM', '2026-01-01', N'zt' FROM lab.t_lab_test_method WHERE method_code = 'CHE_LOD';
SET @spec = SCOPE_IDENTITY();

/* receipts: lot = expected queue (location A unless noted) */
DECLARE @rc TABLE (lot nvarchar(50), step varchar(60), status varchar(12), qmr varchar(15), loc int);
INSERT @rc VALUES
    (N'ZTQ-WHR-A',  'RM_RECEIPT.WH_RECEIVE',    'OPEN',     'PENDING', @locA),
    (N'ZTQ-WHR-B',  'RM_RECEIPT.WH_RECEIVE',    'OPEN',     'PENDING', @locB),   -- other location
    (N'ZTQ-WHS-A',  'RM_RECEIPT.WH_SUPERVISOR', 'OPEN',     'PENDING', @locA),
    (N'ZTQ-QCC-A',  'RM_RECEIPT.QC_CENTER',     'OPEN',     'PENDING', @locA),
    (N'ZTQ-LAB-A',  'RM_RECEIPT.IN_LAB',        'OPEN',     'PENDING', @locA),
    (N'ZTQ-QMR-A',  'RM_RECEIPT.QMR',           'OPEN',     'PENDING', @locA),
    (N'ZTQ-QMRD-A', 'RM_RECEIPT.QMR',           'OPEN',     'APPROVE', @locA),   -- decided, waiting to move on: not in queue
    (N'ZTQ-REL-A',  'RM_RECEIPT.RELEASED',      'RELEASED', 'APPROVE', @locA),
    (N'ZTQ-DEL-A',  'RM_RECEIPT.DELETED',       'DELETED',  'PENDING', @locA);
INSERT lab.t_lab_receipt (receipt_number, stage_code, item_id, location_id, lot_number, receive_date, receipt_status, qmr_status, current_step_id, create_by)
SELECT CONCAT(N'ZT-', x.lot), 'RM', @item, x.loc, x.lot, '2026-04-01', x.status, x.qmr, s.step_id, N'zt'
FROM @rc x JOIN @st s ON s.code = x.step;

/* tests on the lab lot: open at each test step, and closed ones */
DECLARE @lab bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE lot_number = N'ZTQ-LAB-A');
INSERT lab.t_lab_test (receipt_id, spec_id, current_step_id, judgement, remark, create_by)
SELECT @lab, @spec, s.step_id, x.j, x.tag, N'zt'
FROM (VALUES ('TEST_ANALYSIS.TESTER', NULL, N'T-OPEN'), ('TEST_ANALYSIS.REVIEWER', NULL, N'R-OPEN'),
             ('TEST_ANALYSIS.SUPERVISOR', NULL, N'S-OPEN'), ('TEST_ANALYSIS.CLOSED', 'PASS', N'CLOSED'),
             ('TEST_ANALYSIS.TESTER', 'N/A', N'T-DONE')) x (step, j, tag)
JOIN @st s ON s.code = x.step;

/* COA reviews */
INSERT lab.t_lab_document_review (receipt_id, review_type, review_result, current_step_id, remark, create_by)
SELECT @lab, x.t, x.res, s.step_id, x.tag, N'zt'
FROM (VALUES ('QC', 'COA_REVIEW_QC.QC_SUPERVISOR', NULL, N'QC-SUP'), ('QA', 'COA_REVIEW_QA.CLOSED', 'PASS', N'QA-DONE')) x (t, step, res, tag)
JOIN @st s ON s.code = x.step;

/* ---- views: exactly the expected open rows of the test data */
DECLARE @exp TABLE (queue sysname, lot_or_tag nvarchar(50));
INSERT @exp VALUES ('v_lab_queue_wh_receive', N'ZTQ-WHR-A'), ('v_lab_queue_wh_receive', N'ZTQ-WHR-B'),
                   ('v_lab_queue_wh_supervisor', N'ZTQ-WHS-A'), ('v_lab_queue_qc_center', N'ZTQ-QCC-A'), ('v_lab_queue_qmr', N'ZTQ-QMR-A'),
                   ('v_lab_queue_tester', N'T-OPEN'), ('v_lab_queue_reviewer', N'R-OPEN'), ('v_lab_queue_supervisor', N'S-OPEN'),
                   ('v_lab_queue_coa_review', N'QC-SUP');
DECLARE @act TABLE (queue sysname, lot_or_tag nvarchar(50));
INSERT @act SELECT 'v_lab_queue_wh_receive', lot_number FROM lab.v_lab_queue_wh_receive WHERE item_id = @item;
INSERT @act SELECT 'v_lab_queue_wh_supervisor', lot_number FROM lab.v_lab_queue_wh_supervisor WHERE item_id = @item;
INSERT @act SELECT 'v_lab_queue_qc_center', lot_number FROM lab.v_lab_queue_qc_center WHERE item_id = @item;
INSERT @act SELECT 'v_lab_queue_qmr', lot_number FROM lab.v_lab_queue_qmr WHERE item_id = @item;
INSERT @act SELECT 'v_lab_queue_tester', remark FROM lab.v_lab_queue_tester WHERE item_id = @item;
INSERT @act SELECT 'v_lab_queue_reviewer', remark FROM lab.v_lab_queue_reviewer WHERE item_id = @item;
INSERT @act SELECT 'v_lab_queue_supervisor', remark FROM lab.v_lab_queue_supervisor WHERE item_id = @item;
INSERT @act SELECT 'v_lab_queue_coa_review', remark FROM lab.v_lab_queue_coa_review WHERE item_id = @item;
INSERT @fail (msg) SELECT CONCAT(N'missing in ', queue, N': ', lot_or_tag) FROM (SELECT * FROM @exp EXCEPT SELECT * FROM @act) x;
INSERT @fail (msg) SELECT CONCAT(N'not open work in ', queue, N': ', lot_or_tag) FROM (SELECT * FROM @act EXCEPT SELECT * FROM @exp) x;
IF (SELECT COUNT(*) FROM lab.v_lab_lot_trace WHERE lot_number = N'ZTQ-LAB-A') <> 5
    INSERT @fail (msg) VALUES (N'v_lab_lot_trace: expected one row per test of the lot (5)');

/* ---- scoped SP: zt_wh is mapped to location A; zt_admin is in ADMIN; zt_none has no location.
        Warehouse queues are scoped, lab queues are not (BR-14 as legacy applies it) */
INSERT sec.t_com_user (user_id, user_group_id, first_name, create_by)
SELECT N'zt_admin', user_group_id, N'zt', N'zt' FROM sec.t_com_user_group WHERE name = N'ADMIN';
INSERT mst.t_mst_user_location (user_id, location_id, create_by) VALUES (N'zt_wh', @locA, N'zt');
DECLARE @lotfilter nvarchar(max) = N'{"items":[{"field":"lot_number","operator":"startsWith","value":"ZTQ-WHR"}]}';
DECLARE @itemfilter nvarchar(max) = N'{"items":[{"field":"item_number","operator":"equals","value":"ZT-Q-1"}]}';

DECLARE @case TABLE (no int PRIMARY KEY, queue varchar(30), usr nvarchar(40), filter nvarchar(max) NULL, expected int);
INSERT @case VALUES
    (1, 'WH_RECEIVE', N'zt_wh',    @lotfilter, 1),     -- only location A
    (2, 'WH_RECEIVE', N'zt_admin', @lotfilter, 2),     -- every location
    (3, 'WH_RECEIVE', N'zt_none',  @lotfilter, 0),     -- no mapping, nothing
    (4, 'TESTER',     N'zt_wh',    N'{"Items":[{"Field":"item_number","Operator":"equals","Value":"ZT-Q-1"}]}', 1),   -- BS-API-Core shape
    (5, 'QC_SUPERVISOR', N'zt_wh', @itemfilter, 1),
    (6, 'QC_COA',     N'zt_wh',    @itemfilter, 0),    -- the step filter keeps QC_SUPERVISOR rows out
    (7, 'QMR',        N'zt_wh',    @itemfilter, 1),
    (8, 'TESTER',     N'zt_none',  @itemfilter, 1),    -- lab queues are not scoped by location
    (9, 'WH_SUPERVISOR', N'zt_none', @itemfilter, 0),  -- warehouse queues are
    (10, 'WH_RECEIVE', N'zt_admin',
         N'{"items":[{"field":"lot_number","operator":"startsWith","value":"ZTQ-WHR"},{"field":"lot_number","operator":"doesNotContain","value":"-B"}]}', 1),
    (11, 'WH_RECEIVE', N'zt_admin',
         N'{"items":[{"field":"lot_number","operator":"startsWith","value":"ZTQ-WHR"},{"field":"lot_number","operator":"doesNotEqual","value":"ZTQ-WHR-A"}]}', 1);
DECLARE @no int, @queue varchar(30), @usr nvarchar(40), @filter nvarchar(max), @expected int;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT no, queue, usr, filter, expected FROM @case ORDER BY no;
OPEN c; FETCH NEXT FROM c INTO @no, @queue, @usr, @filter, @expected;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @n = NULL; SET @err = NULL;
    EXEC lab.usp_lab_queue_get @in_vchQueue = @queue, @in_vchUserId = @usr, @in_vchFilterModel = @filter, @in_intPageSize = 50,
         @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
    IF @err <> 0 OR @n <> @expected
        INSERT @fail (msg) VALUES (CONCAT(N'queue case ', @no, N' (', @queue, N', ', @usr, N'): expected ', @expected, N', got ', @n, N' err ', @err, N' ', @msg));
    FETCH NEXT FROM c INTO @no, @queue, @usr, @filter, @expected;
END
CLOSE c; DEALLOCATE c;

EXEC lab.usp_lab_queue_get @in_vchQueue = 'NOPE', @in_vchUserId = N'zt_wh', @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 50401 INSERT @fail (msg) VALUES (CONCAT(N'unknown queue: expected 50401, got ', @err));
-- an operator the SP cannot apply is refused, never ignored (the grid would show unfiltered rows under an active filter)
SET @filter = N'{"items":[{"field":"lot_number","operator":"matchesRegex","value":"ZTQ"}]}';
EXEC lab.usp_lab_queue_get @in_vchQueue = 'WH_RECEIVE', @in_vchUserId = N'zt_admin', @in_vchFilterModel = @filter,
     @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 50203 INSERT @fail (msg) VALUES (CONCAT(N'unknown filter operator: expected 50203, got ', @err, N' ', @msg));
EXEC lab.usp_lab_queue_get @in_vchOperation = N'DELETE', @in_vchQueue = 'QMR', @in_vchUserId = N'zt_wh', @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
IF @err <> 50400 INSERT @fail (msg) VALUES (CONCAT(N'write operation on a queue: expected 50400, got ', @err));

ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'rm/040_queues: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS rm/040_queues';
