/* 240_wf_customer_coa.sql - customer COA workflow (design section 5, legacy COA/CoaReport -> CoaReportReview ->
   CoaReportApprove and the COAFG pages), idempotent.

   CUSTOMER_COA (entity CERTIFICATE = coa.t_coa_certificate)
     (create) -CREATE-> COA_CREATE -SUBMIT-> COA_REVIEW -APPROVE-> COA_APPROVE -APPROVE (e-sign)-> APPROVED
                          |  DELETE            |  RECHECK -> COA_CREATE           |  RECHECK -> COA_CREATE
                          v                    |  REJECT  -> CANCELLED            |  REJECT  -> CANCELLED
                       CANCELLED
   certificate_status set by the API with each action: CREATE -> DRAFT, SUBMIT -> REVIEW, RECHECK -> RECHECK,
   last APPROVE -> APPROVED, DELETE / REJECT -> CANCELLED (legacy REJECT deleted the COA; V2 keeps it as CANCELLED).
   SUBMIT: guard COA_LINES_COMPLETE (coa.fn_coa_certificate_check: lot released, at least one line, every line has a
   result). Review and approval by another user than the step before (DIFFERENT_USER_PREV_STEP).
   Header and lines are frozen by triggers once APPROVED / CANCELLED; lines change only in DRAFT / RECHECK.
   PROVISIONAL roles: COA_ISSUER creates, QA_SUPERVISOR reviews, QMR approves (legacy supervisor / QMR).
   Rows are matched on natural keys and never deleted. */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');

DECLARE @wf TABLE (workflow_code varchar(50) PRIMARY KEY, entity_type varchar(30), workflow_name nvarchar(200));
INSERT @wf VALUES ('CUSTOMER_COA', 'CERTIFICATE', N'Customer COA (create - review - approve)');

DECLARE @step TABLE (workflow_code varchar(50), step_seq tinyint, step_code varchar(30), step_name nvarchar(100),
                     process nvarchar(800) NULL, is_system bit, is_final bit, PRIMARY KEY (workflow_code, step_code));
INSERT @step VALUES
    ('CUSTOMER_COA', 1, 'COA_CREATE',  N'COA create',  N'/coa/create',  0, 0),
    ('CUSTOMER_COA', 2, 'COA_REVIEW',  N'COA review',  N'/coa/review',  0, 0),
    ('CUSTOMER_COA', 3, 'COA_APPROVE', N'COA approve', N'/coa/approve', 0, 0),
    ('CUSTOMER_COA', 8, 'APPROVED',    N'Approved',    NULL,            0, 1),
    ('CUSTOMER_COA', 9, 'CANCELLED',   N'Cancelled',   NULL,            0, 1);

DECLARE @tr TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                   guard_code varchar(50) NULL, requires_esign bit);
INSERT @tr VALUES
    ('CUSTOMER_COA', NULL,          'CREATE',  'COA_CREATE',  NULL,                       0),
    ('CUSTOMER_COA', 'COA_CREATE',  'SUBMIT',  'COA_REVIEW',  'COA_LINES_COMPLETE',       0),
    ('CUSTOMER_COA', 'COA_CREATE',  'DELETE',  'CANCELLED',   'REMARK_REQUIRED',          0),
    ('CUSTOMER_COA', 'COA_REVIEW',  'APPROVE', 'COA_APPROVE', 'DIFFERENT_USER_PREV_STEP', 0),
    ('CUSTOMER_COA', 'COA_REVIEW',  'RECHECK', 'COA_CREATE',  'REMARK_REQUIRED',          0),
    ('CUSTOMER_COA', 'COA_REVIEW',  'REJECT',  'CANCELLED',   'REMARK_REQUIRED',          0),
    ('CUSTOMER_COA', 'COA_APPROVE', 'APPROVE', 'APPROVED',    'DIFFERENT_USER_PREV_STEP', 1),
    ('CUSTOMER_COA', 'COA_APPROVE', 'RECHECK', 'COA_CREATE',  'REMARK_REQUIRED',          0),
    ('CUSTOMER_COA', 'COA_APPROVE', 'REJECT',  'CANCELLED',   'REMARK_REQUIRED',          0);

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
