/* coa.fn_coa_certificate_check - readiness of a customer COA, inline TVF (one row, none for an unknown id).
   The CUSTOMER_COA guard COA_LINES_COMPLETE (SUBMIT) is is_complete = 1:
     lot_released    the lot of the certificate is RELEASED (QMR approved)
     line_count      printed lines (at least one)
     missing_results lines without a result: an EXTRA line not filled in, or a REFER line (1/5L, 1/10L, 1/30L) for which
                     no earlier lot of the scope has a closed test - the lab has to test it first */
CREATE OR ALTER FUNCTION coa.fn_coa_certificate_check (@in_bigCertificateId bigint)
RETURNS TABLE
AS
RETURN
SELECT  c.certificate_id,
        c.certificate_status,
        CAST(CASE WHEN r.receipt_status = 'RELEASED' THEN 1 ELSE 0 END AS bit) AS lot_released,
        l.line_count,
        l.missing_results,
        CAST(CASE WHEN r.receipt_status = 'RELEASED' AND l.line_count > 0 AND l.missing_results = 0 THEN 1 ELSE 0 END AS bit) AS is_complete
FROM coa.t_coa_certificate c
JOIN lab.t_lab_receipt r ON r.receipt_id = c.receipt_id
CROSS APPLY (SELECT COUNT(*) AS line_count,
                    ISNULL(SUM(CASE WHEN NULLIF(LTRIM(RTRIM(cl.result_text)), N'') IS NULL THEN 1 ELSE 0 END), 0) AS missing_results
             FROM coa.t_coa_certificate_line cl
             WHERE cl.certificate_id = c.certificate_id) l
WHERE c.certificate_id = @in_bigCertificateId;
GO
