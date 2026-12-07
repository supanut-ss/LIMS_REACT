/* =====================================================================================
   tests/lab/040_lab_views.sql - lab.v_lab_test_form, lab.v_lab_spec / v_lab_spec_current. Rolled back where it writes.
   ===================================================================================== */
SET NOCOUNT ON;
DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

/* ---- result form of MIC_TPC: legacy order, the calculated fields and the result field */
DECLARE @form TABLE (seq int IDENTITY, parameter_code varchar(50), is_calculated bit, is_result bit);
INSERT @form (parameter_code, is_calculated, is_result)
SELECT parameter_code, is_calculated, is_result FROM lab.v_lab_test_form WHERE method_code = 'MIC_TPC' ORDER BY sort_order;
DECLARE @expect TABLE (seq int, parameter_code varchar(50), is_calculated bit, is_result bit);
INSERT @expect VALUES (1, 'colony_count_1', 0, 0), (2, 'colony_count_2', 0, 0), (3, 'dilution', 0, 0),
                      (4, 'calculate_value', 1, 0), (5, 'interprete_value', 1, 1);
INSERT @fail (msg)
SELECT CONCAT(N'MIC_TPC form differs at ', e.seq, N': ', e.parameter_code)
FROM (SELECT * FROM @expect EXCEPT SELECT * FROM @form) e;
IF (SELECT COUNT(*) FROM @form) <> 5 INSERT @fail (msg) VALUES (N'MIC_TPC form: expected 5 parameters');
IF EXISTS (SELECT test_parameter_id FROM lab.v_lab_test_form GROUP BY test_parameter_id HAVING COUNT(*) > 1)
    INSERT @fail (msg) VALUES (N'v_lab_test_form: key not unique');
IF EXISTS (SELECT 1 FROM lab.v_lab_test_form WHERE method_code = 'CHE_LOD' AND parameter_code = 'percent_value'
           AND NOT (is_result = 1 AND is_calculated = 1 AND decimal_places = 2 AND uom_code = '%'))
   OR NOT EXISTS (SELECT 1 FROM lab.v_lab_test_form WHERE method_code = 'CHE_LOD' AND parameter_code = 'percent_value')
    INSERT @fail (msg) VALUES (N'CHE_LOD percent_value: expected result, calculated, 2 decimals, unit %');

/* ---- spec views */
BEGIN TRANSACTION;
DECLARE @item int, @m int = (SELECT test_method_id FROM lab.t_lab_test_method WHERE method_code = 'CHE_PH');
INSERT mst.t_mst_item (item_number, item_name, item_type, create_by) VALUES (N'ZT-VIEW-1', N'view test', 'FG', N'zt');
SET @item = SCOPE_IDENTITY();
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, version_no, limit_min, limit_max, effective_from, effective_to, create_by)
VALUES (@item, @m, 'FG', 1, 4.0, 5.0, '2026-01-01', '2026-03-01', N'zt'),
       (@item, @m, 'FG', 2, 4.2, 5.0, '2026-03-01', NULL, N'zt');
IF (SELECT COUNT(*) FROM lab.v_lab_spec WHERE item_id = @item) <> 2
    INSERT @fail (msg) VALUES (N'v_lab_spec: expected both versions');
IF (SELECT COUNT(*) FROM lab.v_lab_spec_current WHERE item_id = @item) <> 1
   OR NOT EXISTS (SELECT 1 FROM lab.v_lab_spec_current WHERE item_id = @item AND version_no = 2 AND method_code = 'CHE_PH' AND item_number = N'ZT-VIEW-1')
    INSERT @fail (msg) VALUES (N'v_lab_spec_current: expected only version 2 with item / method texts');
IF EXISTS (SELECT 1 FROM lab.v_lab_spec WHERE item_id = @item AND is_current = 1 AND version_no = 1)
    INSERT @fail (msg) VALUES (N'v_lab_spec: closed version flagged current');
ROLLBACK TRANSACTION;

IF OBJECT_ID(N'lab.v_lab_form_mic_tpc', N'V') IS NULL
    INSERT @fail (msg) VALUES (N'compatibility view lab.v_lab_form_mic_tpc missing');

IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @cnt int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'lab/040_lab_views: %d violation(s) - see list above', 16, 1, @cnt);
    RETURN;
END
PRINT 'PASS lab/040_lab_views';
