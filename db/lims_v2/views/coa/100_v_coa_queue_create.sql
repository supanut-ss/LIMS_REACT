/* coa.v_coa_queue_create - customer COAs at CUSTOMER_COA.COA_CREATE: DRAFT / RECHECK certificates of their creators (create screen, SUBMIT needs is_complete = 1)
   (bsKeyId = certificate_id). Served by lab.usp_lab_queue_get queue COA_CREATE; not scoped by location (lab / QA
   queue). Open-work predicate certificate_status IN ('DRAFT', 'RECHECK', 'REVIEW') = filter of IX_t_coa_certificate_queue. */
CREATE OR ALTER VIEW coa.v_coa_queue_create
AS
SELECT  c.certificate_id, c.certificate_number, c.certificate_status, c.receipt_id, r.receipt_number, r.stage_code, r.item_id,
        i.item_number, i.item_name, r.lot_number, r.location_id, t.template_code, p.partner_name AS customer_name, c.issue_date,
        c.invoice_no, c.product_name, c.current_step_id, s.step_code, k.lot_released, k.line_count, k.missing_results, k.is_complete,
        c.remark, c.create_by, c.create_date, c.update_by, c.update_date
FROM wf.t_wf_workflow w
JOIN wf.t_wf_workflow_step s       ON s.workflow_id = w.workflow_id AND s.step_code = 'COA_CREATE'
JOIN coa.t_coa_certificate c       ON c.current_step_id = s.step_id AND c.certificate_status IN ('DRAFT', 'RECHECK', 'REVIEW')
JOIN lab.t_lab_receipt r           ON r.receipt_id = c.receipt_id
JOIN mst.t_mst_item i              ON i.item_id = r.item_id
LEFT JOIN coa.t_coa_template t     ON t.template_id = c.template_id
LEFT JOIN mst.t_mst_partner p      ON p.partner_id = t.customer_id
CROSS APPLY coa.fn_coa_certificate_check(c.certificate_id) k
WHERE w.workflow_code = 'CUSTOMER_COA';
GO
