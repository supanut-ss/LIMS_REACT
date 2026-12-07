/* =====================================================================================
   tests/rm/010_rm_workflow.sql - exact contract of RM_RECEIPT, COA_REVIEW_QC and COA_REVIEW_QA (design section 5.2).
   The generic rules (reachability, screens, registered codes ...) are in tests/wf/010. Read-only.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

DECLARE @expect TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                       guard_code varchar(50) NULL, requires_esign bit);
INSERT @expect VALUES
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

DECLARE @actual TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                       guard_code varchar(50) NULL, requires_esign bit);
INSERT @actual
SELECT workflow_code, from_step_code, action_code, to_step_code, guard_code, requires_esign
FROM wf.v_wf_definition WHERE workflow_code IN ('RM_RECEIPT', 'COA_REVIEW_QC', 'COA_REVIEW_QA');

INSERT @fail (msg)
SELECT CONCAT(N'missing / different: ', workflow_code, N' ', ISNULL(from_code, '(entry)'), N' ', action_code, N' -> ', to_code)
FROM (SELECT * FROM @expect EXCEPT SELECT * FROM @actual) x;
INSERT @fail (msg)
SELECT CONCAT(N'unexpected: ', workflow_code, N' ', ISNULL(from_code, '(entry)'), N' ', action_code, N' -> ', to_code)
FROM (SELECT * FROM @actual EXCEPT SELECT * FROM @expect) x;

-- IN_LAB is moved by the system; the terminal steps of a lot
INSERT @fail (msg)
SELECT CONCAT(N'step flags wrong: ', s.step_code)
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id AND w.workflow_code = 'RM_RECEIPT'
WHERE (s.step_code = 'IN_LAB' AND (s.is_system = 0 OR s.menu_id IS NOT NULL))
   OR (s.step_code IN ('RELEASED', 'QUARANTINED', 'DELETED') AND s.is_final = 0)
   OR (s.step_code NOT IN ('IN_LAB', 'RELEASED', 'QUARANTINED', 'DELETED') AND (s.is_final = 1 OR s.is_system = 1));
IF (SELECT COUNT(*) FROM wf.t_wf_workflow WHERE workflow_code IN ('RM_RECEIPT', 'COA_REVIEW_QC', 'COA_REVIEW_QA') AND is_active = 1) <> 3
    INSERT @fail (msg) VALUES (N'RM_RECEIPT / COA_REVIEW_QC / COA_REVIEW_QA not all active');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'rm/010_rm_workflow: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS rm/010_rm_workflow';
