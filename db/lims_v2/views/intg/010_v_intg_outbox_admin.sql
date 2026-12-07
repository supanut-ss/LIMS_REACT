/* intg.v_intg_outbox_admin - outbox monitor for the WMS interface screen (bsKeyId = outbox_id): status, attempts,
   last error, age, and the lot the event is about. Retry / dead-letter actions are API commands
   (POST /admin/outbox/{id}/retry, design section 8). */
CREATE OR ALTER VIEW intg.v_intg_outbox_admin
AS
SELECT  o.outbox_id,
        o.event_type,
        o.aggregate_id,
        o.idempotency_key,
        o.outbox_status,
        o.attempts,
        o.next_attempt_date,
        o.last_error,
        o.sent_date,
        DATEDIFF(minute, o.create_date, ISNULL(o.sent_date, GETDATE())) AS age_minutes,
        r.receipt_number,
        r.stage_code,
        r.lot_number,
        i.item_number,
        i.item_name,
        o.payload_json,
        o.create_by,
        o.create_date
FROM intg.t_intg_outbox o
LEFT JOIN lab.t_lab_receipt r ON r.receipt_id = o.aggregate_id
                             AND o.event_type IN ('LOT_RELEASED', 'LOT_QUARANTINED', 'FG_TO_WMS')
LEFT JOIN mst.t_mst_item i    ON i.item_id = r.item_id;
GO
