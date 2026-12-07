/* lab.v_lab_queue_wh_supervisor - lots waiting for the warehouse supervisor (RM_RECEIPT.WH_SUPERVISOR).
   Queue view (design alignment section 2.3), served scoped by lab.usp_lab_queue_get; bsKeyId = receipt_id.
   The open-work predicate is inside the view with literals, and the view starts from the step row and FORCESEEKs into the
   filtered index IX_t_lab_receipt_queue: the step id is only known through the step code, so without the hint the optimizer scanned
   the whole table for the page query (tests/rm/060_queue_plans.ps1 checks the actual plan of the page and the count).
   Generated with the other queue views - same column names as the base view lab.v_lab_receipt_history. */
CREATE OR ALTER VIEW lab.v_lab_queue_wh_supervisor
AS
SELECT  r.receipt_id, r.receipt_number, r.stage_code, r.item_id, i.item_number, i.item_name, r.partner_id, p.partner_name,
        mf.partner_name AS manufacturer_name, r.location_id, l.location_code, l.location_name, r.line_code, r.inbound_order_number,
        r.lot_number, r.external_lot, r.qty_received, u.uom_code, r.mfg_date, r.expiry_date, r.receive_date, r.seq_in_year,
        r.chk_appearance, r.chk_contaminant, r.chk_metal, r.requires_coa, r.requires_analysis, r.coa_status, r.analysis_status,
        r.tests_total, r.tests_closed, r.tests_failed, r.is_hold, r.qmr_status, r.current_step_id, s.step_code, s.step_name, r.remark,
        r.create_by, r.create_date, r.update_by, r.update_date
FROM wf.t_wf_workflow w
JOIN wf.t_wf_workflow_step s     ON s.workflow_id = w.workflow_id
JOIN lab.t_lab_receipt r WITH (FORCESEEK (IX_t_lab_receipt_queue (stage_code, current_step_id)))
                                 ON r.current_step_id = s.step_id AND r.receipt_status = 'OPEN' AND r.stage_code IN ('RM', 'PM', 'JP')
JOIN mst.t_mst_item i            ON i.item_id = r.item_id
LEFT JOIN mst.t_mst_partner p    ON p.partner_id = r.partner_id
LEFT JOIN mst.t_mst_partner mf   ON mf.partner_id = r.manufacturer_id
LEFT JOIN mst.t_mst_location l   ON l.location_id = r.location_id
LEFT JOIN mst.t_mst_uom u        ON u.uom_id = r.uom_id
WHERE w.workflow_code = 'RM_RECEIPT' AND s.step_code = 'WH_SUPERVISOR';
GO
