/* =====================================================================================
   tests/wf/010_wf_definition.sql - consistency of every workflow definition + the TEST_ANALYSIS contract
   Read-only. Rules (design section 5): a transition stays inside its workflow; every non-final step can be left and
   every step can be reached from an entry action; a step a user acts on has a screen (sec menu) that some group may
   edit; system / final steps have no screen; action and guard codes are registered (combobox WF_ACTION / WF_GUARD).
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');

/* ---- transitions stay inside their workflow */
INSERT @fail (msg)
SELECT CONCAT(N'transition ', t.transition_id, N' (', w.workflow_code, N' ', t.action_code, N') uses a step of another workflow')
FROM wf.t_wf_transition t
JOIN wf.t_wf_workflow w ON w.workflow_id = t.workflow_id
LEFT JOIN wf.t_wf_workflow_step f ON f.step_id = t.from_step_id
JOIN wf.t_wf_workflow_step s ON s.step_id = t.to_step_id
WHERE s.workflow_id <> t.workflow_id OR (t.from_step_id IS NOT NULL AND f.workflow_id <> t.workflow_id);

/* ---- every workflow has an entry action and a final step */
INSERT @fail (msg)
SELECT CONCAT(N'workflow without entry transition: ', w.workflow_code) FROM wf.t_wf_workflow w
WHERE w.is_active = 1 AND NOT EXISTS (SELECT 1 FROM wf.t_wf_transition t WHERE t.workflow_id = w.workflow_id AND t.from_step_id IS NULL);
INSERT @fail (msg)
SELECT CONCAT(N'workflow without final step: ', w.workflow_code) FROM wf.t_wf_workflow w
WHERE w.is_active = 1 AND NOT EXISTS (SELECT 1 FROM wf.t_wf_workflow_step s WHERE s.workflow_id = w.workflow_id AND s.is_final = 1);

/* ---- non-final steps can be left, final steps cannot */
INSERT @fail (msg)
SELECT CONCAT(N'non-final step without outgoing transition: ', w.workflow_code, N'.', s.step_code)
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE s.is_final = 0 AND NOT EXISTS (SELECT 1 FROM wf.t_wf_transition t WHERE t.from_step_id = s.step_id);
INSERT @fail (msg)
SELECT CONCAT(N'final step with outgoing transition: ', w.workflow_code, N'.', s.step_code)
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE s.is_final = 1 AND EXISTS (SELECT 1 FROM wf.t_wf_transition t WHERE t.from_step_id = s.step_id);
INSERT @fail (msg)
SELECT CONCAT(N'step is both system and final: ', w.workflow_code, N'.', s.step_code)
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE s.is_final = 1 AND s.is_system = 1;

/* ---- every step is reachable from an entry action */
--     breadth-first over a set of visited steps (a recursive CTE would walk every path of the RECHECK cycles)
DECLARE @reach TABLE (step_id int PRIMARY KEY);
INSERT @reach SELECT DISTINCT to_step_id FROM wf.t_wf_transition WHERE from_step_id IS NULL;
WHILE @@ROWCOUNT > 0
    INSERT @reach
    SELECT DISTINCT t.to_step_id
    FROM wf.t_wf_transition t JOIN @reach r ON r.step_id = t.from_step_id
    WHERE NOT EXISTS (SELECT 1 FROM @reach x WHERE x.step_id = t.to_step_id);
INSERT @fail (msg)
SELECT CONCAT(N'step not reachable from an entry action: ', w.workflow_code, N'.', s.step_code)
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE NOT EXISTS (SELECT 1 FROM @reach r WHERE r.step_id = s.step_id);

/* ---- screens: a user step has an active LIMS WEB menu that a non-admin group may edit; system / final steps have none */
INSERT @fail (msg)
SELECT CONCAT(N'user step without valid menu: ', w.workflow_code, N'.', s.step_code)
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
LEFT JOIN sec.t_com_menu m ON m.menu_id = s.menu_id AND m.app_id = @app_id AND m.platform = 'WEB' AND m.is_active = 1
                          AND m.parent_menu_id IS NOT NULL
WHERE s.is_final = 0 AND s.is_system = 0 AND m.menu_id IS NULL;
INSERT @fail (msg)
SELECT CONCAT(N'system / final step must not have a menu: ', w.workflow_code, N'.', s.step_code)
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE (s.is_final = 1 OR s.is_system = 1) AND s.menu_id IS NOT NULL;
INSERT @fail (msg)
SELECT CONCAT(N'no non-admin group may act on step ', w.workflow_code, N'.', s.step_code, N' (is_edit_view on its menu)')
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE s.is_final = 0 AND s.is_system = 0
  AND NOT EXISTS (SELECT 1 FROM sec.t_com_user_group_menu gm
                  JOIN sec.t_com_user_group ug ON ug.user_group_id = gm.user_group_id AND ug.app_id = @app_id AND ug.name <> N'ADMIN'
                  WHERE gm.menu_id = s.menu_id AND gm.is_edit_view = 1);
INSERT @fail (msg)
SELECT CONCAT(N'menu used by two steps: ', menu_id) FROM wf.t_wf_workflow_step WHERE menu_id IS NOT NULL
GROUP BY menu_id HAVING COUNT(*) > 1;

/* ---- codes: uppercase words; actions and guards registered */
INSERT @fail (msg)
SELECT CONCAT(N'bad code (A-Z 0-9 _ only): ', x.code)
FROM (SELECT workflow_code AS code FROM wf.t_wf_workflow UNION ALL SELECT step_code FROM wf.t_wf_workflow_step
      UNION ALL SELECT action_code FROM wf.t_wf_transition UNION ALL SELECT guard_code FROM wf.t_wf_transition WHERE guard_code IS NOT NULL) x
WHERE x.code COLLATE Latin1_General_BIN LIKE '%[^A-Z0-9_]%';
INSERT @fail (msg)
SELECT DISTINCT CONCAT(N'action not in combobox WF_ACTION: ', t.action_code) FROM wf.t_wf_transition t
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_combobox_item c WHERE c.app_id = @app_id AND c.group_name = 'WF_ACTION'
                  AND c.value_member = t.action_code AND c.is_active = 1);
INSERT @fail (msg)
SELECT DISTINCT CONCAT(N'guard not in combobox WF_GUARD: ', t.guard_code) FROM wf.t_wf_transition t
WHERE t.guard_code IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM sec.t_com_combobox_item c WHERE c.app_id = @app_id AND c.group_name = 'WF_GUARD'
                  AND c.value_member = t.guard_code AND c.is_active = 1);

/* ---- TEST_ANALYSIS contract (design section 5.2) - exactly these transitions */
DECLARE @expect TABLE (from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30), guard_code varchar(50) NULL, requires_esign bit);
INSERT @expect VALUES
    (NULL,         'CREATE',       'TESTER',     NULL,                                0),
    (NULL,         'CREATE_REFER', 'REVIEWER',   NULL,                                0),
    ('TESTER',     'SUBMIT',       'REVIEWER',   NULL,                                0),
    ('REVIEWER',   'PASS',         'SUPERVISOR', 'DIFFERENT_USER_PREV_STEP', 0),
    ('REVIEWER',   'RECHECK',      'TESTER',     'REMARK_REQUIRED',                   0),
    ('SUPERVISOR', 'PASS',         'CLOSED',     'DIFFERENT_USER_PREV_STEP', 1),
    ('SUPERVISOR', 'NOT_PASS',     'CLOSED',     'DIFFERENT_USER_PREV_STEP', 1),
    ('SUPERVISOR', 'RECHECK',      'TESTER',     'REMARK_REQUIRED',                   0);

DECLARE @actual TABLE (from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30), guard_code varchar(50) NULL, requires_esign bit);
INSERT @actual
SELECT from_step_code, action_code, to_step_code, guard_code, requires_esign FROM wf.v_wf_definition WHERE workflow_code = 'TEST_ANALYSIS';

IF NOT EXISTS (SELECT 1 FROM wf.t_wf_workflow WHERE workflow_code = 'TEST_ANALYSIS' AND entity_type = 'TEST' AND is_active = 1)
    INSERT @fail (msg) VALUES (N'workflow TEST_ANALYSIS (entity TEST) missing');
INSERT @fail (msg)
SELECT CONCAT(N'TEST_ANALYSIS missing / different: ', ISNULL(e.from_code, '(entry)'), N' ', e.action_code, N' -> ', e.to_code)
FROM (SELECT * FROM @expect EXCEPT SELECT * FROM @actual) e;
INSERT @fail (msg)
SELECT CONCAT(N'TEST_ANALYSIS unexpected: ', ISNULL(a.from_code, '(entry)'), N' ', a.action_code, N' -> ', a.to_code)
FROM (SELECT * FROM @actual EXCEPT SELECT * FROM @expect) a;
IF (SELECT COUNT(*) FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
    WHERE w.workflow_code = 'TEST_ANALYSIS' AND s.step_code = 'CLOSED' AND s.is_final = 1) <> 1
    INSERT @fail (msg) VALUES (N'TEST_ANALYSIS final step CLOSED missing');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'wf/010_wf_definition: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS wf/010_wf_definition';
