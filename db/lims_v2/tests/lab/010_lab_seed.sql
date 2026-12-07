/* =====================================================================================
   tests/lab/010_lab_seed.sql - phase 4 seed: frequency rules (BR-01 contract), test methods / parameters from the
   spike, combobox lists that mirror CHECKs, Lab Configuration screens, TH/EN resources. Read-only.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);
DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');

/* ---- frequency rules: exactly the legacy codes with their behaviour */
DECLARE @fr TABLE (frequency_code varchar(20) PRIMARY KEY, period_type varchar(12), n_every smallint NULL, counter_period char(1) NULL,
                   applies_to varchar(12), refer_from_first bit);
INSERT @fr VALUES
    ('1/L', 'LOT', NULL, NULL, 'ALL', 0), ('1/1L', 'LOT', NULL, NULL, 'ALL', 0), ('1/M (Com)', 'LOT', NULL, NULL, 'ALL', 0),
    ('1/Y', 'YEAR', NULL, 'Y', 'ALL', 1), ('1/M', 'MONTH', NULL, 'M', 'ALL', 1), ('1/W', 'WEEK', NULL, 'W', 'ALL', 1),
    ('1/L*', 'SUPPLIER_DAY', NULL, 'S', 'ALL', 1), ('1/D', 'DAY', NULL, 'D', 'PRODUCTION', 1),
    ('1/5L', 'NTH_LOT', 5, 'Y', 'PRODUCTION', 0), ('1/10L', 'NTH_LOT', 10, 'Y', 'PRODUCTION', 0), ('1/30L', 'NTH_LOT', 30, 'Y', 'PRODUCTION', 0);
INSERT @fail (msg)
SELECT CONCAT(N'frequency rule missing / different: ', x.frequency_code)
FROM (SELECT * FROM @fr EXCEPT
      SELECT frequency_code, period_type, n_every, counter_period, applies_to, refer_from_first FROM lab.t_lab_frequency_rule) x;
INSERT @fail (msg)
SELECT CONCAT(N'unexpected frequency rule: ', frequency_code) FROM lab.t_lab_frequency_rule
WHERE frequency_code NOT IN (SELECT frequency_code FROM @fr);

/* ---- methods and parameters */
IF (SELECT COUNT(*) FROM lab.t_lab_test_method WHERE is_active = 1) < 41
    INSERT @fail (msg) VALUES (N'expected at least the 41 RM methods of the spike');
INSERT @fail (msg)
SELECT CONCAT(N'method without parameters: ', m.method_code) FROM lab.t_lab_test_method m
WHERE NOT EXISTS (SELECT 1 FROM lab.t_lab_test_parameter p WHERE p.test_method_id = m.test_method_id);
INSERT @fail (msg)
SELECT CONCAT(N'method needs exactly one result parameter: ', m.method_code, N' (', m.result_type, N', ', COUNT(p.test_parameter_id), N')')
FROM lab.t_lab_test_method m
LEFT JOIN lab.t_lab_test_parameter p ON p.test_method_id = m.test_method_id AND p.is_result = 1
WHERE m.result_type <> 'PASSFAIL'
GROUP BY m.method_code, m.result_type
HAVING COUNT(p.test_parameter_id) <> 1;
INSERT @fail (msg)
SELECT CONCAT(N'calculated parameters but no calc_code: ', m.method_code) FROM lab.t_lab_test_method m
WHERE m.calc_code IS NULL AND EXISTS (SELECT 1 FROM lab.t_lab_test_parameter p WHERE p.test_method_id = m.test_method_id AND p.is_calculated = 1);
INSERT @fail (msg)
SELECT CONCAT(N'calc_code but nothing calculated: ', m.method_code) FROM lab.t_lab_test_method m
WHERE m.calc_code IS NOT NULL AND NOT EXISTS (SELECT 1 FROM lab.t_lab_test_parameter p WHERE p.test_method_id = m.test_method_id AND p.is_calculated = 1);
INSERT @fail (msg)
SELECT CONCAT(N'numeric result parameter is not a number: ', m.method_code, N'.', p.parameter_code)
FROM lab.t_lab_test_method m JOIN lab.t_lab_test_parameter p ON p.test_method_id = m.test_method_id AND p.is_result = 1
WHERE m.result_type = 'NUMERIC' AND m.analysis_group <> 'MICRO' AND p.data_type <> 'NUMBER';
INSERT @fail (msg)
SELECT CONCAT(N'method code pattern: ', method_code) FROM lab.t_lab_test_method
WHERE method_code COLLATE Latin1_General_BIN LIKE '%[^A-Z0-9_]%' OR legacy_method IS NULL;

-- the legacy-compatible report view lab.v_lab_form_mic_tpc reads these parameter codes of MIC_TPC
INSERT @fail (msg)
SELECT CONCAT(N'MIC_TPC parameter missing (used by lab.v_lab_form_mic_tpc): ', x.code)
FROM (VALUES ('colony_count_1'), ('colony_count_2'), ('dilution'), ('calculate_value'), ('interprete_value')) x (code)
WHERE NOT EXISTS (SELECT 1 FROM lab.t_lab_test_parameter p JOIN lab.t_lab_test_method m ON m.test_method_id = p.test_method_id
                  WHERE m.method_code = 'MIC_TPC' AND p.parameter_code = x.code);

/* ---- combobox lists that mirror a CHECK constraint */
DECLARE @mirror TABLE (group_name varchar(50) PRIMARY KEY, constraint_name sysname NOT NULL);
INSERT @mirror VALUES
    ('ANALYSIS_GROUP', N'CK_t_lab_test_method_analysis_group'), ('RESULT_TYPE', N'CK_t_lab_test_method_result_type'),
    ('PARAMETER_DATA_TYPE', N'CK_t_lab_test_parameter_data_type'), ('SPEC_STAGE', N'CK_t_lab_spec_stage_code'),
    ('FREQUENCY_PERIOD', N'CK_t_lab_frequency_rule_period_type');
INSERT @fail (msg)
SELECT CONCAT(N'combobox ', m.group_name, N': value ', c.value_member, N' not allowed by ', m.constraint_name)
FROM @mirror m
JOIN sec.t_com_combobox_item c ON c.app_id = @app_id AND c.group_name = m.group_name AND c.is_active = 1
JOIN sys.check_constraints k ON k.name = m.constraint_name
WHERE k.definition NOT LIKE N'%''' + REPLACE(REPLACE(c.value_member, N'[', N'[[]'), N'_', N'[_]') + N'''%';
INSERT @fail (msg)
SELECT CONCAT(N'combobox ', m.group_name, N': ', ISNULL(cnt.n, 0), N' values, ', m.constraint_name, N' has ',
              (LEN(k.definition) - LEN(REPLACE(k.definition, N'''', N''))) / 2)
FROM @mirror m
JOIN sys.check_constraints k ON k.name = m.constraint_name
OUTER APPLY (SELECT COUNT(*) AS n FROM sec.t_com_combobox_item c WHERE c.app_id = @app_id AND c.group_name = m.group_name AND c.is_active = 1) cnt
WHERE ISNULL(cnt.n, 0) <> (LEN(k.definition) - LEN(REPLACE(k.definition, N'''', N''))) / 2;
INSERT @fail (msg)
SELECT CONCAT(N'combobox group empty: ', g) FROM (VALUES ('PREFIX_LIMIT'), ('SAMPLING_TYPE')) x (g)
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_combobox_item c WHERE c.app_id = @app_id AND c.group_name = x.g AND c.is_active = 1);

/* ---- screens and resources */
INSERT @fail (msg)
SELECT CONCAT(N'Lab Configuration screen missing: ', x.p)
FROM (VALUES (N'/lab-config/method'), (N'/lab-config/spec'), (N'/lab-config/frequency'), (N'/lab-config/mpn')) x (p)
WHERE NOT EXISTS (SELECT 1 FROM sec.t_com_menu m JOIN sec.t_com_menu h ON h.menu_id = m.parent_menu_id AND h.menu_group = N'Lab Configuration'
                  WHERE m.app_id = @app_id AND m.process = x.p AND m.is_active = 1);
INSERT @fail (msg)
SELECT CONCAT(N'resource missing: ', o.name, N'.', c.name)
FROM sys.objects o JOIN sys.columns c ON c.object_id = o.object_id
WHERE o.schema_id = SCHEMA_ID(N'lab') AND o.type IN ('U', 'V')
  AND o.name IN (N't_lab_test_method', N't_lab_test_parameter', N't_lab_frequency_rule', N't_lab_mpn_reference',
                 N'v_lab_spec', N'v_lab_spec_current', N'v_lab_test_form')
  AND c.is_hidden = 0 AND TYPE_NAME(c.system_type_id) <> 'timestamp'
  AND NOT EXISTS (SELECT 1 FROM sec.t_com_resource r WHERE r.app_id = @app_id AND r.platform = 'WEB' AND r.resource_group = o.name
                  AND r.resource_name = c.name AND r.is_active = 1 AND ISNULL(r.resource_th, N'') <> N'');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'lab/010_lab_seed: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS lab/010_lab_seed';
