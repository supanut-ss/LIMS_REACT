/* =====================================================================================
   00_structure.sql - structure check of the LIMS2 baseline (Phase 0)
   Fails (RAISERROR 16) with the list of all violations; prints PASS otherwise. Read-only.
   Expected counts are for the CORE baseline - update them when the generator output changes
   or an optional module (--with Ox) is added.
   ===================================================================================== */
SET NOCOUNT ON;

DECLARE @expected TABLE (item sysname PRIMARY KEY, expected int NOT NULL);
INSERT @expected VALUES
    (N'lims_tables', 40), (N'history_tables', 3), (N'sec_tables', 20), (N'sequences', 20), (N'foreign_keys', 70);

DECLARE @fail TABLE (id int IDENTITY PRIMARY KEY, msg nvarchar(400) NOT NULL);

/* ---- object counts */
DECLARE @actual TABLE (item sysname PRIMARY KEY, actual int NOT NULL);
INSERT @actual
SELECT N'lims_tables', COUNT(*) FROM sys.tables WHERE SCHEMA_NAME(schema_id) <> N'sec' AND is_ms_shipped = 0 AND temporal_type <> 1
UNION ALL SELECT N'history_tables', COUNT(*) FROM sys.tables WHERE temporal_type = 1
UNION ALL SELECT N'sec_tables', COUNT(*) FROM sys.tables WHERE SCHEMA_NAME(schema_id) = N'sec'
UNION ALL SELECT N'sequences', COUNT(*) FROM sys.sequences
UNION ALL SELECT N'foreign_keys', COUNT(*) FROM sys.foreign_keys;

INSERT @fail (msg)
SELECT CONCAT(N'count ', e.item, N': expected ', e.expected, N', actual ', a.actual)
FROM @expected e JOIN @actual a ON a.item = e.item
WHERE a.actual <> e.expected;

/* ---- optional-module schemas must not exist in the core baseline */
INSERT @fail (msg)
SELECT CONCAT(N'optional schema present: ', name)
FROM sys.schemas WHERE name IN (N'nc', N'iqc', N'inv');

/* ---- system-versioned masters (design section 10.3): history table <name>_history in the same schema */
DECLARE @temporal TABLE (table_name nvarchar(300) PRIMARY KEY);
INSERT @temporal VALUES (N'mst.t_mst_item'), (N'mst.t_mst_item_qc_profile'), (N'mst.t_mst_location');
INSERT @fail (msg)
SELECT CONCAT(N'not system-versioned: ', x.table_name)
FROM @temporal x
LEFT JOIN sys.tables t ON t.object_id = OBJECT_ID(x.table_name)
LEFT JOIN sys.tables h ON h.object_id = t.history_table_id
WHERE t.temporal_type IS NULL OR t.temporal_type <> 2
   OR h.name IS NULL OR h.name <> t.name + N'_history' OR h.schema_id <> t.schema_id;
INSERT @fail (msg)
SELECT CONCAT(N'unexpected system-versioned table: ', SCHEMA_NAME(schema_id), N'.', name)
FROM sys.tables
WHERE temporal_type = 2 AND SCHEMA_NAME(schema_id) + N'.' + name NOT IN (SELECT table_name FROM @temporal);

/* ---- every LIMS table has a primary key (history tables cannot have one) */
INSERT @fail (msg)
SELECT CONCAT(N'no primary key: ', SCHEMA_NAME(t.schema_id), N'.', t.name)
FROM sys.tables t
WHERE SCHEMA_NAME(t.schema_id) <> N'sec' AND t.temporal_type <> 1
  AND NOT EXISTS (SELECT 1 FROM sys.key_constraints k WHERE k.parent_object_id = t.object_id AND k.type = 'PK');

/* ---- no system-named constraints outside sec */
INSERT @fail (msg)
SELECT CONCAT(N'system-named constraint: ', SCHEMA_NAME(c.schema_id), N'.', c.name)
FROM (
    SELECT name, schema_id, is_system_named FROM sys.key_constraints
    UNION ALL SELECT name, schema_id, is_system_named FROM sys.foreign_keys
    UNION ALL SELECT name, schema_id, is_system_named FROM sys.default_constraints
    UNION ALL SELECT name, schema_id, is_system_named FROM sys.check_constraints
) c
WHERE SCHEMA_NAME(c.schema_id) <> N'sec' AND c.is_system_named = 1;

/* ---- constraint / index names follow the convention (PK_, FK_, DF_, CK_, UX_, IX_ + table name) */
INSERT @fail (msg)
SELECT CONCAT(N'bad name: ', SCHEMA_NAME(o.schema_id), N'.', o.name, N' (', o.type_desc, N')')
FROM sys.objects o
JOIN sys.tables t ON t.object_id = o.parent_object_id
WHERE SCHEMA_NAME(t.schema_id) <> N'sec'
  AND o.type IN ('PK', 'F', 'D', 'C', 'UQ')
  AND o.name NOT LIKE CASE o.type WHEN 'PK' THEN N'PK[_]' WHEN 'F' THEN N'FK[_]' WHEN 'D' THEN N'DF[_]'
                                  WHEN 'C' THEN N'CK[_]' ELSE N'UX[_]' END + t.name + N'%';

INSERT @fail (msg)
SELECT CONCAT(N'bad index name: ', SCHEMA_NAME(t.schema_id), N'.', t.name, N'.', i.name)
FROM sys.indexes i
JOIN sys.tables t ON t.object_id = i.object_id
WHERE SCHEMA_NAME(t.schema_id) <> N'sec'
  AND i.type > 0 AND i.is_primary_key = 0
  AND i.name NOT LIKE CASE WHEN i.is_unique = 1 THEN N'UX[_]' ELSE N'IX[_]' END + t.name + N'[_]%';

/* ---- triggers (phase 7, immutability rules only): TR_<table>_<purpose>, on LIMS tables, AFTER triggers */
INSERT @fail (msg)
SELECT CONCAT(N'bad trigger: ', SCHEMA_NAME(t.schema_id), N'.', tr.name)
FROM sys.triggers tr
JOIN sys.tables t ON t.object_id = tr.parent_id
WHERE tr.name NOT LIKE N'TR[_]' + t.name + N'[_]%' OR tr.is_instead_of_trigger = 1 OR SCHEMA_NAME(t.schema_id) = N'sec';

/* ---- every foreign key is supported by an index whose leading column is the FK's first column,
        unless it is a reviewed exception. Design rule (tuning analysis section 5.2): index every FK *used for navigation*.
        The FKs below point to small masters / lookups or are navigated rarely; they stay unindexed until
        phase 5 query plans show a need. A NEW foreign key must be indexed or added here on purpose. */
DECLARE @fk_no_index TABLE (fk_name sysname PRIMARY KEY);
INSERT @fk_no_index VALUES
    -- lookups to small masters (uom, partner, item, location, equipment, attachment, method, parameter, rule, template)
    (N'FK_t_lab_test_method_t_mst_uom'), (N'FK_t_lab_test_parameter_t_mst_uom'), (N'FK_t_lab_spec_t_mst_uom'),
    (N'FK_t_lab_receipt_t_mst_uom'), (N'FK_t_coa_certificate_t_mst_uom'), (N'FK_t_mst_item_t_mst_uom'),
    (N'FK_t_lab_spec_t_mst_partner'), (N'FK_t_lab_receipt_t_mst_partner_manufacturer'), (N'FK_t_coa_template_t_mst_partner'),
    (N'FK_t_mst_partner_t_mst_partner'), (N'FK_t_lab_sampling_plan_item_t_mst_item'), (N'FK_t_coa_template_item_t_mst_item'),
    (N'FK_t_lab_sampling_plan_t_mst_location'), (N'FK_t_lab_sampling_plan_item_t_mst_location'), (N'FK_t_lab_receipt_t_mst_location'),
    (N'FK_t_mst_equipment_t_mst_location'), (N'FK_t_lab_receipt_t_mst_equipment'), (N'FK_t_lab_test_run_t_mst_equipment'),
    (N'FK_t_mst_user_profile_t_com_attachment'), (N'FK_t_wf_action_log_t_com_attachment'),
    (N'FK_t_lab_sampling_plan_item_t_lab_test_method'), (N'FK_t_coa_template_item_t_lab_test_method'),
    (N'FK_t_lab_test_measurement_t_lab_test_parameter'), (N'FK_t_lab_spec_t_lab_frequency_rule'),
    (N'FK_t_coa_certificate_t_coa_template'), (N'FK_t_coa_certificate_line_t_lab_test_method'),
    -- workflow step references (queues use the filtered queue indexes, not a plain step index)
    (N'FK_t_lab_receipt_t_wf_workflow_step'), (N'FK_t_lab_sample_t_wf_workflow_step'),
    (N'FK_t_wf_transition_t_wf_workflow_step_from'), (N'FK_t_wf_transition_t_wf_workflow_step_to'), (N'FK_t_wf_action_log_t_wf_workflow_step_step'), (N'FK_t_wf_action_log_t_wf_workflow_step_to_step'),
    -- rarely navigated links - review in phase 5 (BR-02 refer tests, BR-04 refer lots, retests, COA lines, inbox, swab plan)
    (N'FK_t_lab_test_t_lab_test_refer'), (N'FK_t_lab_test_t_lab_test_retest'), (N'FK_t_lab_receipt_t_lab_receipt_refer'),
    (N'FK_t_coa_certificate_line_t_lab_test'), (N'FK_t_intg_inbox_t_lab_receipt'), (N'FK_t_lab_receipt_t_lab_sampling_plan_item');

INSERT @fail (msg)
SELECT CONCAT(N'FK without index: ', SCHEMA_NAME(fk.schema_id), N'.', fk.name, N' (', COL_NAME(fkc.parent_object_id, fkc.parent_column_id), N')')
FROM sys.foreign_keys fk
JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id AND fkc.constraint_column_id = 1
WHERE SCHEMA_NAME(fk.schema_id) <> N'sec'
  AND fk.name NOT IN (SELECT fk_name FROM @fk_no_index)
  AND NOT EXISTS (
        SELECT 1 FROM sys.index_columns ic
        WHERE ic.object_id = fkc.parent_object_id AND ic.column_id = fkc.parent_column_id
          AND ic.key_ordinal = 1);

-- keep the exception list honest: an exception that no longer exists, or is now indexed, must be removed
INSERT @fail (msg)
SELECT CONCAT(N'stale FK exception (remove from list): ', x.fk_name)
FROM @fk_no_index x
WHERE NOT EXISTS (SELECT 1 FROM sys.foreign_keys fk WHERE fk.name = x.fk_name)
   OR EXISTS (SELECT 1 FROM sys.foreign_keys fk
              JOIN sys.foreign_key_columns fkc ON fkc.constraint_object_id = fk.object_id AND fkc.constraint_column_id = 1
              JOIN sys.index_columns ic ON ic.object_id = fkc.parent_object_id AND ic.column_id = fkc.parent_column_id AND ic.key_ordinal = 1
              WHERE fk.name = x.fk_name);

/* ---- audit columns: every LIMS table has create_by + create_date, except tables designed without them
        (child value rows, logs with their own action_by/action_date, counters, lookup/aggregate tables);
        mutable tables (update_by) have the full set */
DECLARE @no_audit TABLE (table_name nvarchar(300) PRIMARY KEY);
INSERT @no_audit VALUES
    (N'lab.t_lab_test_measurement'), (N'wf.t_wf_action_log'), (N'coa.t_coa_certificate_line'), (N'mst.t_com_running'),
    (N'rpt.t_rpt_daily_lab_summary'), (N'lab.t_lab_mpn_reference'), (N'lab.t_lab_frequency_counter');

INSERT @fail (msg)
SELECT CONCAT(N'missing ', x.col, N': ', SCHEMA_NAME(t.schema_id), N'.', t.name)
FROM sys.tables t
CROSS JOIN (VALUES (N'create_by'), (N'create_date')) x(col)
WHERE SCHEMA_NAME(t.schema_id) <> N'sec'
  AND SCHEMA_NAME(t.schema_id) + N'.' + t.name NOT IN (SELECT table_name FROM @no_audit)
  AND COL_LENGTH(SCHEMA_NAME(t.schema_id) + N'.' + t.name, x.col) IS NULL;

INSERT @fail (msg)
SELECT CONCAT(N'missing ', x.col, N': ', SCHEMA_NAME(t.schema_id), N'.', t.name)
FROM sys.tables t
CROSS JOIN (VALUES (N'update_date'), (N'rowversion')) x(col)
WHERE SCHEMA_NAME(t.schema_id) <> N'sec'
  AND COL_LENGTH(SCHEMA_NAME(t.schema_id) + N'.' + t.name, N'update_by') IS NOT NULL
  AND COL_LENGTH(SCHEMA_NAME(t.schema_id) + N'.' + t.name, x.col) IS NULL;

/* ---- database settings from the create script */
IF CAST(DATABASEPROPERTYEX(DB_NAME(), 'Collation') AS sysname) <> N'Thai_CI_AS'
    INSERT @fail (msg) VALUES (N'collation is not Thai_CI_AS');
IF NOT EXISTS (SELECT 1 FROM sys.databases WHERE database_id = DB_ID() AND is_read_committed_snapshot_on = 1)
    INSERT @fail (msg) VALUES (N'READ_COMMITTED_SNAPSHOT is OFF');
IF NOT EXISTS (SELECT 1 FROM sys.database_query_store_options WHERE actual_state_desc <> N'OFF')
    INSERT @fail (msg) VALUES (N'Query Store is OFF');

/* ---- result */
IF EXISTS (SELECT 1 FROM @fail)
BEGIN
    DECLARE @n int = (SELECT COUNT(*) FROM @fail);
    DECLARE @list nvarchar(max) = (SELECT STRING_AGG(msg, NCHAR(10)) WITHIN GROUP (ORDER BY id) FROM @fail);
    PRINT @list;
    RAISERROR(N'00_structure: %d violation(s) - see list above', 16, 1, @n);
    RETURN;
END
PRINT 'PASS 00_structure';
