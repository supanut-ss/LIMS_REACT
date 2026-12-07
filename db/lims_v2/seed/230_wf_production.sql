/* 230_wf_production.sql - Bulk / FG receipt and process-control workflows (design section 5.2), idempotent.

   BULK_RECEIPT / FG_RECEIPT (entity RECEIPT, stage BULK / FG) - same shape as RM_RECEIPT with production steps:
     (create) -CREATE-> PROD_RECEIVE -SUBMIT-> PROD_SUPERVISOR -SUBMIT--------> QC_CENTER -RECEIVE-> IN_LAB -COMPLETE-> QMR
                           |                     |  -SUBMIT_DIRECT (no QC) ---------------------------------------> QMR
                         DELETE                DELETE                            RECHECK -> PROD_RECEIVE (BR-07), DELETE
     QMR -APPROVE-> RELEASED (+ outbox LOT_RELEASED, FG: FG_TO_WMS) | -QUARANTINE-> QUARANTINED | -RECHECK_ANALYSIS-> IN_LAB
     FG PROD_RECEIVE SUBMIT: guard FG_RECEIVE_VALID (BR-08: bulk lot exists unless the item needs no bulk link, no
     duplicate, QR matches); PROD_SUPERVISOR SUBMIT: guard PROCESS_CONTROL_READY (BR-09: one process-control test per
     active PC spec, a flagged item without PC spec is an error)
   PROCESS_CONTROL (entity TEST, specs of stage PC_BULK / PC_FG, test_origin PROCESS, no sample)
     (create) -CREATE-> PC_TEST -SUBMIT-> PC_APPROVAL -PASS / NOT_PASS-> CLOSED | -RECHECK-> PC_TEST   (L-03)
   PROVISIONAL roles: production receivers enter process control, production supervisors approve it (legacy submit_by /
   approve_by of t_lims_qaqc_process_control_*_test; the group matrix comes from LIMS_NK_Security).
   Rows are matched on natural keys and never deleted. */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');

DECLARE @wf TABLE (workflow_code varchar(50) PRIMARY KEY, entity_type varchar(30), workflow_name nvarchar(200));
INSERT @wf VALUES
    ('BULK_RECEIPT',    'RECEIPT', N'Bulk / IP receipt'),
    ('FG_RECEIPT',      'RECEIPT', N'FG receipt'),
    ('PROCESS_CONTROL', 'TEST',    N'Process control test');

DECLARE @step TABLE (workflow_code varchar(50), step_seq tinyint, step_code varchar(30), step_name nvarchar(100),
                     process nvarchar(800) NULL, is_system bit, is_final bit, PRIMARY KEY (workflow_code, step_code));
INSERT @step
SELECT w.code, s.seq, s.step_code, s.step_name, REPLACE(s.process, '{p}', w.prefix), s.is_system, s.is_final
FROM (VALUES ('BULK_RECEIPT', '/bulk'), ('FG_RECEIPT', '/fg')) w (code, prefix)
CROSS JOIN (VALUES
    (1, 'PROD_RECEIVE',    N'Production receive',    N'{p}/prod-receive',    0, 0),
    (2, 'PROD_SUPERVISOR', N'Production supervisor', N'{p}/prod-supervisor', 0, 0),
    (3, 'QC_CENTER',       N'QC Center',             N'{p}/qc-center',       0, 0),
    (4, 'IN_LAB',          N'In laboratory',         NULL,                   1, 0),
    (5, 'QMR',             N'QMR decision',          N'{p}/qmr',             0, 0),
    (7, 'RELEASED',        N'Released',              NULL,                   0, 1),
    (8, 'QUARANTINED',     N'Quarantined N/C',       NULL,                   0, 1),
    (9, 'DELETED',         N'Deleted',               NULL,                   0, 1)) s (seq, step_code, step_name, process, is_system, is_final);
INSERT @step VALUES
    ('PROCESS_CONTROL', 1, 'PC_TEST',     N'Process control entry',    N'/prod/pc-test',     0, 0),
    ('PROCESS_CONTROL', 2, 'PC_APPROVAL', N'Process control approval', N'/prod/pc-approval', 0, 0),
    ('PROCESS_CONTROL', 9, 'CLOSED',      N'Closed',                   NULL,                 0, 1);

DECLARE @tr TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                   guard_code varchar(50) NULL, requires_esign bit);
INSERT @tr
SELECT w.code, t.from_code, t.action_code, t.to_code,
       CASE WHEN w.code = 'FG_RECEIPT' AND t.from_code = 'PROD_RECEIVE' AND t.action_code = 'SUBMIT' THEN 'FG_RECEIVE_VALID' ELSE t.guard_code END,
       t.requires_esign
FROM (VALUES ('BULK_RECEIPT'), ('FG_RECEIPT')) w (code)
CROSS JOIN (VALUES
    (NULL,              'CREATE',           'PROD_RECEIVE',    NULL,                    0),
    ('PROD_RECEIVE',    'SUBMIT',           'PROD_SUPERVISOR', NULL,                    0),
    ('PROD_RECEIVE',    'DELETE',           'DELETED',         'REMARK_REQUIRED',       0),
    ('PROD_SUPERVISOR', 'SUBMIT',           'QC_CENTER',       'PROCESS_CONTROL_READY', 0),
    ('PROD_SUPERVISOR', 'SUBMIT_DIRECT',    'QMR',             'NO_QC_REQUIRED',        0),
    ('PROD_SUPERVISOR', 'DELETE',           'DELETED',         'REMARK_REQUIRED',       0),
    ('QC_CENTER',       'RECEIVE',          'IN_LAB',          'REFER_LOT_RECEIVED',    0),
    ('QC_CENTER',       'RECHECK',          'PROD_RECEIVE',    'REMARK_REQUIRED',       0),
    ('QC_CENTER',       'DELETE',           'DELETED',         'REMARK_REQUIRED',       0),
    ('IN_LAB',          'COMPLETE',         'QMR',             'RESULTS_COMPLETE',      0),
    ('QMR',             'APPROVE',          'RELEASED',        NULL,                    1),
    ('QMR',             'QUARANTINE',       'QUARANTINED',     NULL,                    1),
    ('QMR',             'RECHECK_ANALYSIS', 'IN_LAB',          'REMARK_REQUIRED',       0)) t (from_code, action_code, to_code, guard_code, requires_esign);
INSERT @tr VALUES
    ('PROCESS_CONTROL', NULL,          'CREATE',   'PC_TEST',     NULL,                       0),
    ('PROCESS_CONTROL', 'PC_TEST',     'SUBMIT',   'PC_APPROVAL', NULL,                       0),
    ('PROCESS_CONTROL', 'PC_APPROVAL', 'PASS',     'CLOSED',      'DIFFERENT_USER_PREV_STEP', 0),
    ('PROCESS_CONTROL', 'PC_APPROVAL', 'NOT_PASS', 'CLOSED',      'DIFFERENT_USER_PREV_STEP', 0),
    ('PROCESS_CONTROL', 'PC_APPROVAL', 'RECHECK',  'PC_TEST',     'REMARK_REQUIRED',          0);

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
