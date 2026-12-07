"""Phase 4 spike: method x stage x column matrix of the legacy lab tables (LIMS_NK) + legacy calculations.

Reads LIMS_NK_Schema_Reference.md, takes the core-scope lab tables
  t_lims_lab_*      -> stage RM      t_lims_bulk_lab_* -> stage BULK
  t_lims_fg_lab_*   -> stage FG      t_sw_lab_*        -> stage SWAB_WW
strips the stage prefix to get the method name and separates the framework columns (keys, lot / item copies,
status, tester, dates, recheck counters - the same in every lab table) from the raw-data columns of the method.

With the legacy source (LIMS_AJT_NK/WMS_NEW) it also reads the lab form user control of each method and stage
(Lab/, LabBulk/, LabFG/, SwabLab/, WasteWaterLab/ AscxControl uc*.ascx.cs): the fields set in
PreSaveEntityEvent (calculated), the field copied to the test result (method.result = ...), the formula lines
and the rounding.

Usage:
  python lab_method_matrix.py <LIMS_NK_Schema_Reference.md> <out_matrix.json> [<LIMS_AJT_NK/WMS_NEW> <out_catalogue.md>]
The JSON is the input of the method seed generator (gen_lab_method_seed.py).
"""
import json
import os
import re
import sys
from collections import Counter, defaultdict

PREFIXES = [('t_lims_bulk_lab_', 'BULK'), ('t_lims_fg_lab_', 'FG'), ('t_lims_lab_', 'RM'), ('t_sw_lab_', 'SWAB_WW')]
EXTRA_FRAMEWORK = {'item_number', 'item_description', 'is_repeat', 'recheck_round'}   # per-stage copies / workflow state
REFERENCE_TABLES = {'microbio_mpn_standard'}                                            # data, not a method -> lab.t_lab_mpn_reference
STAGE_DIRS = {'RM': ['Lab'], 'BULK': ['LabBulk'], 'FG': ['LabFG'], 'SWAB_WW': ['SwabLab', 'WasteWaterLab']}
ALIASES = {'ym': 'yeastmold', 'ymair': 'yeastmoldair'}

def stage_of(table):
    for p, s in PREFIXES:
        if table.startswith(p):
            return s, table[len(p):]
    return None, None

def parse_schema(path):
    text = open(path, encoding='utf-8').read()
    tables = {}
    for block in re.split(r'\n(?=#### )', text):
        m = re.match(r'#### (t_[a-z0-9_]+)\s*\n', block)
        if not m:
            continue
        name = m.group(1)
        stage, method = stage_of(name)
        if not stage:
            continue
        rows = re.search(r'Rows: \*\*([\d,]+)\*\*', block)
        cols = []
        for line in block.splitlines():
            c = re.match(r'\|\s*(\d+)\s*\|\s*([A-Za-z0-9_]+)\s*\|\s*([^|]+?)\s*\|\s*([YN])\s*\|\s*([^|]*?)\s*\|\s*([^|]*?)\s*\|', line)
            if c:
                cols.append(dict(name=c.group(2), type=c.group(3), key=c.group(5)))
        tables[name] = dict(table=name, stage=stage, method=method,
                            rows=int(rows.group(1).replace(',', '')) if rows else None, columns=cols)
    return tables

def norm(s):
    s = s.lower().replace('_', '')
    return ALIASES.get(s, s)

def index_controls(src):
    idx = {}
    for stage, dirs in STAGE_DIRS.items():
        for d in dirs:
            for root, _, files in os.walk(os.path.join(src, d)):
                for f in files:
                    m = re.match(r'uc(\w+?)(Bulk|FG)?\.ascx\.cs$', f)
                    if m:
                        idx.setdefault((stage, norm(m.group(1))), []).append(os.path.join(root, f))
    return idx

def read_control(path, src, own=None):
    code = open(path, encoding='utf-8-sig', errors='replace').read()
    m = re.search(r'PreSaveEntityEvent\s*\(\s*\)(.*?)\n\s*catch\b', code, re.S)
    block = m.group(1) if m else ''
    calc = []
    for f in re.findall(r'_objectEntity\.(\w+)\s*=\s*(?!null\b)(?!"COMPLETED")', block):
        if f not in calc and f not in ('status', 'test_by', 'test_date', 'remark'):
            calc.append(f)
    # result field: method.result = _objectEntity.X | method.result = var (+ _objectEntity.X = var) | result = rows.X
    result = re.findall(r'method\.result\s*=\s*_objectEntity\.(\w+)', code)
    if not result:
        for var in re.findall(r'method\.result\s*=\s*(\w+)\s*[.;]', code):
            result += re.findall(r'_objectEntity\.(\w+)\s*=\s*' + re.escape(var) + r'\s*;', code)
    if not result:
        result = re.findall(r'\bresult\s*=\s*rows\.(\w+)', code)
    result = [r for r in result if own is None or r in own]
    formulas = []
    for line in block.splitlines():
        t = line.strip()
        if re.match(r'(float|double|decimal|var)\s+\w+\s*=.*[-+*/]', t) and 'model' not in t and 'Where(' not in t:
            if t not in formulas:
                formulas.append(t)
    rounding = sorted(set(int(x) for x in re.findall(r'Math\.Round\([^,]+,\s*(\d+)', block)))
    calc = [c for c in calc if own is None or c in own]          # fields of this method only (copy-paste leftovers out)
    return dict(control=os.path.relpath(path, src).replace('\\', '/'), calculated=calc,
                result=result[0] if result else None, formulas=formulas[:12], rounding=rounding)

def main():
    if len(sys.argv) not in (3, 5):
        sys.exit(__doc__)
    tables = parse_schema(sys.argv[1])
    freq = Counter(c['name'] for t in tables.values() for c in t['columns'])
    framework = sorted({n for n, k in freq.items() if k >= len(tables) / 2} | EXTRA_FRAMEWORK)
    src = sys.argv[3] if len(sys.argv) == 5 else None
    controls = index_controls(src) if src else {}
    methods = defaultdict(lambda: dict(stages={}, columns={}))
    for t in sorted(tables.values(), key=lambda x: (x['method'], x['stage'])):
        data_cols = [c for c in t['columns']
                     if c['name'] not in framework and c['key'] != 'PK' and not c['key'].startswith('FK')]
        m = methods[t['method']]
        st = dict(table=t['table'], rows=t['rows'], columns=[c['name'] for c in data_cols])
        if src:
            files = controls.get((t['stage'], norm(t['method'])), [])
            st['legacy'] = [read_control(f, src, set(st['columns'])) for f in files]
        m['stages'][t['stage']] = st
        for c in data_cols:
            m['columns'].setdefault(c['name'], dict(type=c['type'], stages=[]))['stages'].append(t['stage'])
    for name in REFERENCE_TABLES:
        if name in methods:
            methods[name]['reference_table'] = True
    out = dict(source=os.path.basename(sys.argv[1]), legacy_source='LIMS_AJT_NK/WMS_NEW' if src else None,
               tables=len(tables), framework_columns=framework, methods={k: v for k, v in sorted(methods.items())})
    json.dump(out, open(sys.argv[2], 'w', encoding='utf-8', newline='\n'), indent=1, ensure_ascii=False)
    if src:
        write_catalogue(out, sys.argv[4])
    print(f"tables {len(tables)} | methods {len(methods)} | framework columns {len(framework)}"
          + (f" | controls found for {sum(1 for m in methods.values() for s in m['stages'].values() if s.get('legacy'))} method-stages" if src else ''))

def write_catalogue(d, path):
    L = ['# LIMS V2 - Lab method catalogue (phase 4 spike, generated)', '',
         '> Generated by `tools/lab_method_matrix.py` from [LIMS_NK_Schema_Reference.md](LIMS_NK_Schema_Reference.md) '
         '(column lists of the legacy lab tables) and the legacy lab form controls in `LIMS_AJT_NK/WMS_NEW` '
         '(calculations). Do not edit by hand - change the script or `gen_lab_method_seed.py`.', '',
         '**Status: for review with the lab** (method codes, result type, which field is the result, calculations). '
         'Row counts are from the extraction of 2026-11-25.', '',
         f"- {d['tables']} core lab tables (stages RM, BULK, FG, SWAB_WW) → {len(d['methods'])} legacy methods "
         f"({sum(1 for m in d['methods'].values() if m.get('reference_table'))} of them is reference data: the MPN table).",
         f"- Framework columns (same in every lab table, become `lab.t_lab_test` / `t_lab_test_run` columns, not parameters): "
         + ', '.join(f'`{c}`' for c in d['framework_columns']) + '.',
         '- **DIFF** = the stages store different raw-data columns for the method (the V2 parameter list is the union; '
         'stage-only parameters are marked).', '',
         '## Summary', '',
         '| Legacy method | Stages (rows) | Parameters | Calculated in legacy | Result field | DIFF |',
         '|---|---|---:|---|---|:-:|']
    for name, m in d['methods'].items():
        stages = ', '.join(f"{s} ({x['rows']:,})" for s, x in m['stages'].items())
        calc = sorted({c for x in m['stages'].values() for l in x.get('legacy', []) for c in l['calculated']})
        res = sorted({l['result'] for x in m['stages'].values() for l in x.get('legacy', []) if l['result']})
        diff = len({tuple(x['columns']) for x in m['stages'].values()}) > 1
        ref = ' *(reference data)*' if m.get('reference_table') else ''
        L.append(f"| `{name}`{ref} | {stages} | {len(m['columns'])} | {', '.join(f'`{c}`' for c in calc) or '-'} | "
                 f"{', '.join(f'`{r}`' for r in res) or '-'} | {'DIFF' if diff else ''} |")
    L += ['', '## Methods', '']
    for name, m in d['methods'].items():
        L.append(f"### `{name}`")
        L.append('')
        L.append('| Parameter (legacy column) | Type | Stages |')
        L.append('|---|---|---|')
        for c, info in m['columns'].items():
            st = 'all' if len(info['stages']) == len(m['stages']) else ', '.join(info['stages'])
            L.append(f"| `{c}` | {info['type']} | {st} |")
        for s, x in m['stages'].items():
            for l in x.get('legacy', []):
                L.append('')
                L.append(f"Legacy {s}: `{l['control']}` - result `{l['result'] or '-'}`, calculated "
                         f"{', '.join(f'`{c}`' for c in l['calculated']) or '-'}"
                         + (f", rounding {', '.join(str(r) for r in l['rounding'])} decimals" if l['rounding'] else ''))
                if l['formulas']:
                    L.append('```csharp')
                    L += l['formulas']
                    L.append('```')
        if not any(x.get('legacy') for x in m['stages'].values()):
            L.append('')
            L.append('Legacy control: not found.')
        L.append('')
    open(path, 'w', encoding='utf-8', newline='\n').write('\n'.join(L))

if __name__ == '__main__':
    main()
