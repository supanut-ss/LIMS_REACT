/* =====================================================================================
   lab.usp_lab_frequency_register - count a new receipt in the frequency counters (design section 6.2, BR-01 / BR-02)
   Call inside the receipt-create transaction, after the INSERT of lab.t_lab_receipt.
   - one row per (scope, period type, period key) of lab.fn_lab_receipt_periods, created on first use
   - "first lot" = earliest create day, then lowest lot number (legacy order); a later lot of the SAME create day with
     a lower lot number takes over - unless the current first lot is already QC-received (first_received = 1 freezes it,
     design decision #2)
   - lot_count of the Y counter = the lot's sequence in the year -> lab.t_lab_receipt.seq_in_year (1/5L, 1/10L, 1/30L)
   - UPDATE WITH (UPDLOCK, HOLDLOCK): concurrent receipts of the same scope / period are serialized, other scopes are not
   - idempotent: a receipt with seq_in_year set is already registered (no second count)
   ===================================================================================== */
CREATE OR ALTER PROCEDURE lab.usp_lab_frequency_register
    @in_bigReceiptId bigint
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS (SELECT 1 FROM lab.t_lab_receipt WHERE receipt_id = @in_bigReceiptId)
        THROW 50301, N'usp_lab_frequency_register: receipt not found', 1;
    IF EXISTS (SELECT 1 FROM lab.t_lab_receipt WHERE receipt_id = @in_bigReceiptId AND seq_in_year IS NOT NULL)
        RETURN;   -- already registered

    DECLARE @p TABLE (scope_key varchar(60), period_type char(1), period_key varchar(10), lot_number nvarchar(50), create_day date,
                      PRIMARY KEY (period_type));
    INSERT @p SELECT scope_key, period_type, period_key, lot_number, create_day FROM lab.fn_lab_receipt_periods(@in_bigReceiptId);
    IF NOT EXISTS (SELECT 1 FROM @p) RETURN;   -- stage without counters

    DECLARE @seq int, @type char(1), @scope varchar(60), @key varchar(10), @lot nvarchar(50), @day date;
    DECLARE @out TABLE (lot_count int);

    BEGIN TRANSACTION;
    DECLARE c CURSOR LOCAL FAST_FORWARD FOR SELECT period_type, scope_key, period_key, lot_number, create_day FROM @p ORDER BY period_type;
    OPEN c; FETCH NEXT FROM c INTO @type, @scope, @key, @lot, @day;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        DELETE @out;
        UPDATE lab.t_lab_frequency_counter WITH (UPDLOCK, HOLDLOCK)
           SET first_receipt_id = CASE WHEN first_received = 0 AND first_create_day = @day AND @lot < first_lot_number
                                       THEN @in_bigReceiptId ELSE first_receipt_id END,
               first_lot_number = CASE WHEN first_received = 0 AND first_create_day = @day AND @lot < first_lot_number
                                       THEN @lot ELSE first_lot_number END,
               lot_count = lot_count + 1
        OUTPUT inserted.lot_count INTO @out
         WHERE scope_key = @scope AND period_type = @type AND period_key = @key;
        IF NOT EXISTS (SELECT 1 FROM @out)
        BEGIN
            INSERT lab.t_lab_frequency_counter (scope_key, period_type, period_key, first_receipt_id, first_lot_number,
                                                first_create_day, first_received, lot_count)
            VALUES (@scope, @type, @key, @in_bigReceiptId, @lot, @day, 0, 1);
            INSERT @out VALUES (1);
        END
        IF @type = 'Y' SET @seq = (SELECT lot_count FROM @out);
        FETCH NEXT FROM c INTO @type, @scope, @key, @lot, @day;
    END
    CLOSE c; DEALLOCATE c;

    UPDATE lab.t_lab_receipt SET seq_in_year = @seq WHERE receipt_id = @in_bigReceiptId;
    COMMIT TRANSACTION;
END
GO
