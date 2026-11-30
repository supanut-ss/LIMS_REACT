/* wf.v_wf_lot_history - business audit trail of a lot: every action on the receipt and on its samples / tests
   (wf.t_wf_action_log.root_receipt_id = lot key, one seek on IX_t_wf_action_log_lot). bsKeyId = action_log_id;
   the screen filters by root_receipt_id (or lot_number) and sorts by action_date.
   Read-only: the action log is append-only (security/010_app_role.sql denies UPDATE / DELETE). */
CREATE OR ALTER VIEW wf.v_wf_lot_history
AS
SELECT  al.action_log_id,
        al.root_receipt_id,
        rc.receipt_number,
        rc.lot_number,
        al.action_date,
        al.entity_type,
        al.entity_id,
        w.workflow_code,
        al.step_id,
        fs.step_code,
        fs.step_name,
        al.action_code,
        al.to_step_id,
        ts.step_code                    AS to_step_code,
        ts.step_name                    AS to_step_name,
        al.action_result,
        al.result_value,
        al.remark,
        al.action_by,
        usr.action_by_name,
        CAST(CASE WHEN al.esign_attachment_id IS NULL THEN 0 ELSE 1 END AS bit) AS is_esigned,
        al.esign_attachment_id
FROM wf.t_wf_action_log al
LEFT JOIN lab.t_lab_receipt rc          ON rc.receipt_id = al.root_receipt_id
LEFT JOIN wf.t_wf_workflow_step fs      ON fs.step_id = al.step_id
LEFT JOIN wf.t_wf_workflow_step ts      ON ts.step_id = al.to_step_id
LEFT JOIN wf.t_wf_workflow w            ON w.workflow_id = ISNULL(fs.workflow_id, ts.workflow_id)
OUTER APPLY (SELECT TOP (1) LTRIM(RTRIM(CONCAT(u.first_name, N' ', u.last_name))) AS action_by_name
             FROM sec.t_com_user u WHERE u.user_id = al.action_by) usr;   -- sec.t_com_user has no PK (WCS copy)
GO
