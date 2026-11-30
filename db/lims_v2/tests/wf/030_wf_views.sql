/* =====================================================================================
   tests/wf/030_wf_views.sql - wf.v_wf_definition and wf.v_wf_lot_history
   Writes a small lot history (rolled back): entry, submit, recheck, submit for one test of a lot, and an action of
   another lot that must not appear.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

/* ---- definition view: one row per transition, key unique, entry rows flagged */
IF EXISTS (SELECT transition_id FROM wf.v_wf_definition GROUP BY transition_id HAVING COUNT(*) > 1)
    INSERT @fail (msg) VALUES (N'v_wf_definition: transition_id not unique');
IF (SELECT COUNT(*) FROM wf.v_wf_definition) <> (SELECT COUNT(*) FROM wf.t_wf_transition)
    INSERT @fail (msg) VALUES (N'v_wf_definition: row count differs from t_wf_transition');
IF EXISTS (SELECT 1 FROM wf.v_wf_definition
           WHERE (is_entry = 1 AND from_step_id IS NOT NULL) OR (is_entry = 0 AND from_step_id IS NULL))
    INSERT @fail (msg) VALUES (N'v_wf_definition: is_entry inconsistent');
IF NOT EXISTS (SELECT 1 FROM wf.v_wf_definition WHERE workflow_code = 'TEST_ANALYSIS' AND from_step_code = 'TESTER'
               AND action_code = 'SUBMIT' AND menu_process = N'/lab/test/entry')
    INSERT @fail (msg) VALUES (N'v_wf_definition: TESTER SUBMIT not shown with its screen');

/* ---- lot history */
DECLARE @tester int, @reviewer int, @lot bigint = -900001, @other bigint = -900002;
SELECT @tester = s.step_id FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE w.workflow_code = 'TEST_ANALYSIS' AND s.step_code = 'TESTER';
SELECT @reviewer = s.step_id FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id
WHERE w.workflow_code = 'TEST_ANALYSIS' AND s.step_code = 'REVIEWER';
DECLARE @user nvarchar(40) = (SELECT TOP (1) user_id FROM sec.t_com_user ORDER BY user_id);

BEGIN TRANSACTION;
INSERT wf.t_wf_action_log (action_date, entity_type, entity_id, root_receipt_id, step_id, to_step_id, action_code, remark, action_by) VALUES
    ('2026-11-28T08:00:00', 'TEST', -1, @lot,   NULL,      @tester,   'CREATE',  NULL,            ISNULL(@user, N'zt')),
    ('2026-11-28T09:00:00', 'TEST', -1, @lot,   @tester,   @reviewer, 'SUBMIT',  NULL,            ISNULL(@user, N'zt')),
    ('2026-11-28T10:00:00', 'TEST', -1, @lot,   @reviewer, @tester,   'RECHECK', N'wrong dilution', N'zt_reviewer'),
    ('2026-11-28T11:00:00', 'TEST', -1, @lot,   @tester,   @reviewer, 'SUBMIT',  NULL,            ISNULL(@user, N'zt')),
    ('2026-11-28T09:30:00', 'TEST', -2, @other, @tester,   @reviewer, 'SUBMIT',  NULL,            N'zt');

IF (SELECT COUNT(*) FROM wf.v_wf_lot_history WHERE root_receipt_id = @lot) <> 4
    INSERT @fail (msg) VALUES (N'v_wf_lot_history: expected 4 rows for the lot');
IF EXISTS (SELECT 1 FROM wf.v_wf_lot_history WHERE root_receipt_id = @lot AND workflow_code <> 'TEST_ANALYSIS')
    INSERT @fail (msg) VALUES (N'v_wf_lot_history: workflow_code wrong (entry rows must resolve through to_step_id)');
IF NOT EXISTS (SELECT 1 FROM wf.v_wf_lot_history WHERE root_receipt_id = @lot AND action_code = 'RECHECK'
               AND step_code = 'REVIEWER' AND to_step_code = 'TESTER' AND remark = N'wrong dilution' AND is_esigned = 0)
    INSERT @fail (msg) VALUES (N'v_wf_lot_history: RECHECK row not shown with from / to step and remark');
IF @user IS NOT NULL AND NOT EXISTS (SELECT 1 FROM wf.v_wf_lot_history WHERE root_receipt_id = @lot AND action_by = @user AND action_by_name IS NOT NULL)
    INSERT @fail (msg) VALUES (N'v_wf_lot_history: action_by_name not resolved from sec.t_com_user');
IF EXISTS (SELECT action_log_id FROM wf.v_wf_lot_history GROUP BY action_log_id HAVING COUNT(*) > 1)
    INSERT @fail (msg) VALUES (N'v_wf_lot_history: action_log_id not unique');
ROLLBACK TRANSACTION;

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'wf/030_wf_views: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS wf/030_wf_views';
