/* =====================================================================================
   tests/coa/040_coa_lifecycle.sql - phase 7 DoD: a certificate for a released lot is built, goes through
   CUSTOMER_COA (create -> submit -> recheck -> submit -> review -> approve with e-sign) and is read by the print view.
   Simulated in SQL like the API: every action must be a defined transition, status set with each action, action log.
   Also: queues per step, lot candidates, a second certificate rejected (CANCELLED, frozen). Own ZT data, rolled back.
   ===================================================================================== */
SET NOCOUNT ON;
IF OBJECT_ID('tempdb..#fail') IS NOT NULL DROP TABLE #fail;
CREATE TABLE #fail (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
GO
CREATE PROCEDURE #zt_coa_move
    @id bigint, @action varchar(20), @user nvarchar(40), @status varchar(10), @esign bit = 0
AS
BEGIN
    SET NOCOUNT ON;
    -- compiled in tempdb (other collation): compare string parameters with COLLATE
    DECLARE @from int, @to int, @needs bit, @root bigint;
    SELECT @from = current_step_id, @root = receipt_id FROM coa.t_coa_certificate WHERE certificate_id = @id;
    SELECT @to = t.to_step_id, @needs = t.requires_esign
    FROM wf.t_wf_transition t JOIN wf.t_wf_workflow w ON w.workflow_id = t.workflow_id
    WHERE w.workflow_code = 'CUSTOMER_COA' AND t.action_code = @action COLLATE Thai_CI_AS
      AND (t.from_step_id = @from OR (t.from_step_id IS NULL AND @from IS NULL));
    IF @to IS NULL
    BEGIN
        INSERT #fail (msg) VALUES (CONCAT(N'transition not allowed: ', @action, N' on certificate ', @id));
        RETURN;
    END
    IF @needs <> @esign
        INSERT #fail (msg) VALUES (CONCAT(N'e-sign flag of ', @action, N' expected ', @esign));
    UPDATE coa.t_coa_certificate
       SET current_step_id = @to, certificate_status = @status COLLATE Thai_CI_AS, update_by = @user, update_date = GETDATE()
     WHERE certificate_id = @id;
    INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, remark, action_by)
    VALUES ('CERTIFICATE', @id, @root, @from, @to, @action, CASE WHEN @action COLLATE Thai_CI_AS IN ('RECHECK', 'REJECT') THEN N'zt remark' END, @user);
END
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @uom smallint = (SELECT uom_id FROM mst.t_mst_uom WHERE uom_code = '%');
DECLARE @item int, @wh int, @m int, @s int, @tpl int, @cust int, @r bigint, @t bigint;
INSERT mst.t_mst_item (item_number, item_name, item_type, base_uom_id, create_by) VALUES (N'ZT-LCC-BK', N'zt lifecycle bulk', 'BULK', @uom, N'zt'); SET @item = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-LCC-W', N'zt', 'BULK', N'zt'); SET @wh = SCOPE_IDENTITY();
INSERT mst.t_mst_partner (partner_type, partner_code, partner_name, create_by) VALUES ('CUSTOMER', N'ZT-CUS', N'zt customer', N'zt'); SET @cust = SCOPE_IDENTITY();
INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_LCC_M', N'zt moisture', 'CHEMICAL', 'NUMERIC', N'zt'); SET @m = SCOPE_IDENTITY();
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_max, uom_id, frequency_code, coa_display, coa_sequence, effective_from, create_by)
VALUES (@item, @m, 'BULK', '<=', 5, @uom, '1/L', 1, 10, '2026-01-01', N'zt'); SET @s = SCOPE_IDENTITY();
SET @r = NEXT VALUE FOR lab.seq_receipt_id;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, lot_number, qty_received, uom_id, mfg_date, receive_date, receipt_status, qmr_status, create_by)
VALUES (@r, N'ZT-LCC-1', 'BULK', @item, @wh, N'ZT-L', N'ZTLCC1', 500, @uom, '2026-12-01', '2026-12-01', 'RELEASED', 'APPROVE', N'zt');
SET @t = NEXT VALUE FOR lab.seq_test_id;
INSERT lab.t_lab_test (test_id, receipt_id, spec_id, result_value, judgement, create_by) VALUES (@t, @r, @s, 3.2, 'PASS', N'zt');
INSERT coa.t_coa_template (template_code, template_name, customer_id, report_code, create_by) VALUES ('ZTLCC', N'zt lifecycle', @cust, 'ZT_RPT', N'zt'); SET @tpl = SCOPE_IDENTITY();
INSERT coa.t_coa_template_item (template_id, line_type, item_id, line_label, spec_text, line_value, sort_order, create_by)
VALUES (@tpl, 'PRODUCT', @item, N'ZT BLEND', NULL, NULL, 0, N'zt'), (@tpl, 'EXTRA', NULL, N'ZT Batch ref', N'as shipped', NULL, 90, N'zt');

-- lot candidate before any certificate
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_lot_candidate WHERE receipt_id = @r AND certificates = 0)
    INSERT #fail (msg) VALUES (N'released lot listed in a template must be a lot candidate with 0 certificates');

/* ---- create + CREATE */
DECLARE @c bigint, @no nvarchar(30);
EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @r, @in_intTemplateId = @tpl, @in_vchInvoiceNo = N'ZT-INV', @in_vchPackingSize = N'25 kg',
     @in_decQty = 40, @in_vchUserId = N'zt_issuer', @out_bigCertificateId = @c OUTPUT, @out_vchCertificateNumber = @no OUTPUT;
EXEC #zt_coa_move @c, 'CREATE', N'zt_issuer', 'DRAFT';
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_queue_create WHERE certificate_id = @c AND is_complete = 0 AND missing_results = 1)
    INSERT #fail (msg) VALUES (N'new draft must be in queue COA_CREATE, not complete (extra line empty)');

/* ---- fill extra, SUBMIT (guard COA_LINES_COMPLETE = fn check) */
DECLARE @ln smallint = (SELECT line_no FROM coa.t_coa_certificate_line WHERE certificate_id = @c AND line_source = 'EXTRA');
EXEC coa.usp_coa_certificate_line_set @c, @ln, N'REF-1', N'zt_issuer';
IF NOT EXISTS (SELECT 1 FROM coa.fn_coa_certificate_check(@c) WHERE is_complete = 1)
    INSERT #fail (msg) VALUES (N'guard COA_LINES_COMPLETE must pass before SUBMIT');
EXEC #zt_coa_move @c, 'SUBMIT', N'zt_issuer', 'REVIEW';
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_queue_review WHERE certificate_id = @c)
   OR EXISTS (SELECT 1 FROM coa.v_coa_queue_create WHERE certificate_id = @c)
    INSERT #fail (msg) VALUES (N'submitted certificate must move from queue COA_CREATE to COA_REVIEW');

/* ---- RECHECK back to the creator, change, rebuild, SUBMIT again */
EXEC #zt_coa_move @c, 'RECHECK', N'zt_qa', 'RECHECK';
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_queue_create WHERE certificate_id = @c AND certificate_status = 'RECHECK')
    INSERT #fail (msg) VALUES (N'rechecked certificate must be back in queue COA_CREATE with status RECHECK');
UPDATE coa.t_coa_certificate SET invoice_no = N'ZT-INV-2', update_by = N'zt_issuer' WHERE certificate_id = @c;
EXEC coa.usp_coa_certificate_build @c, N'zt_issuer';
EXEC #zt_coa_move @c, 'SUBMIT', N'zt_issuer', 'REVIEW';

/* ---- review, approval with e-sign */
EXEC #zt_coa_move @c, 'APPROVE', N'zt_qa', 'REVIEW';
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_queue_approve WHERE certificate_id = @c AND certificate_status = 'REVIEW')
    INSERT #fail (msg) VALUES (N'reviewed certificate must be in queue COA_APPROVE');
EXEC #zt_coa_move @c, 'APPROVE', N'zt_qmr', 'APPROVED', 1;
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_certificate WHERE certificate_id = @c AND certificate_status = 'APPROVED' AND step_code = 'APPROVED')
    INSERT #fail (msg) VALUES (N'certificate must end APPROVED at step APPROVED');
IF EXISTS (SELECT 1 FROM coa.v_coa_queue_create WHERE certificate_id = @c UNION ALL SELECT 1 FROM coa.v_coa_queue_review WHERE certificate_id = @c
           UNION ALL SELECT 1 FROM coa.v_coa_queue_approve WHERE certificate_id = @c)
    INSERT #fail (msg) VALUES (N'approved certificate must leave every queue');

/* ---- print view */
IF (SELECT COUNT(*) FROM coa.v_coa_certificate_print WHERE certificate_id = @c) <> 2
    INSERT #fail (msg) VALUES (N'print view: expected 2 lines');
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_certificate_print
               WHERE certificate_id = @c AND line_no = 1 AND line_source = 'TEST' AND line_label = N'zt moisture' AND spec_text = N'<= 5'
                 AND unit_text = N'%' AND result_text = N'3.2' AND certificate_number = @no AND product_name = N'ZT BLEND'
                 AND customer_name = N'zt customer' AND report_code = 'ZT_RPT' AND lot_number = N'ZTLCC1' AND mfg_date = '2026-12-01'
                 AND invoice_no = N'ZT-INV-2' AND packing_size = N'25 kg' AND qty = 40 AND uom_code = '%'
                 AND reviewed_by = N'zt_qa' AND approved_by = N'zt_qmr' AND approved_date IS NOT NULL)
    INSERT #fail (msg) VALUES (N'print view: header / line 1 / review / approval values not as expected');
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_certificate_print WHERE certificate_id = @c AND line_no = 2 AND line_source = 'EXTRA' AND result_text = N'REF-1')
    INSERT #fail (msg) VALUES (N'print view: extra line result kept through recheck and rebuild');
IF (SELECT COUNT(*) FROM wf.t_wf_action_log WHERE entity_type = 'CERTIFICATE' AND entity_id = @c) <> 6
    INSERT #fail (msg) VALUES (N'action log: expected 6 actions (create, submit, recheck, submit, approve, approve)');

/* ---- second certificate: rejected at review -> CANCELLED, frozen, not counted as candidate certificate */
DECLARE @c2 bigint;
EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @r, @in_intTemplateId = @tpl, @in_vchUserId = N'zt_issuer', @out_bigCertificateId = @c2 OUTPUT;
EXEC #zt_coa_move @c2, 'CREATE', N'zt_issuer', 'DRAFT';
SET @ln = (SELECT line_no FROM coa.t_coa_certificate_line WHERE certificate_id = @c2 AND line_source = 'EXTRA');
EXEC coa.usp_coa_certificate_line_set @c2, @ln, N'REF-2', N'zt_issuer';
EXEC #zt_coa_move @c2, 'SUBMIT', N'zt_issuer', 'REVIEW';
EXEC #zt_coa_move @c2, 'REJECT', N'zt_qa', 'CANCELLED';
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_certificate WHERE certificate_id = @c2 AND certificate_status = 'CANCELLED' AND step_code = 'CANCELLED')
    INSERT #fail (msg) VALUES (N'rejected certificate must be CANCELLED');
IF NOT EXISTS (SELECT 1 FROM coa.v_coa_lot_candidate WHERE receipt_id = @r AND certificates = 1)
    INSERT #fail (msg) VALUES (N'lot candidate: cancelled certificates must not count');

DECLARE @keep TABLE (msg nvarchar(400));
INSERT @keep SELECT msg FROM #fail;
ROLLBACK TRANSACTION;
INSERT #fail (msg) SELECT msg FROM @keep;

IF EXISTS (SELECT 1 FROM coa.t_coa_template WHERE template_code = 'ZTLCC') INSERT #fail (msg) VALUES (N'test data left behind');

IF EXISTS (SELECT 1 FROM #fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM #fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM #fail);
    PRINT @list;
    RAISERROR(N'coa/040_coa_lifecycle: %d violation(s) - see list above', 16, 1, @cnt);
END
ELSE
    PRINT N'PASS coa/040_coa_lifecycle';
