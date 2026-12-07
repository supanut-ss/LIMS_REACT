/* lab.v_lab_test_form - definition of the result form of a test method: the method and its parameters in form order
   (bsKeyId = test_parameter_id). The API builds the worksheet of a test from it; is_calculated fields are read-only
   on the form and filled by the calculation named in calc_code; the is_result field becomes the test result. */
CREATE OR ALTER VIEW lab.v_lab_test_form
AS
SELECT  p.test_parameter_id,
        m.test_method_id,
        m.method_code,
        m.test_item_name,
        m.analysis_group,
        m.result_type,
        m.calc_code,
        m.is_active                     AS method_is_active,
        p.parameter_code,
        p.parameter_name,
        p.data_type,
        p.uom_id,
        u.uom_code,
        p.decimal_places,
        p.is_calculated,
        p.is_result,
        p.sort_order
FROM lab.t_lab_test_method m
JOIN lab.t_lab_test_parameter p ON p.test_method_id = m.test_method_id
LEFT JOIN mst.t_mst_uom u       ON u.uom_id = p.uom_id;
GO
