/* =====================================================================================
   lab.usp_lab_frequency_unregister - take a deleted receipt out of the frequency counters (DELETE of a lot, BR-12)
   Call in the delete transaction (the receipt row stays, receipt_status = 'DELETED').
   - lot_count - 1 for every counter of the receipt; a counter that drops to 0 is removed
   - when the receipt was the first lot: the next first lot is chosen again from the remaining (not deleted) receipts of
     the same scope and period with the same rule (earliest create day, lowest lot number); first_received follows that
     lot (a sample exists = QC-received)
   - seq_in_year of the other lots is not renumbered (legacy computes the sequence at receive time as well)
   - idempotent: a receipt without seq_in_year is not registered
   ===================================================================================== */
CREATE OR ALTER PROCEDURE lab.usp_lab_frequency_unregister
    @in_bigReceiptId bigint
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM lab.t_lab_receipt WHERE receipt_id = @in_bigReceiptId AND seq_in_year IS NOT NULL)
        RETURN;

    DECLARE @p TABLE (scope_key varchar(60), period_type char(1), period_key varchar(10), PRIMARY KEY (period_type));
    INSERT @p SELECT scope_key, period_type, period_key FROM lab.fn_lab_receipt_periods(@in_bigReceiptId);

    DECLARE @item int, @partner int, @location int, @line nvarchar(20), @stage varchar(10);
    SELECT @item = item_id, @partner = partner_id, @location = location_id, @line = line_code, @stage = stage_code
    FROM lab.t_lab_receipt WHERE receipt_id = @in_bigReceiptId;

    BEGIN TRANSACTION;
    -- every counter of the receipt loses one lot (locks the rows for the rest of the transaction)
    UPDATE c WITH (UPDLOCK, HOLDLOCK)
       SET lot_count = c.lot_count - 1
      FROM lab.t_lab_frequency_counter c
      JOIN @p p ON p.scope_key = c.scope_key AND p.period_type = c.period_type AND p.period_key = c.period_key;

    -- counters where the receipt was first: pick the next first lot among the remaining receipts of the scope / period
    UPDATE c
       SET first_receipt_id = n.receipt_id, first_lot_number = n.lot_number, first_create_day = n.create_day,
           first_received   = CASE WHEN EXISTS (SELECT 1 FROM lab.t_lab_sample s WHERE s.receipt_id = n.receipt_id) THEN 1 ELSE 0 END
      FROM lab.t_lab_frequency_counter c
      JOIN @p p ON p.scope_key = c.scope_key AND p.period_type = c.period_type AND p.period_key = c.period_key
     CROSS APPLY (SELECT TOP (1) o.receipt_id, o.lot_number, o.create_day
                  FROM lab.t_lab_receipt r
                  CROSS APPLY lab.fn_lab_receipt_periods(r.receipt_id) o
                  WHERE r.item_id = @item AND r.receipt_id <> @in_bigReceiptId AND r.receipt_status <> 'DELETED'
                    AND r.seq_in_year IS NOT NULL
                    AND ((@stage IN ('RM', 'PM', 'JP') AND r.stage_code IN ('RM', 'PM', 'JP') AND ISNULL(r.partner_id, 0) = ISNULL(@partner, 0))
                      OR (@stage IN ('BULK', 'FG') AND r.stage_code IN ('BULK', 'FG') AND ISNULL(r.location_id, 0) = ISNULL(@location, 0)
                          AND ISNULL(r.line_code, N'') = ISNULL(@line, N'')))
                    AND o.scope_key = c.scope_key AND o.period_type = c.period_type AND o.period_key = c.period_key
                  ORDER BY o.create_day, o.lot_number, o.receipt_id) n
     WHERE c.first_receipt_id = @in_bigReceiptId AND c.lot_count > 0;

    DELETE c
      FROM lab.t_lab_frequency_counter c
      JOIN @p p ON p.scope_key = c.scope_key AND p.period_type = c.period_type AND p.period_key = c.period_key
     WHERE c.lot_count <= 0;

    UPDATE lab.t_lab_receipt SET seq_in_year = NULL WHERE receipt_id = @in_bigReceiptId;
    COMMIT TRANSACTION;
END
GO
