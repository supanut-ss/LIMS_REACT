/* lab.v_lab_document_review - supplier COA reviews (QC / QA track) with their receipt and workflow position
   (bsKeyId = document_review_id). Base of lab.v_lab_queue_coa_review. */
CREATE OR ALTER VIEW lab.v_lab_document_review
AS
SELECT  d.document_review_id,
        d.receipt_id,
        r.receipt_number,
        r.stage_code,
        r.item_id,
        i.item_number,
        i.item_name,
        r.partner_id,
        p.partner_name,
        r.lot_number,
        r.location_id,
        r.receive_date,
        d.review_type,
        d.review_result,
        d.current_step_id,
        w.workflow_code,
        s.step_code,
        s.step_name,
        d.remark,
        d.create_by,
        d.create_date,
        d.update_by,
        d.update_date
FROM lab.t_lab_document_review d
JOIN lab.t_lab_receipt r             ON r.receipt_id = d.receipt_id
JOIN mst.t_mst_item i                ON i.item_id = r.item_id
LEFT JOIN mst.t_mst_partner p        ON p.partner_id = r.partner_id
LEFT JOIN wf.t_wf_workflow_step s    ON s.step_id = d.current_step_id
LEFT JOIN wf.t_wf_workflow w         ON w.workflow_id = s.workflow_id;
GO
