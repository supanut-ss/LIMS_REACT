/* coa.v_coa_template_item - lines of the COA templates with item / method texts (bsKeyId = template_item_id), for the
   template master (/coa/template). Writes go to coa.t_coa_template_item (dynamic CRUD, schema coa). */
CREATE OR ALTER VIEW coa.v_coa_template_item
AS
SELECT  ti.template_item_id,
        ti.template_id,
        t.template_code,
        t.template_name,
        ti.line_type,
        ti.item_id,
        i.item_number,
        i.item_name,
        ti.test_method_id,
        m.method_code,
        m.test_item_name,
        ti.line_label,
        ti.spec_text,
        ti.unit_text,
        ti.line_value,
        ti.sort_order,
        ti.create_by,
        ti.create_date,
        ti.update_by,
        ti.update_date
FROM coa.t_coa_template_item ti
JOIN coa.t_coa_template t            ON t.template_id = ti.template_id
LEFT JOIN mst.t_mst_item i           ON i.item_id = ti.item_id
LEFT JOIN lab.t_lab_test_method m    ON m.test_method_id = ti.test_method_id;
GO
