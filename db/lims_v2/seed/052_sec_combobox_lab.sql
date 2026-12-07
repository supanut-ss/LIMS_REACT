/* 052_sec_combobox_lab.sql - combobox lists of the lab configuration screens (idempotent).
   Mirror a CHECK constraint (tests/lab/010 keeps them equal):
     ANALYSIS_GROUP (t_lab_test_method.analysis_group), RESULT_TYPE (.result_type), PARAMETER_DATA_TYPE
     (t_lab_test_parameter.data_type), SPEC_STAGE (t_lab_spec.stage_code), FREQUENCY_PERIOD (t_lab_frequency_rule.period_type)
   Free lists:
     PREFIX_LIMIT  - PROVISIONAL: legacy keeps them as data (t_lims_prefix_limit + t_wms_rule PREFIX_LIMIT_VALIDATION on .117,
                     not reachable); the operators found in the legacy code are NONE, <, >, =, '-' (range).
                     lab.usp_lab_spec_crud checks the limits each prefix needs (< <= : max, > >= : min, BETWEEN : both, TEXT : text)
     SAMPLING_TYPE - legacy sampling_type values Chemical, Microbio, Sensory, Physical, Packaging_Inspection, Reserve
                     (RESERVE belongs to optional module O4 - kept so specs of legacy items can be migrated) */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

MERGE sec.t_com_combobox_item AS t
USING (VALUES
    ('ANALYSIS_GROUP', 'CHEMICAL',   N'Chemical',          N'เคมี',                    1),
    ('ANALYSIS_GROUP', 'MICRO',      N'Microbiology',      N'จุลชีววิทยา',               2),
    ('ANALYSIS_GROUP', 'SENSORY',    N'Sensory',           N'ประสาทสัมผัส',              3),
    ('ANALYSIS_GROUP', 'PHYSICAL',   N'Physical',          N'กายภาพ',                  4),
    ('ANALYSIS_GROUP', 'PACKAGING',  N'Packaging',         N'บรรจุภัณฑ์',                5),
    ('ANALYSIS_GROUP', 'PROCESS',    N'Process control',   N'ควบคุมกระบวนการ',           6),
    ('ANALYSIS_GROUP', 'ADDITIONAL', N'Additional',        N'เพิ่มเติม',                  7),
    ('ANALYSIS_GROUP', 'IQC',        N'Internal QC',       N'IQC',                     8),

    ('RESULT_TYPE', 'NUMERIC',  N'Numeric',                N'ตัวเลข',                   1),
    ('RESULT_TYPE', 'TEXT',     N'Text',                   N'ข้อความ',                   2),
    ('RESULT_TYPE', 'PASSFAIL', N'Pass / fail',            N'ผ่าน / ไม่ผ่าน',              3),
    ('RESULT_TYPE', 'DETECT',   N'Detected / not detected', N'พบ / ไม่พบ',               4),

    ('PARAMETER_DATA_TYPE', 'NUMBER',   N'Number',         N'ตัวเลข',                   1),
    ('PARAMETER_DATA_TYPE', 'TEXT',     N'Text',           N'ข้อความ',                   2),
    ('PARAMETER_DATA_TYPE', 'BOOL',     N'Yes / no',       N'ใช่ / ไม่ใช่',                3),
    ('PARAMETER_DATA_TYPE', 'DATETIME', N'Date / time',    N'วันที่ / เวลา',               4),

    ('SPEC_STAGE', 'RM',      N'Raw material',             N'วัตถุดิบ',                  1),
    ('SPEC_STAGE', 'PM',      N'Packaging material',       N'วัสดุบรรจุภัณฑ์',            2),
    ('SPEC_STAGE', 'JP',      N'JP inbound',               N'รับเข้า JP',                3),
    ('SPEC_STAGE', 'BULK',    N'Bulk',                     N'Bulk',                    4),
    ('SPEC_STAGE', 'FG',      N'Finished goods',           N'สินค้าสำเร็จรูป',             5),
    ('SPEC_STAGE', 'PC_BULK', N'Process control (Bulk)',   N'ควบคุมกระบวนการ (Bulk)',      6),
    ('SPEC_STAGE', 'PC_FG',   N'Process control (FG)',     N'ควบคุมกระบวนการ (FG)',        7),
    ('SPEC_STAGE', 'SWAB',    N'Swab',                     N'Swab',                    8),
    ('SPEC_STAGE', 'WW',      N'Waste water',              N'น้ำเสีย',                    9),
    ('SPEC_STAGE', 'COA',     N'Customer COA',             N'COA ลูกค้า',                10),

    ('FREQUENCY_PERIOD', 'LOT',          N'Every lot',               N'ทุกล็อต',                    1),
    ('FREQUENCY_PERIOD', 'DAY',          N'First lot of mfg date',   N'ล็อตแรกของวันผลิต',            2),
    ('FREQUENCY_PERIOD', 'WEEK',         N'First lot of week',       N'ล็อตแรกของสัปดาห์',            3),
    ('FREQUENCY_PERIOD', 'MONTH',        N'First lot of month',      N'ล็อตแรกของเดือน',             4),
    ('FREQUENCY_PERIOD', 'YEAR',         N'First lot of year',       N'ล็อตแรกของปี',                5),
    ('FREQUENCY_PERIOD', 'SUPPLIER_DAY', N'First lot of day (01)',   N'ล็อตแรกของวัน (ลงท้าย 01)',     6),
    ('FREQUENCY_PERIOD', 'NTH_LOT',      N'Every n-th lot',          N'ทุกล็อตที่ n',                 7),

    ('PREFIX_LIMIT', 'NONE',    N'No limit',               N'ไม่มีเกณฑ์',                 1),
    ('PREFIX_LIMIT', '<',       N'Less than',              N'น้อยกว่า',                   2),
    ('PREFIX_LIMIT', '<=',      N'Not more than',          N'ไม่เกิน',                    3),
    ('PREFIX_LIMIT', '>',       N'More than',              N'มากกว่า',                   4),
    ('PREFIX_LIMIT', '>=',      N'Not less than',          N'ไม่น้อยกว่า',                 5),
    ('PREFIX_LIMIT', '=',       N'Equal to',               N'เท่ากับ',                    6),
    ('PREFIX_LIMIT', 'BETWEEN', N'Between (range)',        N'ช่วง',                      7),
    ('PREFIX_LIMIT', 'TEXT',    N'Text standard',          N'เกณฑ์ข้อความ',                8),
    ('PREFIX_LIMIT', 'ND',      N'Not detected',           N'ไม่พบ',                      9),

    ('SAMPLING_TYPE', 'CHEMICAL',  N'Chemical',            N'เคมี',                      1),
    ('SAMPLING_TYPE', 'MICRO',     N'Microbiology',        N'จุลชีววิทยา',                 2),
    ('SAMPLING_TYPE', 'SENSORY',   N'Sensory',             N'ประสาทสัมผัส',                3),
    ('SAMPLING_TYPE', 'PHYSICAL',  N'Physical',            N'กายภาพ',                    4),
    ('SAMPLING_TYPE', 'PACKAGING', N'Packaging inspection', N'ตรวจบรรจุภัณฑ์',              5),
    ('SAMPLING_TYPE', 'RESERVE',   N'Reserve sample',      N'ตัวอย่างเก็บสำรอง',            6)
) AS s (group_name, value_member, display_member, description, seq)
   ON t.app_id = @app_id AND t.group_name = s.group_name AND t.value_member = s.value_member
WHEN MATCHED AND (ISNULL(t.display_member, N'') <> s.display_member OR ISNULL(t.description, N'') <> s.description
                  OR ISNULL(t.display_sequence, -1) <> s.seq OR t.is_active = 0) THEN
    UPDATE SET display_member = s.display_member, description = s.description, display_sequence = s.seq, is_active = 1
WHEN NOT MATCHED THEN
    INSERT (app_id, group_name, value_member, display_member, description, display_sequence, is_active, micro_service_name, create_by)
    VALUES (@app_id, s.group_name, s.value_member, s.display_member, s.description, s.seq, 1, 'LIMS', N'seed');
