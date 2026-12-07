/* intg.fn_intg_fg_to_wms_payload - payload of the FG_TO_WMS event of a released / quarantined FG lot, inline TVF.
   Field content of the legacy interface table t_lims_interface_fg_to_wms (item code / name / type, building, product
   date, lot, quantity, unit, analysis conclusion, final conclusion, remark) in English JSON names; the WMS adapter in the
   API maps them to the receiver's format. Usage: SELECT payload_json FROM intg.fn_intg_fg_to_wms_payload(@receipt_id). */
CREATE OR ALTER FUNCTION intg.fn_intg_fg_to_wms_payload (@in_bigReceiptId bigint)
RETURNS TABLE
AS
RETURN
SELECT  r.receipt_id,
        (SELECT r.receipt_number, i.item_number, i.item_name, i.item_type, l.location_code AS warehouse, r.line_code AS line,
                r.mfg_date AS product_date, r.lot_number, r.qty_received AS qty, u.uom_code AS unit, r.analysis_status,
                r.qmr_status AS final_conclusion, r.qmr_by, r.qmr_date, r.remark
         FOR JSON PATH, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES) AS payload_json
FROM lab.t_lab_receipt r
JOIN mst.t_mst_item i           ON i.item_id = r.item_id
LEFT JOIN mst.t_mst_location l  ON l.location_id = r.location_id
LEFT JOIN mst.t_mst_uom u       ON u.uom_id = r.uom_id
WHERE r.receipt_id = @in_bigReceiptId AND r.stage_code = 'FG';
GO
