/* lab.fn_lab_fg_bulk_lot - BR-08 bulk link data for an FG receive, inline TVF (the decision itself is the API guard
   FG_RECEIVE_VALID). One row:
     bulk_required   - 1 unless the FG item's profile says requires_bulk_link = 0 (legacy exceptions F112 / F242 / F243 / F258
                       are now data) or the FG warehouse flow is JP(FG) (legacy skips the check there)
     bulk_receipt_id - the bulk lot with this number of a bulk item linked to the FG item (mst.t_mst_item_relation BULK_FG),
                       not deleted; legacy does not compare the warehouse ("แก้ไขไม่เช็ค WH") - neither does this
     bulk_found      - a matching bulk lot exists
   Usage: SELECT * FROM lab.fn_lab_fg_bulk_lot(@fg_item_id, @fg_location_id, @bulk_lot_number). */
CREATE OR ALTER FUNCTION lab.fn_lab_fg_bulk_lot (@in_intFgItemId int, @in_intLocationId int, @in_vchBulkLot nvarchar(50))
RETURNS TABLE
AS
RETURN
SELECT  CAST(CASE WHEN ISNULL(p.requires_bulk_link, 1) = 0 OR l.flow_code = 'JP(FG)' THEN 0 ELSE 1 END AS bit) AS bulk_required,
        b.receipt_id AS bulk_receipt_id,
        b.item_id    AS bulk_item_id,
        b.receipt_status AS bulk_receipt_status,
        b.qmr_status AS bulk_qmr_status,
        CAST(CASE WHEN b.receipt_id IS NULL THEN 0 ELSE 1 END AS bit) AS bulk_found
FROM (SELECT @in_intFgItemId AS item_id) x
LEFT JOIN mst.t_mst_item_qc_profile p ON p.item_id = x.item_id
LEFT JOIN mst.t_mst_location l        ON l.location_id = @in_intLocationId
OUTER APPLY (SELECT TOP (1) r.receipt_id, r.item_id, r.receipt_status, r.qmr_status
             FROM mst.t_mst_item_relation rel
             JOIN lab.t_lab_receipt r ON r.item_id = rel.parent_item_id AND r.lot_number = @in_vchBulkLot
                                     AND r.stage_code = 'BULK' AND r.receipt_status <> 'DELETED'
             WHERE rel.child_item_id = x.item_id AND rel.relation_type = 'BULK_FG'
             ORDER BY r.receive_date DESC, r.receipt_id DESC) b;
GO
