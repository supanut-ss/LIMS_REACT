/* =====================================================================================
   tests/prod/010_prod_workflow.sql - contract of BULK_RECEIPT, FG_RECEIPT and PROCESS_CONTROL (design section 5.2),
   FG QR format, process-control master data (BR-09). Generic rules are in tests/wf/010. Read-only.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

DECLARE @expect TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                       guard_code varchar(50) NULL, requires_esign bit);
INSERT @expect
SELECT w.code, t.f, t.a, t.t, CASE WHEN w.code = 'FG_RECEIPT' AND t.f = 'PROD_RECEIVE' AND t.a = 'SUBMIT' THEN 'FG_RECEIVE_VALID' ELSE t.g END, t.e
FROM (VALUES ('BULK_RECEIPT'), ('FG_RECEIPT')) w (code)
CROSS JOIN (VALUES
    (NULL, 'CREATE', 'PROD_RECEIVE', NULL, 0), ('PROD_RECEIVE', 'SUBMIT', 'PROD_SUPERVISOR', NULL, 0),
    ('PROD_RECEIVE', 'DELETE', 'DELETED', 'REMARK_REQUIRED', 0), ('PROD_SUPERVISOR', 'SUBMIT', 'QC_CENTER', 'PROCESS_CONTROL_READY', 0),
    ('PROD_SUPERVISOR', 'SUBMIT_DIRECT', 'QMR', 'NO_QC_REQUIRED', 0), ('PROD_SUPERVISOR', 'DELETE', 'DELETED', 'REMARK_REQUIRED', 0),
    ('QC_CENTER', 'RECEIVE', 'IN_LAB', 'REFER_LOT_RECEIVED', 0), ('QC_CENTER', 'RECHECK', 'PROD_RECEIVE', 'REMARK_REQUIRED', 0),
    ('QC_CENTER', 'DELETE', 'DELETED', 'REMARK_REQUIRED', 0), ('IN_LAB', 'COMPLETE', 'QMR', 'RESULTS_COMPLETE', 0),
    ('QMR', 'APPROVE', 'RELEASED', NULL, 1), ('QMR', 'QUARANTINE', 'QUARANTINED', NULL, 1),
    ('QMR', 'RECHECK_ANALYSIS', 'IN_LAB', 'REMARK_REQUIRED', 0)) t (f, a, t, g, e);
INSERT @expect VALUES
    ('PROCESS_CONTROL', NULL, 'CREATE', 'PC_TEST', NULL, 0), ('PROCESS_CONTROL', 'PC_TEST', 'SUBMIT', 'PC_APPROVAL', NULL, 0),
    ('PROCESS_CONTROL', 'PC_APPROVAL', 'PASS', 'CLOSED', 'DIFFERENT_USER_PREV_STEP', 0),
    ('PROCESS_CONTROL', 'PC_APPROVAL', 'NOT_PASS', 'CLOSED', 'DIFFERENT_USER_PREV_STEP', 0),
    ('PROCESS_CONTROL', 'PC_APPROVAL', 'RECHECK', 'PC_TEST', 'REMARK_REQUIRED', 0);
DECLARE @actual TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                       guard_code varchar(50) NULL, requires_esign bit);
INSERT @actual SELECT workflow_code, from_step_code, action_code, to_step_code, guard_code, requires_esign
FROM wf.v_wf_definition WHERE workflow_code IN ('BULK_RECEIPT', 'FG_RECEIPT', 'PROCESS_CONTROL');
INSERT @fail (msg) SELECT CONCAT(N'missing / different: ', workflow_code, N' ', ISNULL(from_code, '(entry)'), N' ', action_code)
FROM (SELECT * FROM @expect EXCEPT SELECT * FROM @actual) x;
INSERT @fail (msg) SELECT CONCAT(N'unexpected: ', workflow_code, N' ', ISNULL(from_code, '(entry)'), N' ', action_code)
FROM (SELECT * FROM @actual EXCEPT SELECT * FROM @expect) x;

/* FG QR: 12 fields in legacy order */
DECLARE @qr TABLE (seq int, tag varchar(50));
INSERT @qr VALUES (1, 'inbound_order_number'), (2, 'warehouse'), (3, 'line'), (4, 'item_number'), (5, 'lot_number'), (6, 'mfg_date'),
                  (7, 'expiry_date'), (8, 'amount'), (9, 'analysis'), (10, 'packing_machine'), (11, 'bulk_lot_number'), (12, 'shift');
INSERT @fail (msg)
SELECT CONCAT(N'FG QR field ', q.seq, N' ', q.tag, N' missing') FROM @qr q
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_barcode_format b WHERE b.tag_function = 'LIMS_FG_QR' AND b.tag_sequence = q.seq
                  AND b.tag_name = q.tag AND b.is_active = N'YES');
IF (SELECT COUNT(*) FROM sec.t_com_barcode_format WHERE tag_function = 'LIMS_FG_QR') <> 12
    INSERT @fail (msg) VALUES (N'FG QR must have exactly 12 fields');

/* BR-09 master data: every flagged Bulk / FG item has a current process-control spec; PC methods have a result field */
INSERT @fail (msg) SELECT CONCAT(N'item flagged has_process_control without PC spec: ', item_number) FROM lab.v_lab_pc_spec_missing;
INSERT @fail (msg)
SELECT CONCAT(N'process-control method without result parameter: ', m.method_code) FROM lab.t_lab_test_method m
WHERE m.analysis_group = 'PROCESS' AND NOT EXISTS (SELECT 1 FROM lab.t_lab_test_parameter p WHERE p.test_method_id = m.test_method_id AND p.is_result = 1);
INSERT @fail (msg)
SELECT CONCAT(N'PC spec on a non-PROCESS method: ', s.spec_id) FROM lab.t_lab_spec s JOIN lab.t_lab_test_method m ON m.test_method_id = s.test_method_id
WHERE s.stage_code IN ('PC_BULK', 'PC_FG') AND m.analysis_group <> 'PROCESS';

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'prod/010_prod_workflow: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS prod/010_prod_workflow';
