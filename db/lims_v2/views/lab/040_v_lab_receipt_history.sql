/* lab.v_lab_receipt_history - every receipt with its texts, workflow position and statuses (bsKeyId = receipt_id).
   Base of the receipt queue views (lab.v_lab_queue_wh_receive ...); the history screen filters it by item / lot / date. */
CREATE OR ALTER VIEW lab.v_lab_receipt_history
AS
SELECT  r.receipt_id,
        r.receipt_number,
        r.stage_code,
        r.item_id,
        i.item_number,
        i.item_name,
        r.partner_id,
        p.partner_code,
        p.partner_name,
        r.manufacturer_id,
        mf.partner_name                 AS manufacturer_name,
        r.location_id,
        l.location_code,
        l.location_name,
        r.line_code,
        r.inbound_order_number,
        r.lot_number,
        r.external_lot,
        r.qty_received,
        r.uom_id,
        u.uom_code,
        r.mfg_date,
        r.expiry_date,
        r.receive_date,
        r.seq_in_year,
        r.chk_appearance,
        r.chk_contaminant,
        r.chk_metal,
        r.requires_coa,
        r.requires_analysis,
        r.coa_status,
        r.analysis_status,
        r.tests_total,
        r.tests_closed,
        r.tests_failed,
        r.is_hold,
        r.qmr_status,
        r.qmr_by,
        r.qmr_date,
        r.receipt_status,
        r.current_step_id,
        w.workflow_code,
        s.step_code,
        s.step_name,
        r.remark,
        r.create_by,
        r.create_date,
        r.update_by,
        r.update_date
FROM lab.t_lab_receipt r
JOIN mst.t_mst_item i                ON i.item_id = r.item_id
LEFT JOIN mst.t_mst_partner p        ON p.partner_id = r.partner_id
LEFT JOIN mst.t_mst_partner mf       ON mf.partner_id = r.manufacturer_id
LEFT JOIN mst.t_mst_location l       ON l.location_id = r.location_id
LEFT JOIN mst.t_mst_uom u            ON u.uom_id = r.uom_id
LEFT JOIN wf.t_wf_workflow_step s    ON s.step_id = r.current_step_id
LEFT JOIN wf.t_wf_workflow w         ON w.workflow_id = s.workflow_id;
GO
