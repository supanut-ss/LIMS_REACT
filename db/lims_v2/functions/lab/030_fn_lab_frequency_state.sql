/* lab.fn_lab_frequency_state - what the test plan (BR-01 / BR-02) and the refer-lot guard (BR-03) need to know about a
   receipt, one PK seek per period (design section 6.2), inline TVF:
     is_first        - the receipt is the first lot of its scope in the period (1/Y, 1/M, 1/W, 1/L*, 1/D apply to it)
     first_receipt_id / first_lot_number - the lot non-first receipts refer to (BR-02)
     first_received  - the first lot is already QC-received; a non-first lot with first_received = 0 is blocked (BR-03)
     lot_count       - lots of the scope in the period; for 'Y' this is the lot's sequence in the year at registration
   The receipt must be registered (lab.usp_lab_frequency_register). Requires fn_lab_receipt_periods (same folder). */
CREATE OR ALTER FUNCTION lab.fn_lab_frequency_state (@in_bigReceiptId bigint)
RETURNS TABLE
AS
RETURN
SELECT  p.receipt_id,
        p.scope_key,
        p.period_type,
        p.period_key,
        c.first_receipt_id,
        c.first_lot_number,
        CAST(CASE WHEN c.first_receipt_id = p.receipt_id THEN 1 ELSE 0 END AS bit) AS is_first,
        c.first_received,
        c.lot_count
FROM lab.fn_lab_receipt_periods(@in_bigReceiptId) p
LEFT JOIN lab.t_lab_frequency_counter c
       ON c.scope_key = p.scope_key AND c.period_type = p.period_type AND c.period_key = p.period_key;
GO
