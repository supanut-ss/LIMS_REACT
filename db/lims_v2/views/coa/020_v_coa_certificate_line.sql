/* coa.v_coa_certificate_line - printed lines of a customer COA with the lot the result comes from (bsKeyId =
   certificate_line_key = '<certificate_id>-<line_no>'). source_lot_number differs from the certificate lot on REFER
   lines (1/5L, 1/10L, 1/30L result of an earlier lot). Read-only: results of EXTRA lines are entered through
   coa.usp_coa_certificate_line_set. */
CREATE OR ALTER VIEW coa.v_coa_certificate_line
AS
SELECT  CONCAT(cl.certificate_id, N'-', cl.line_no) AS certificate_line_key,
        cl.certificate_id,
        c.certificate_number,
        c.certificate_status,
        cl.line_no,
        cl.line_source,
        cl.line_label,
        cl.spec_text,
        cl.unit_text,
        cl.result_text,
        cl.test_method_id,
        m.method_code,
        cl.test_id,
        sr.receipt_number               AS source_receipt_number,
        sr.lot_number                   AS source_lot_number
FROM coa.t_coa_certificate_line cl
JOIN coa.t_coa_certificate c         ON c.certificate_id = cl.certificate_id
LEFT JOIN lab.t_lab_test_method m    ON m.test_method_id = cl.test_method_id
LEFT JOIN lab.t_lab_test t           ON t.test_id = cl.test_id
LEFT JOIN lab.t_lab_receipt sr       ON sr.receipt_id = t.receipt_id;
GO
