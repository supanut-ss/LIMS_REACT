/* =====================================================================================
   coa.usp_coa_certificate_build - (re)builds the printed lines of a customer COA from the lab data (snapshot).
   Replaces the line part of legacy usp_lims_get_coa_list, which read the live tests on every print; V2 copies them
   into coa.t_coa_certificate_line, so what was reviewed and approved is what is printed later (immutable, triggers).

   Allowed while the certificate is DRAFT or RECHECK and its lot is RELEASED. Lines, in print order
   (coa_sequence of the spec / sort_order of the template line, then TEST / REFER before EXTRA, then label):
     TEST   one line per method of the lot's own tests whose spec version (the test's snapshot, BR-11) has
            coa_display = 1; a test replaced by a retest does not count; result only from a CLOSED test (judgement
            set), a REFER test (BR-02) without its own result shows the result of the test it refers to
     REFER  specs of the lot valid at its receive date with an every-n-th-lot frequency (1/5L, 1/10L, 1/30L, BR-01)
            and coa_display = 1 that have no test on this lot: the result of the latest earlier lot of the same
            counter scope (item + stage + warehouse + line, same receive year) with a closed test of the method
            (legacy took the earlier lot of warehouse + item + line by lot sequence). No such lot = line without
            result, which blocks SUBMIT (coa.fn_coa_certificate_check)
     EXTRA  template lines (coa.t_coa_template_item line_type EXTRA) of the certificate's template for every item
            or this item; the result typed on an earlier build is kept (matched on the label), else the default
   Result text: lab.fn_lab_result_text, legacy prints 'PASS' as 'Pass'. Standard: coa_limit_text of the spec, else
   lab.fn_lab_spec_limit_text. Label: coa_display_name of the method, else test_item_name.
   Errors: 50701 unknown certificate / not DRAFT or RECHECK, 50702 lot not released.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE coa.usp_coa_certificate_build
    @in_bigCertificateId bigint,
    @in_vchUserId        nvarchar(40),
    @out_intLineCount    int = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @tc int = @@TRANCOUNT;
    IF @tc = 0 BEGIN TRAN;

    DECLARE @status varchar(10), @receipt bigint, @template int;
    SELECT @status = certificate_status, @receipt = receipt_id, @template = template_id
    FROM coa.t_coa_certificate WITH (UPDLOCK, HOLDLOCK)
    WHERE certificate_id = @in_bigCertificateId;

    IF @status IS NULL OR @status NOT IN ('DRAFT', 'RECHECK')
        THROW 50701, N'usp_coa_certificate_build: certificate not found or not DRAFT / RECHECK', 1;

    DECLARE @item int, @stage varchar(10), @partner int, @location int, @line nvarchar(20), @receive date, @year smallint,
            @released bit;
    SELECT @item = item_id, @stage = stage_code, @partner = partner_id, @location = location_id, @line = line_code,
           @receive = CAST(receive_date AS date), @year = receive_year,
           @released = CASE WHEN receipt_status = 'RELEASED' THEN 1 ELSE 0 END
    FROM lab.t_lab_receipt WHERE receipt_id = @receipt;
    IF @released = 0
        THROW 50702, N'usp_coa_certificate_build: the lot is not released', 1;

    DECLARE @lines TABLE (src_order tinyint NOT NULL, sort_key int NOT NULL, line_source varchar(10) NOT NULL, test_id bigint NULL,
                          test_method_id int NULL, line_label nvarchar(200) NOT NULL, spec_text nvarchar(200) NULL,
                          unit_text nvarchar(50) NULL, result_text nvarchar(200) NULL);

    /* TEST: the lot's own tests, one per method (closed first, then the latest) */
    INSERT @lines (src_order, sort_key, line_source, test_id, test_method_id, line_label, spec_text, unit_text, result_text)
    SELECT 0, x.sort_key, 'TEST', x.test_id, x.test_method_id, x.line_label, x.spec_text, x.unit_text, x.result_text
    FROM (
        SELECT  ISNULL(sp.coa_sequence, 32767) AS sort_key, t.test_id, sp.test_method_id,
                COALESCE(m.coa_display_name, m.test_item_name) AS line_label,
                COALESCE(sp.coa_limit_text, lab.fn_lab_spec_limit_text(sp.prefix_limit, sp.limit_min, sp.limit_max, sp.limit_text)) AS spec_text,
                u.uom_code AS unit_text,
                CASE WHEN t.judgement IS NULL THEN NULL
                     ELSE COALESCE(lab.fn_lab_result_text(t.result_qualifier, t.result_value, t.result_text),
                                   CASE WHEN rt.judgement IS NOT NULL
                                        THEN lab.fn_lab_result_text(rt.result_qualifier, rt.result_value, rt.result_text) END) END AS result_text,
                ROW_NUMBER() OVER (PARTITION BY sp.test_method_id
                                   ORDER BY CASE WHEN t.judgement IS NULL THEN 1 ELSE 0 END, t.test_id DESC) AS rn
        FROM lab.t_lab_test t
        JOIN lab.t_lab_spec sp          ON sp.spec_id = t.spec_id
        JOIN lab.t_lab_test_method m    ON m.test_method_id = sp.test_method_id
        LEFT JOIN mst.t_mst_uom u       ON u.uom_id = sp.uom_id
        LEFT JOIN lab.t_lab_test rt     ON rt.test_id = t.refer_test_id
        WHERE t.receipt_id = @receipt
          AND sp.coa_display = 1
          AND NOT EXISTS (SELECT 1 FROM lab.t_lab_test n WHERE n.receipt_id = t.receipt_id AND n.retest_of_id = t.test_id)
    ) x
    WHERE x.rn = 1;

    /* REFER: every-n-th-lot specs of the lot without a test here -> latest earlier lot of the counter scope */
    INSERT @lines (src_order, sort_key, line_source, test_id, test_method_id, line_label, spec_text, unit_text, result_text)
    SELECT 0, ISNULL(sp.coa_sequence, 32767), 'REFER', src.test_id, sp.test_method_id,
           COALESCE(m.coa_display_name, m.test_item_name),
           COALESCE(sp.coa_limit_text, lab.fn_lab_spec_limit_text(sp.prefix_limit, sp.limit_min, sp.limit_max, sp.limit_text)),
           u.uom_code, src.result_text
    FROM (
        SELECT s.*, ROW_NUMBER() OVER (PARTITION BY s.test_method_id ORDER BY CASE WHEN s.partner_id = @partner THEN 0 ELSE 1 END) AS rn
        FROM lab.t_lab_spec s
        WHERE s.item_id = @item AND s.stage_code = @stage AND s.coa_display = 1
          AND (s.partner_id IS NULL OR s.partner_id = @partner)
          AND s.effective_from <= @receive AND (s.effective_to IS NULL OR s.effective_to > @receive)
    ) sp
    JOIN lab.t_lab_frequency_rule f ON f.frequency_code = sp.frequency_code AND f.period_type = 'NTH_LOT'
    JOIN lab.t_lab_test_method m    ON m.test_method_id = sp.test_method_id
    LEFT JOIN mst.t_mst_uom u       ON u.uom_id = sp.uom_id
    OUTER APPLY (
        SELECT TOP (1) t.test_id, lab.fn_lab_result_text(t.result_qualifier, t.result_value, t.result_text) AS result_text
        FROM lab.t_lab_receipt r
        JOIN lab.t_lab_test t      ON t.receipt_id = r.receipt_id AND t.judgement IS NOT NULL
        JOIN lab.t_lab_spec ts     ON ts.spec_id = t.spec_id AND ts.test_method_id = sp.test_method_id
        WHERE r.item_id = @item AND r.stage_code = @stage AND r.receive_year = @year
          AND ISNULL(r.location_id, 0) = ISNULL(@location, 0) AND ISNULL(r.line_code, N'') = ISNULL(@line, N'')
          AND r.receipt_status <> 'DELETED' AND r.receipt_id <> @receipt
          AND (r.receive_date < @receive OR (CAST(r.receive_date AS date) = @receive AND r.receipt_id < @receipt))
          AND NOT EXISTS (SELECT 1 FROM lab.t_lab_test n WHERE n.receipt_id = t.receipt_id AND n.retest_of_id = t.test_id)
        ORDER BY r.receive_date DESC, r.receipt_id DESC, t.test_id DESC
    ) src
    WHERE sp.rn = 1
      AND NOT EXISTS (SELECT 1 FROM @lines l WHERE l.test_method_id = sp.test_method_id);

    /* EXTRA: template lines; a result typed earlier survives the rebuild */
    DECLARE @old TABLE (line_label nvarchar(200) PRIMARY KEY, result_text nvarchar(200));
    INSERT @old (line_label, result_text)
    SELECT line_label, MAX(result_text)
    FROM coa.t_coa_certificate_line
    WHERE certificate_id = @in_bigCertificateId AND line_source = 'EXTRA' AND result_text IS NOT NULL
    GROUP BY line_label;

    INSERT @lines (src_order, sort_key, line_source, test_id, test_method_id, line_label, spec_text, unit_text, result_text)
    SELECT 1, ti.sort_order, 'EXTRA', NULL, ti.test_method_id, x.line_label, ti.spec_text, ti.unit_text,
           COALESCE(o.result_text, ti.line_value)
    FROM coa.t_coa_template_item ti
    LEFT JOIN lab.t_lab_test_method m ON m.test_method_id = ti.test_method_id
    CROSS APPLY (SELECT COALESCE(ti.line_label, m.coa_display_name, m.test_item_name) AS line_label) x
    LEFT JOIN @old o ON o.line_label = x.line_label
    WHERE ti.template_id = @template AND ti.line_type = 'EXTRA'
      AND (ti.item_id IS NULL OR ti.item_id = @item);

    DELETE coa.t_coa_certificate_line WHERE certificate_id = @in_bigCertificateId;

    INSERT coa.t_coa_certificate_line (certificate_id, line_no, line_source, test_id, test_method_id, line_label, spec_text, unit_text, result_text)
    SELECT @in_bigCertificateId,
           ROW_NUMBER() OVER (ORDER BY sort_key, src_order, line_label, test_method_id),
           line_source, test_id, test_method_id, line_label, spec_text, unit_text,
           CASE WHEN line_source <> 'EXTRA' AND result_text = N'PASS' THEN N'Pass' ELSE result_text END
    FROM @lines;
    SET @out_intLineCount = @@ROWCOUNT;

    UPDATE coa.t_coa_certificate
       SET update_by = @in_vchUserId, update_date = GETDATE()
     WHERE certificate_id = @in_bigCertificateId;

    IF @tc = 0 COMMIT;
END
GO
