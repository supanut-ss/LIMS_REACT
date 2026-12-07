/* lab.usp_lab_frequency_mark_received - freeze "first lot" once that lot is QC-received (design decision #2, BR-03).
   Call in the QC Center RECEIVE transaction of the receipt. From then on a later lot with a lower number on the same
   create day no longer becomes first, and the lots referring to this one are no longer blocked by the BR-03 guard. */
CREATE OR ALTER PROCEDURE lab.usp_lab_frequency_mark_received
    @in_bigReceiptId bigint
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE c
       SET first_received = 1
      FROM lab.t_lab_frequency_counter c
      JOIN lab.fn_lab_receipt_periods(@in_bigReceiptId) p
        ON p.scope_key = c.scope_key AND p.period_type = c.period_type AND p.period_key = c.period_key
     WHERE c.first_receipt_id = @in_bigReceiptId AND c.first_received = 0;
END
GO
