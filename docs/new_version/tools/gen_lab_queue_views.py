"""Generate the queue views of db/lims_v2/views/lab (phases 5 and 6): one view per screen, starting from the step row
(literal workflow / step codes) and FORCESEEK into the filtered queue index of the entity (IX_t_lab_receipt_queue,
IX_t_lab_test_queue), then the texts. Explicit columns, same names as the base views v_lab_receipt_history / v_lab_test.
Usage: python gen_lab_queue_views.py   (writes the files; a new screen = a new line in `views`)."""
import os
OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'db', 'lims_v2', 'views', 'lab'))

RECEIPT_SELECT = """r.receipt_id, r.receipt_number, r.stage_code, r.item_id, i.item_number, i.item_name, r.partner_id, p.partner_name,
        mf.partner_name AS manufacturer_name, r.location_id, l.location_code, l.location_name, r.line_code, r.inbound_order_number,
        r.lot_number, r.external_lot, r.qty_received, u.uom_code, r.mfg_date, r.expiry_date, r.receive_date, r.seq_in_year,
        r.chk_appearance, r.chk_contaminant, r.chk_metal, r.requires_coa, r.requires_analysis, r.coa_status, r.analysis_status,
        r.tests_total, r.tests_closed, r.tests_failed, r.is_hold, r.qmr_status, r.current_step_id, s.step_code, s.step_name, r.remark,
        r.create_by, r.create_date, r.update_by, r.update_date"""
RECEIPT_FROM = """FROM wf.t_wf_workflow w
JOIN wf.t_wf_workflow_step s     ON s.workflow_id = w.workflow_id
JOIN lab.t_lab_receipt r WITH (FORCESEEK (IX_t_lab_receipt_queue (stage_code, current_step_id)))
                                 ON r.current_step_id = s.step_id AND r.receipt_status = 'OPEN' AND r.stage_code IN ({stages}){extra}
JOIN mst.t_mst_item i            ON i.item_id = r.item_id
LEFT JOIN mst.t_mst_partner p    ON p.partner_id = r.partner_id
LEFT JOIN mst.t_mst_partner mf   ON mf.partner_id = r.manufacturer_id
LEFT JOIN mst.t_mst_location l   ON l.location_id = r.location_id
LEFT JOIN mst.t_mst_uom u        ON u.uom_id = r.uom_id
WHERE w.workflow_code = '{wf}' AND s.step_code = '{step}'"""

TEST_SELECT = """t.test_id, t.receipt_id, r.receipt_number, r.stage_code, r.item_id, i.item_number, i.item_name, r.lot_number, r.location_id,
        r.receive_date, t.sample_id, sa.sample_number, t.spec_id, sp.version_no AS spec_version_no, sp.test_method_id, m.method_code,
        m.test_item_name, m.analysis_group, m.result_type, sp.prefix_limit, sp.limit_min, sp.limit_max, sp.limit_text, u.uom_code,
        sp.frequency_code, t.test_origin, t.retest_of_id, t.refer_test_id, t.result_value, t.result_text, t.result_qualifier,
        t.current_step_id, s.step_code, s.step_name, t.due_date, t.remark, t.create_by, t.create_date, t.update_by, t.update_date"""
TEST_FROM = """FROM wf.t_wf_workflow w
JOIN wf.t_wf_workflow_step s     ON s.workflow_id = w.workflow_id
JOIN lab.t_lab_test t WITH (FORCESEEK (IX_t_lab_test_queue (current_step_id)))
                                 ON t.current_step_id = s.step_id AND t.judgement IS NULL
JOIN lab.t_lab_receipt r         ON r.receipt_id = t.receipt_id
JOIN mst.t_mst_item i            ON i.item_id = r.item_id
JOIN lab.t_lab_spec sp           ON sp.spec_id = t.spec_id
JOIN lab.t_lab_test_method m     ON m.test_method_id = sp.test_method_id
LEFT JOIN mst.t_mst_uom u        ON u.uom_id = sp.uom_id
LEFT JOIN lab.t_lab_sample sa    ON sa.sample_id = t.sample_id
WHERE w.workflow_code = '{wf}' AND s.step_code = '{step}'"""

RM = ("'RM', 'PM', 'JP'", 'RM_RECEIPT')
views = [
    ('100_v_lab_queue_wh_receive.sql', 'v_lab_queue_wh_receive', 'RM / PM / JP lots waiting for the warehouse receiver (RM_RECEIPT.WH_RECEIVE)', 'R', 'WH_RECEIVE', '', RM),
    ('110_v_lab_queue_wh_supervisor.sql', 'v_lab_queue_wh_supervisor', 'lots waiting for the warehouse supervisor (RM_RECEIPT.WH_SUPERVISOR)', 'R', 'WH_SUPERVISOR', '', RM),
    ('120_v_lab_queue_qc_center.sql', 'v_lab_queue_qc_center', 'lots waiting for the QC Center receive / sampling (RM_RECEIPT.QC_CENTER)', 'R', 'QC_CENTER', '', RM),
    ('130_v_lab_queue_qmr.sql', 'v_lab_queue_qmr', 'lots waiting for the QMR decision (RM_RECEIPT.QMR, no decision yet)', 'R', 'QMR', " AND r.qmr_status = 'PENDING'", RM),
    ('140_v_lab_queue_tester.sql', 'v_lab_queue_tester', 'open tests at the tester (TEST_ANALYSIS.TESTER), all stages; filter by analysis_group per lab', 'T', 'TESTER', '', ('', 'TEST_ANALYSIS')),
    ('150_v_lab_queue_reviewer.sql', 'v_lab_queue_reviewer', 'open tests at the reviewer (TEST_ANALYSIS.REVIEWER)', 'T', 'REVIEWER', '', ('', 'TEST_ANALYSIS')),
    ('160_v_lab_queue_supervisor.sql', 'v_lab_queue_supervisor', 'open tests at the QC supervisor (TEST_ANALYSIS.SUPERVISOR)', 'T', 'SUPERVISOR', '', ('', 'TEST_ANALYSIS')),
    # phase 6: one view per screen of BULK_RECEIPT / FG_RECEIPT and the process-control steps
    ('200_v_lab_queue_bulk_prod_receive.sql', 'v_lab_queue_bulk_prod_receive', 'bulk / IP lots waiting for the production receiver (BULK_RECEIPT.PROD_RECEIVE)', 'R', 'PROD_RECEIVE', '', ("'BULK'", 'BULK_RECEIPT')),
    ('210_v_lab_queue_bulk_prod_supervisor.sql', 'v_lab_queue_bulk_prod_supervisor', 'bulk lots waiting for the production supervisor (BULK_RECEIPT.PROD_SUPERVISOR)', 'R', 'PROD_SUPERVISOR', '', ("'BULK'", 'BULK_RECEIPT')),
    ('220_v_lab_queue_bulk_qc_center.sql', 'v_lab_queue_bulk_qc_center', 'bulk lots waiting for the QC Center (BULK_RECEIPT.QC_CENTER)', 'R', 'QC_CENTER', '', ("'BULK'", 'BULK_RECEIPT')),
    ('230_v_lab_queue_bulk_qmr.sql', 'v_lab_queue_bulk_qmr', 'bulk lots waiting for the QMR decision (BULK_RECEIPT.QMR)', 'R', 'QMR', " AND r.qmr_status = 'PENDING'", ("'BULK'", 'BULK_RECEIPT')),
    ('240_v_lab_queue_fg_prod_receive.sql', 'v_lab_queue_fg_prod_receive', 'FG lots waiting for the production receiver (FG_RECEIPT.PROD_RECEIVE)', 'R', 'PROD_RECEIVE', '', ("'FG'", 'FG_RECEIPT')),
    ('250_v_lab_queue_fg_prod_supervisor.sql', 'v_lab_queue_fg_prod_supervisor', 'FG lots waiting for the production supervisor (FG_RECEIPT.PROD_SUPERVISOR)', 'R', 'PROD_SUPERVISOR', '', ("'FG'", 'FG_RECEIPT')),
    ('260_v_lab_queue_fg_qc_center.sql', 'v_lab_queue_fg_qc_center', 'FG lots waiting for the QC Center (FG_RECEIPT.QC_CENTER)', 'R', 'QC_CENTER', '', ("'FG'", 'FG_RECEIPT')),
    ('270_v_lab_queue_fg_qmr.sql', 'v_lab_queue_fg_qmr', 'FG lots waiting for the QMR decision (FG_RECEIPT.QMR)', 'R', 'QMR', " AND r.qmr_status = 'PENDING'", ("'FG'", 'FG_RECEIPT')),
    ('280_v_lab_queue_pc_test.sql', 'v_lab_queue_pc_test', 'open process-control tests to enter (PROCESS_CONTROL.PC_TEST)', 'T', 'PC_TEST', '', ('', 'PROCESS_CONTROL')),
    ('290_v_lab_queue_pc_approval.sql', 'v_lab_queue_pc_approval', 'process-control tests to approve (PROCESS_CONTROL.PC_APPROVAL)', 'T', 'PC_APPROVAL', '', ('', 'PROCESS_CONTROL')),
]
TEMPLATE = """/* lab.{view} - {comment}.
   Queue view (design alignment section 2.3), served scoped by lab.usp_lab_queue_get; bsKeyId = {key}.
   The open-work predicate is inside the view with literals, and the view starts from the step row and FORCESEEKs into the
   filtered index {index}: the step id is only known through the step code, so without the hint the optimizer scanned
   the whole table for the page query (tests/rm/060_queue_plans.ps1 checks the actual plan of the page and the count).
   Generated by docs/new_version/tools/gen_lab_queue_views.py - same column names as the base view {base}. */
CREATE OR ALTER VIEW lab.{view}
AS
SELECT  {cols}
{src};
GO
"""
for f, view, comment, kind, step, extra, (stages, wf) in views:
    if kind == 'R':
        cols, src, index, key, base = RECEIPT_SELECT, RECEIPT_FROM.format(step=step, extra=extra, stages=stages, wf=wf), 'IX_t_lab_receipt_queue', 'receipt_id', 'lab.v_lab_receipt_history'
    else:
        cols, src, index, key, base = TEST_SELECT, TEST_FROM.format(step=step, wf=wf), 'IX_t_lab_test_queue', 'test_id', 'lab.v_lab_test'
    open(os.path.join(OUT, f), 'w', encoding='utf-8', newline='\n').write(
        TEMPLATE.format(view=view, comment=comment, key=key, index=index, base=base, cols=cols, src=src))
print('ok', len(views))
