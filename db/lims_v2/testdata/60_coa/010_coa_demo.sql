/* testdata/60_coa/010_coa_demo.sql - DEV demo customer COA data (loaded with -WithTestData). Invented, not from LIMS_NK.
     templates : FMT1 standard format (no customer), FMT2 export format of customer CUS002 with extra lines;
                 BK-0001 / FG-0001 listed in both, item default (coa_format_code) FMT1
     certificates for the released bulk lot B2612011, created like the API would (coa.usp_coa_certificate_create,
     CUSTOMER_COA transitions in the action log, status with each action):
       invoice INV-DEMO-001  APPROVED (issuer -> QA supervisor -> QMR, e-sign transition)  -> print view
       invoice INV-DEMO-002  REVIEW at COA_REVIEW                                         -> queue COA_REVIEW
       invoice INV-DEMO-003  DRAFT at COA_CREATE, extra line 'Halal' still empty           -> queue COA_CREATE, is_complete 0
   Idempotent: skipped when the demo templates exist. Needs testdata 10_mst and 50_prod. */
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM coa.t_coa_template WHERE template_code = 'FMT1') RETURN;

BEGIN TRANSACTION;

INSERT coa.t_coa_template (template_code, template_name, customer_id, report_code, is_active, create_by)
SELECT 'FMT1', N'Format 1 - standard', NULL, 'COA_FORMAT_1', 1, N'testdata'
UNION ALL
SELECT 'FMT2', N'Format 2 - export customer B', p.partner_id, 'COA_FORMAT_2', 1, N'testdata'
FROM mst.t_mst_partner p WHERE p.partner_type = 'CUSTOMER' AND p.partner_code = N'CUS002';

INSERT coa.t_coa_template_item (template_id, line_type, item_id, test_method_id, line_label, spec_text, unit_text, line_value, sort_order, create_by)
SELECT t.template_id, x.line_type, i.item_id, NULL, x.label, x.spec, x.unit, x.val, x.ord, N'testdata'
FROM (VALUES ('FMT1', 'PRODUCT', N'BK-0001', N'Spicy Seasoning (bulk)',      NULL,                    NULL, NULL,              0),
             ('FMT1', 'PRODUCT', N'FG-0001', N'Spicy Seasoning 500 g',       NULL,                    NULL, NULL,              0),
             ('FMT1', 'EXTRA',   NULL,       N'Country of origin',           NULL,                    NULL, N'Thailand',       90),
             ('FMT2', 'PRODUCT', N'BK-0001', N'SPICY SEASONING BLEND',       NULL,                    NULL, NULL,              0),
             ('FMT2', 'PRODUCT', N'FG-0001', N'SPICY SEASONING 500 G',       NULL,                    NULL, NULL,              0),
             ('FMT2', 'EXTRA',   NULL,       N'Allergen',                    N'Declared on label',    NULL, N'Contains soy',   80),
             ('FMT2', 'EXTRA',   NULL,       N'Halal',                       N'Certified',            NULL, NULL,              85),
             ('FMT2', 'EXTRA',   N'FG-0001', N'Net weight',                  N'Not less than 500',    N'g', N'500',            15)
     ) x (template_code, line_type, item_number, label, spec, unit, val, ord)
JOIN coa.t_coa_template t ON t.template_code = x.template_code
LEFT JOIN mst.t_mst_item i ON i.item_number = x.item_number;

UPDATE p SET coa_format_code = 'FMT1', update_by = N'testdata', update_date = GETDATE()
FROM mst.t_mst_item_qc_profile p JOIN mst.t_mst_item i ON i.item_id = p.item_id
WHERE i.item_number IN (N'BK-0001', N'FG-0001') AND ISNULL(p.coa_format_code, '') <> 'FMT1';

DECLARE @st TABLE (code varchar(30) PRIMARY KEY, step_id int);
INSERT @st SELECT s.step_code, s.step_id FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE w.workflow_code = 'CUSTOMER_COA';

DECLARE @lot bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE lot_number = N'B2612011' AND stage_code = 'BULK');
DECLARE @fmt2 int = (SELECT template_id FROM coa.t_coa_template WHERE template_code = 'FMT2');
DECLARE @demo TABLE (seq int PRIMARY KEY, invoice nvarchar(50), template_id int NULL, target varchar(20));
INSERT @demo VALUES (1, N'INV-DEMO-001', @fmt2, 'APPROVED'), (2, N'INV-DEMO-002', @fmt2, 'COA_REVIEW'), (3, N'INV-DEMO-003', @fmt2, 'COA_CREATE');

DECLARE @seq int = 1, @id bigint, @no nvarchar(30), @target varchar(20), @inv nvarchar(50), @tpl int, @line smallint;
WHILE @seq <= 3
BEGIN
    SELECT @inv = invoice, @tpl = template_id, @target = target FROM @demo WHERE seq = @seq;
    EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @lot, @in_intTemplateId = @tpl, @in_dtIssueDate = '2026-12-04',
         @in_vchInvoiceNo = @inv, @in_vchPackingSize = N'25 kg / bag', @in_decQty = 200, @in_vchUserId = N'dev_coa_issuer',
         @out_bigCertificateId = @id OUTPUT, @out_vchCertificateNumber = @no OUTPUT;
    -- CREATE transition (API)
    UPDATE coa.t_coa_certificate SET current_step_id = (SELECT step_id FROM @st WHERE code = 'COA_CREATE') WHERE certificate_id = @id;
    INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, action_by)
    SELECT 'CERTIFICATE', @id, @lot, NULL, step_id, 'CREATE', N'dev_coa_issuer' FROM @st WHERE code = 'COA_CREATE';

    IF @target <> 'COA_CREATE'
    BEGIN
        SET @line = (SELECT line_no FROM coa.t_coa_certificate_line WHERE certificate_id = @id AND line_label = N'Halal');
        EXEC coa.usp_coa_certificate_line_set @id, @line, N'Certified (HAL-DEMO-0001)', N'dev_coa_issuer';
        -- SUBMIT (guard COA_LINES_COMPLETE) -> COA_REVIEW
        UPDATE coa.t_coa_certificate SET current_step_id = (SELECT step_id FROM @st WHERE code = 'COA_REVIEW'), certificate_status = 'REVIEW'
        WHERE certificate_id = @id;
        INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, action_by)
        SELECT 'CERTIFICATE', @id, @lot, f.step_id, t.step_id, 'SUBMIT', N'dev_coa_issuer'
        FROM @st f, @st t WHERE f.code = 'COA_CREATE' AND t.code = 'COA_REVIEW';
    END
    IF @target = 'APPROVED'
    BEGIN
        UPDATE coa.t_coa_certificate SET current_step_id = (SELECT step_id FROM @st WHERE code = 'COA_APPROVE') WHERE certificate_id = @id;
        INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, action_by)
        SELECT 'CERTIFICATE', @id, @lot, f.step_id, t.step_id, 'APPROVE', N'dev_qa_supervisor'
        FROM @st f, @st t WHERE f.code = 'COA_REVIEW' AND t.code = 'COA_APPROVE';
        UPDATE coa.t_coa_certificate SET current_step_id = (SELECT step_id FROM @st WHERE code = 'APPROVED'), certificate_status = 'APPROVED',
                                         update_by = N'dev_qmr', update_date = GETDATE()
        WHERE certificate_id = @id;
        INSERT wf.t_wf_action_log (entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, action_by)
        SELECT 'CERTIFICATE', @id, @lot, f.step_id, t.step_id, 'APPROVE', N'dev_qmr'
        FROM @st f, @st t WHERE f.code = 'COA_APPROVE' AND t.code = 'APPROVED';
    END
    SET @seq += 1;
END

COMMIT TRANSACTION;
