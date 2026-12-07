/* 220_wf_rm_receipt.sql - RM / PM / JP inbound workflows (design section 5.2), idempotent.

   RM_RECEIPT (entity RECEIPT = lab.t_lab_receipt, stages RM / PM / JP)
     (create) -CREATE-> WH_RECEIVE -SUBMIT-> WH_SUPERVISOR -SUBMIT--------> QC_CENTER -RECEIVE-> IN_LAB -COMPLETE-> QMR
                           |                     |  -SUBMIT_DIRECT (item needs no QC) -------------------------> QMR
                         DELETE                DELETE                          RECHECK -> WH_RECEIVE (BR-07), DELETE
     QMR -APPROVE-> RELEASED | -QUARANTINE-> QUARANTINED | -RECHECK_ANALYSIS / RECHECK_COA-> IN_LAB
     IN_LAB is a system step: the roll-up moves the lot on when tests and the COA track are complete.
   COA_REVIEW_QC / COA_REVIEW_QA (entity DOCUMENT_REVIEW = lab.t_lab_document_review, supplier COA review)
     (create) -CREATE-> QC_COA (QA_COA) -SUBMIT-> QC_SUPERVISOR (QA_SUPERVISOR) -PASS / NOT_PASS-> CLOSED | -RECHECK-> QC_COA
   Guards: REMARK_IF_FLAGGED (appearance / contaminant / metal flagged needs a remark), NO_QC_REQUIRED (item profile),
   REFER_LOT_RECEIVED (BR-03), RESULTS_COMPLETE (tests closed + COA reviewed), REMARK_REQUIRED, DIFFERENT_USER_PREV_STEP.
   E-signature: QMR decisions and supervisor COA decisions. Rows are matched on natural keys and never deleted. */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');

DECLARE @wf TABLE (workflow_code varchar(50) PRIMARY KEY, entity_type varchar(30), workflow_name nvarchar(200));
INSERT @wf VALUES
    ('RM_RECEIPT',    'RECEIPT',         N'RM / PM / JP receipt'),
    ('COA_REVIEW_QC', 'DOCUMENT_REVIEW', N'Supplier COA review (QC)'),
    ('COA_REVIEW_QA', 'DOCUMENT_REVIEW', N'Supplier COA review (QA)');

DECLARE @step TABLE (workflow_code varchar(50), step_seq tinyint, step_code varchar(30), step_name nvarchar(100),
                     process nvarchar(800) NULL, is_system bit, is_final bit, PRIMARY KEY (workflow_code, step_code));
INSERT @step VALUES
    ('RM_RECEIPT', 1, 'WH_RECEIVE',    N'Warehouse receive',      N'/rm/wh-receive',      0, 0),
    ('RM_RECEIPT', 2, 'WH_SUPERVISOR', N'Warehouse supervisor',   N'/rm/wh-supervisor',   0, 0),
    ('RM_RECEIPT', 3, 'QC_CENTER',     N'QC Center',              N'/rm/qc-center',       0, 0),
    ('RM_RECEIPT', 4, 'IN_LAB',        N'In laboratory',          NULL,                   1, 0),
    ('RM_RECEIPT', 5, 'QMR',           N'QMR decision',           N'/rm/qmr',             0, 0),
    ('RM_RECEIPT', 7, 'RELEASED',      N'Released',               NULL,                   0, 1),
    ('RM_RECEIPT', 8, 'QUARANTINED',   N'Quarantined N/C',        NULL,                   0, 1),
    ('RM_RECEIPT', 9, 'DELETED',       N'Deleted',                NULL,                   0, 1),
    ('COA_REVIEW_QC', 1, 'QC_COA',        N'QC COA review',       N'/rm/coa-qc',          0, 0),
    ('COA_REVIEW_QC', 2, 'QC_SUPERVISOR', N'QC supervisor',       N'/rm/coa-qc-approve',  0, 0),
    ('COA_REVIEW_QC', 9, 'CLOSED',        N'Closed',              NULL,                   0, 1),
    ('COA_REVIEW_QA', 1, 'QA_COA',        N'QA COA review',       N'/rm/coa-qa',          0, 0),
    ('COA_REVIEW_QA', 2, 'QA_SUPERVISOR', N'QA supervisor',       N'/rm/coa-qa-approve',  0, 0),
    ('COA_REVIEW_QA', 9, 'CLOSED',        N'Closed',              NULL,                   0, 1);

DECLARE @tr TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                   guard_code varchar(50) NULL, requires_esign bit);
INSERT @tr VALUES
    ('RM_RECEIPT', NULL,            'CREATE',           'WH_RECEIVE',    NULL,                       0),
    ('RM_RECEIPT', 'WH_RECEIVE',    'SUBMIT',           'WH_SUPERVISOR', 'REMARK_IF_FLAGGED',        0),
    ('RM_RECEIPT', 'WH_RECEIVE',    'DELETE',           'DELETED',       'REMARK_REQUIRED',          0),
    ('RM_RECEIPT', 'WH_SUPERVISOR', 'SUBMIT',           'QC_CENTER',     NULL,                       0),
    ('RM_RECEIPT', 'WH_SUPERVISOR', 'SUBMIT_DIRECT',    'QMR',           'NO_QC_REQUIRED',           0),
    ('RM_RECEIPT', 'WH_SUPERVISOR', 'DELETE',           'DELETED',       'REMARK_REQUIRED',          0),
    ('RM_RECEIPT', 'QC_CENTER',     'RECEIVE',          'IN_LAB',        'REFER_LOT_RECEIVED',       0),
    ('RM_RECEIPT', 'QC_CENTER',     'RECHECK',          'WH_RECEIVE',    'REMARK_REQUIRED',          0),
    ('RM_RECEIPT', 'QC_CENTER',     'DELETE',           'DELETED',       'REMARK_REQUIRED',          0),
    ('RM_RECEIPT', 'IN_LAB',        'COMPLETE',         'QMR',           'RESULTS_COMPLETE',         0),
    ('RM_RECEIPT', 'QMR',           'APPROVE',          'RELEASED',      NULL,                       1),
    ('RM_RECEIPT', 'QMR',           'QUARANTINE',       'QUARANTINED',   NULL,                       1),
    ('RM_RECEIPT', 'QMR',           'RECHECK_ANALYSIS', 'IN_LAB',        'REMARK_REQUIRED',          0),
    ('RM_RECEIPT', 'QMR',           'RECHECK_COA',      'IN_LAB',        'REMARK_REQUIRED',          0),
    ('COA_REVIEW_QC', NULL,            'CREATE',   'QC_COA',        NULL,                       0),
    ('COA_REVIEW_QC', 'QC_COA',        'SUBMIT',   'QC_SUPERVISOR', NULL,                       0),
    ('COA_REVIEW_QC', 'QC_SUPERVISOR', 'PASS',     'CLOSED',        'DIFFERENT_USER_PREV_STEP', 1),
    ('COA_REVIEW_QC', 'QC_SUPERVISOR', 'NOT_PASS', 'CLOSED',        'DIFFERENT_USER_PREV_STEP', 1),
    ('COA_REVIEW_QC', 'QC_SUPERVISOR', 'RECHECK',  'QC_COA',        'REMARK_REQUIRED',          0),
    ('COA_REVIEW_QA', NULL,            'CREATE',   'QA_COA',        NULL,                       0),
    ('COA_REVIEW_QA', 'QA_COA',        'SUBMIT',   'QA_SUPERVISOR', NULL,                       0),
    ('COA_REVIEW_QA', 'QA_SUPERVISOR', 'PASS',     'CLOSED',        'DIFFERENT_USER_PREV_STEP', 1),
    ('COA_REVIEW_QA', 'QA_SUPERVISOR', 'NOT_PASS', 'CLOSED',        'DIFFERENT_USER_PREV_STEP', 1),
    ('COA_REVIEW_QA', 'QA_SUPERVISOR', 'RECHECK',  'QA_COA',        'REMARK_REQUIRED',          0);

MERGE wf.t_wf_workflow AS t
USING @wf AS s ON t.workflow_code = s.workflow_code
WHEN MATCHED AND (t.entity_type <> s.entity_type OR t.workflow_name <> s.workflow_name OR t.is_active = 0) THEN
    UPDATE SET entity_type = s.entity_type, workflow_name = s.workflow_name, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (workflow_code, entity_type, workflow_name, is_active, create_by) VALUES (s.workflow_code, s.entity_type, s.workflow_name, 1, N'seed');

MERGE wf.t_wf_workflow_step AS t
USING (
    SELECT w.workflow_id, s.step_seq, s.step_code, s.step_name, m.menu_id, s.is_system, s.is_final
    FROM @step s
    JOIN wf.t_wf_workflow w ON w.workflow_code = s.workflow_code
    LEFT JOIN sec.t_com_menu m ON m.app_id = @app_id AND m.platform = 'WEB' AND m.process = s.process
) AS s
   ON t.workflow_id = s.workflow_id AND t.step_code = s.step_code
WHEN MATCHED AND (t.step_seq <> s.step_seq OR t.step_name <> s.step_name OR ISNULL(t.menu_id, -1) <> ISNULL(s.menu_id, -1)
                  OR t.is_system <> s.is_system OR t.is_final <> s.is_final) THEN
    UPDATE SET step_seq = s.step_seq, step_name = s.step_name, menu_id = s.menu_id, is_system = s.is_system, is_final = s.is_final,
               update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (workflow_id, step_seq, step_code, step_name, menu_id, is_system, is_final, create_by)
    VALUES (s.workflow_id, s.step_seq, s.step_code, s.step_name, s.menu_id, s.is_system, s.is_final, N'seed');

MERGE wf.t_wf_transition AS t
USING (
    SELECT w.workflow_id, f.step_id AS from_step_id, v.action_code, tt.step_id AS to_step_id, v.guard_code, v.requires_esign
    FROM @tr v
    JOIN wf.t_wf_workflow w ON w.workflow_code = v.workflow_code
    LEFT JOIN wf.t_wf_workflow_step f ON f.workflow_id = w.workflow_id AND f.step_code = v.from_code
    JOIN wf.t_wf_workflow_step tt ON tt.workflow_id = w.workflow_id AND tt.step_code = v.to_code
) AS s
   ON t.workflow_id = s.workflow_id AND t.action_code = s.action_code
  AND (t.from_step_id = s.from_step_id OR (t.from_step_id IS NULL AND s.from_step_id IS NULL))
WHEN MATCHED AND (t.to_step_id <> s.to_step_id OR ISNULL(t.guard_code, '') <> ISNULL(s.guard_code, '') OR t.requires_esign <> s.requires_esign) THEN
    UPDATE SET to_step_id = s.to_step_id, guard_code = s.guard_code, requires_esign = s.requires_esign, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (workflow_id, from_step_id, action_code, to_step_id, guard_code, requires_esign, create_by)
    VALUES (s.workflow_id, s.from_step_id, s.action_code, s.to_step_id, s.guard_code, s.requires_esign, N'seed');
