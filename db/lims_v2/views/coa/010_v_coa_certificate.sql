/* coa.v_coa_certificate - customer COAs with lot, item, template / customer and workflow position (bsKeyId =
   certificate_id). Base of the certificate list (/coa/history), the queues and the print view. */
CREATE OR ALTER VIEW coa.v_coa_certificate
AS
SELECT  c.certificate_id,
        c.certificate_number,
        c.certificate_status,
        c.current_step_id,
        s.step_code,
        s.step_name,
        c.receipt_id,
        r.receipt_number,
        r.stage_code,
        r.item_id,
        i.item_number,
        i.item_name,
        r.lot_number,
        r.location_id,
        l.location_code,
        r.line_code,
        c.template_id,
        t.template_code,
        t.template_name,
        t.report_code,
        t.customer_id,
        p.partner_code                  AS customer_code,
        p.partner_name                  AS customer_name,
        c.issue_date,
        c.invoice_no,
        c.packing_size,
        c.qty,
        c.uom_id,
        u.uom_code,
        c.product_name,
        c.mfg_date,
        c.expiry_date,
        c.remark,
        c.create_by,
        c.create_date,
        c.update_by,
        c.update_date
FROM coa.t_coa_certificate c
JOIN lab.t_lab_receipt r             ON r.receipt_id = c.receipt_id
JOIN mst.t_mst_item i                ON i.item_id = r.item_id
LEFT JOIN mst.t_mst_location l       ON l.location_id = r.location_id
LEFT JOIN coa.t_coa_template t       ON t.template_id = c.template_id
LEFT JOIN mst.t_mst_partner p        ON p.partner_id = t.customer_id
LEFT JOIN mst.t_mst_uom u            ON u.uom_id = c.uom_id
LEFT JOIN wf.t_wf_workflow_step s    ON s.step_id = c.current_step_id;
GO
