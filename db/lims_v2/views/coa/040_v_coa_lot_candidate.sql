/* coa.v_coa_lot_candidate - lots a customer COA can be created for (bsKeyId = receipt_id): released RM / PM / JP /
   Bulk / FG lots whose item is listed in at least one active template. default_template_code = the item default
   (mst.t_mst_item_qc_profile.coa_format_code), certificates = COAs of the lot that are not cancelled. */
CREATE OR ALTER VIEW coa.v_coa_lot_candidate
AS
SELECT  r.receipt_id,
        r.receipt_number,
        r.stage_code,
        r.item_id,
        i.item_number,
        i.item_name,
        r.lot_number,
        r.location_id,
        l.location_code,
        r.line_code,
        r.mfg_date,
        r.expiry_date,
        r.qty_received,
        u.uom_code,
        r.receive_date,
        qp.coa_format_code              AS default_template_code,
        (SELECT COUNT(*) FROM coa.t_coa_certificate c
         WHERE c.receipt_id = r.receipt_id AND c.certificate_status <> 'CANCELLED') AS certificates
FROM lab.t_lab_receipt r
JOIN mst.t_mst_item i                    ON i.item_id = r.item_id
LEFT JOIN mst.t_mst_location l           ON l.location_id = r.location_id
LEFT JOIN mst.t_mst_uom u                ON u.uom_id = r.uom_id
LEFT JOIN mst.t_mst_item_qc_profile qp   ON qp.item_id = r.item_id
WHERE r.receipt_status = 'RELEASED'
  AND r.stage_code IN ('RM', 'PM', 'JP', 'BULK', 'FG')
  AND EXISTS (SELECT 1 FROM coa.t_coa_template_item ti
              JOIN coa.t_coa_template t ON t.template_id = ti.template_id AND t.is_active = 1
              WHERE ti.line_type = 'PRODUCT' AND ti.item_id = r.item_id);
GO
