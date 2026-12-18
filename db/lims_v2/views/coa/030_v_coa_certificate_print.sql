/* coa.v_coa_certificate_print - data source of the customer COA report (decision D4: report service / Jasper reads a
   view), one row per printed line with the header repeated (bsKeyId = certificate_line_key). Replaces legacy
   usp_lims_get_coa_list(@in_vchCoaID): the lines are the stored snapshot (coa.t_coa_certificate_line), never the live
   tests. The report picks its layout from report_code (legacy coa_format Format 1..8) and prints only APPROVED
   certificates; reviewed_* / approved_* come from the CUSTOMER_COA action log, approve_esign_attachment_id is the
   e-signature of the approval (legacy printed the QMR signature image of t_lims_qmr_signature). */
CREATE OR ALTER VIEW coa.v_coa_certificate_print
AS
SELECT  CONCAT(v.certificate_id, N'-', cl.line_no) AS certificate_line_key,
        v.certificate_id, v.certificate_number, v.certificate_status, v.template_code, v.report_code,
        v.customer_code, v.customer_name, v.product_name, v.item_number, v.item_name, v.stage_code, v.receipt_number,
        v.lot_number, v.mfg_date, v.expiry_date, v.issue_date, v.invoice_no, v.packing_size, v.qty, v.uom_code,
        cl.line_no, cl.line_source, cl.line_label, cl.spec_text, cl.unit_text, cl.result_text,
        rv.action_by                    AS reviewed_by,
        rv.action_date                  AS reviewed_date,
        ap.action_by                    AS approved_by,
        LTRIM(CONCAT(au.first_name, N' ', au.last_name)) AS approved_by_name,
        ap.action_date                  AS approved_date,
        ap.esign_attachment_id          AS approve_esign_attachment_id
FROM coa.v_coa_certificate v
JOIN coa.t_coa_certificate_line cl ON cl.certificate_id = v.certificate_id
OUTER APPLY (SELECT TOP (1) a.action_by, a.action_date
             FROM wf.t_wf_action_log a
             JOIN wf.t_wf_workflow_step st ON st.step_id = a.step_id AND st.step_code = 'COA_REVIEW'
             JOIN wf.t_wf_workflow w       ON w.workflow_id = st.workflow_id AND w.workflow_code = 'CUSTOMER_COA'
             WHERE a.entity_type = 'CERTIFICATE' AND a.entity_id = v.certificate_id AND a.action_code = 'APPROVE'
             ORDER BY a.action_date DESC, a.action_log_id DESC) rv
OUTER APPLY (SELECT TOP (1) a.action_by, a.action_date, a.esign_attachment_id
             FROM wf.t_wf_action_log a
             JOIN wf.t_wf_workflow_step st ON st.step_id = a.step_id AND st.step_code = 'COA_APPROVE'
             JOIN wf.t_wf_workflow w       ON w.workflow_id = st.workflow_id AND w.workflow_code = 'CUSTOMER_COA'
             WHERE a.entity_type = 'CERTIFICATE' AND a.entity_id = v.certificate_id AND a.action_code = 'APPROVE'
             ORDER BY a.action_date DESC, a.action_log_id DESC) ap
LEFT JOIN sec.t_com_user au ON au.user_id = ap.action_by;
GO
