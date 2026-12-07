/* lab.v_lab_queue_tester - open tests at the tester (TEST_ANALYSIS.TESTER), all stages; filter by analysis_group per lab.
   Queue view (design alignment section 2.3), served scoped by lab.usp_lab_queue_get; bsKeyId = test_id.
   The open-work predicate is inside the view with literals, and the view starts from the step row and FORCESEEKs into the
   filtered index IX_t_lab_test_queue: the step id is only known through the step code, so without the hint the optimizer scanned
   the whole table for the page query (tests/rm/060_queue_plans.ps1 checks the actual plan of the page and the count).
   Generated with the other queue views - same column names as the base view lab.v_lab_test. */
CREATE OR ALTER VIEW lab.v_lab_queue_tester
AS
SELECT  t.test_id, t.receipt_id, r.receipt_number, r.stage_code, r.item_id, i.item_number, i.item_name, r.lot_number, r.location_id,
        r.receive_date, t.sample_id, sa.sample_number, t.spec_id, sp.version_no AS spec_version_no, sp.test_method_id, m.method_code,
        m.test_item_name, m.analysis_group, m.result_type, sp.prefix_limit, sp.limit_min, sp.limit_max, sp.limit_text, u.uom_code,
        sp.frequency_code, t.test_origin, t.retest_of_id, t.refer_test_id, t.result_value, t.result_text, t.result_qualifier,
        t.current_step_id, s.step_code, s.step_name, t.due_date, t.remark, t.create_by, t.create_date, t.update_by, t.update_date
FROM wf.t_wf_workflow w
JOIN wf.t_wf_workflow_step s     ON s.workflow_id = w.workflow_id
JOIN lab.t_lab_test t WITH (FORCESEEK (IX_t_lab_test_queue (current_step_id)))
                                 ON t.current_step_id = s.step_id AND t.judgement IS NULL
JOIN lab.t_lab_receipt r         ON r.receipt_id = t.receipt_id
JOIN mst.t_mst_item i            ON i.item_id = r.item_id
JOIN lab.t_lab_spec sp           ON sp.spec_id = t.spec_id
JOIN lab.t_lab_test_method m     ON m.test_method_id = sp.test_method_id
LEFT JOIN mst.t_mst_uom u        ON u.uom_id = sp.uom_id
LEFT JOIN lab.t_lab_sample sa    ON sa.sample_id = t.sample_id
WHERE w.workflow_code = 'TEST_ANALYSIS' AND s.step_code = 'TESTER';
GO
