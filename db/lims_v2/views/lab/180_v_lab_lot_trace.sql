/* lab.v_lab_lot_trace - one lot from receipt to result: one row per test of the receipt (a receipt without tests
   gives one row with empty test columns). bsKeyId = trace_key ('receipt_id-test_id'); filter by lot_number / item. */
CREATE OR ALTER VIEW lab.v_lab_lot_trace
AS
SELECT  CONCAT(r.receipt_id, '-', ISNULL(t.test_id, 0)) AS trace_key,
        r.receipt_id,
        r.receipt_number,
        r.stage_code,
        r.item_number,
        r.item_name,
        r.partner_name,
        r.lot_number,
        r.receive_date,
        r.receipt_status,
        r.step_code                     AS receipt_step_code,
        r.qmr_status,
        r.coa_status,
        r.analysis_status,
        t.test_id,
        t.sample_number,
        t.method_code,
        t.test_item_name,
        t.spec_version_no,
        t.prefix_limit,
        t.limit_min,
        t.limit_max,
        t.limit_text,
        t.test_origin,
        t.result_value,
        t.result_text,
        t.result_qualifier,
        t.judgement,
        t.step_code                     AS test_step_code
FROM lab.v_lab_receipt_history r
LEFT JOIN lab.v_lab_test t ON t.receipt_id = r.receipt_id;
GO
