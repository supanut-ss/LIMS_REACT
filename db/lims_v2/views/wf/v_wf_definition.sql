/* wf.v_wf_definition - admin view of the workflow definitions: one row per transition with its from / to step,
   the screen (sec menu) that performs it and the rules (bsKeyId = transition_id). Entry transitions have no from step.
   Steps themselves are edited in wf.t_wf_workflow_step (child grid of the Workflows screen). */
CREATE OR ALTER VIEW wf.v_wf_definition
AS
SELECT  tr.transition_id,
        w.workflow_id,
        w.workflow_code,
        w.workflow_name,
        w.entity_type,
        w.is_active                         AS workflow_is_active,
        tr.from_step_id,
        fs.step_seq                         AS from_step_seq,
        fs.step_code                        AS from_step_code,
        fs.step_name                        AS from_step_name,
        tr.action_code,
        tr.to_step_id,
        ts.step_seq                         AS to_step_seq,
        ts.step_code                        AS to_step_code,
        ts.step_name                        AS to_step_name,
        ts.is_final                         AS to_step_is_final,
        tr.guard_code,
        tr.requires_esign,
        CAST(CASE WHEN tr.from_step_id IS NULL THEN 1 ELSE 0 END AS bit) AS is_entry,
        fs.menu_id,
        m.menu_name,
        m.process                           AS menu_process,
        tr.create_by,
        tr.create_date,
        tr.update_by,
        tr.update_date
FROM wf.t_wf_transition tr
JOIN wf.t_wf_workflow w             ON w.workflow_id = tr.workflow_id
LEFT JOIN wf.t_wf_workflow_step fs  ON fs.step_id = tr.from_step_id
JOIN wf.t_wf_workflow_step ts       ON ts.step_id = tr.to_step_id
LEFT JOIN sec.t_com_menu m          ON m.menu_id = fs.menu_id;
GO
