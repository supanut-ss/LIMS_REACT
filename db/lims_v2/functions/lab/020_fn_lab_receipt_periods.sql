/* lab.fn_lab_receipt_periods - the frequency counter rows (scope, period type, period key) a receipt belongs to
   (design section 6.2), inline TVF. Shared by the register / unregister procedures and lab.fn_lab_frequency_state.
     scope   RM / PM / JP  : 'P:{item_id}:{partner_id}'                 (item + supplier)
             BULK / FG     : 'L:{item_id}:{location_id}:{line_code}'    (item + warehouse + line)
             other stages  : no counters (no rows)
     periods Y, M, W       : receive date
             S (1/L*)      : receive date, only lots whose number ends with 01 (legacy getFirstLotOfSupplier)
             D (1/D)       : mfg date, BULK / FG only (and only when the mfg date is known) */
CREATE OR ALTER FUNCTION lab.fn_lab_receipt_periods (@in_bigReceiptId bigint)
RETURNS TABLE
AS
RETURN
SELECT  r.receipt_id,
        CAST(CASE WHEN r.stage_code IN ('RM', 'PM', 'JP')
                  THEN CONCAT('P:', r.item_id, ':', ISNULL(r.partner_id, 0))
                  ELSE CONCAT('L:', r.item_id, ':', ISNULL(r.location_id, 0), ':', ISNULL(r.line_code, N'')) END AS varchar(60)) AS scope_key,
        p.period_type,
        k.period_key,
        r.lot_number,
        CAST(r.create_date AS date) AS create_day
FROM lab.t_lab_receipt r
CROSS APPLY (VALUES ('Y', r.receive_date), ('M', r.receive_date), ('W', r.receive_date),
                    ('S', CASE WHEN RIGHT(r.lot_number, 2) = N'01' THEN r.receive_date END),
                    ('D', CASE WHEN r.stage_code IN ('BULK', 'FG') THEN r.mfg_date END)) p (period_type, period_date)
CROSS APPLY lab.fn_lab_period_key(p.period_type, p.period_date) k
WHERE r.receipt_id = @in_bigReceiptId
  AND r.stage_code IN ('RM', 'PM', 'JP', 'BULK', 'FG')
  AND p.period_date IS NOT NULL;
GO
