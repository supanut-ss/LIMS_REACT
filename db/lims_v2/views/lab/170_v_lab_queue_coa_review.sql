/* lab.v_lab_queue_coa_review - open supplier COA reviews of every COA step (QC_COA, QC_SUPERVISOR, QA_COA,
   QA_SUPERVISOR); step_code tells the step, lab.usp_lab_queue_get filters it per screen. bsKeyId = document_review_id.
   Starts from the steps of the two COA workflows and FORCESEEKs into the filtered IX_t_lab_document_review_queue
   (open-work predicate review_result IS NULL inside the view) - see the queue views of the receipts. */
CREATE OR ALTER VIEW lab.v_lab_queue_coa_review
AS
SELECT  d.document_review_id, d.receipt_id, r.receipt_number, r.stage_code, r.item_id, i.item_number, i.item_name, r.partner_id,
        p.partner_name, r.lot_number, r.location_id, r.receive_date, d.review_type, d.current_step_id, s.step_code, s.step_name, d.remark,
        d.create_by, d.create_date, d.update_by, d.update_date
FROM wf.t_wf_workflow w
JOIN wf.t_wf_workflow_step s     ON s.workflow_id = w.workflow_id
JOIN lab.t_lab_document_review d WITH (FORCESEEK (IX_t_lab_document_review_queue (current_step_id)))
                                 ON d.current_step_id = s.step_id AND d.review_result IS NULL
JOIN lab.t_lab_receipt r         ON r.receipt_id = d.receipt_id
JOIN mst.t_mst_item i            ON i.item_id = r.item_id
LEFT JOIN mst.t_mst_partner p    ON p.partner_id = r.partner_id
WHERE w.workflow_code IN ('COA_REVIEW_QC', 'COA_REVIEW_QA');
GO
