/* testdata/lab/010_lab_specs.sql - DEV demo specs for the test items (loaded with -WithTestData), created through
   lab.usp_lab_spec_crud so the data goes the same way as from the screen. Invented limits, not from LIMS_NK.
   Idempotent: a key that already has a current spec is skipped. Needs testdata/mst (items, partners). */
SET NOCOUNT ON;

DECLARE @s TABLE (seq int IDENTITY PRIMARY KEY, item_number nvarchar(50), method_code varchar(50), stage_code varchar(10),
                  partner_code nvarchar(50) NULL, prefix_limit varchar(20), limit_min decimal(18,6) NULL, limit_max decimal(18,6) NULL,
                  limit_text nvarchar(100) NULL, uom_code varchar(20) NULL, frequency_code varchar(20), sampling_type varchar(30),
                  auto_result_text nvarchar(100) NULL);
INSERT @s (item_number, method_code, stage_code, partner_code, prefix_limit, limit_min, limit_max, limit_text, uom_code, frequency_code, sampling_type, auto_result_text)
VALUES
    (N'RM-0001', 'MIC_TPC',        'RM', NULL,     '<=',      NULL, 100000, NULL, 'CFU/G', '1/L',  'MICRO',    NULL),
    (N'RM-0001', 'MIC_YEAST_MOLD', 'RM', NULL,     '<=',      NULL, 1000,   NULL, 'CFU/G', '1/M',  'MICRO',    NULL),
    (N'RM-0001', 'MIC_SALMONELLA', 'RM', NULL,     'ND',      NULL, NULL,   NULL, NULL,    '1/L',  'MICRO',    N'ND'),
    (N'RM-0001', 'CHE_LOD',        'RM', NULL,     '<=',      NULL, 12,     NULL, '%',     '1/L',  'CHEMICAL', NULL),
    (N'RM-0001', 'CHE_LOD',        'RM', N'SUP005', '<=',     NULL, 11,     NULL, '%',     '1/W',  'CHEMICAL', NULL),
    (N'RM-0001', 'SEN_GENERAL',    'RM', NULL,     'TEXT',    NULL, NULL,   N'Characteristic odour, free from foreign matter', NULL, '1/L', 'SENSORY', NULL),
    (N'RM-0002', 'MIC_TPC',        'RM', NULL,     '<=',      NULL, 10000,  NULL, 'CFU/G', '1/L',  'MICRO',    NULL),
    (N'RM-0002', 'MIC_ECOLI_MPN',  'RM', NULL,     '<',       NULL, 3,      NULL, 'MPN/G', '1/W',  'MICRO',    NULL),
    (N'RM-0002', 'CHE_KF',         'RM', NULL,     '<=',      NULL, 14,     NULL, '%',     '1/M',  'CHEMICAL', NULL),
    (N'RM-0003', 'CHE_BRIX',       'RM', NULL,     'BETWEEN', 99.5, 100,    NULL, '%',     '1/Y',  'CHEMICAL', NULL),
    (N'RM-0005', 'MIC_TPC',        'RM', NULL,     '<=',      NULL, 1000000, NULL, 'CFU/G', '1/L*', 'MICRO',    NULL),
    (N'RM-0005', 'SEN_APPEARANCE', 'RM', NULL,     'TEXT',    NULL, NULL,   N'Fresh, no mould', NULL, '1/L', 'SENSORY', NULL),
    (N'RM-0007', 'CHE_NACL',       'RM', NULL,     'BETWEEN', 14,   18,     NULL, '%',     '1/L',  'CHEMICAL', NULL),
    (N'RM-0007', 'CHE_PH',         'RM', NULL,     'BETWEEN', 4.5,  5.5,    NULL, 'PH',    '1/M',  'CHEMICAL', NULL),
    (N'RM-0008', 'SEN_COLOR_L',    'RM', NULL,     '>=',      60,   NULL,   NULL, NULL,    '1/L',  'SENSORY',  NULL);

DECLARE @seq int = 1, @max int = (SELECT MAX(seq) FROM @s), @data nvarchar(max), @n int, @msg nvarchar(4000), @err int;
WHILE @seq <= @max
BEGIN
    SET @data = NULL;
    SELECT @data = (
        SELECT i.item_id, m.test_method_id, s.stage_code, p.partner_id, s.prefix_limit, s.limit_min, s.limit_max, s.limit_text,
               u.uom_id, s.frequency_code, s.sampling_type, s.auto_result_text, '2026-01-01' AS effective_from
        FOR JSON PATH, WITHOUT_ARRAY_WRAPPER)
    FROM @s s
    JOIN mst.t_mst_item i ON i.item_number = s.item_number
    JOIN lab.t_lab_test_method m ON m.method_code = s.method_code
    LEFT JOIN mst.t_mst_partner p ON p.partner_type = 'SUPPLIER' AND p.partner_code = s.partner_code
    LEFT JOIN mst.t_mst_uom u ON u.uom_code = s.uom_code
    WHERE s.seq = @seq
      AND NOT EXISTS (SELECT 1 FROM lab.t_lab_spec x
                      WHERE x.item_id = i.item_id AND x.test_method_id = m.test_method_id AND x.stage_code = s.stage_code
                        AND (x.partner_id = p.partner_id OR (x.partner_id IS NULL AND p.partner_id IS NULL))
                        AND x.is_active = 1 AND x.effective_to IS NULL);
    IF @data IS NOT NULL
    BEGIN
        EXEC lab.usp_lab_spec_crud @in_vchOperation = N'INSERT', @in_vchUserId = N'testdata', @Data = @data,
             @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
        IF @err <> 0
        BEGIN
            RAISERROR(N'testdata spec %d failed: %s', 16, 1, @seq, @msg);
            RETURN;
        END
    END
    SET @seq += 1;
END

-- one changed spec, so the demo has a history: RM-0001 TPC limit tightened -> version 2
DECLARE @spec int = (SELECT s.spec_id FROM lab.v_lab_spec_current s WHERE s.item_number = N'RM-0001' AND s.method_code = 'MIC_TPC' AND s.partner_id IS NULL);
IF @spec IS NOT NULL AND NOT EXISTS (SELECT 1 FROM lab.v_lab_spec WHERE item_number = N'RM-0001' AND method_code = 'MIC_TPC' AND version_no = 2)
BEGIN
    SET @data = CONCAT(N'{"spec_id":', @spec, N',"limit_max":50000,"effective_from":"2026-07-01","remark":"tightened after supplier audit"}');
    EXEC lab.usp_lab_spec_crud @in_vchOperation = N'UPDATE', @in_vchUserId = N'testdata', @Data = @data,
         @out_intRowCount = @n OUTPUT, @out_vchMessage = @msg OUTPUT, @out_intErrorCode = @err OUTPUT;
    IF @err <> 0 RAISERROR(N'testdata spec update failed: %s', 16, 1, @msg);
END
