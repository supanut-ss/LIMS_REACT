/* 210_wf_test_analysis.sql - engine-wide workflow TEST_ANALYSIS (design section 5.2), idempotent.
   Used by the tests of RM / Bulk / FG / Swab / WW (entity_type TEST = lab.t_lab_test):

     (create) --CREATE--------> TESTER --SUBMIT--> REVIEWER --PASS-----------> SUPERVISOR --PASS / NOT_PASS--> CLOSED
     (create) --CREATE_REFER--------------------->    |  ^ --RECHECK--> TESTER     |  --RECHECK--> TESTER
                                                     (refer tests start at REVIEWER with the copied result)
   Guards: REVIEWER PASS and SUPERVISOR PASS / NOT_PASS = DIFFERENT_USER_PREV_STEP (segregation of duties,
   design section 10.1); every RECHECK = REMARK_REQUIRED. SUPERVISOR decisions need an e-signature (section 10.2).
   The MANAGER step (Special Test) is added with optional module O1; module workflows are seeded in their phase.
   Rows are matched on natural keys and never deleted here (an admin may have added rows on the Workflows screen). */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');

MERGE wf.t_wf_workflow AS t
USING (VALUES ('TEST_ANALYSIS', 'TEST', N'Test analysis (tester - reviewer - supervisor)')) AS s (workflow_code, entity_type, workflow_name)
   ON t.workflow_code = s.workflow_code
WHEN MATCHED AND (t.entity_type <> s.entity_type OR t.workflow_name <> s.workflow_name OR t.is_active = 0) THEN
    UPDATE SET entity_type = s.entity_type, workflow_name = s.workflow_name, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (workflow_code, entity_type, workflow_name, is_active, create_by) VALUES (s.workflow_code, s.entity_type, s.workflow_name, 1, N'seed');

DECLARE @wf smallint = (SELECT workflow_id FROM wf.t_wf_workflow WHERE workflow_code = 'TEST_ANALYSIS');

/* ---- steps (natural key workflow_id + step_code); menu = screen that performs the step */
MERGE wf.t_wf_workflow_step AS t
USING (
    SELECT v.step_seq, v.step_code, v.step_name, m.menu_id, v.is_system, v.is_final
    FROM (VALUES
        (1, 'TESTER',     N'Tester',     N'/lab/test/entry',   0, 0),
        (2, 'REVIEWER',   N'Reviewer',   N'/lab/test/review',  0, 0),
        (3, 'SUPERVISOR', N'Supervisor', N'/lab/test/approve', 0, 0),
        (9, 'CLOSED',     N'Closed',     NULL,                 0, 1)
    ) v (step_seq, step_code, step_name, process, is_system, is_final)
    LEFT JOIN sec.t_com_menu m ON m.app_id = @app_id AND m.platform = 'WEB' AND m.process = v.process
) AS s
   ON t.workflow_id = @wf AND t.step_code = s.step_code
WHEN MATCHED AND (t.step_seq <> s.step_seq OR t.step_name <> s.step_name OR ISNULL(t.menu_id, -1) <> ISNULL(s.menu_id, -1)
                  OR t.is_system <> s.is_system OR t.is_final <> s.is_final) THEN
    UPDATE SET step_seq = s.step_seq, step_name = s.step_name, menu_id = s.menu_id, is_system = s.is_system, is_final = s.is_final,
               update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (workflow_id, step_seq, step_code, step_name, menu_id, is_system, is_final, create_by)
    VALUES (@wf, s.step_seq, s.step_code, s.step_name, s.menu_id, s.is_system, s.is_final, N'seed');

/* ---- transitions (natural key workflow_id + from_step_id + action_code; from NULL = entry) */
MERGE wf.t_wf_transition AS t
USING (
    SELECT f.step_id AS from_step_id, v.action_code, tt.step_id AS to_step_id, v.guard_code, v.requires_esign
    FROM (VALUES
        (NULL,         'CREATE',       'TESTER',     NULL,                                0),
        (NULL,         'CREATE_REFER', 'REVIEWER',   NULL,                                0),
        ('TESTER',     'SUBMIT',       'REVIEWER',   NULL,                                0),
        ('REVIEWER',   'PASS',         'SUPERVISOR', 'DIFFERENT_USER_PREV_STEP', 0),
        ('REVIEWER',   'RECHECK',      'TESTER',     'REMARK_REQUIRED',                   0),
        ('SUPERVISOR', 'PASS',         'CLOSED',     'DIFFERENT_USER_PREV_STEP', 1),
        ('SUPERVISOR', 'NOT_PASS',     'CLOSED',     'DIFFERENT_USER_PREV_STEP', 1),
        ('SUPERVISOR', 'RECHECK',      'TESTER',     'REMARK_REQUIRED',                   0)
    ) v (from_code, action_code, to_code, guard_code, requires_esign)
    LEFT JOIN wf.t_wf_workflow_step f  ON f.workflow_id = @wf AND f.step_code = v.from_code
    JOIN wf.t_wf_workflow_step tt      ON tt.workflow_id = @wf AND tt.step_code = v.to_code
) AS s
   ON t.workflow_id = @wf AND t.action_code = s.action_code
  AND (t.from_step_id = s.from_step_id OR (t.from_step_id IS NULL AND s.from_step_id IS NULL))
WHEN MATCHED AND (t.to_step_id <> s.to_step_id OR ISNULL(t.guard_code, '') <> ISNULL(s.guard_code, '') OR t.requires_esign <> s.requires_esign) THEN
    UPDATE SET to_step_id = s.to_step_id, guard_code = s.guard_code, requires_esign = s.requires_esign,
               update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (workflow_id, from_step_id, action_code, to_step_id, guard_code, requires_esign, create_by)
    VALUES (@wf, s.from_step_id, s.action_code, s.to_step_id, s.guard_code, s.requires_esign, N'seed');
