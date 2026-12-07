"""Generate the test method + parameter seed of LIMS V2 from the phase 4 spike matrix.

Usage:  python gen_lab_method_seed.py <lab_method_matrix.json> <out_seed.sql> [--stages RM,BULK,FG,SWAB_WW]

- A method is generated when it has a legacy table in one of --stages (default RM: phase 4 = methods used by RM;
  phase 6 adds BULK,FG and phase 8 SWAB_WW - the MERGE only adds rows, existing methods keep their parameters).
- Parameters = raw-data columns of the method in the selected stages (union), legacy column order;
  parameter_code = column without the method's common prefix (tpc_colony_count_1 -> colony_count_1).
- Rules (review with the lab - LIMS_V2_Lab_Method_Catalogue.md):
    analysis_group : chemical_* CHEMICAL, microbio_* MICRO, sensory_* SENSORY
    result_type    : *_nd and salmonella DETECT; other micro counts NUMERIC (result_value + qualifier '<');
                     numeric result column NUMERIC; text result column TEXT; no result column PASSFAIL (checklists)
    is_result      : the column legacy copies to the test result (method.result = ...)
    is_calculated  : columns legacy sets in PreSaveEntityEvent; calc_code = method_code when the method calculates
                     (CHE_MOISTURE shares the LOD calculation, as in legacy ucChemicalLod IsMoisture)
    decimal_places : the result's rounding in legacy when there is exactly one
- Not generated: microbio_mpn_standard (reference data -> lab.t_lab_mpn_reference), packing_inspection(_detail)
  (88-column PM inspection checklist - needs its own design with the lab).
"""
import json
import os
import re
import sys

EXCLUDE = {'microbio_mpn_standard': 'reference data (lab.t_lab_mpn_reference)',
           'packing_inspection': 'PM inspection checklist - own design', 'packing_inspection_detail': 'PM inspection checklist - own design'}
GROUP = {'chemical': ('CHE', 'CHEMICAL'), 'microbio': ('MIC', 'MICRO'), 'sensory': ('SEN', 'SENSORY')}
CODE_OVERRIDE = {'sensory': 'SEN_GENERAL'}
CALC_OVERRIDE = {'chemical_moisture': 'CHE_LOD'}
RESULT_OVERRIDE = {'chemical_moisture': 'lod_percent_value'}
NAMES = {
    'chemical_bod': 'BOD', 'chemical_brix': 'Brix', 'chemical_cod': 'COD', 'chemical_dry_basis': 'Dry basis',
    'chemical_ds': 'Dissolved solids', 'chemical_fat': 'Fat', 'chemical_islb': 'Insoluble matter', 'chemical_kf': 'Moisture (Karl Fischer)',
    'chemical_lod': 'Loss on drying', 'chemical_moisture': 'Moisture', 'chemical_msg': 'MSG', 'chemical_nacl': 'Salt (NaCl)',
    'chemical_ntg': 'Total nitrogen', 'chemical_oil': 'Oil and grease', 'chemical_ph': 'pH', 'chemical_pt': 'Protein',
    'chemical_pt_ingredients': 'Protein (ingredients, dry basis)', 'chemical_sd': 'Sodium carbonate', 'chemical_ss': 'Suspended solids',
    'chemical_tsugar': 'Total sugar',
    'microbio_bacillus': 'Bacillus cereus', 'microbio_c_perfringens_cfu': 'Clostridium perfringens (CFU)',
    'microbio_c_perfringens_nd': 'Clostridium perfringens (detection)', 'microbio_clostridium': 'Clostridium',
    'microbio_clostridium_water': 'Clostridium (water)', 'microbio_coliform': 'Coliform', 'microbio_coliform_cfu': 'Coliform (CFU)',
    'microbio_coliform_hand': 'Coliform (hand swab)', 'microbio_coliform_mpn': 'Coliform (MPN)', 'microbio_coliform_nd': 'Coliform (detection)',
    'microbio_ecoli': 'E. coli', 'microbio_ecoli_cfu': 'E. coli (CFU)', 'microbio_ecoli_hand': 'E. coli (hand swab)',
    'microbio_ecoli_mpn': 'E. coli (MPN)', 'microbio_ecoli_nd': 'E. coli (detection)', 'microbio_mold': 'Mold',
    'microbio_residue': 'Residue', 'microbio_s_aureus_cfu': 'S. aureus (CFU)', 'microbio_s_aureus_nd': 'S. aureus (detection)',
    'microbio_salmonella': 'Salmonella', 'microbio_salmonella_hand': 'Salmonella (hand swab)', 'microbio_salmonella_water': 'Salmonella (water)',
    'microbio_stap': 'Staphylococcus', 'microbio_stap_hand': 'Staphylococcus (hand swab)', 'microbio_stap_nd': 'Staphylococcus (detection)',
    'microbio_tpc': 'Total plate count', 'microbio_tpc_air': 'Total plate count (air)', 'microbio_tpc_hand': 'Total plate count (hand swab)',
    'microbio_tpc_swab': 'Total plate count (swab)', 'microbio_tpc_water': 'Total plate count (water)', 'microbio_yeast': 'Yeast',
    'microbio_yeast_mold': 'Yeast and mold', 'microbio_yeast_mold_air': 'Yeast and mold (air)',
    'sensory': 'Sensory', 'sensory_appearance': 'Appearance', 'sensory_checklist': 'Sensory checklist',
    'sensory_checklist_cook_do': 'Sensory checklist (Cook Do)', 'sensory_checklist_quick_meal': 'Sensory checklist (quick meal)',
    'sensory_color': 'Color', 'sensory_color_a': 'Color a*', 'sensory_color_b': 'Color b*', 'sensory_color_l': 'Color L*',
    'sensory_cook_do': 'Sensory (Cook Do)', 'sensory_flavor': 'Flavor', 'sensory_odour': 'Odour', 'sensory_quick_meal': 'Sensory (quick meal)',
}

def data_type(t):
    t = t.lower()
    if t.startswith(('float', 'int', 'decimal', 'numeric', 'real', 'bigint', 'smallint', 'tinyint', 'money')):
        return 'NUMBER'
    if t.startswith('bit'):
        return 'BOOL'
    if t.startswith(('date', 'time', 'smalldatetime')):
        return 'DATETIME'
    return 'TEXT'

def method_code(name):
    if name in CODE_OVERRIDE:
        return CODE_OVERRIDE[name]
    head, _, rest = name.partition('_')
    return (GROUP[head][0] + '_' + rest).upper()

def common_prefix(cols):
    first = cols[0]
    if '_' not in first:
        return ''
    p = first.split('_')[0] + '_'
    return p if len(cols) > 1 and all(c.startswith(p) for c in cols) and all(len(c) > len(p) for c in cols) else ''

def q(s):
    return 'NULL' if s is None else "'" + str(s).replace("'", "''") + "'"

def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    stages = ['RM']
    for a in sys.argv[1:]:
        if a.startswith('--stages'):
            stages = (a.split('=', 1)[1] if '=' in a else sys.argv[sys.argv.index(a) + 1]).split(',')
    args = [a for a in args if a not in (','.join(stages),)]
    if len(args) != 2:
        sys.exit(__doc__)
    d = json.load(open(args[0], encoding='utf-8'))
    methods, params, skipped = [], [], []
    for name, m in d['methods'].items():
        st = {s: x for s, x in m['stages'].items() if s in stages}
        if not st:
            continue
        if name in EXCLUDE:
            skipped.append((name, EXCLUDE[name]))
            continue
        cols = []
        for x in st.values():
            for c in x['columns']:
                if c not in cols:
                    cols.append(c)
        legacy = [l for x in st.values() for l in x.get('legacy', [])]
        calc = {c for l in legacy for c in l['calculated']}
        results = [l['result'] for l in legacy if l['result']]
        result = RESULT_OVERRIDE.get(name) or (results[0] if results else None)
        rounding = sorted({r for l in legacy for r in l['rounding']})
        head = name.split('_')[0]
        code = method_code(name)
        rtype_col = data_type(m['columns'][result]['type']) if result else None
        if head == 'microbio':
            rtype = 'DETECT' if name.endswith('_nd') or 'salmonella' in name else 'NUMERIC'
        elif rtype_col == 'NUMBER':
            rtype = 'NUMERIC'
        elif rtype_col:
            rtype = 'TEXT'
        else:
            rtype = 'PASSFAIL'
        calc_code = CALC_OVERRIDE.get(name) or (code if calc or name in CALC_OVERRIDE else None)
        methods.append(dict(code=code, name=NAMES.get(name, name.replace('_', ' ').capitalize()), group=GROUP[head][1],
                            rtype=rtype, calc=calc_code, legacy=name, stages=','.join(st)))
        pfx = common_prefix(cols)
        seen = set()
        for i, c in enumerate(cols, start=1):
            pc = c[len(pfx):] if pfx else c
            if pc in seen:
                pc = c
            seen.add(pc)
            uom = '%' if 'percent' in c else ('PPM' if c.endswith('ppm_value') else None)
            dec = rounding[0] if c == result and len(rounding) == 1 and data_type(m['columns'][c]['type']) == 'NUMBER' else None
            params.append(dict(method=code, code=pc[:50], name=pc.replace('_', ' ').capitalize()[:200],
                               dtype=data_type(m['columns'][c]['type']), uom=uom, dec=dec,
                               calc=1 if (c in calc or (name == 'chemical_moisture' and c == result)) else 0,
                               res=1 if c == result else 0, sort=i * 10, legacy=c))
    L = [f"/* 310_lab_test_method.sql - test methods + parameters (idempotent).",
         f"   GENERATED by docs/new_version/tools/gen_lab_method_seed.py --stages {','.join(stages)} from tools/lab_method_matrix.json",
         f"   (phase 4 spike) - do not edit by hand; regenerate. Catalogue for the lab review: LIMS_V2_Lab_Method_Catalogue.md.",
         f"   {len(methods)} methods, {len(params)} parameters. Not generated: " + '; '.join(f'{n} ({r})' for n, r in skipped) + '.',
         "   MERGE adds and updates rows on natural keys (method_code / method + parameter_code) and never deletes. */",
         'SET NOCOUNT ON;', '',
         'DECLARE @m TABLE (method_code varchar(50) PRIMARY KEY, test_item_name nvarchar(200), analysis_group varchar(20),',
         '                  result_type varchar(10), calc_code varchar(50), legacy_method varchar(100));',
         'INSERT @m VALUES']
    L.append(',\n'.join(f"    ({q(x['code'])}, N{q(x['name'])}, {q(x['group'])}, {q(x['rtype'])}, {q(x['calc'])}, {q(x['legacy'])})"
                        for x in methods) + ';')
    L += ['',
          'MERGE lab.t_lab_test_method AS t',
          'USING @m AS s ON t.method_code = s.method_code',
          'WHEN MATCHED AND (t.test_item_name <> s.test_item_name OR t.analysis_group <> s.analysis_group OR t.result_type <> s.result_type',
          "                  OR ISNULL(t.calc_code, '') <> ISNULL(s.calc_code, '') OR ISNULL(t.legacy_method, '') <> ISNULL(s.legacy_method, '')) THEN",
          '    UPDATE SET test_item_name = s.test_item_name, analysis_group = s.analysis_group, result_type = s.result_type,',
          "               calc_code = s.calc_code, legacy_method = s.legacy_method, update_by = N'seed', update_date = GETDATE()",
          'WHEN NOT MATCHED THEN',
          '    INSERT (method_code, test_item_name, analysis_group, result_type, calc_code, legacy_method, is_active, create_by)',
          "    VALUES (s.method_code, s.test_item_name, s.analysis_group, s.result_type, s.calc_code, s.legacy_method, 1, N'seed');",
          '',
          'DECLARE @p TABLE (method_code varchar(50), parameter_code varchar(50), parameter_name nvarchar(200), data_type varchar(10),',
          '                  uom_code varchar(20), decimal_places tinyint, is_calculated bit, is_result bit, sort_order smallint,',
          '                  legacy_column varchar(100), PRIMARY KEY (method_code, parameter_code));',
          'INSERT @p VALUES']
    L.append(',\n'.join(f"    ({q(p['method'])}, {q(p['code'])}, N{q(p['name'])}, {q(p['dtype'])}, {q(p['uom'])}, "
                        f"{'NULL' if p['dec'] is None else p['dec']}, {p['calc']}, {p['res']}, {p['sort']}, {q(p['legacy'])})" for p in params) + ';')
    L += ['',
          'MERGE lab.t_lab_test_parameter AS t',
          'USING (',
          '    SELECT m.test_method_id, p.parameter_code, p.parameter_name, p.data_type, u.uom_id, p.decimal_places, p.is_calculated,',
          '           p.is_result, p.sort_order, p.legacy_column',
          '    FROM @p p',
          '    JOIN lab.t_lab_test_method m ON m.method_code = p.method_code',
          '    LEFT JOIN mst.t_mst_uom u ON u.uom_code = p.uom_code',
          ') AS s ON t.test_method_id = s.test_method_id AND t.parameter_code = s.parameter_code',
          'WHEN MATCHED AND (t.parameter_name <> s.parameter_name OR t.data_type <> s.data_type OR ISNULL(t.uom_id, -1) <> ISNULL(s.uom_id, -1)',
          '                  OR ISNULL(t.decimal_places, 255) <> ISNULL(s.decimal_places, 255) OR t.is_calculated <> s.is_calculated',
          "                  OR t.is_result <> s.is_result OR t.sort_order <> s.sort_order OR ISNULL(t.legacy_column, '') <> ISNULL(s.legacy_column, '')) THEN",
          '    UPDATE SET parameter_name = s.parameter_name, data_type = s.data_type, uom_id = s.uom_id, decimal_places = s.decimal_places,',
          '               is_calculated = s.is_calculated, is_result = s.is_result, sort_order = s.sort_order, legacy_column = s.legacy_column,',
          "               update_by = N'seed', update_date = GETDATE()",
          'WHEN NOT MATCHED THEN',
          '    INSERT (test_method_id, parameter_code, parameter_name, data_type, uom_id, decimal_places, is_calculated, is_result, sort_order,',
          '            legacy_column, create_by)',
          '    VALUES (s.test_method_id, s.parameter_code, s.parameter_name, s.data_type, s.uom_id, s.decimal_places, s.is_calculated,',
          "            s.is_result, s.sort_order, s.legacy_column, N'seed');", '']
    open(args[1], 'w', encoding='utf-8', newline='\n').write('\n'.join(L))
    print(f"stages {','.join(stages)} | methods {len(methods)} | parameters {len(params)} | skipped {len(skipped)}")

if __name__ == '__main__':
    main()
