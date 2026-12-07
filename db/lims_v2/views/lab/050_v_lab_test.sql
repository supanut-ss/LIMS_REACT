/* lab.v_lab_test - every test with its receipt, sample, spec version (snapshot, BR-11) and workflow position
   (bsKeyId = test_id). Base of the test queue views (tester / reviewer / supervisor) and of the lot trace. */
CREATE OR ALTER VIEW lab.v_lab_test
AS
SELECT  t.test_id,
        t.receipt_id,
        r.receipt_number,
        r.stage_code,
        r.item_id,
        i.item_number,
        i.item_name,
        r.lot_number,
        r.location_id,
        r.receive_date,
        t.sample_id,
        sa.sample_number,
        t.spec_id,
        sp.version_no                   AS spec_version_no,
        sp.test_method_id,
        m.method_code,
        m.test_item_name,
        m.analysis_group,
        m.result_type,
        sp.prefix_limit,
        sp.limit_min,
        sp.limit_max,
        sp.limit_text,
        u.uom_code,
        sp.frequency_code,
        t.test_origin,
        t.retest_of_id,
        t.refer_test_id,
        t.result_value,
        t.result_text,
        t.result_qualifier,
        t.judgement,
        t.current_step_id,
        w.workflow_code,
        s.step_code,
        s.step_name,
        t.due_date,
        t.remark,
        t.create_by,
        t.create_date,
        t.update_by,
        t.update_date
FROM lab.t_lab_test t
JOIN lab.t_lab_receipt r             ON r.receipt_id = t.receipt_id
JOIN mst.t_mst_item i                ON i.item_id = r.item_id
JOIN lab.t_lab_spec sp               ON sp.spec_id = t.spec_id
JOIN lab.t_lab_test_method m         ON m.test_method_id = sp.test_method_id
LEFT JOIN mst.t_mst_uom u            ON u.uom_id = sp.uom_id
LEFT JOIN lab.t_lab_sample sa        ON sa.sample_id = t.sample_id
LEFT JOIN wf.t_wf_workflow_step s    ON s.step_id = t.current_step_id
LEFT JOIN wf.t_wf_workflow w         ON w.workflow_id = s.workflow_id;
GO
