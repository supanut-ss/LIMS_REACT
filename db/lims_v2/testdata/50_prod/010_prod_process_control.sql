/* testdata/50_prod/010_prod_process_control.sql - DEV demo process-control master data (BR-09).
   Legacy keeps process controls as data (t_lims_process_control, 176 rows, mapped to items in
   t_lims_manage_process_control with prefix / standard / unit); the phase 11 ETL loads them as test methods of group
   PROCESS (one text parameter 'result', the result field) and specs of stage PC_BULK / PC_FG. These demo rows follow
   that shape so every item flagged has_process_control has a current PC spec (lab.v_lab_pc_spec_missing is empty).
   Idempotent (natural keys). Needs testdata 10_mst. */
SET NOCOUNT ON;
SET XACT_ABORT ON;

MERGE lab.t_lab_test_method AS t
USING (VALUES
    ('PC_MIX_TIME',     N'Mixing time',            'TEXT'),
    ('PC_MIX_TEMP',     N'Mixing temperature',     'TEXT'),
    ('PC_SEAL_CHECK',   N'Seal check',             'PASSFAIL'),
    ('PC_NET_WEIGHT',   N'Net weight',             'TEXT'),
    ('PC_LOT_PRINT',    N'Lot / expiry printing',  'PASSFAIL')
) AS s (method_code, test_item_name, result_type)
   ON t.method_code = s.method_code
WHEN NOT MATCHED THEN
    INSERT (method_code, test_item_name, analysis_group, result_type, legacy_method, create_by)
    VALUES (s.method_code, s.test_item_name, 'PROCESS', s.result_type, 'process_control', N'testdata');

INSERT lab.t_lab_test_parameter (test_method_id, parameter_code, parameter_name, data_type, is_result, sort_order, create_by)
SELECT m.test_method_id, 'result', N'Result', 'TEXT', 1, 10, N'testdata'
FROM lab.t_lab_test_method m
WHERE m.method_code LIKE 'PC[_]%'
  AND NOT EXISTS (SELECT 1 FROM lab.t_lab_test_parameter p WHERE p.test_method_id = m.test_method_id AND p.parameter_code = 'result');

/* PC specs: bulk items -> mixing; FG items -> seal, weight, printing (only items flagged has_process_control) */
DECLARE @s TABLE (seq int IDENTITY PRIMARY KEY, item_id int, method_code varchar(50), stage varchar(10), prefix varchar(20), limit_text nvarchar(100));
INSERT @s (item_id, method_code, stage, prefix, limit_text)
SELECT i.item_id, m.code, CASE WHEN i.item_type = 'FG' THEN 'PC_FG' ELSE 'PC_BULK' END, m.prefix, m.std
FROM mst.t_mst_item i
JOIN mst.t_mst_item_qc_profile p ON p.item_id = i.item_id AND p.has_process_control = 1
JOIN (VALUES ('BULK', 'PC_MIX_TIME', 'NONE', N'15-20 min'), ('BULK', 'PC_MIX_TEMP', 'NONE', N'<= 40 C'),
             ('FG', 'PC_SEAL_CHECK', 'TEXT', N'No leak'), ('FG', 'PC_NET_WEIGHT', 'NONE', N'>= declared weight'),
             ('FG', 'PC_LOT_PRINT', 'TEXT', N'Readable, correct')) m (item_type, code, prefix, std)
  ON m.item_type = i.item_type
WHERE i.item_number IN (N'BK-0001', N'BK-0002', N'BK-0003', N'BK-0004', N'FG-0001', N'FG-0002', N'FG-0003', N'FG-0004', N'FG-0005');

DECLARE @seq int = 1, @max int = (SELECT MAX(seq) FROM @s), @data nvarchar(max), @n int, @msg nvarchar(4000), @err int;
WHILE @seq <= @max
BEGIN
    SET @data = NULL;
    SELECT @data = (SELECT s.item_id, m.test_method_id, s.stage AS stage_code, s.prefix AS prefix_limit, s.limit_text,
                           '1/L' AS frequency_code, s.limit_text AS auto_result_text, '2026-01-01' AS effective_from
                    FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
    FROM @s s JOIN lab.t_lab_test_method m ON m.method_code = s.method_code
    WHERE s.seq = @seq
      AND NOT EXISTS (SELECT 1 FROM lab.t_lab_spec x WHERE x.item_id = s.item_id AND x.test_method_id = m.test_method_id
                      AND x.stage_code = s.stage AND x.partner_id IS NULL AND x.is_active = 1 AND x.effective_to IS NULL);
    IF @data IS NOT NULL
    BEGIN
        EXEC lab.usp_lab_spec_crud @in_vchOperation = N'INSERT', @in_vchUserId = N'testdata', @Data = @data,
             @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
        IF @err <> 0 BEGIN RAISERROR(N'PC spec %d failed: %s', 16, 1, @seq, @msg); RETURN; END
    END
    SET @seq += 1;
END

/* production specs for the demo lots (stage BULK / FG); the customer COA (phase 7) prints those with coa_display = 1
   in coa_sequence order - FG-0001 MIC_TPC is 1/5L, so COAs of its non-selected lots take an earlier lot's result */
INSERT lab.t_lab_spec (item_id, test_method_id, stage_code, prefix_limit, limit_min, limit_max, limit_text, uom_id, frequency_code,
                       sampling_type, coa_display, coa_sequence, effective_from, create_by)
SELECT i.item_id, m.test_method_id, i.item_type, x.prefix, x.lo, x.hi, x.txt, u.uom_id, x.freq, x.sampling, x.coa, x.coa_seq,
       '2026-01-01', N'testdata'
FROM (VALUES (N'BK-0001', 'CHE_LOD', '<=', NULL, 5, NULL, '%', '1/L', 'CHEMICAL', 1, 10),
             (N'BK-0001', 'MIC_TPC', '<=', NULL, 10000, NULL, 'CFU/G', '1/D', 'MICRO', 1, 20),
             (N'BK-0002', 'CHE_LOD', '<=', NULL, 5, NULL, '%', '1/L', 'CHEMICAL', 1, 10),
             (N'BK-0004', 'CHE_MSG', 'BETWEEN', 10, 14, NULL, '%', '1/L', 'CHEMICAL', 0, NULL),
             (N'FG-0001', 'CHE_NACL', 'BETWEEN', 18, 24, NULL, '%', '1/L', 'CHEMICAL', 1, 10),
             (N'FG-0001', 'MIC_TPC', '<=', NULL, 10000, NULL, 'CFU/G', '1/5L', 'MICRO', 1, 20),
             (N'FG-0001', 'SEN_COOK_DO', 'NONE', NULL, NULL, N'Characteristic taste and odour', NULL, '1/L', 'SENSORY', 1, 30),
             (N'FG-0005', 'CHE_LOD', '<=', NULL, 3, NULL, '%', '1/L', 'CHEMICAL', 0, NULL)) x
             (item_number, method_code, prefix, lo, hi, txt, uom, freq, sampling, coa, coa_seq)
JOIN mst.t_mst_item i ON i.item_number = x.item_number
JOIN lab.t_lab_test_method m ON m.method_code = x.method_code
LEFT JOIN mst.t_mst_uom u ON u.uom_code = x.uom
WHERE NOT EXISTS (SELECT 1 FROM lab.t_lab_spec s WHERE s.item_id = i.item_id AND s.test_method_id = m.test_method_id
                  AND s.stage_code = i.item_type AND s.partner_id IS NULL AND s.is_active = 1 AND s.effective_to IS NULL);
