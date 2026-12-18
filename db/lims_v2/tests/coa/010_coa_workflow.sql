/* =====================================================================================
   tests/coa/010_coa_workflow.sql - contract of CUSTOMER_COA (seed/240) and its screens, queues and objects.
   Generic workflow rules (guards / actions registered, one entry, reachable steps) are in tests/wf/010. Read-only.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

DECLARE @expect TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                       guard_code varchar(50) NULL, requires_esign bit);
INSERT @expect VALUES
    ('CUSTOMER_COA', NULL,          'CREATE',  'COA_CREATE',  NULL,                       0),
    ('CUSTOMER_COA', 'COA_CREATE',  'SUBMIT',  'COA_REVIEW',  'COA_LINES_COMPLETE',       0),
    ('CUSTOMER_COA', 'COA_CREATE',  'DELETE',  'CANCELLED',   'REMARK_REQUIRED',          0),
    ('CUSTOMER_COA', 'COA_REVIEW',  'APPROVE', 'COA_APPROVE', 'DIFFERENT_USER_PREV_STEP', 0),
    ('CUSTOMER_COA', 'COA_REVIEW',  'RECHECK', 'COA_CREATE',  'REMARK_REQUIRED',          0),
    ('CUSTOMER_COA', 'COA_REVIEW',  'REJECT',  'CANCELLED',   'REMARK_REQUIRED',          0),
    ('CUSTOMER_COA', 'COA_APPROVE', 'APPROVE', 'APPROVED',    'DIFFERENT_USER_PREV_STEP', 1),
    ('CUSTOMER_COA', 'COA_APPROVE', 'RECHECK', 'COA_CREATE',  'REMARK_REQUIRED',          0),
    ('CUSTOMER_COA', 'COA_APPROVE', 'REJECT',  'CANCELLED',   'REMARK_REQUIRED',          0);
DECLARE @actual TABLE (workflow_code varchar(50), from_code varchar(30) NULL, action_code varchar(20), to_code varchar(30),
                       guard_code varchar(50) NULL, requires_esign bit);
INSERT @actual SELECT workflow_code, from_step_code, action_code, to_step_code, guard_code, requires_esign
FROM wf.v_wf_definition WHERE workflow_code = 'CUSTOMER_COA';
INSERT @fail (msg) SELECT CONCAT(N'missing / different: ', ISNULL(from_code, '(entry)'), N' ', action_code)
FROM (SELECT * FROM @expect EXCEPT SELECT * FROM @actual) x;
INSERT @fail (msg) SELECT CONCAT(N'unexpected: ', ISNULL(from_code, '(entry)'), N' ', action_code)
FROM (SELECT * FROM @actual EXCEPT SELECT * FROM @expect) x;

IF NOT EXISTS (SELECT 1 FROM wf.t_wf_workflow WHERE workflow_code = 'CUSTOMER_COA' AND entity_type = 'CERTIFICATE' AND is_active = 1)
    INSERT @fail (msg) VALUES (N'CUSTOMER_COA must be an active workflow of entity CERTIFICATE');
INSERT @fail (msg)
SELECT CONCAT(N'final step flag wrong: ', s.step_code)
FROM wf.t_wf_workflow_step s JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id AND w.workflow_code = 'CUSTOMER_COA'
WHERE s.is_final <> CASE WHEN s.step_code IN ('APPROVED', 'CANCELLED') THEN 1 ELSE 0 END;

/* each working step has its screen, and a non-admin group may act on it (is_edit_view); the step menus are the
   PROVISIONAL role matrix: issuer creates, QA supervisor reviews, QMR approves */
DECLARE @role TABLE (step_code varchar(30) PRIMARY KEY, process nvarchar(800), group_name nvarchar(50));
INSERT @role VALUES ('COA_CREATE', N'/coa/create', N'COA_ISSUER'), ('COA_REVIEW', N'/coa/review', N'QA_SUPERVISOR'),
                    ('COA_APPROVE', N'/coa/approve', N'QMR');
INSERT @fail (msg)
SELECT CONCAT(N'step without its screen: ', r.step_code)
FROM @role r
WHERE NOT EXISTS (SELECT 1 FROM wf.t_wf_workflow_step s
                  JOIN wf.t_wf_workflow w ON w.workflow_id = s.workflow_id AND w.workflow_code = 'CUSTOMER_COA'
                  JOIN sec.t_com_menu m ON m.menu_id = s.menu_id AND m.process = r.process AND m.is_active = 1
                  WHERE s.step_code = r.step_code);
INSERT @fail (msg)
SELECT CONCAT(N'group cannot act on step: ', r.group_name, N' ', r.step_code)
FROM @role r
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_menu m
                  JOIN sec.t_com_user_group_menu gm ON gm.menu_id = m.menu_id AND gm.is_view = 1 AND gm.is_edit_view = 1
                  JOIN sec.t_com_user_group g ON g.user_group_id = gm.user_group_id AND g.name = r.group_name
                  WHERE m.process = r.process AND m.platform = 'WEB');
-- the creator may cancel a draft (DELETE action needs is_delete_view)
IF NOT EXISTS (SELECT 1 FROM sec.t_com_menu m
               JOIN sec.t_com_user_group_menu gm ON gm.menu_id = m.menu_id AND gm.is_delete_view = 1
               JOIN sec.t_com_user_group g ON g.user_group_id = gm.user_group_id AND g.name = N'COA_ISSUER'
               WHERE m.process = N'/coa/create')
    INSERT @fail (msg) VALUES (N'COA_ISSUER needs is_delete_view on /coa/create (DELETE action)');
-- reviewers / approvers do not edit templates or create certificates unless granted
IF EXISTS (SELECT 1 FROM sec.t_com_menu m
           JOIN sec.t_com_user_group_menu gm ON gm.menu_id = m.menu_id AND (gm.is_add_view = 1 OR gm.is_edit_view = 1)
           JOIN sec.t_com_user_group g ON g.user_group_id = gm.user_group_id AND g.name = N'QMR'
           WHERE m.process IN (N'/coa/create', N'/coa/template'))
    INSERT @fail (msg) VALUES (N'QMR must not create certificates or edit templates');

/* queues answer through lab.usp_lab_queue_get */
DECLARE @q TABLE (queue varchar(30) PRIMARY KEY);
INSERT @q VALUES ('COA_CREATE'), ('COA_REVIEW'), ('COA_APPROVE');
DECLARE @queue varchar(30), @n int, @msg nvarchar(4000), @err int;
DECLARE @sink TABLE (certificate_id bigint, certificate_number nvarchar(30), certificate_status varchar(10), receipt_id bigint,
                     receipt_number nvarchar(30), stage_code varchar(10), item_id int, item_number nvarchar(50), item_name nvarchar(200),
                     lot_number nvarchar(50), location_id int, template_code varchar(50), customer_name nvarchar(200), issue_date date,
                     invoice_no nvarchar(50), product_name nvarchar(200), current_step_id int, step_code varchar(30), lot_released bit,
                     line_count int, missing_results int, is_complete bit, remark nvarchar(500), create_by nvarchar(40), create_date datetime,
                     update_by nvarchar(40), update_date datetime);
DECLARE qc CURSOR LOCAL FAST_FORWARD FOR SELECT queue FROM @q;
OPEN qc; FETCH NEXT FROM qc INTO @queue;
WHILE @@FETCH_STATUS = 0
BEGIN
    INSERT @sink
    EXEC lab.usp_lab_queue_get @in_vchQueue = @queue, @in_vchUserId = N'dev_admin', @in_intPageSize = 5,
         @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
    IF @err <> 0 INSERT @fail (msg) VALUES (CONCAT(N'queue ', @queue, N': ', @err, N' ', @msg));
    FETCH NEXT FROM qc INTO @queue;
END
CLOSE qc; DEALLOCATE qc;

/* registries, objects, security */
INSERT @fail (msg)
SELECT CONCAT(N'missing object: ', o.name)
FROM (VALUES (N'coa.usp_coa_certificate_create'), (N'coa.usp_coa_certificate_build'), (N'coa.usp_coa_certificate_line_set'), (N'coa.usp_coa_certificate_crud'),
             (N'coa.fn_coa_certificate_check'), (N'coa.v_coa_certificate'), (N'coa.v_coa_certificate_line'), (N'coa.v_coa_certificate_print'),
             (N'coa.v_coa_lot_candidate'), (N'coa.v_coa_template_item'), (N'coa.v_coa_queue_create'), (N'coa.v_coa_queue_review'),
             (N'coa.v_coa_queue_approve'), (N'coa.TR_t_coa_certificate_immutable'), (N'coa.TR_t_coa_certificate_line_immutable'),
             (N'lab.fn_lab_spec_limit_text'), (N'lab.fn_lab_result_text'), (N'lab.fn_lab_number_text')) o (name)
WHERE OBJECT_ID(o.name) IS NULL;
INSERT @fail (msg)
SELECT CONCAT(N'trigger disabled: ', name) FROM sys.triggers WHERE parent_id IN (OBJECT_ID('coa.t_coa_certificate'), OBJECT_ID('coa.t_coa_certificate_line')) AND is_disabled = 1;
IF NOT EXISTS (SELECT 1 FROM sys.database_permissions p
               WHERE p.major_id = OBJECT_ID('coa.t_coa_certificate_line') AND p.grantee_principal_id = DATABASE_PRINCIPAL_ID(N'lims_app')
                 AND p.state = 'D' AND p.permission_name = 'INSERT')
   OR NOT EXISTS (SELECT 1 FROM sys.database_permissions p
                  WHERE p.major_id = OBJECT_ID('coa.t_coa_certificate_line') AND p.grantee_principal_id = DATABASE_PRINCIPAL_ID(N'lims_app')
                    AND p.state = 'D' AND p.permission_name = 'UPDATE')
    INSERT @fail (msg) VALUES (N'lims_app must be denied INSERT / UPDATE on coa.t_coa_certificate_line');
IF NOT EXISTS (SELECT 1 FROM mst.t_com_config WHERE config_key = 'RUNNING.CERTIFICATE' AND config_value LIKE N'%{0%}%')
    INSERT @fail (msg) VALUES (N'running number RUNNING.CERTIFICATE missing');

/* text helpers */
IF lab.fn_lab_number_text(12.500000) <> N'12.5' OR lab.fn_lab_number_text(3) <> N'3' OR lab.fn_lab_number_text(-0.05) <> N'-0.05'
   OR lab.fn_lab_number_text(NULL) IS NOT NULL OR lab.fn_lab_number_text(10000) <> N'10000'
    INSERT @fail (msg) VALUES (N'fn_lab_number_text');
IF lab.fn_lab_spec_limit_text('BETWEEN', 18, 24, NULL) <> N'18 - 24' OR lab.fn_lab_spec_limit_text('<=', NULL, 5, NULL) <> N'<= 5'
   OR lab.fn_lab_spec_limit_text('>=', 60, NULL, NULL) <> N'>= 60' OR lab.fn_lab_spec_limit_text('ND', NULL, NULL, NULL) <> N'Not detected'
   OR lab.fn_lab_spec_limit_text('TEXT', NULL, NULL, N'Fresh') <> N'Fresh' OR lab.fn_lab_spec_limit_text('<=', NULL, NULL, N'see text') <> N'see text'
   OR lab.fn_lab_spec_limit_text(NULL, NULL, NULL, NULL) IS NOT NULL
    INSERT @fail (msg) VALUES (N'fn_lab_spec_limit_text');
IF lab.fn_lab_result_text('<', 10, NULL) <> N'< 10' OR lab.fn_lab_result_text(NULL, 2.5, NULL) <> N'2.5'
   OR lab.fn_lab_result_text('ND', NULL, NULL) <> N'ND' OR lab.fn_lab_result_text(NULL, 1, N'Pass') <> N'Pass'
   OR lab.fn_lab_result_text(NULL, NULL, N'  ') IS NOT NULL
    INSERT @fail (msg) VALUES (N'fn_lab_result_text');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'coa/010_coa_workflow: %d violation(s) - see list above', 16, 1, @cnt);
END
ELSE
    PRINT N'PASS coa/010_coa_workflow';
