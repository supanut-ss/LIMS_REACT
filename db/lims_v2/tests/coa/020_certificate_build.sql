/* =====================================================================================
   tests/coa/020_certificate_build.sql - phase 7: certificate lines come from CLOSED tests of the lot only
   (coa.usp_coa_certificate_create / _build / _line_set, coa.fn_coa_certificate_check). Own ZT data, rolled back.
     lot A  released, own tests; NaCl first NOT PASS then retested -> the retest counts
     lot B  released, NaCl own test, sensory = REFER test (BR-02) without own result -> result of lot A, MIC 1/5L not
            tested -> REFER line with lot A's result (same item / warehouse / line / year, earlier lot);
            a process-control test (spec without coa_display) and an OPEN test of a COA spec of another lot are ignored
     lot D  released, other line (no earlier lot in its scope) -> REFER line without result blocks SUBMIT
     lot C  not released -> refused
   Checks: header defaults, exact line set and order, EXTRA lines by item, result entry only on EXTRA lines, rebuild keeps
   typed results, default template from the item profile, errors 50702 / 50710 / 50711 / 50712 / 50720 / 50701.
   ===================================================================================== */
SET NOCOUNT ON;
GO
CREATE PROCEDURE #zt_coa_setup
AS
BEGIN
SET NOCOUNT ON;
DECLARE @uom smallint = (SELECT uom_id FROM mst.t_mst_uom WHERE uom_code = '%');
DECLARE @item int, @other int, @rm int, @wh int, @m_nacl int, @m_mic int, @m_sen int, @m_pc int;
INSERT mst.t_mst_item (item_number, item_name, item_type, base_uom_id, create_by) VALUES (N'ZT-COA-FG', N'zt coa fg', 'FG', @uom, N'zt'); SET @item = SCOPE_IDENTITY();
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-COA-BK', N'zt coa bulk', 'BULK', N'zt'); SET @other = SCOPE_IDENTITY();
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-COA-SW', N'zt swab', 'RM', N'zt'); SET @rm = SCOPE_IDENTITY();
INSERT mst.t_mst_location (location_type, location_code, location_name, flow_code, create_by) VALUES ('WH', N'ZT-COA-W', N'zt', 'FG', N'zt'); SET @wh = SCOPE_IDENTITY();
INSERT lab.t_lab_test_method (method_code, test_item_name, coa_display_name, analysis_group, result_type, create_by) VALUES ('ZT_COA_NACL', N'zt nacl', N'Salt (NaCl)', 'CHEMICAL', 'NUMERIC', N'zt'); SET @m_nacl = SCOPE_IDENTITY();
INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_COA_MIC', N'Total plate count zt', 'MICRO', 'NUMERIC', N'zt'); SET @m_mic = SCOPE_IDENTITY();
INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_COA_SEN', N'Taste zt', 'SENSORY', 'TEXT', N'zt'); SET @m_sen = SCOPE_IDENTITY();
INSERT lab.t_lab_test_method (method_code, test_item_name, analysis_group, result_type, create_by) VALUES ('ZT_COA_PC', N'zt pc', 'PROCESS', 'TEXT', N'zt'); SET @m_pc = SCOPE_IDENTITY();

DECLARE @s_nacl int, @s_mic int, @s_sen int, @s_pc int;
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_min, limit_max, uom_id, frequency_code, coa_display, coa_sequence, effective_from, create_by)
VALUES (@item, @m_nacl, 'FG', 'BETWEEN', 18, 24, @uom, '1/L', 1, 10, '2026-01-01', N'zt'); SET @s_nacl = SCOPE_IDENTITY();
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_max, frequency_code, coa_display, coa_sequence, coa_limit_text, effective_from, create_by)
VALUES (@item, @m_mic, 'FG', '<=', 10000, '1/5L', 1, 20, N'Not more than 10,000', '2026-01-01', N'zt'); SET @s_mic = SCOPE_IDENTITY();
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_text, frequency_code, coa_display, coa_sequence, effective_from, create_by)
VALUES (@item, @m_sen, 'FG', 'TEXT', N'Characteristic', '1/D', 1, 30, '2026-01-01', N'zt'); SET @s_sen = SCOPE_IDENTITY();
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_text, frequency_code, coa_display, effective_from, create_by)
VALUES (@item, @m_pc, 'PC_FG', 'TEXT', N'ok', '1/L', 0, '2026-01-01', N'zt'); SET @s_pc = SCOPE_IDENTITY();

DECLARE @tpl int, @tpl2 int;
INSERT coa.t_coa_template (template_code, template_name, report_code, create_by) VALUES ('ZTT1', N'zt format 1', 'ZT_REPORT', N'zt'); SET @tpl = SCOPE_IDENTITY();
INSERT coa.t_coa_template (template_code, template_name, create_by) VALUES ('ZTT2', N'zt format 2 (other items)', N'zt'); SET @tpl2 = SCOPE_IDENTITY();
INSERT coa.t_coa_template_item (template_id, line_type, item_id, test_method_id, line_label, spec_text, unit_text, line_value, sort_order, create_by)
VALUES (@tpl,  'PRODUCT', @item,  NULL, N'ZT PRODUCT 500 G', NULL, NULL, NULL, 0, N'zt'),
       (@tpl,  'EXTRA',   NULL,   NULL, N'ZT Origin', NULL, NULL, N'Thailand', 90, N'zt'),
       (@tpl,  'EXTRA',   @item,  NULL, N'ZT Weight', N'>= 500', N'g', NULL, 15, N'zt'),
       (@tpl,  'EXTRA',   @other, NULL, N'ZT Bulk only', NULL, NULL, N'x', 5, N'zt'),
       (@tpl2, 'PRODUCT', @other, NULL, N'ZT BULK', NULL, NULL, NULL, 0, N'zt');

-- lots: A, B (line L1, released), C (not released), D (line L2, released)
DECLARE @A bigint, @B bigint, @C bigint, @D bigint, @E bigint;
SET @A = NEXT VALUE FOR lab.seq_receipt_id;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, lot_number, qty_received, uom_id, mfg_date, expiry_date, receive_date, receipt_status, qmr_status, create_by)
VALUES (@A, N'ZT-COA-A', 'FG', @item, @wh, N'ZT-L1', N'ZTA01', 10, @uom, '2026-12-10', '2027-12-10', '2026-12-10', 'RELEASED', 'APPROVE', N'zt');
SET @B = NEXT VALUE FOR lab.seq_receipt_id;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, lot_number, qty_received, uom_id, mfg_date, expiry_date, receive_date, receipt_status, qmr_status, create_by)
VALUES (@B, N'ZT-COA-B', 'FG', @item, @wh, N'ZT-L1', N'ZTB02', 20, @uom, '2026-12-11', '2027-12-11', '2026-12-11', 'RELEASED', 'APPROVE', N'zt');
SET @C = NEXT VALUE FOR lab.seq_receipt_id;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, lot_number, receive_date, create_by)
VALUES (@C, N'ZT-COA-C', 'FG', @item, @wh, N'ZT-L1', N'ZTC03', '2026-12-12', N'zt');
SET @D = NEXT VALUE FOR lab.seq_receipt_id;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, location_id, line_code, lot_number, receive_date, receipt_status, qmr_status, create_by)
VALUES (@D, N'ZT-COA-D', 'FG', @item, @wh, N'ZT-L2', N'ZTD04', '2026-12-12', 'RELEASED', 'APPROVE', N'zt');
SET @E = NEXT VALUE FOR lab.seq_receipt_id;
INSERT lab.t_lab_receipt (receipt_id, receipt_number, stage_code, item_id, lot_number, receive_date, receipt_status, create_by)
VALUES (@E, N'ZT-COA-E', 'SWAB', @rm, N'ZTE05', '2026-12-12', 'RELEASED', N'zt');

-- lot A: NaCl 30 NOT PASS -> retest 21 PASS, MIC 500, sensory PASS
DECLARE @a_nacl1 bigint, @a_nacl2 bigint, @a_mic bigint, @a_sen bigint;
SET @a_nacl1 = NEXT VALUE FOR lab.seq_test_id; INSERT lab.t_lab_test (test_id, receipt_id, spec_id, result_value, judgement, create_by) VALUES (@a_nacl1, @A, @s_nacl, 30, 'NOT PASS', N'zt');
SET @a_nacl2 = NEXT VALUE FOR lab.seq_test_id; INSERT lab.t_lab_test (test_id, receipt_id, spec_id, retest_of_id, result_value, judgement, create_by) VALUES (@a_nacl2, @A, @s_nacl, @a_nacl1, 21, 'PASS', N'zt');
SET @a_mic = NEXT VALUE FOR lab.seq_test_id; INSERT lab.t_lab_test (test_id, receipt_id, spec_id, result_value, judgement, create_by) VALUES (@a_mic, @A, @s_mic, 500, 'PASS', N'zt');
SET @a_sen = NEXT VALUE FOR lab.seq_test_id; INSERT lab.t_lab_test (test_id, receipt_id, spec_id, result_text, judgement, create_by) VALUES (@a_sen, @A, @s_sen, N'PASS', 'PASS', N'zt');
-- lot B: NaCl 20.5, sensory refers to A, PC test (not on COA); lot C: open MIC test (not released, never used)
DECLARE @b_nacl bigint, @b_sen bigint;
SET @b_nacl = NEXT VALUE FOR lab.seq_test_id; INSERT lab.t_lab_test (test_id, receipt_id, spec_id, result_value, judgement, create_by) VALUES (@b_nacl, @B, @s_nacl, 20.5, 'PASS', N'zt');
SET @b_sen = NEXT VALUE FOR lab.seq_test_id; INSERT lab.t_lab_test (test_id, receipt_id, spec_id, test_origin, refer_test_id, judgement, create_by) VALUES (@b_sen, @B, @s_sen, 'REFER', @a_sen, 'PASS', N'zt');
INSERT lab.t_lab_test (receipt_id, spec_id, test_origin, result_text, judgement, create_by) VALUES (@B, @s_pc, 'PROCESS', N'ok', 'PASS', N'zt');
INSERT lab.t_lab_test (receipt_id, spec_id, result_value, create_by) VALUES (@C, @s_mic, 1, N'zt');
-- lot D: NaCl and sensory only (MIC 1/5L not tested, no earlier lot on line L2)
INSERT lab.t_lab_test (receipt_id, spec_id, result_value, judgement, create_by) VALUES (@D, @s_nacl, 19, 'PASS', N'zt');
INSERT lab.t_lab_test (receipt_id, spec_id, result_text, judgement, create_by) VALUES (@D, @s_sen, N'PASS', 'PASS', N'zt');

END
GO
SET NOCOUNT ON;
SET XACT_ABORT OFF;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

BEGIN TRAN;
EXEC #zt_coa_setup;
DECLARE @uom smallint = (SELECT uom_id FROM mst.t_mst_uom WHERE uom_code = '%');
DECLARE @item int = (SELECT item_id FROM mst.t_mst_item WHERE item_number = N'ZT-COA-FG');
DECLARE @m_nacl int = (SELECT test_method_id FROM lab.t_lab_test_method WHERE method_code = 'ZT_COA_NACL'),
        @m_mic int = (SELECT test_method_id FROM lab.t_lab_test_method WHERE method_code = 'ZT_COA_MIC'),
        @m_sen int = (SELECT test_method_id FROM lab.t_lab_test_method WHERE method_code = 'ZT_COA_SEN');
DECLARE @tpl int = (SELECT template_id FROM coa.t_coa_template WHERE template_code = 'ZTT1'),
        @tpl2 int = (SELECT template_id FROM coa.t_coa_template WHERE template_code = 'ZTT2');
DECLARE @A bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-COA-A'),
        @B bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-COA-B'),
        @C bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-COA-C'),
        @D bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-COA-D'),
        @E bigint = (SELECT receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-COA-E');
DECLARE @a_nacl1 bigint = (SELECT test_id FROM lab.t_lab_test WHERE receipt_id = @A AND result_value = 30),
        @a_nacl2 bigint = (SELECT test_id FROM lab.t_lab_test WHERE receipt_id = @A AND result_value = 21),
        @a_mic bigint = (SELECT test_id FROM lab.t_lab_test WHERE receipt_id = @A AND result_value = 500),
        @b_nacl bigint = (SELECT test_id FROM lab.t_lab_test WHERE receipt_id = @B AND result_value = 20.5),
        @b_sen bigint = (SELECT test_id FROM lab.t_lab_test WHERE receipt_id = @B AND test_origin = 'REFER');

/* ---- 1. create on lot B */
DECLARE @cB bigint, @noB nvarchar(30);
BEGIN TRY
    EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @B, @in_intTemplateId = @tpl, @in_vchInvoiceNo = N'ZT-INV-1',
         @in_vchUserId = N'zt_issuer', @out_bigCertificateId = @cB OUTPUT, @out_vchCertificateNumber = @noB OUTPUT;
END TRY
BEGIN CATCH
    INSERT @fail (msg) VALUES (CONCAT(N'create lot B failed: ', ERROR_MESSAGE()));
END CATCH

IF NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate WHERE certificate_id = @cB AND certificate_number = @noB AND certificate_status = 'DRAFT'
               AND product_name = N'ZT PRODUCT 500 G' AND mfg_date = '2026-12-11' AND expiry_date = '2027-12-11' AND uom_id = @uom
               AND issue_date = CAST(GETDATE() AS date) AND current_step_id IS NULL AND create_by = N'zt_issuer')
    INSERT @fail (msg) VALUES (N'lot B header: status / product name / dates / uom / issue date not as expected');
IF @noB NOT LIKE N'COA[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
    INSERT @fail (msg) VALUES (CONCAT(N'certificate number not from RUNNING.CERTIFICATE: ', @noB));

/* ---- 2. exact lines of lot B */
DECLARE @expect TABLE (line_no smallint, line_source varchar(10), test_id bigint NULL, test_method_id int NULL, line_label nvarchar(200),
                       spec_text nvarchar(200) NULL, unit_text nvarchar(50) NULL, result_text nvarchar(200) NULL);
INSERT @expect VALUES
    (1, 'TEST',  @b_nacl, @m_nacl, N'Salt (NaCl)',          N'18 - 24',              N'%',  N'20.5'),
    (2, 'EXTRA', NULL,    NULL,    N'ZT Weight',            N'>= 500',               N'g',  NULL),
    (3, 'REFER', @a_mic,  @m_mic,  N'Total plate count zt', N'Not more than 10,000', NULL,  N'500'),
    (4, 'TEST',  @b_sen,  @m_sen,  N'Taste zt',             N'Characteristic',       NULL,  N'Pass'),
    (5, 'EXTRA', NULL,    NULL,    N'ZT Origin',            NULL,                    NULL,  N'Thailand');
INSERT @fail (msg)
SELECT CONCAT(N'lot B line missing / different: ', line_no, N' ', line_source, N' ', line_label, N' = ', ISNULL(result_text, N'(null)'))
FROM (SELECT * FROM @expect
      EXCEPT SELECT line_no, line_source, test_id, test_method_id, line_label, spec_text, unit_text, result_text
             FROM coa.t_coa_certificate_line WHERE certificate_id = @cB) x;
INSERT @fail (msg)
SELECT CONCAT(N'lot B unexpected line: ', line_no, N' ', line_source, N' ', line_label, N' = ', ISNULL(result_text, N'(null)'))
FROM (SELECT line_no, line_source, test_id, test_method_id, line_label, spec_text, unit_text, result_text
      FROM coa.t_coa_certificate_line WHERE certificate_id = @cB
      EXCEPT SELECT * FROM @expect) x;

/* ---- 3. readiness + result entry */
IF NOT EXISTS (SELECT 1 FROM coa.fn_coa_certificate_check(@cB) WHERE lot_released = 1 AND line_count = 5 AND missing_results = 1 AND is_complete = 0)
    INSERT @fail (msg) VALUES (N'lot B check: expected 5 lines, 1 missing, not complete');
EXEC coa.usp_coa_certificate_line_set @cB, 2, N'  505 ', N'zt_issuer';
IF NOT EXISTS (SELECT 1 FROM coa.fn_coa_certificate_check(@cB) WHERE missing_results = 0 AND is_complete = 1)
    INSERT @fail (msg) VALUES (N'lot B check: complete after the extra result was entered');

/* ---- 4. rebuild keeps the typed result, same lines */
EXEC coa.usp_coa_certificate_build @cB, N'zt_issuer';
IF NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate_line WHERE certificate_id = @cB AND line_no = 2 AND result_text = N'505')
   OR (SELECT COUNT(*) FROM coa.t_coa_certificate_line WHERE certificate_id = @cB) <> 5
    INSERT @fail (msg) VALUES (N'rebuild lost the typed EXTRA result or changed the line count');

/* ---- 5. lot A: the retest counts, MIC is an own TEST line */
DECLARE @cA bigint;
EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @A, @in_intTemplateId = @tpl, @in_vchUserId = N'zt_issuer', @out_bigCertificateId = @cA OUTPUT;
IF NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate_line WHERE certificate_id = @cA AND test_id = @a_nacl2 AND result_text = N'21' AND line_source = 'TEST')
   OR EXISTS (SELECT 1 FROM coa.t_coa_certificate_line WHERE certificate_id = @cA AND test_id = @a_nacl1)
    INSERT @fail (msg) VALUES (N'lot A: NaCl line must come from the retest (21), not the replaced test');
IF NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate_line WHERE certificate_id = @cA AND test_id = @a_mic AND line_source = 'TEST' AND result_text = N'500')
    INSERT @fail (msg) VALUES (N'lot A: MIC must be an own TEST line');

/* ---- 6. lot D: no earlier lot in its scope -> REFER line without result, never complete */
DECLARE @cD bigint;
EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @D, @in_intTemplateId = @tpl, @in_vchUserId = N'zt_issuer', @out_bigCertificateId = @cD OUTPUT;
UPDATE coa.t_coa_certificate SET current_step_id = NULL WHERE certificate_id = @cD;   -- no-op write, must be allowed in DRAFT
DECLARE @wl smallint = (SELECT line_no FROM coa.t_coa_certificate_line WHERE certificate_id = @cD AND line_label = N'ZT Weight');
EXEC coa.usp_coa_certificate_line_set @cD, @wl, N'501', N'zt_issuer';
IF NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate_line WHERE certificate_id = @cD AND line_source = 'REFER' AND test_method_id = @m_mic
               AND test_id IS NULL AND result_text IS NULL)
    INSERT @fail (msg) VALUES (N'lot D: expected a REFER line without source and result');
IF NOT EXISTS (SELECT 1 FROM coa.fn_coa_certificate_check(@cD) WHERE missing_results = 1 AND is_complete = 0)
    INSERT @fail (msg) VALUES (N'lot D: the REFER line without result must block SUBMIT');

/* ---- 7. default template from the item profile */
INSERT mst.t_mst_item_qc_profile (item_id, coa_format_code, create_by) VALUES (@item, 'ZTT1', N'zt');
DECLARE @cDef bigint;
EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @B, @in_vchUserId = N'zt_issuer', @out_bigCertificateId = @cDef OUTPUT;
IF NOT EXISTS (SELECT 1 FROM coa.t_coa_certificate WHERE certificate_id = @cDef AND template_id = @tpl)
    INSERT @fail (msg) VALUES (N'default template (coa_format_code) not used');

IF @@TRANCOUNT > 0 ROLLBACK;

/* ---- 8. refusals: each in its own transaction (a refusal under XACT_ABORT dooms the caller's work) */
DECLARE @cases TABLE (seq int PRIMARY KEY, expected int, label nvarchar(100));
INSERT @cases VALUES (1, 50702, N'lot not released'), (2, 50710, N'not a lot stage (SWAB)'), (3, 50712, N'template does not list the item'),
                     (4, 50712, N'template not active'), (5, 50710, N'unknown lot'), (6, 50711, N'no template and no item default'),
                     (7, 50720, N'result entry on a TEST line'), (8, 50701, N'build of a REVIEW certificate'),
                     (9, 50701, N'result entry on a REVIEW certificate');
DECLARE @i int = 1, @x int, @label nvarchar(100), @err int, @rc bigint;
WHILE @i <= 9
BEGIN
    SELECT @x = expected, @label = label FROM @cases WHERE seq = @i;
    SET @err = 0;
    BEGIN TRAN;
    EXEC #zt_coa_setup;
    SELECT @B = receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-COA-B';
    SELECT @C = receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-COA-C';
    SELECT @E = receipt_id FROM lab.t_lab_receipt WHERE receipt_number = N'ZT-COA-E';
    SELECT @tpl = template_id FROM coa.t_coa_template WHERE template_code = 'ZTT1';
    SELECT @tpl2 = template_id FROM coa.t_coa_template WHERE template_code = 'ZTT2';
    BEGIN TRY
        IF @i = 1 EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @C, @in_intTemplateId = @tpl, @in_vchUserId = N'zt';
        IF @i = 2 EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @E, @in_intTemplateId = @tpl, @in_vchUserId = N'zt';
        IF @i = 3 EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @B, @in_intTemplateId = @tpl2, @in_vchUserId = N'zt';
        IF @i = 4
        BEGIN
            UPDATE coa.t_coa_template SET is_active = 0 WHERE template_id = @tpl;
            EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @B, @in_intTemplateId = @tpl, @in_vchUserId = N'zt';
        END
        IF @i = 5 EXEC coa.usp_coa_certificate_create @in_bigReceiptId = -1, @in_intTemplateId = @tpl, @in_vchUserId = N'zt';
        IF @i = 6 EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @B, @in_vchUserId = N'zt';
        IF @i IN (7, 8, 9)
        BEGIN
            EXEC coa.usp_coa_certificate_create @in_bigReceiptId = @B, @in_intTemplateId = @tpl, @in_vchUserId = N'zt', @out_bigCertificateId = @rc OUTPUT;
            IF @i IN (8, 9) UPDATE coa.t_coa_certificate SET certificate_status = 'REVIEW' WHERE certificate_id = @rc;
            IF @i = 7 EXEC coa.usp_coa_certificate_line_set @rc, 1, N'99', N'zt';
            IF @i = 8 EXEC coa.usp_coa_certificate_build @rc, N'zt';
            IF @i = 9 EXEC coa.usp_coa_certificate_line_set @rc, 2, N'1', N'zt';
        END
    END TRY
    BEGIN CATCH
        SET @err = ERROR_NUMBER();
    END CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    IF @err <> @x INSERT @fail (msg) VALUES (CONCAT(@label, N': expected ', @x, N', got ', @err));
    SET @i += 1;
END

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'coa/020_certificate_build: %d violation(s) - see list above', 16, 1, @cnt);
END
ELSE
    PRINT N'PASS coa/020_certificate_build';
