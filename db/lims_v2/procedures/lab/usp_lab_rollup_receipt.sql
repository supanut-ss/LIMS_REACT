/* =====================================================================================
   lab.usp_lab_rollup_receipt - test / COA roll-up of a receipt (design section 6.4, replaces v_lims_qmr_review)
   Call in the same transaction as every change that can move it: tests created (test plan), a test closed by the
   supervisor (PASS / NOT PASS), a retest created (QMR recheck), a COA review finished or rechecked.

   Counts are taken again from the receipt's own tests (IX_t_lab_test_receipt, one seek) instead of adding deltas, so
   the counters cannot drift; a test that was superseded by a retest (retest_of_id) does not count.
     analysis_status : N/A (no analysis needed) | PENDING (no tests yet) | PROCESSING (open tests) | NOT PASS | PASS
     coa_status      : N/A (no COA needed) | PENDING (no review / review open) | NOT PASS | PASS (QC and QA reviews)
   OUTPUT for the API: the statuses the QMR decision (BR-05, C# QmrDecider) reads, and results_complete
   (= the RM_RECEIPT guard RESULTS_COMPLETE: nothing pending). The decision itself is not made here.
   ===================================================================================== */
CREATE OR ALTER PROCEDURE lab.usp_lab_rollup_receipt
    @in_bigReceiptId bigint
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @total int, @closed int, @failed int, @coa varchar(10);

    SELECT @total  = COUNT(*),
           @closed = SUM(CASE WHEN t.judgement IS NOT NULL THEN 1 ELSE 0 END),
           @failed = SUM(CASE WHEN t.judgement = 'NOT PASS' THEN 1 ELSE 0 END)
    FROM lab.t_lab_test t
    WHERE t.receipt_id = @in_bigReceiptId
      AND NOT EXISTS (SELECT 1 FROM lab.t_lab_test r WHERE r.receipt_id = t.receipt_id AND r.retest_of_id = t.test_id);

    SELECT @coa = CASE WHEN COUNT(*) = 0 THEN 'PENDING'
                       WHEN SUM(CASE WHEN review_result IS NULL THEN 1 ELSE 0 END) > 0 THEN 'PENDING'
                       WHEN SUM(CASE WHEN review_result = 'NOT PASS' THEN 1 ELSE 0 END) > 0 THEN 'NOT PASS'
                       ELSE 'PASS' END
    FROM lab.t_lab_document_review
    WHERE receipt_id = @in_bigReceiptId;

    UPDATE lab.t_lab_receipt
       SET tests_total     = @total,
           tests_closed    = ISNULL(@closed, 0),
           tests_failed    = ISNULL(@failed, 0),
           analysis_status = CASE WHEN requires_analysis = 0 THEN 'N/A'
                                  WHEN @total = 0 THEN 'PENDING'
                                  WHEN ISNULL(@closed, 0) < @total THEN 'PROCESSING'
                                  WHEN ISNULL(@failed, 0) > 0 THEN 'NOT PASS'
                                  ELSE 'PASS' END,
           coa_status      = CASE WHEN requires_coa = 0 THEN 'N/A' ELSE @coa END
    OUTPUT inserted.receipt_id, inserted.analysis_status, inserted.coa_status, inserted.is_hold, inserted.chk_contaminant,
           inserted.tests_total, inserted.tests_closed, inserted.tests_failed,
           CAST(CASE WHEN inserted.analysis_status IN ('PENDING', 'PROCESSING') OR inserted.coa_status = 'PENDING'
                     THEN 0 ELSE 1 END AS bit) AS results_complete
     WHERE receipt_id = @in_bigReceiptId;
END
GO
