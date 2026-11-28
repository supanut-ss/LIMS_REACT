/* 050_sec_combobox_mst.sql - combobox lists used by the master data screens (idempotent).
   Natural key: app_id + group_name + value_member. display_member = English label, description = Thai label.

   Groups that mirror a CHECK constraint (the test keeps them equal to the constraint):
     ITEM_TYPE (t_mst_item.item_type), PARTNER_TYPE, LOCATION_TYPE, FLOW_CODE (t_mst_location.flow_code),
     RELATION_TYPE (t_mst_item_relation), RISK_LEVEL (t_mst_item_qc_profile)
   Free lists (no CHECK):
     UOM_CLASS, EQUIPMENT_TYPE (design values; legacy t_lims_packing_machine = PACKING_MACHINE)
     ITEM_CATEGORY - legacy t_wms_item_category is empty (0 rows on .117), so no values yet: confirm the category
                     list with the users / legacy item data in phase 11 */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

MERGE sec.t_com_combobox_item AS t
USING (VALUES
    ('ITEM_TYPE', 'RM',     N'Raw material',            N'วัตถุดิบ',                1),
    ('ITEM_TYPE', 'PM',     N'Packaging material',      N'วัสดุบรรจุภัณฑ์',          2),
    ('ITEM_TYPE', 'BULK',   N'Bulk',                    N'Bulk',                    3),
    ('ITEM_TYPE', 'IP',     N'Intermediate product',    N'สินค้ากึ่งสำเร็จรูป',        4),
    ('ITEM_TYPE', 'FG',     N'Finished goods',          N'สินค้าสำเร็จรูป',           5),
    ('ITEM_TYPE', 'SWAB',   N'Swab',                    N'Swab',                    6),
    ('ITEM_TYPE', 'WATER',  N'Water / waste water',     N'น้ำ / น้ำเสีย',             7),
    ('ITEM_TYPE', 'OTHER',  N'Other',                   N'อื่น ๆ',                   8),

    ('PARTNER_TYPE', 'SUPPLIER',     N'Supplier',       N'ผู้จำหน่าย',               1),
    ('PARTNER_TYPE', 'MANUFACTURER', N'Manufacturer',   N'ผู้ผลิต',                  2),
    ('PARTNER_TYPE', 'CUSTOMER',     N'Customer',       N'ลูกค้า',                   3),

    ('LOCATION_TYPE', 'WH',       N'Warehouse',         N'คลังสินค้า',               1),
    ('LOCATION_TYPE', 'BUILDING', N'Building',          N'อาคาร',                   2),
    ('LOCATION_TYPE', 'LINE',     N'Production line',   N'ไลน์ผลิต',                 3),
    ('LOCATION_TYPE', 'AREA',     N'Area',              N'พื้นที่',                   4),
    ('LOCATION_TYPE', 'POINT',    N'Sampling point',    N'จุดเก็บตัวอย่าง',            5),
    ('LOCATION_TYPE', 'STORE',    N'Store',             N'ห้องเก็บ',                  6),

    ('FLOW_CODE', 'RM',     N'RM inbound',              N'รับวัตถุดิบ',               1),
    ('FLOW_CODE', 'PM',     N'PM inbound',              N'รับวัสดุบรรจุภัณฑ์',         2),
    ('FLOW_CODE', 'JP',     N'JP inbound',              N'รับเข้า JP',               3),
    ('FLOW_CODE', 'JP(FG)', N'JP finished goods',       N'สินค้าสำเร็จรูป JP',         4),
    ('FLOW_CODE', 'BULK',   N'Bulk production',         N'ผลิต Bulk',                5),
    ('FLOW_CODE', 'FG',     N'FG production',           N'ผลิตสินค้าสำเร็จรูป',         6),

    ('RELATION_TYPE', 'BULK_FG', N'Bulk to FG',         N'Bulk ไปยังสินค้าสำเร็จรูป',   1),
    ('RELATION_TYPE', 'BOM',     N'Bill of materials',  N'สูตรการผลิต (BOM)',        2),
    ('RELATION_TYPE', 'XREF',    N'Cross reference',    N'รหัสอ้างอิง',               3),

    ('RISK_LEVEL', 'NORMAL',         N'Normal',                  N'ปกติ',                   1),
    ('RISK_LEVEL', 'LOW',            N'Low',                     N'ต่ำ',                     2),
    ('RISK_LEVEL', 'SPECIAL_LOW',    N'Special low',             N'ต่ำพิเศษ',                 3),
    ('RISK_LEVEL', 'SPECIAL_LOW_QC', N'Special low (QC check)',  N'ต่ำพิเศษ (QC ตรวจสอบ)',      4),

    ('UOM_CLASS', 'MASS',   N'Mass',                    N'น้ำหนัก',                  1),
    ('UOM_CLASS', 'VOLUME', N'Volume',                  N'ปริมาตร',                  2),
    ('UOM_CLASS', 'COUNT',  N'Count',                   N'จำนวนนับ',                 3),
    ('UOM_CLASS', 'CONC',   N'Concentration / result',  N'ความเข้มข้น / ผลวิเคราะห์',    4),

    ('EQUIPMENT_TYPE', 'PACKING_MACHINE', N'Packing machine', N'เครื่องบรรจุ',          1),
    ('EQUIPMENT_TYPE', 'BALANCE',         N'Balance',         N'เครื่องชั่ง',            2),
    ('EQUIPMENT_TYPE', 'PH_METER',        N'pH meter',        N'เครื่องวัด pH',          3),
    ('EQUIPMENT_TYPE', 'OVEN',            N'Oven',            N'ตู้อบ',                 4),
    ('EQUIPMENT_TYPE', 'INCUBATOR',       N'Incubator',       N'ตู้บ่มเชื้อ',             5)
) AS s (group_name, value_member, display_member, description, seq)
   ON t.app_id = @app_id AND t.group_name = s.group_name AND t.value_member = s.value_member
WHEN MATCHED AND (ISNULL(t.display_member, N'') <> s.display_member OR ISNULL(t.description, N'') <> s.description
                  OR ISNULL(t.display_sequence, -1) <> s.seq OR t.is_active = 0) THEN
    UPDATE SET display_member = s.display_member, description = s.description, display_sequence = s.seq, is_active = 1
WHEN NOT MATCHED THEN
    INSERT (app_id, group_name, value_member, display_member, description, display_sequence, is_active, micro_service_name, create_by)
    VALUES (@app_id, s.group_name, s.value_member, s.display_member, s.description, s.seq, 1, 'LIMS', N'seed');
