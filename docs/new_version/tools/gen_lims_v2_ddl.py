"""Generate the LIMS V2 database create script from a compact table spec.

Naming convention follows the WCS database on 10.10.60.44 (BS-Platform):
  - schema per module, lowercase:            mst, lab, wf, coa, nc, iqc, inv, intg, rpt (+ sec reused as-is)
  - table:                                   <schema>.t_<schema>_<entity>   (shared: t_com_<entity>, masters: t_mst_<entity>)
  - columns:                                 snake_case, PK <entity>_id, audit create_by/create_date/update_by/update_date/rowversion
  - sequence (transaction PK):               <schema>.seq_<entity>_id  -> DEFAULT (NEXT VALUE FOR ...)
  - constraints:                             PK_<table>, FK_<table>_<ref table>[_<column>], DF_<table>_<column>,
                                             CK_<table>_<column>, UX_<table>_<purpose>, IX_<table>_<purpose>
  - descriptions:                            MS_Description extended properties on tables and columns

Usage:  python gen_lims_v2_ddl.py <sec_schema.sql> <out.sql> <out_dictionary.md> [--with O1,O2,...]

By default only the CORE modules are generated (tables that the first release really uses).
Optional modules (see LIMS_V2_Implementation_Plan.md §4) are added with --with:
  O1 Special Test · O2 NC · O3 IQC · O4 Reserve sample inventory · O5 Integrations LabX + OCR
"""
import sys, re

OPTIONAL_MODULES = {'O1': 'Special Test', 'O2': 'NC', 'O3': 'IQC', 'O4': 'Reserve sample inventory',
                    'O5': 'Integrations LabX + OCR'}

args = sys.argv[1:]
MODS = set()
if '--with' in args:
    i = args.index('--with')
    MODS = {m.strip().upper() for m in args[i + 1].split(',') if m.strip()}
    del args[i:i + 2]
unknown = MODS - OPTIONAL_MODULES.keys()
if len(args) != 3 or unknown:
    sys.exit(__doc__ + (f"\nUnknown module(s): {', '.join(sorted(unknown))}" if unknown else ''))
SEC_SQL, OUT_SQL, OUT_MD = args

def opt(mod, *vals):
    """Values (check-constraint words, columns) that exist only when optional module `mod` is generated."""
    return vals if mod in MODS else ()

AUDIT = 'audit'        # create_by, create_date, update_by, update_date, rowversion
CREATE_ONLY = 'create' # create_by, create_date (append-only tables)

def C(name, typ, null=True, default=None, fk=None, check=None, desc=None):
    return dict(name=name, typ=typ, null=null, default=default, fk=fk, check=check, desc=desc)

def T(schema, entity, desc, pk, cols, audit=AUDIT, ux=(), ix=(), checks=(), prefix=None, compress=False, temporal=False):
    # temporal=True: system-versioned (hidden valid_from/valid_to, history table <name>_history)
    name = f"t_{prefix or schema}_{entity}"
    return dict(schema=schema, name=name, entity=entity, desc=desc, pk=pk, cols=cols, audit=audit,
                ux=ux, ix=ix, checks=checks, compress=compress, temporal=temporal)

def IN(*vals):
    return 'IN (' + ', '.join("'" + v + "'" for v in vals) + ')'

# pk = ('seq', col, type) -> sequence; ('identity', col, type); ('natural', [cols])
STAGE = IN('RM', 'PM', 'JP', 'BULK', 'FG', *opt('O1', 'ST'), 'SWAB', 'WW')
TABLES = [
# ============================================================ MASTER (mst)
T('mst', 'uom', 'Unit of measure (replaces t_lims_uom, t_st_uom, t_sw_uom, t_nc_uom, t_wms_item_uom)',
  ('identity', 'uom_id', 'smallint'), [
    C('uom_code', 'varchar(20)', False, desc='Unit code, e.g. KG, G, ML, CFU/G'),
    C('uom_name', 'nvarchar(100)', False),
    C('uom_class', 'varchar(20)', desc='MASS / VOLUME / COUNT / CONC'),
    C('is_active', 'bit', False, '((1))')],
  ux=[('code', ['uom_code'], None)]),
T('mst', 'partner', 'Supplier / manufacturer / customer (replaces t_wms_supplier, t_lims_manufacturer)',
  ('identity', 'partner_id', 'int'), [
    C('partner_type', 'varchar(12)', False, check=IN('SUPPLIER', 'MANUFACTURER', 'CUSTOMER')),
    C('partner_code', 'nvarchar(50)', False),
    C('partner_name', 'nvarchar(200)', False),
    C('parent_partner_id', 'int', fk='mst.t_mst_partner', desc='Manufacturer -> its supplier'),
    C('address', 'nvarchar(500)'), C('country_code', 'char(2)'), C('phone', 'varchar(50)'),
    C('email', 'nvarchar(120)'), C('contact', 'nvarchar(200)'),
    C('is_active', 'bit', False, '((1))'),
    C('legacy_id', 'uniqueidentifier', desc='Key in LIMS_NK (migration traceability)')],
  ux=[('type_code', ['partner_type', 'partner_code'], None)]),
T('mst', 'item', 'Item master for all stages (replaces t_wms_item + t_wms_item_rm/_fg/_bulk/_pm/_qa, RM_master, t_sw_item, t_st_item)',
  ('identity', 'item_id', 'int'), [
    C('item_number', 'nvarchar(50)', False, desc='Item code (legacy item_number / item_rm_code)'),
    C('item_name', 'nvarchar(500)', False),
    C('item_alias', 'nvarchar(200)'),
    C('item_type', 'varchar(10)', False, check=IN('RM', 'PM', 'BULK', 'IP', 'FG', 'SWAB', 'WATER', 'OTHER')),
    C('category_code', 'varchar(50)', desc='sec.t_com_combobox_item group ITEM_CATEGORY'),
    C('base_uom_id', 'smallint', fk='mst.t_mst_uom'),
    C('shelf_life_days', 'int'),
    C('is_active', 'bit', False, '((1))'),
    C('legacy_id', 'uniqueidentifier')],
  ux=[('item_number', ['item_number'], None)], ix=[('type', ['item_type'], ['item_number', 'item_name'], 'is_active = 1')],
  temporal=True),
T('mst', 'item_qc_profile', 'QC attributes of an item (1:1 with item; legacy t_wms_item_rm QC columns)',
  ('natural', ['item_id']), [
    C('item_id', 'int', False, fk='mst.t_mst_item'),
    C('requires_coa', 'bit', False, '((0))', desc='Supplier COA must be reviewed (legacy coa)'),
    C('requires_analysis', 'bit', False, '((1))', desc='Lab analysis required (legacy analysis_result)'),
    C('coa_format_code', 'varchar(50)', desc='default customer COA template of the item (coa.t_coa_template.template_code, legacy coa_format)'),
    C('is_allergen', 'bit', False, '((0))'),
    C('contains_text', 'nvarchar(500)'), C('may_contain_text', 'nvarchar(500)'),
    C('risk_level', 'varchar(20)', False, "('NORMAL')", check=IN('NORMAL', 'LOW', 'SPECIAL_LOW', 'SPECIAL_LOW_QC')),
    C('is_fresh_food', 'bit', False, '((0))', desc='BR-04: skip manual QC Center receive after first lot of month'),
    C('is_qc_receive_only', 'bit', False, '((0))'),
    C('is_result_only', 'bit', False, '((0))'),
    C('has_process_control', 'bit', False, '((0))'),
    C('requires_bulk_link', 'bit', False, '((1))', desc='BR-08: FG must reference a bulk lot (legacy hard-coded exceptions F112/F242/F243/F258)')],
  temporal=True),
T('mst', 'item_partner', 'Approved item x supplier (legacy t_wms_item_rm is keyed by item + supplier)',
  ('natural', ['item_id', 'partner_id']), [
    C('item_id', 'int', False, fk='mst.t_mst_item'), C('partner_id', 'int', False, fk='mst.t_mst_partner'),
    C('is_active', 'bit', False, '((1))')], ix=[('partner', ['partner_id'], None, None)]),
T('mst', 'item_relation', 'Bulk -> FG, BOM and cross-reference links (t_wms_item_bulk_fg, *_bom, *_crossref)',
  ('natural', ['parent_item_id', 'child_item_id', 'relation_type']), [
    C('parent_item_id', 'int', False, fk='mst.t_mst_item'), C('child_item_id', 'int', False, fk='mst.t_mst_item'),
    C('relation_type', 'varchar(10)', False, check=IN('BOM', 'BULK_FG', 'XREF')),
    C('qty_per', 'decimal(18,6)')], ix=[('child', ['child_item_id', 'relation_type'], None, None)]),
T('mst', 'location', 'Warehouse / building / line / area / sampling point hierarchy (t_wms_wh, t_st_building, t_sw_building, t_nc_building, t_wms_wh_item_line, t_inv_location)',
  ('identity', 'location_id', 'int'), [
    C('parent_location_id', 'int', fk='mst.t_mst_location'),
    C('location_type', 'varchar(10)', False, check=IN('WH', 'BUILDING', 'LINE', 'AREA', 'POINT', 'STORE')),
    C('location_code', 'nvarchar(50)', False), C('location_name', 'nvarchar(200)', False),
    C('flow_code', 'varchar(20)', check=IN('RM', 'PM', 'JP', 'JP(FG)', 'BULK', 'FG'),
      desc='Legacy wh_id semantics (RM / PM / JP / JP(FG) / BULK / FG): drives scan mode and auto rules'),
    C('is_active', 'bit', False, '((1))'), C('legacy_id', 'uniqueidentifier')],
  ux=[('type_code', ['location_type', 'location_code'], None)], ix=[('parent', ['parent_location_id'], None, None)],
  temporal=True),
T('mst', 'equipment', 'Packing machines and lab instruments (t_lims_packing_machine, IQC instruments)',
  ('identity', 'equipment_id', 'int'), [
    C('equipment_code', 'nvarchar(50)', False), C('equipment_name', 'nvarchar(200)', False),
    C('equipment_type', 'varchar(30)', False, desc='combobox EQUIPMENT_TYPE: PACKING_MACHINE / BALANCE / PH_METER / OVEN / INCUBATOR ...'),
    C('serial_number', 'nvarchar(100)'), C('location_id', 'int', fk='mst.t_mst_location'),
    C('is_active', 'bit', False, '((1))')], ux=[('code', ['equipment_code'], None)]),
T('mst', 'user_profile', 'LIMS-specific user data; the user itself lives in sec.t_com_user (same user_id)',
  ('natural', ['user_id']), [
    C('user_id', 'nvarchar(40)', False, desc='= sec.t_com_user.user_id'),
    C('full_name_th', 'nvarchar(200)'), C('position', 'nvarchar(100)'), C('division', 'nvarchar(100)'),
    C('signature_attachment_id', 'bigint', fk='mst.t_com_attachment', desc='Signature image for reports / COA'),
    C('is_supervisor', 'bit', False, '((0))'), C('is_section_manager', 'bit', False, '((0))'), C('is_qmr', 'bit', False, '((0))')]),
T('mst', 'user_location', 'Data scope: locations a user may see/act on (t_wms_wh_user, t_wms_owner_user, t_st/_sw_building_user)',
  ('natural', ['user_id', 'location_id']), [
    C('user_id', 'nvarchar(40)', False), C('location_id', 'int', False, fk='mst.t_mst_location')],
  audit=CREATE_ONLY, ix=[('location', ['location_id'], None, None)]),
T('mst', 'attachment', 'File metadata; content on file storage (t_lims_documents, t_lims_upload_document, t_lims_master_file, image columns)',
  ('seq', 'attachment_id', 'bigint'), [
    C('entity_type', 'varchar(30)', False), C('entity_id', 'bigint', False),
    C('attachment_type', 'varchar(30)', desc='combobox DOC_TYPE'),
    C('attachment_name', 'nvarchar(255)', False), C('mime_type', 'varchar(100)'),
    C('storage_path', 'nvarchar(1000)', False), C('size_bytes', 'bigint'), C('sha256', 'binary(32)'),
    C('is_active', 'bit', False, '((1))')],
  audit=CREATE_ONLY, prefix='com', ix=[('entity', ['entity_type', 'entity_id'], None, 'is_active = 1')]),
T('mst', 'config', 'Key/value settings (printer, barcode, LabX folders, OCR endpoint ...). Secrets are not stored here.',
  ('natural', ['config_key']), [
    C('config_key', 'varchar(50)', False), C('config_value', 'nvarchar(400)'), C('description', 'nvarchar(400)')],
  prefix='com'),
T('mst', 'running', 'Document running numbers with period reset (17 legacy running tables). Same shape as inv.t_com_running in WCS',
  ('natural', ['running_type', 'working_date']), [
    C('running_type', 'varchar(25)', False, desc='RECEIPT_RM / LOT_BULK / LOT_FG / SWAB_PLAN / NC_DOC / COA ...'),
    C('working_date', 'varchar(10)', False, desc="Period key, e.g. '2611' (yyMM) or '-'"),
    C('last_running', 'int', False), C('format_mask', 'varchar(50)', desc="e.g. 'R{yy}{MM}{0000}'")],
  audit=None, prefix='com'),

# ============================================================ LAB definitions (lab)
T('lab', 'test_method', 'Test method / lab form (t_lims_analysis_method, t_st_/t_sw_analysis_method, t_lims_process_control, t_lims_coa_parameter)',
  ('identity', 'test_method_id', 'int'), [
    C('method_code', 'varchar(50)', False, desc='e.g. MIC_TPC, CHE_MOISTURE, SEN_COLOR_L, PKG_DIMENSION, PC_TEMPERATURE'),
    C('test_item_name', 'nvarchar(200)', False), C('method_name', 'nvarchar(200)'),
    C('analysis_group', 'varchar(20)', False, check=IN('CHEMICAL', 'MICRO', 'SENSORY', 'PHYSICAL', 'PACKAGING', 'PROCESS', 'ADDITIONAL', 'IQC')),
    C('result_type', 'varchar(10)', False, check=IN('NUMERIC', 'TEXT', 'PASSFAIL', 'DETECT')),
    C('calc_code', 'varchar(50)', desc='Calculation strategy name in the API'),
    C('default_uom_id', 'smallint', fk='mst.t_mst_uom'),
    C('coa_display_name', 'nvarchar(200)'),
    C('legacy_method', 'varchar(100)', desc='Legacy method = lab table name without stage prefix, e.g. microbio_tpc (tools/lab_method_matrix.json)'),
    C('is_active', 'bit', False, '((1))'), C('legacy_id', 'uniqueidentifier')],
  ux=[('code', ['method_code'], None)]),
T('lab', 'test_parameter', 'Raw-data fields of a test method (columns of the 227 legacy lab tables)',
  ('identity', 'test_parameter_id', 'int'), [
    C('test_method_id', 'int', False, fk='lab.t_lab_test_method'),
    C('parameter_code', 'varchar(50)', False), C('parameter_name', 'nvarchar(200)', False),
    C('data_type', 'varchar(10)', False, check=IN('NUMBER', 'TEXT', 'BOOL', 'DATETIME')),
    C('uom_id', 'smallint', fk='mst.t_mst_uom'), C('decimal_places', 'tinyint'),
    C('is_calculated', 'bit', False, '((0))'), C('is_result', 'bit', False, '((0))'),
    C('sort_order', 'smallint', False, '((0))'),
    C('legacy_column', 'varchar(100)', desc='Column of the legacy lab table(s) (ETL mapping)')],
  ux=[('code', ['test_method_id', 'parameter_code'], None)]),
T('lab', 'mpn_reference', 'MPN table (6 identical legacy *_mpn_standard tables)',
  ('natural', ['tubes_pattern']), [
    C('tubes_pattern', 'varchar(20)', False), C('mpn_value', 'decimal(18,4)', False),
    C('lower_limit', 'decimal(18,4)'), C('upper_limit', 'decimal(18,4)')], audit=None),
T('lab', 'frequency_rule', 'Test frequency rules for Auto Add Method (BR-01)',
  ('natural', ['frequency_code']), [
    C('frequency_code', 'varchar(20)', False, desc="'1/L','1/1L','1/M (Com)','1/Y','1/M','1/W','1/D','1/L*','1/5L','1/10L','1/30L'"),
    C('period_type', 'varchar(12)', False, check=IN('LOT', 'DAY', 'WEEK', 'MONTH', 'YEAR', 'SUPPLIER_DAY', 'NTH_LOT')),
    C('n_every', 'smallint', desc='NTH_LOT: every n-th lot of the year (plus the first lot)'),
    C('counter_period', 'char(1)', check=IN('Y', 'M', 'W', 'D', 'S'),
      desc='Period of lab.t_lab_frequency_counter the rule reads (lab.fn_lab_period_key); NULL = applies to every lot'),
    C('applies_to', 'varchar(12)', False, "('ALL')", check=IN('ALL', 'PRODUCTION'),
      desc='PRODUCTION = Bulk / FG stages only (1/D, 1/nL). Scope of the counter follows the stage: RM/PM/JP item + partner, Bulk/FG item + location + line'),
    C('refer_from_first', 'bit', False, '((0))', desc='Non-first lots copy the result of the first lot of the period (BR-02)'),
    C('description', 'nvarchar(255)')],
  checks=[('n_every_needed', "(period_type = 'NTH_LOT' AND n_every > 1) OR (period_type <> 'NTH_LOT' AND n_every IS NULL)"),
          ('counter_needed', "(period_type = 'LOT' AND counter_period IS NULL) OR (period_type <> 'LOT' AND counter_period IS NOT NULL)")]),
T('lab', 'frequency_counter', 'First lot / lot count per scope and period - O(1) frequency decision (BR-01, BR-03)',
  ('natural', ['scope_key', 'period_type', 'period_key']), [
    C('scope_key', 'varchar(60)', False, desc="'P:{item}:{partner}' or 'L:{item}:{location}:{line}'"),
    C('period_type', 'char(1)', False, check=IN('Y', 'M', 'W', 'D', 'S')),
    C('period_key', 'varchar(10)', False, desc='lab.fn_lab_period_key: yyyy / yyyy-MM / yyyy-Www / yyyy-MM-dd'),
    C('first_receipt_id', 'bigint', False), C('first_lot_number', 'nvarchar(50)', False),
    C('first_create_day', 'date', False), C('first_received', 'bit', False, '((0))'),
    C('lot_count', 'int', False)], audit=None),
T('lab', 'spec', 'Specification version: item x method x stage (x partner) with limits. Immutable: change = new version',
  ('identity', 'spec_id', 'int'), [
    C('item_id', 'int', False, fk='mst.t_mst_item'), C('test_method_id', 'int', False, fk='lab.t_lab_test_method'),
    C('stage_code', 'varchar(10)', False, check=IN('RM', 'PM', 'JP', 'BULK', 'FG', 'PC_BULK', 'PC_FG', *opt('O1', 'ST'), 'SWAB', 'WW', 'COA')),
    C('partner_id', 'int', fk='mst.t_mst_partner'),
    C('version_no', 'smallint', False, '((1))'),
    C('prefix_limit', 'varchar(20)', desc='combobox PREFIX_LIMIT: NONE, <=, >=, BETWEEN, ND ...'),
    C('limit_min', 'decimal(18,6)'), C('limit_max', 'decimal(18,6)'), C('limit_text', 'nvarchar(100)'),
    C('uom_id', 'smallint', fk='mst.t_mst_uom'),
    C('frequency_code', 'varchar(20)', fk='lab.t_lab_frequency_rule'),
    C('sampling_type', 'varchar(30)', desc='combobox SAMPLING_TYPE: CHEMICAL / MICRO / SENSORY / CHEMICAL_MIX / MICRO_MIX / PACKAGING'),
    C('auto_result_text', 'nvarchar(100)', desc='Prefilled result (legacy result = standard_result / PASS)'),
    C('test_days', 'smallint', False, '((0))'),
    C('coa_display', 'bit', False, '((0))'), C('coa_sequence', 'smallint'), C('coa_limit_text', 'nvarchar(100)'),
    C('test_report_active', 'bit', False, '((1))'), C('sequence_no', 'smallint'),
    C('effective_from', 'date', False), C('effective_to', 'date', desc='NULL = current version'),
    C('is_active', 'bit', False, '((1))'), C('remark', 'nvarchar(500)'), C('legacy_id', 'uniqueidentifier')],
  ux=[('current', ['item_id', 'stage_code', 'partner_id', 'test_method_id'], 'is_active = 1 AND effective_to IS NULL')],
  ix=[('method', ['test_method_id'], None, None)],
  checks=[('effective', 'effective_to IS NULL OR effective_to >= effective_from'),
          ('limits', 'limit_min IS NULL OR limit_max IS NULL OR limit_min <= limit_max')]),
T('lab', 'sampling_plan', 'Swab / waste-water sampling plan header (t_sw_swab_plan_header, t_sw_waste_water_sampling_plan)',
  ('seq', 'sampling_plan_id', 'bigint'), [
    C('plan_number', 'nvarchar(30)', False), C('plan_type', 'varchar(10)', False, check=IN('SWAB', 'WW')),
    C('location_id', 'int', fk='mst.t_mst_location'), C('plan_date', 'date', False),
    C('plan_status', 'varchar(20)', False, "('DRAFT')", check=IN('DRAFT', 'SUBMITTED', 'COMPLETED', 'CANCELLED')),
    C('legacy_id', 'uniqueidentifier')], ux=[('number', ['plan_number'], None)]),
T('lab', 'sampling_plan_item', 'Sampling points of a plan (t_sw_swab_plan_detail/_item)',
  ('seq', 'sampling_plan_item_id', 'bigint'), [
    C('sampling_plan_id', 'bigint', False, fk='lab.t_lab_sampling_plan'),
    C('location_id', 'int', False, fk='mst.t_mst_location'), C('item_id', 'int', fk='mst.t_mst_item'),
    C('test_method_id', 'int', fk='lab.t_lab_test_method')],
  audit=CREATE_ONLY, ix=[('plan', ['sampling_plan_id'], None, None)]),

# ============================================================ LAB execution (lab)
T('lab', 'receipt', 'Received lot / sampling event, all stages (t_lims_inbound_receive, _bulk, _fg, t_sw_swab_receive, t_sw_waste_water_receive, t_st_special_test_receive)',
  ('seq', 'receipt_id', 'bigint'), [
    C('receipt_number', 'nvarchar(30)', False),
    C('stage_code', 'varchar(10)', False, check=STAGE),
    C('item_id', 'int', False, fk='mst.t_mst_item'),
    C('partner_id', 'int', fk='mst.t_mst_partner', desc='Supplier'),
    C('manufacturer_id', 'int', fk=('mst.t_mst_partner', 'manufacturer')),
    C('location_id', 'int', fk='mst.t_mst_location', desc='Warehouse / building'),
    C('line_code', 'nvarchar(20)'),
    C('equipment_id', 'int', fk='mst.t_mst_equipment', desc='Packing machine (FG)'),
    C('shift_code', 'varchar(10)'),
    C('parent_receipt_id', 'bigint', fk=('lab.t_lab_receipt', 'parent'), desc='FG -> bulk lot'),
    C('refer_receipt_id', 'bigint', fk=('lab.t_lab_receipt', 'refer'), desc='JP external refer lot (BR-04)'),
    C('sampling_plan_item_id', 'bigint', fk='lab.t_lab_sampling_plan_item'),
    *opt('O1', C('special_request_item_id', 'bigint')),
    C('inbound_order_number', 'nvarchar(50)'),
    C('lot_number', 'nvarchar(50)', False), C('external_lot', 'nvarchar(50)'),
    C('qty_received', 'decimal(18,4)'), C('uom_id', 'smallint', fk='mst.t_mst_uom'),
    C('mfg_date', 'date'), C('expiry_date', 'date', desc="Legacy nvarchar(8) 'yyyyMMdd'"), C('receive_date', 'date', False),
    C('receive_year', 'AS (CONVERT(smallint, YEAR([receive_date]))) PERSISTED', desc='Computed: year of receive_date (FG duplicate rule BR-08)'),
    C('seq_in_year', 'int', desc='Lot sequence in year and scope (1/5L, 1/10L, 1/30L)'),
    C('chk_appearance', 'bit'), C('chk_contaminant', 'bit'), C('chk_metal', 'bit'),
    C('requires_coa', 'bit', False, '((0))'), C('requires_analysis', 'bit', False, '((1))'),
    C('coa_status', 'varchar(10)', False, "('N/A')", check=IN('N/A', 'PENDING', 'PASS', 'NOT PASS')),
    C('analysis_status', 'varchar(10)', False, "('N/A')", check=IN('N/A', 'PENDING', 'PROCESSING', 'PASS', 'NOT PASS')),
    C('tests_total', 'smallint', False, '((0))'), C('tests_closed', 'smallint', False, '((0))'), C('tests_failed', 'smallint', False, '((0))'),
    C('is_hold', 'bit', False, '((0))'),
    C('qmr_status', 'varchar(15)', False, "('PENDING')", check=IN('PENDING', 'APPROVE', 'QUARANTINE N/C', 'RECHECK')),
    C('qmr_by', 'nvarchar(40)'), C('qmr_date', 'datetime'),
    C('receipt_status', 'varchar(12)', False, "('OPEN')", check=IN('OPEN', 'RELEASED', 'QUARANTINED', 'DELETED')),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step'),
    C('remark', 'nvarchar(500)'),
    C('legacy_id', 'uniqueidentifier'), C('legacy_table', 'varchar(60)')],
  ux=[('number', ['receipt_number'], None),
      ('fg_duplicate', ['item_id', 'location_id', 'lot_number', 'equipment_id', 'shift_code', 'receive_year'], "stage_code = 'FG' AND receipt_status <> 'DELETED'")],
  ix=[('item_lot', ['item_id', 'lot_number'], ['stage_code', 'receipt_status', 'receive_date'], None),
      ('lot', ['lot_number'], None, None),
      ('queue', ['stage_code', 'current_step_id', 'location_id', 'receive_date'], ['item_id', 'lot_number'], "receipt_status = 'OPEN'"),
      ('qmr_ready', ['stage_code', 'receive_date'], ['coa_status', 'analysis_status', 'is_hold'], "qmr_status = 'PENDING'"),
      ('parent', ['parent_receipt_id'], None, 'parent_receipt_id IS NOT NULL'),
      ('partner_item', ['partner_id', 'item_id'], None, 'partner_id IS NOT NULL'),
      ('legacy', ['legacy_id'], None, 'legacy_id IS NOT NULL')]),
T('lab', 'sample', 'QC Center sample of a receipt (t_lims_qaqc_scan, _bulk, _fg, t_st_qaqc_scan, t_sw_swab_qaqc_scan, t_sw_waste_water_qaqc_scan)',
  ('seq', 'sample_id', 'bigint'), [
    C('receipt_id', 'bigint', False, fk='lab.t_lab_receipt'),
    C('sample_number', 'nvarchar(30)', False, desc='Printed barcode'),
    C('plate_no', 'int'),
    C('qc_center_status', 'varchar(10)', False, "('CHECKING')", check=IN('CHECKING', 'COMPLETED')),
    C('scan_by', 'nvarchar(40)'), C('scan_date', 'datetime'),
    C('is_hold', 'bit', False, '((0))'),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step'),
    C('legacy_id', 'uniqueidentifier'), C('legacy_table', 'varchar(60)')],
  ux=[('number', ['sample_number'], None)], ix=[('receipt', ['receipt_id'], None, None)]),
T('lab', 'sample_part', 'Sampling types scanned for a sample (legacy comma list lims_scaned)',
  ('natural', ['sample_id', 'sampling_type']), [
    C('sample_id', 'bigint', False, fk='lab.t_lab_sample'), C('sampling_type', 'varchar(30)', False)],
  audit=CREATE_ONLY),
T('lab', 'document_review', 'Supplier COA review track QC / QA (legacy qc_coa_*, qc_supervisor_*, qa_coa_*, qa_supervisor_*)',
  ('seq', 'document_review_id', 'bigint'), [
    C('receipt_id', 'bigint', False, fk='lab.t_lab_receipt'),
    C('review_type', 'varchar(2)', False, check=IN('QC', 'QA')),
    C('review_result', 'varchar(10)', check=IN('PASS', 'NOT PASS')),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step'),
    C('remark', 'nvarchar(500)')],
  ux=[('receipt_type', ['receipt_id', 'review_type'], None)],
  ix=[('queue', ['current_step_id'], ['receipt_id', 'review_type'], 'review_result IS NULL')]),
T('lab', 'test', 'One test of a sample against a spec version (9 legacy analysis/process-control test tables)',
  ('seq', 'test_id', 'bigint'), [
    C('sample_id', 'bigint', fk='lab.t_lab_sample', desc='NULL for process-control tests on the receipt'),
    C('receipt_id', 'bigint', False, fk='lab.t_lab_receipt'),
    C('spec_id', 'int', False, fk='lab.t_lab_spec'),
    C('retest_of_id', 'bigint', fk=('lab.t_lab_test', 'retest')),
    C('refer_test_id', 'bigint', fk=('lab.t_lab_test', 'refer'), desc='Result copied from first lot / external lot (BR-02)'),
    C('test_origin', 'varchar(10)', False, "('AUTO')", check=IN('AUTO', 'MANUAL', 'REFER', 'PROCESS')),
    C('result_value', 'decimal(18,6)'), C('result_text', 'nvarchar(100)'),
    C('result_qualifier', 'varchar(5)', desc="'<', '>', 'ND', 'TNTC'"),
    C('judgement', 'varchar(10)', check=IN('PASS', 'NOT PASS', 'N/A')),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step'),
    C('due_date', 'date'), C('remark', 'nvarchar(500)'),
    C('legacy_id', 'uniqueidentifier'), C('legacy_table', 'varchar(60)')],
  ix=[('sample', ['sample_id'], ['spec_id', 'judgement'], None),
      ('receipt', ['receipt_id'], ['spec_id', 'judgement'], None),
      ('spec', ['spec_id'], None, None),
      ('queue', ['current_step_id', 'due_date', 'create_date'], ['receipt_id', 'sample_id', 'spec_id'], 'judgement IS NULL'),   # = queue sort order (phase 5 plan test)
      ('legacy', ['legacy_id'], None, 'legacy_id IS NOT NULL')]),
T('lab', 'test_run', 'Worksheet attempt of a test (repeat / recheck round)',
  ('seq', 'test_run_id', 'bigint'), [
    C('test_id', 'bigint', False, fk='lab.t_lab_test'),
    C('run_no', 'tinyint', False, '((1))'), C('is_repeat', 'bit', False, '((0))'),
    C('equipment_id', 'int', fk='mst.t_mst_equipment'),
    C('test_by', 'nvarchar(40)'), C('test_date', 'datetime'),
    C('run_source', 'varchar(10)', False, "('MANUAL')", check=IN('MANUAL', *opt('O5', 'INSTRUMENT', 'OCR'), 'IMPORT')),
    C('run_status', 'varchar(10)', False, "('PENDING')", check=IN('PENDING', 'SUBMIT', 'RECHECK', 'COMPLETED')),
    C('remark', 'nvarchar(500)'), C('legacy_id', 'uniqueidentifier'), C('legacy_table', 'varchar(60)')],
  ux=[('test_run', ['test_id', 'run_no'], None)]),
T('lab', 'test_measurement', 'Raw values of a run (replaces the 227 per-test lab tables and packing inspection detail)',
  ('natural', ['test_run_id', 'test_parameter_id', 'replicate_no']), [
    C('test_run_id', 'bigint', False, fk='lab.t_lab_test_run'),
    C('test_parameter_id', 'int', False, fk='lab.t_lab_test_parameter'),
    C('replicate_no', 'smallint', False, '((1))', desc='Replicate / box number'),
    C('value_number', 'decimal(18,6)'), C('value_text', 'nvarchar(200)')],
  audit=None, compress=True),
T('lab', 'special_request', 'Special test request header (t_st_request_header)',
  ('seq', 'special_request_id', 'bigint'), [
    C('request_number', 'nvarchar(30)', False),
    C('applicant_user_id', 'nvarchar(40)'), C('applicant_name', 'nvarchar(200)'),
    C('factory', 'nvarchar(100)'), C('contact_json', 'nvarchar(1000)'),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step'),
    C('request_status', 'varchar(15)', False, "('DRAFT')", check=IN('DRAFT', 'SUBMITTED', 'LAB ANALYZE', 'WAITING APPROVE', 'FINISH', 'CANCELLED')),
    C('remark', 'nvarchar(500)'), C('legacy_id', 'uniqueidentifier')],
  ux=[('number', ['request_number'], None)]),
T('lab', 'special_request_item', 'Special test samples / methods (t_st_request_detail, _objective, _information, _sample_item, _method)',
  ('seq', 'special_request_item_id', 'bigint'), [
    C('special_request_id', 'bigint', False, fk='lab.t_lab_special_request'),
    C('item_id', 'int', fk='mst.t_mst_item'), C('sample_desc', 'nvarchar(500)'),
    C('objective_code', 'varchar(50)', desc='combobox ST_OBJECTIVE'),
    C('test_method_id', 'int', fk='lab.t_lab_test_method'), C('qty', 'decimal(18,4)'),
    C('legacy_id', 'uniqueidentifier')], ix=[('request', ['special_request_id'], None, None)]),

# ============================================================ WORKFLOW (wf)
T('wf', 'workflow', 'Workflow definition per entity and stage',
  ('identity', 'workflow_id', 'smallint'), [
    C('workflow_code', 'varchar(50)', False), C('entity_type', 'varchar(30)', False),
    C('workflow_name', 'nvarchar(200)', False), C('is_active', 'bit', False, '((1))')],
  ux=[('code', ['workflow_code'], None)]),
T('wf', 'workflow_step', 'Ordered steps; permission = sec menu (menu_id) of the screen that performs the step',
  ('identity', 'step_id', 'int'), [
    C('workflow_id', 'smallint', False, fk='wf.t_wf_workflow'),
    C('step_seq', 'tinyint', False), C('step_code', 'varchar(30)', False),
    C('step_name', 'nvarchar(100)', False),
    C('menu_id', 'int', desc='sec.t_com_menu.menu_id - user group needs is_edit_view on this menu to act (NULL for system / final steps)'),
    C('is_system', 'bit', False, '((0))', desc='Moved by the system (roll-up, auto rule); no user acts on it, so no menu'),
    C('is_final', 'bit', False, '((0))', desc='Terminal step: no outgoing transition')],
  ux=[('workflow_seq', ['workflow_id', 'step_seq'], None), ('workflow_code', ['workflow_id', 'step_code'], None)]),
T('wf', 'transition', 'Allowed actions = state machine (from step + action -> to step)',
  ('identity', 'transition_id', 'int'), [
    C('workflow_id', 'smallint', False, fk='wf.t_wf_workflow'),
    C('from_step_id', 'int', fk=('wf.t_wf_workflow_step', 'from'), desc='NULL = entry action that creates the entity at to_step_id'),
    C('action_code', 'varchar(20)', False, desc='combobox WF_ACTION: CREATE / SUBMIT / PASS / NOT_PASS / RECHECK / DELETE / APPROVE / QUARANTINE ...'),
    C('to_step_id', 'int', False, fk=('wf.t_wf_workflow_step', 'to'), desc='Step after the action (a final step ends the workflow)'),
    C('guard_code', 'varchar(50)', desc='Named rule in the API (combobox WF_GUARD), e.g. REMARK_REQUIRED, DIFFERENT_USER_PREV_STEP'),
    C('requires_esign', 'bit', False, '((0))')],
  ux=[('action', ['workflow_id', 'from_step_id', 'action_code'], None)]),
T('wf', 'step_condition', 'Routing conditions (t_nc_approval_route_level_condition, t_nc_condition)',
  ('identity', 'step_condition_id', 'int'), [
    C('step_id', 'int', False, fk=('wf.t_wf_workflow_step', 'step')),
    C('condition_code', 'varchar(50)', False), C('condition_value', 'nvarchar(200)'),
    C('next_step_id', 'int', fk=('wf.t_wf_workflow_step', 'next'))]),
T('wf', 'approval_task', 'Pending work for named approvers (NC route levels, building judgement)',
  ('seq', 'approval_task_id', 'bigint'), [
    C('entity_type', 'varchar(30)', False), C('entity_id', 'bigint', False),
    C('step_id', 'int', False, fk='wf.t_wf_workflow_step'),
    C('assignee_user_id', 'nvarchar(40)'), C('assignee_user_group_id', 'int', desc='sec.t_com_user_group'),
    C('task_status', 'varchar(10)', False, "('PENDING')", check=IN('PENDING', 'DONE', 'CANCELLED')),
    C('due_date', 'datetime')],
  ix=[('inbox_user', ['assignee_user_id'], ['entity_type', 'entity_id', 'step_id'], "task_status = 'PENDING'"),
      ('inbox_group', ['assignee_user_group_id'], ['entity_type', 'entity_id', 'step_id'], "task_status = 'PENDING'"),
      ('entity', ['entity_type', 'entity_id'], None, None)]),
T('wf', 'action_log', 'Immutable business audit trail (13 legacy log tables + step column groups)',
  ('seq', 'action_log_id', 'bigint'), [
    C('action_date', 'datetime2(3)', False, '(sysdatetime())'),
    C('entity_type', 'varchar(30)', False), C('entity_id', 'bigint', False),
    C('root_receipt_id', 'bigint', desc='Lot key: whole lot history in one seek'),
    C('step_id', 'int', fk='wf.t_wf_workflow_step', desc='Step the action was taken at (NULL for an entry action)'),
    C('to_step_id', 'int', fk='wf.t_wf_workflow_step', desc='Step after the action (as executed, independent of later definition changes)'),
    C('action_code', 'varchar(20)', False), C('action_result', 'varchar(20)'),
    C('result_value', 'nvarchar(100)'), C('remark', 'nvarchar(500)'),
    C('action_by', 'nvarchar(40)', False), C('esign_attachment_id', 'bigint', fk='mst.t_com_attachment')],
  audit=None, compress=True,
  ix=[('entity', ['entity_type', 'entity_id', 'action_date'], None, None),
      ('user', ['action_by', 'action_date'], None, None),
      ('lot', ['root_receipt_id', 'action_date'], None, 'root_receipt_id IS NOT NULL')]),

# ============================================================ COA (coa)
T('coa', 'template', 'Customer COA template = one print format (legacy coa_format Format 1..8 of t_lims_coa_mapping_item); the item default is mst.t_mst_item_qc_profile.coa_format_code',
  ('identity', 'template_id', 'int'), [
    C('template_code', 'varchar(50)', False), C('template_name', 'nvarchar(200)', False),
    C('customer_id', 'int', fk='mst.t_mst_partner'),
    C('report_code', 'varchar(50)', desc='report of the print service that renders this format (legacy Format 1..8 -> RDL)'),
    C('is_active', 'bit', False, '((1))')],
  ux=[('code', ['template_code'], None)]),
T('coa', 'template_item', 'Lines of a COA template: PRODUCT = item may use the format, with its display name (t_lims_coa_mapping_item); EXTRA = additional printed line (t_lims_manage_coa_additional + _additional_master)',
  ('identity', 'template_item_id', 'int'), [
    C('template_id', 'int', False, fk='coa.t_coa_template'),
    C('line_type', 'varchar(10)', False, "('EXTRA')", check=IN('PRODUCT', 'EXTRA')),
    C('item_id', 'int', fk='mst.t_mst_item', desc='EXTRA: NULL = every item of the format'),
    C('test_method_id', 'int', fk='lab.t_lab_test_method', desc='EXTRA: label from the method COA name when line_label is empty'),
    C('line_label', 'nvarchar(200)', desc='PRODUCT: product name printed on the COA; EXTRA: line label'),
    C('spec_text', 'nvarchar(200)'), C('unit_text', 'nvarchar(50)'),
    C('line_value', 'nvarchar(200)', desc='EXTRA: default result (legacy t_lims_coa_additional_master.result)'),
    C('sort_order', 'smallint', False, '((0))', desc='EXTRA: position among the spec lines (same scale as t_lab_spec.coa_sequence)')],
  checks=[('line_type_shape', "(line_type = 'PRODUCT' AND item_id IS NOT NULL AND test_method_id IS NULL) "
                              "OR (line_type = 'EXTRA' AND (line_label IS NOT NULL OR test_method_id IS NOT NULL))")],
  ux=[('product', ['template_id', 'item_id'], "line_type = 'PRODUCT'")],
  ix=[('template_item', ['template_id', 'item_id'], None, None)]),
T('coa', 'certificate', 'Issued customer COA (t_lims_coa); header and lines are immutable once APPROVED (triggers)',
  ('seq', 'certificate_id', 'bigint'), [
    C('certificate_number', 'nvarchar(30)', False),
    C('receipt_id', 'bigint', False, fk='lab.t_lab_receipt'), C('template_id', 'int', fk='coa.t_coa_template'),
    C('issue_date', 'date', False), C('invoice_no', 'nvarchar(50)'), C('packing_size', 'nvarchar(50)'),
    C('qty', 'decimal(18,4)'), C('uom_id', 'smallint', fk='mst.t_mst_uom'),
    C('product_name', 'nvarchar(200)', desc='printed product name, set by the build (template PRODUCT line or item name)'),
    C('mfg_date', 'date', desc='printed packing date: the lot mfg date unless changed (legacy manual_packing_date)'),
    C('expiry_date', 'date', desc='printed expiry date: the lot expiry date unless changed (legacy manual_expiry_date)'),
    C('certificate_status', 'varchar(10)', False, "('DRAFT')", check=IN('DRAFT', 'REVIEW', 'APPROVED', 'RECHECK', 'CANCELLED')),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step'), C('remark', 'nvarchar(500)'), C('legacy_id', 'uniqueidentifier')],
  ux=[('number', ['certificate_number'], None)],
  ix=[('receipt', ['receipt_id'], None, None),
      ('queue', ['current_step_id', 'issue_date', 'certificate_id'], None, "certificate_status IN ('DRAFT', 'RECHECK', 'REVIEW')")]),
T('coa', 'certificate_line', 'Printed lines of an issued COA (t_lims_coa_additional_list + the lot results of usp_lims_get_coa_list): TEST = closed test of the lot, REFER = closed test of an earlier lot (1/5L, 1/10L, 1/30L), EXTRA = template line',
  ('natural', ['certificate_id', 'line_no']), [
    C('certificate_id', 'bigint', False, fk='coa.t_coa_certificate'), C('line_no', 'smallint', False),
    C('line_source', 'varchar(10)', False, check=IN('TEST', 'REFER', 'EXTRA')),
    C('test_id', 'bigint', fk='lab.t_lab_test'), C('test_method_id', 'int', fk='lab.t_lab_test_method'),
    C('line_label', 'nvarchar(200)', False),
    C('spec_text', 'nvarchar(200)'), C('unit_text', 'nvarchar(50)'), C('result_text', 'nvarchar(200)')], audit=None,
  checks=[('source_test', "(line_source = 'EXTRA' AND test_id IS NULL) OR (line_source <> 'EXTRA')")]),

# ============================================================ NC (nc)
T('nc', 'document', 'Non-conformance document (t_nc_document)',
  ('seq', 'document_id', 'bigint'), [
    C('document_number', 'nvarchar(30)', False), C('issue_date', 'datetime', False),
    C('product_class', 'varchar(20)', False, check=IN('RAW_MATERIAL', 'PACKING_MATERIAL', 'FINISHED_PRODUCT', 'RETURNED_PRODUCT', 'CO_PRODUCT', 'OTHER')),
    C('trouble_code', 'varchar(50)', desc='combobox NC_TROUBLE'),
    C('request_division', 'nvarchar(100)'), C('request_position', 'nvarchar(100)'),
    C('document_status', 'varchar(15)', False, "('DRAFT')", check=IN('DRAFT', 'IN PROGRESS', 'COMPLETED', 'REJECTED', 'EXPIRED')),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step'),
    C('last_action_date', 'datetime'), C('legacy_id', 'uniqueidentifier')],
  ux=[('number', ['document_number'], None)]),
T('nc', 'document_item', 'NC item / lot (t_nc_document_item)',
  ('seq', 'document_item_id', 'bigint'), [
    C('document_id', 'bigint', False, fk='nc.t_nc_document'), C('receipt_id', 'bigint', fk='lab.t_lab_receipt'),
    C('item_id', 'int', fk='mst.t_mst_item'), C('item_description', 'nvarchar(500)'),
    C('lot_number', 'nvarchar(50)'), C('issue_qty', 'decimal(18,4)'), C('uom_id', 'smallint', fk='mst.t_mst_uom'),
    C('partner_id', 'int', fk='mst.t_mst_partner'),
    C('receiving_date', 'date'), C('production_date', 'date'), C('packing_date', 'date'), C('mfg_date', 'date'),
    C('keeping_place', 'nvarchar(200)'), C('reference_no', 'nvarchar(50)'), C('detail', 'nvarchar(max)'),
    C('concession_qty', 'decimal(18,4)'), C('concession_option', 'varchar(20)', desc='combobox NC_CONCESSION (legacy opt1..opt4)'),
    C('is_complete', 'bit', False, '((0))'), C('legacy_id', 'uniqueidentifier')],
  ix=[('document', ['document_id'], None, None)]),
T('nc', 'item_disposition', 'Consideration / judgement by factory, technical, business unit and building (legacy column groups)',
  ('seq', 'item_disposition_id', 'bigint'), [
    C('document_item_id', 'bigint', False, fk='nc.t_nc_document_item'),
    C('disposition_type', 'varchar(10)', False, check=IN('FACTORY', 'TECHNICAL', 'BUSINESS', 'INTERNAL')),
    C('location_id', 'int', fk='mst.t_mst_location'), C('assign_user_id', 'nvarchar(40)'),
    C('assign_department', 'nvarchar(100)'), C('assign_division', 'nvarchar(100)'),
    C('judgement_code', 'varchar(50)', desc='combobox NC_JUDGEMENT'), C('remark', 'nvarchar(1000)'),
    C('is_approved', 'bit')], ix=[('item', ['document_item_id'], None, None)]),
T('nc', 'email_template', 'NC notification templates (t_nc_email_template, t_nc_template_format); sending uses sec.t_com_email_sending_repository',
  ('identity', 'email_template_id', 'int'), [
    C('template_code', 'varchar(50)', False), C('email_subject', 'nvarchar(500)', False), C('email_body_html', 'nvarchar(max)', False)],
  ux=[('code', ['template_code'], None)]),

# ============================================================ IQC (iqc)
T('iqc', 'check_run', 'Instrument / standard / media check (20 legacy t_iqc_* tables)',
  ('seq', 'check_run_id', 'bigint'), [
    C('test_method_id', 'int', False, fk='lab.t_lab_test_method'), C('equipment_id', 'int', fk='mst.t_mst_equipment'),
    C('run_date', 'date', False), C('reagent_lot', 'nvarchar(50)'), C('acceptance_text', 'nvarchar(200)'),
    C('judgement', 'varchar(10)', check=IN('PASS', 'NOT PASS')),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step'), C('test_by', 'nvarchar(40)'),
    C('remark', 'nvarchar(500)'), C('legacy_id', 'uniqueidentifier'), C('legacy_table', 'varchar(60)')],
  ix=[('method_date', ['test_method_id', 'run_date'], None, None)]),
T('iqc', 'check_measurement', 'Raw values of an IQC check',
  ('natural', ['check_run_id', 'test_parameter_id', 'replicate_no']), [
    C('check_run_id', 'bigint', False, fk='iqc.t_iqc_check_run'),
    C('test_parameter_id', 'int', False, fk='lab.t_lab_test_parameter'),
    C('replicate_no', 'smallint', False, '((1))'), C('value_number', 'decimal(18,6)'), C('value_text', 'nvarchar(200)')],
  audit=None),
T('iqc', 'acceptance_standard', 'Acceptance limits per IQC method (t_iqc_acceptance_standard)',
  ('identity', 'acceptance_standard_id', 'int'), [
    C('test_method_id', 'int', False, fk='lab.t_lab_test_method'),
    C('limit_min', 'decimal(18,6)'), C('limit_max', 'decimal(18,6)'), C('limit_text', 'nvarchar(200)'),
    C('effective_from', 'date', False), C('effective_to', 'date')]),

# ============================================================ INVENTORY reserve sample (inv)
T('inv', 'reserve_sample', 'Retained sample stock (t_inv_reserve_sample, t_inv_reserve_pack)',
  ('seq', 'reserve_sample_id', 'bigint'), [
    C('receipt_id', 'bigint', False, fk='lab.t_lab_receipt'), C('location_id', 'int', fk='mst.t_mst_location'),
    C('qty', 'decimal(18,4)', False), C('uom_id', 'smallint', fk='mst.t_mst_uom'), C('pack_count', 'int'),
    C('keep_until', 'date'),
    C('sample_status', 'varchar(10)', False, "('IN STOCK')", check=IN('IN STOCK', 'ISSUED', 'DISPOSED')),
    C('legacy_id', 'uniqueidentifier')], ix=[('receipt', ['receipt_id'], None, None)]),
T('inv', 'request', 'Issue / disposal request (t_inv_issue_request, t_inv_disposal_request)',
  ('seq', 'request_id', 'bigint'), [
    C('request_number', 'nvarchar(30)', False), C('request_type', 'varchar(10)', False, check=IN('ISSUE', 'DISPOSAL')),
    C('request_status', 'varchar(10)', False, "('DRAFT')", check=IN('DRAFT', 'SUBMITTED', 'APPROVED', 'REJECTED', 'COMPLETED')),
    C('current_step_id', 'int', fk='wf.t_wf_workflow_step')], ux=[('number', ['request_number'], None)]),
T('inv', 'request_item', 'Request lines',
  ('natural', ['request_id', 'line_no']), [
    C('request_id', 'bigint', False, fk='inv.t_inv_request'), C('line_no', 'smallint', False),
    C('reserve_sample_id', 'bigint', False, fk='inv.t_inv_reserve_sample'), C('qty', 'decimal(18,4)', False)],
  audit=CREATE_ONLY),
T('inv', 'transaction', 'Reserve sample movements (t_inv_transaction, t_inv_label_print_log). Name as inv.t_inv_transaction in WCS',
  ('seq', 'transaction_id', 'bigint'), [
    C('reserve_sample_id', 'bigint', False, fk='inv.t_inv_reserve_sample'),
    C('movement_type', 'varchar(10)', False, check=IN('IN', 'OUT', 'ADJUST', 'DISPOSE', 'PRINT')),
    C('qty', 'decimal(18,4)', False), C('request_id', 'bigint', fk='inv.t_inv_request')],
  audit=CREATE_ONLY, ix=[('sample_date', ['reserve_sample_id', 'create_date'], None, None)]),

# ============================================================ INTEGRATION (intg)
T('intg', 'instrument_reading', 'Raw instrument readings (LabX CSV, balance, ...). Mapped to lab.t_lab_test_run (11 t_host_lims_* tables)',
  ('seq', 'instrument_reading_id', 'bigint'), [
    C('instrument_type', 'varchar(30)', False), C('equipment_id', 'int', fk='mst.t_mst_equipment'),
    C('barcode', 'nvarchar(100)'), C('read_date', 'datetime2(0)', False),
    C('file_name', 'nvarchar(260)'), C('file_sha256', 'binary(32)'),
    C('payload_json', 'nvarchar(max)', False, check='ISJSON([payload_json]) = 1'),
    C('test_run_id', 'bigint', fk='lab.t_lab_test_run'),
    C('reading_status', 'varchar(10)', False, "('NEW')", check=IN('NEW', 'MAPPED', 'ERROR', 'IGNORED')),
    C('error_message', 'nvarchar(1000)')],
  audit=CREATE_ONLY,
  ix=[('pending', ['instrument_type', 'read_date'], None, "reading_status = 'NEW'"), ('barcode', ['barcode'], None, None)]),
T('intg', 'message_log', 'Interface message log (t_interface_process_log_execute, OCR log, WMS export tables)',
  ('seq', 'message_log_id', 'bigint'), [
    C('channel', 'varchar(30)', False), C('direction', 'varchar(3)', False, check=IN('IN', 'OUT')),
    C('business_key', 'nvarchar(100)'), C('payload_json', 'nvarchar(max)'),
    C('message_status', 'varchar(10)', False, check=IN('NEW', 'SUCCESS', 'ERROR')),
    C('error_message', 'nvarchar(2000)'), C('processed_date', 'datetime')],
  audit=CREATE_ONLY, compress=True,
  ix=[('pending', ['channel', 'create_date'], None, "message_status IN ('NEW', 'ERROR')"), ('key', ['channel', 'business_key'], None, None)]),
T('intg', 'inbox', 'Idempotent inbound messages (e.g. WMS receipt lines imported once)',
  ('natural', ['channel', 'external_id']), [
    C('channel', 'varchar(30)', False), C('external_id', 'varchar(100)', False),
    C('receipt_id', 'bigint', fk='lab.t_lab_receipt')], audit=CREATE_ONLY),
T('intg', 'outbox', 'Transactional outbox to WMS and other systems (t_lims_interface_fg_to_wms)',
  ('seq', 'outbox_id', 'bigint'), [
    C('event_type', 'varchar(50)', False, desc='combobox OUTBOX_EVENT: LOT_RELEASED / LOT_QUARANTINED / FG_TO_WMS ...'),
    C('aggregate_id', 'bigint', False),
    C('idempotency_key', 'varchar(100)', False, desc='One row per business fact, e.g. FG_TO_WMS:{receipt_id}:{decision action_log_id}; also sent to the receiver'),
    C('payload_json', 'nvarchar(max)', False),
    C('outbox_status', 'varchar(10)', False, "('NEW')", check=IN('NEW', 'SENT', 'ERROR', 'DEAD')),
    C('attempts', 'tinyint', False, '((0))'), C('next_attempt_date', 'datetime', False, '(getdate())'),
    C('last_error', 'nvarchar(2000)'), C('sent_date', 'datetime')],
  audit=CREATE_ONLY, ux=[('idempotency', ['idempotency_key'], None)],
  ix=[('due', ['next_attempt_date'], ['event_type', 'aggregate_id'], "outbox_status IN ('NEW', 'ERROR')")]),
T('intg', 'ocr_result', 'OCR result of a supplier COA (t_interface_lims_ocr_result)',
  ('seq', 'ocr_result_id', 'bigint'), [
    C('attachment_id', 'bigint', fk='mst.t_com_attachment'), C('receipt_id', 'bigint', fk='lab.t_lab_receipt'),
    C('lot_number', 'nvarchar(50)'), C('tracking_status', 'varchar(20)', False), C('raw_json', 'nvarchar(max)')],
  audit=CREATE_ONLY),
T('intg', 'ocr_result_item', 'OCR fields (t_interface_lims_ocr_result_item)',
  ('natural', ['ocr_result_id', 'line_no']), [
    C('ocr_result_id', 'bigint', False, fk='intg.t_intg_ocr_result'), C('line_no', 'smallint', False),
    C('field_name', 'nvarchar(200)', False), C('field_value', 'nvarchar(500)'), C('confidence', 'decimal(5,2)')],
  audit=None),

# ============================================================ REPORT (rpt)
T('rpt', 'daily_lab_summary', 'Pre-aggregated daily facts for dashboards (refreshed by background job)',
  ('natural', ['summary_date', 'stage_code', 'location_id', 'test_method_id']), [
    C('summary_date', 'date', False), C('stage_code', 'varchar(10)', False),
    C('location_id', 'int', False), C('test_method_id', 'int', False),
    C('tests_created', 'int', False), C('tests_completed', 'int', False), C('tests_failed', 'int', False),
    C('avg_tat_minutes', 'int', desc='QC Center scan -> supervisor approve')],
  audit=None, compress=True),
]

# ------------------------------------------------------------------ module selection
# Tables owned by an optional module; every other table is CORE and always generated.
TABLE_MODULE = {
    'lab.t_lab_special_request': 'O1', 'lab.t_lab_special_request_item': 'O1',
    'wf.t_wf_step_condition': 'O2', 'wf.t_wf_approval_task': 'O2',       # only NC routes to named approvers
    'nc.t_nc_document': 'O2', 'nc.t_nc_document_item': 'O2', 'nc.t_nc_item_disposition': 'O2',
    'nc.t_nc_email_template': 'O2',
    'iqc.t_iqc_check_run': 'O3', 'iqc.t_iqc_check_measurement': 'O3', 'iqc.t_iqc_acceptance_standard': 'O3',
    'inv.t_inv_reserve_sample': 'O4', 'inv.t_inv_request': 'O4', 'inv.t_inv_request_item': 'O4',
    'inv.t_inv_transaction': 'O4',
    'intg.t_intg_instrument_reading': 'O5', 'intg.t_intg_ocr_result': 'O5', 'intg.t_intg_ocr_result_item': 'O5',
}
def full(t): return f"{t['schema']}.{t['name']}"
_names = {full(t) for t in TABLES}
assert TABLE_MODULE.keys() <= _names, f"TABLE_MODULE lists unknown tables: {TABLE_MODULE.keys() - _names}"
TABLES = [t for t in TABLES if TABLE_MODULE.get(full(t), 'CORE') in MODS | {'CORE'}]

# ------------------------------------------------------------------ helpers
BY = {full(t): t for t in TABLES}
for t in TABLES:                       # a generated table must never reference a table that was left out
    for c in t['cols']:
        ref = c['fk'] if isinstance(c['fk'], str) else (c['fk'][0] if c['fk'] else None)
        if ref and ref not in BY:
            sys.exit(f"{full(t)}.{c['name']} references {ref} ({TABLE_MODULE.get(ref, 'CORE')}), which is not generated - "
                     f"add --with {TABLE_MODULE.get(ref, '?')}")
MODULE_TEXT = 'CORE' + ''.join(f' + {m} {OPTIONAL_MODULES[m]}' for m in sorted(MODS))

def audit_cols(kind):
    if kind == AUDIT:
        return [C('create_by', 'nvarchar(40)', False, desc='User ID of the person that created the record'),
                C('create_date', 'datetime', False, '(getdate())', desc='Created date/time (server)'),
                C('update_by', 'nvarchar(40)', desc='User ID of the last modifier'),
                C('update_date', 'datetime', desc='Last modified date/time'),
                C('rowversion', 'rowversion', False, desc='Concurrency token (API ETag)')]
    if kind == CREATE_ONLY:
        return [C('create_by', 'nvarchar(40)', False), C('create_date', 'datetime', False, '(getdate())')]
    return []

def pk_cols(t):
    k = t['pk']
    if k[0] in ('seq', 'identity'):
        return [k[1]]
    return k[1]

def all_cols(t):
    cols = []
    k = t['pk']
    if k[0] == 'seq':
        cols.append(C(k[1], k[2], False, f"(NEXT VALUE FOR [{t['schema']}].[seq_{t['entity']}_id])", desc='Primary key'))
    elif k[0] == 'identity':
        cols.append(C(k[1], k[2] + ' IDENTITY(1,1)', False, desc='Primary key'))
    cols += t['cols'] + audit_cols(t['audit'])
    return cols

def q(s): return s.replace("'", "''")

out = []
w = out.append
w("""/* =====================================================================================
   LIMS V2 - database create script (generated by doc/new_version/tools/gen_lims_v2_ddl.py)
   -------------------------------------------------------------------------------------
   Target   : a NEW, EMPTY database. DO NOT run against LIMS_NK, LIMS_NK_Security or WCS.
   Modules  : @@MODULES@@ (optional modules are added later as migrations - see LIMS_V2_Implementation_Plan.md)
   Naming   : follows WCS (10.10.60.44, BS-Platform) - see LIMS_V2_Naming_Convention.md
   Security : schema [sec] is a structural copy of WCS.sec (20 tables, 3 views, 21 SPs, 2 functions,
              8 sequences) so BS-API-Secure (Authentication / TokenManagement / ApiGateway) works unchanged.
              No user, token or password data is copied.
   Run with : sqlcmd -S <server> -E -b -i LIMS_V2_Database_Create.sql -v DatabaseName="LIMS2"
              (DatabaseName is required; there is no default so a wrong target is never assumed)
   ===================================================================================== */
:on error exit
SET NOCOUNT ON;
GO
IF DB_ID(N'$(DatabaseName)') IS NOT NULL
BEGIN
    RAISERROR(N'Database $(DatabaseName) already exists - script stopped (it only creates new databases).', 16, 1);
END
GO
CREATE DATABASE [$(DatabaseName)] COLLATE Thai_CI_AS;
GO
ALTER DATABASE [$(DatabaseName)] SET RECOVERY FULL;
ALTER DATABASE [$(DatabaseName)] SET READ_COMMITTED_SNAPSHOT ON WITH ROLLBACK IMMEDIATE;
ALTER DATABASE [$(DatabaseName)] SET QUERY_STORE = ON;
ALTER DATABASE [$(DatabaseName)] SET AUTO_UPDATE_STATISTICS_ASYNC ON;
ALTER DATABASE [$(DatabaseName)] SET PAGE_VERIFY CHECKSUM;
GO
USE [$(DatabaseName)];
GO
DECLARE @lvl int = CAST(PARSENAME(CAST(SERVERPROPERTY('ProductVersion') AS varchar(20)), 4) AS int) * 10;
IF @lvl > 160 SET @lvl = 160;
DECLARE @sql nvarchar(200) = N'ALTER DATABASE CURRENT SET COMPATIBILITY_LEVEL = ' + CAST(@lvl AS nvarchar(5));
EXEC (@sql);
GO
""".replace('@@MODULES@@', MODULE_TEXT))

# ---- sec (verbatim structure from WCS, sequences reset to 1)
sec = open(SEC_SQL, encoding='utf-8').read()
sec = re.sub(r'START WITH \d+', 'START WITH 1', sec)
w('/* ##################################################################################### */')
w('/* ##### [sec] - copied from WCS.sec (structure only)                                 ##### */')
w('/* ##################################################################################### */')
w(sec)
w('')

# ---- LIMS schemas and sequences
schemas = []
for t in TABLES:
    if t['schema'] not in schemas:
        schemas.append(t['schema'])
w('/* ##################################################################################### */')
w('/* ##### LIMS module schemas                                                         ##### */')
w('/* ##################################################################################### */')
for s in schemas:
    w(f'CREATE SCHEMA [{s}];\nGO')
for t in TABLES:
    if t['pk'][0] == 'seq':
        w(f"CREATE SEQUENCE [{t['schema']}].[seq_{t['entity']}_id] AS {t['pk'][2]} START WITH 1 INCREMENT BY 1 CACHE 50;\nGO")

# ---- tables (without FKs)
fk_stmts = []
md = []
for t in TABLES:
    tn = t['name']
    cols = all_cols(t)
    w(f"/* ---------- {full(t)} : {t['desc']} */")
    lines = []
    for c in cols:
        typ = c['typ']
        if typ.startswith('AS '):   # computed column
            lines.append(f"    [{c['name']}] {typ}")
        else:
            lines.append(f"    [{c['name']}] {typ} {'NULL' if c['null'] else 'NOT NULL'}")
    if t['temporal']:
        lines.append("    [valid_from] datetime2(3) GENERATED ALWAYS AS ROW START HIDDEN NOT NULL")
        lines.append("    [valid_to] datetime2(3) GENERATED ALWAYS AS ROW END HIDDEN NOT NULL")
        lines.append("    PERIOD FOR SYSTEM_TIME ([valid_from], [valid_to])")
    pkc = ', '.join(f'[{c}]' for c in pk_cols(t))
    comp = ' WITH (DATA_COMPRESSION = PAGE)' if t['compress'] else ''
    lines.append(f"    CONSTRAINT [PK_{tn}] PRIMARY KEY CLUSTERED ({pkc}){comp}")
    w(f"CREATE TABLE [{t['schema']}].[{tn}] (\n" + ',\n'.join(lines) + '\n);\nGO')
    for c in cols:
        if c['default']:
            w(f"ALTER TABLE [{t['schema']}].[{tn}] ADD CONSTRAINT [DF_{tn}_{c['name']}] DEFAULT {c['default']} FOR [{c['name']}];")
        if c['check']:
            w(f"ALTER TABLE [{t['schema']}].[{tn}] ADD CONSTRAINT [CK_{tn}_{c['name']}] CHECK ([{c['name']}] {c['check']});"
              if not c['check'].startswith('ISJSON') else
              f"ALTER TABLE [{t['schema']}].[{tn}] ADD CONSTRAINT [CK_{tn}_{c['name']}] CHECK ({c['check']});")
        if c['fk']:
            ref, suffix = (c['fk'], None) if isinstance(c['fk'], str) else c['fk']
            rt = BY[ref]
            rpk = pk_cols(rt)[0]
            same_ref = sum(1 for x in cols if x['fk'] and (x['fk'] if isinstance(x['fk'], str) else x['fk'][0]) == ref)
            if same_ref > 1 and not suffix:
                suffix = c['name'].removesuffix('_id')        # FK_<table>_<ref>_<column> when a table refers twice
            name = f"FK_{tn}_{rt['name']}" + (f"_{suffix}" if suffix else '')
            fk_stmts.append(f"ALTER TABLE [{t['schema']}].[{tn}] ADD CONSTRAINT [{name}] FOREIGN KEY ([{c['name']}]) REFERENCES [{rt['schema']}].[{rt['name']}] ([{rpk}]);")
    for (cn, expr) in t['checks']:
        w(f"ALTER TABLE [{t['schema']}].[{tn}] ADD CONSTRAINT [CK_{tn}_{cn}] CHECK ({expr});")
    for (p, kc, filt) in t['ux']:
        f_ = f' WHERE {filt}' if filt else ''
        w(f"CREATE UNIQUE NONCLUSTERED INDEX [UX_{tn}_{p}] ON [{t['schema']}].[{tn}] ({', '.join('['+k+']' for k in kc)}){f_};")
    for (p, kc, inc, filt) in t['ix']:
        i_ = f" INCLUDE ({', '.join('['+k+']' for k in inc)})" if inc else ''
        f_ = f' WHERE {filt}' if filt else ''
        comp = ' WITH (DATA_COMPRESSION = PAGE)' if t['compress'] else ''
        w(f"CREATE NONCLUSTERED INDEX [IX_{tn}_{p}] ON [{t['schema']}].[{tn}] ({', '.join('['+k+']' for k in kc)}){i_}{f_}{comp};")
    if t['temporal']:   # SQL Server creates the history table; its clustered index is renamed to the convention
        hn = f"{tn}_history"
        w(f"ALTER TABLE [{t['schema']}].[{tn}] SET (SYSTEM_VERSIONING = ON (HISTORY_TABLE = [{t['schema']}].[{hn}], DATA_CONSISTENCY_CHECK = ON));")
        w(f"EXEC sp_rename N'{t['schema']}.{hn}.ix_{hn}', N'IX_{hn}_period', N'INDEX';")
        w(f"EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'History of {t['schema']}.{tn} (system-versioned, read-only)', @level0type=N'SCHEMA', @level0name=N'{t['schema']}', @level1type=N'TABLE', @level1name=N'{hn}';")
    w(f"EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'{q(t['desc'])}', @level0type=N'SCHEMA', @level0name=N'{t['schema']}', @level1type=N'TABLE', @level1name=N'{tn}';")
    for c in cols:
        if c['desc']:
            w(f"EXEC sys.sp_addextendedproperty @name=N'MS_Description', @value=N'{q(c['desc'])}', @level0type=N'SCHEMA', @level0name=N'{t['schema']}', @level1type=N'TABLE', @level1name=N'{tn}', @level2type=N'COLUMN', @level2name=N'{c['name']}';")
    w('GO\n')
    # dictionary
    md.append(f"### `{full(t)}`\n\n{t['desc']}\n")
    md.append('| Column | Type | Null | Default / Check / FK | Description |\n|---|---|:-:|---|---|')
    for c in cols:
        extra = []
        if c['default']: extra.append('DF ' + c['default'])
        if c['check']: extra.append('CK ' + c['check'])
        if c['fk']:
            ref = c['fk'] if isinstance(c['fk'], str) else c['fk'][0]
            extra.append('FK → `' + ref + '`')
        if c['name'] in pk_cols(t): extra.insert(0, 'PK')
        md.append(f"| {c['name']} | {c['typ']} | {'Y' if c['null'] else 'N'} | {'; '.join(extra).replace('|', '/')} | {(c['desc'] or '').replace('|', '/')} |")
    for (cn, expr) in t['checks']:
        md.append(f"\nCheck `CK_{tn}_{cn}`: `{expr}`")
    if t['temporal']:
        md.append("| valid_from | datetime2(3) | N | GENERATED ALWAYS AS ROW START HIDDEN | System-versioning period start |")
        md.append("| valid_to | datetime2(3) | N | GENERATED ALWAYS AS ROW END HIDDEN | System-versioning period end |")
        md.append(f"\nSystem-versioned: history in `{t['schema']}.{tn}_history` (query with `FOR SYSTEM_TIME`).")
    idx = [f"UX_{tn}_{p} ({', '.join(kc)})" + (f" WHERE {f}" if f else '') for p, kc, f in t['ux']]
    idx += [f"IX_{tn}_{p} ({', '.join(kc)})" + (f" INCLUDE ({', '.join(inc)})" if inc else '') + (f" WHERE {f}" if f else '') for p, kc, inc, f in t['ix']]
    if idx:
        md.append('\nIndexes: ' + ' · '.join(f'`{i}`' for i in idx))
    md.append('')

w('/* ##################################################################################### */')
w('/* ##### Foreign keys                                                                ##### */')
w('/* ##################################################################################### */')
for s in fk_stmts:
    w(s)
w('GO')
w("""/* ##### Reporting compatibility view (example): legacy shape of t_lims_lab_microbio_tpc rebuilt
   from measurement rows, so existing RDL reports can be repointed. One view per lab form. */
CREATE VIEW [lab].[v_lab_form_mic_tpc] AS
SELECT  r.test_run_id, t.test_id, t.sample_id, rc.lot_number, i.item_number, i.item_name,
        r.test_by, r.test_date, r.run_status,
        MAX(CASE WHEN p.parameter_code = 'colony_count_1'   THEN m.value_number END) AS tpc_colony_count_1,
        MAX(CASE WHEN p.parameter_code = 'colony_count_2'   THEN m.value_number END) AS tpc_colony_count_2,
        MAX(CASE WHEN p.parameter_code = 'dilution'         THEN m.value_number END) AS tpc_dilution,
        MAX(CASE WHEN p.parameter_code = 'calculate_value'  THEN m.value_number END) AS tpc_calculate_value,
        MAX(CASE WHEN p.parameter_code = 'interprete_value' THEN m.value_text   END) AS tpc_interprete_value
FROM lab.t_lab_test_run r
JOIN lab.t_lab_test t               ON t.test_id = r.test_id
JOIN lab.t_lab_spec s               ON s.spec_id = t.spec_id
JOIN lab.t_lab_test_method tm       ON tm.test_method_id = s.test_method_id AND tm.method_code = 'MIC_TPC'
JOIN lab.t_lab_receipt rc           ON rc.receipt_id = t.receipt_id
JOIN mst.t_mst_item i               ON i.item_id = rc.item_id
JOIN lab.t_lab_test_measurement m   ON m.test_run_id = r.test_run_id
JOIN lab.t_lab_test_parameter p     ON p.test_parameter_id = m.test_parameter_id
GROUP BY r.test_run_id, t.test_id, t.sample_id, rc.lot_number, i.item_number, i.item_name, r.test_by, r.test_date, r.run_status;
GO""")
w(f"PRINT 'LIMS V2 database $(DatabaseName) created: sec + {len(TABLES)} LIMS tables ({MODULE_TEXT})';")
w('GO')

open(OUT_SQL, 'w', encoding='utf-8').write('\n'.join(out))

hdr = [f"# LIMS V2 - Data Dictionary (generated)\n",
       f"> Generated by `tools/gen_lims_v2_ddl.py` together with [LIMS_V2_Database_Create.sql](LIMS_V2_Database_Create.sql). "
       f"{len(TABLES)} LIMS tables + 20 `sec` tables reused from WCS. Naming rules: [LIMS_V2_Naming_Convention.md](LIMS_V2_Naming_Convention.md).\n",
       f"> Modules: **{MODULE_TEXT}**. Tables of optional modules not listed here are defined in the generator "
       f"(`TABLE_MODULE`) and created later with `--with <module>` - see [LIMS_V2_Implementation_Plan.md](LIMS_V2_Implementation_Plan.md) §4.\n",
       '| Schema | Tables |\n|---|---|']
for s in schemas:
    hdr.append(f"| `{s}` | " + ', '.join(f"`{t['name']}`" for t in TABLES if t['schema'] == s) + ' |')
hdr.append('| `sec` | reused from WCS - see [LIMS_V2_Naming_Convention.md](LIMS_V2_Naming_Convention.md) §4 |\n')
open(OUT_MD, 'w', encoding='utf-8').write('\n'.join(hdr + md))
print('modules', MODULE_TEXT, '| tables', len(TABLES), 'history', sum(1 for t in TABLES if t['temporal']), 'fks', len(fk_stmts),
      'sequences', sum(1 for t in TABLES if t['pk'][0] == 'seq'))
