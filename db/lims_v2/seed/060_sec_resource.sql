/* 060_sec_resource.sql - TH/EN labels of the LIMS tables and views shown on screens (idempotent).
   Each module phase adds its objects to @object and the labels of its new column names to @label.
   Rule (alignment doc): resource_group = table / view name, resource_name = column name, platform WEB.
   Labels are defined once per column name in @label and applied to every visible column of the objects in
   @object (hidden period columns and rowversion are skipped). A column without a label stops the seed, so a
   new column cannot reach a screen without its TH/EN text. */
SET NOCOUNT ON;

DECLARE @app_id int = (SELECT app_id FROM sec.t_com_application WHERE application_name = N'LIMS');
IF @app_id IS NULL BEGIN RAISERROR(N'LIMS application row missing - run 010_sec_application.sql first', 16, 1); RETURN; END

DECLARE @object TABLE (object_name nvarchar(300) PRIMARY KEY);
INSERT @object VALUES
    (N'mst.t_mst_uom'), (N'mst.t_mst_partner'), (N'mst.t_mst_item'), (N'mst.v_mst_item'), (N'mst.t_mst_item_qc_profile'),
    (N'mst.t_mst_item_partner'), (N'mst.t_mst_item_relation'), (N'mst.t_mst_location'), (N'mst.t_mst_equipment'),
    (N'mst.t_mst_user_profile'), (N'mst.t_mst_user_location'), (N'mst.v_mst_user_location_scope'), (N'mst.t_com_config'),
    -- phase 3
    (N'wf.t_wf_workflow'), (N'wf.t_wf_workflow_step'), (N'wf.t_wf_transition'), (N'wf.v_wf_definition'), (N'wf.v_wf_lot_history'),
    -- phase 4 (the spec grid in SP mode uses the columns of lab.v_lab_spec)
    (N'lab.t_lab_test_method'), (N'lab.t_lab_test_parameter'), (N'lab.t_lab_frequency_rule'), (N'lab.t_lab_mpn_reference'),
    (N'lab.v_lab_spec'), (N'lab.v_lab_spec_current'), (N'lab.v_lab_test_form'),
    -- phase 5 (lab execution tables, base views, queues)
    (N'lab.t_lab_receipt'), (N'lab.t_lab_sample'), (N'lab.t_lab_sample_part'), (N'lab.t_lab_document_review'), (N'lab.t_lab_test'),
    (N'lab.t_lab_test_run'), (N'lab.t_lab_test_measurement'), (N'lab.v_lab_receipt_history'), (N'lab.v_lab_test'),
    (N'lab.v_lab_document_review'), (N'lab.v_lab_queue_wh_receive'), (N'lab.v_lab_queue_wh_supervisor'), (N'lab.v_lab_queue_qc_center'),
    (N'lab.v_lab_queue_qmr'), (N'lab.v_lab_queue_tester'), (N'lab.v_lab_queue_reviewer'), (N'lab.v_lab_queue_supervisor'),
    (N'lab.v_lab_queue_coa_review'), (N'lab.v_lab_lot_trace'),
    -- phase 6 (Bulk / FG / process-control queues, PC data check, WMS outbox)
    (N'lab.v_lab_queue_bulk_prod_receive'), (N'lab.v_lab_queue_bulk_prod_supervisor'), (N'lab.v_lab_queue_bulk_qc_center'),
    (N'lab.v_lab_queue_bulk_qmr'), (N'lab.v_lab_queue_fg_prod_receive'), (N'lab.v_lab_queue_fg_prod_supervisor'),
    (N'lab.v_lab_queue_fg_qc_center'), (N'lab.v_lab_queue_fg_qmr'), (N'lab.v_lab_queue_pc_test'), (N'lab.v_lab_queue_pc_approval'),
    (N'lab.v_lab_pc_spec_missing'), (N'intg.t_intg_outbox'), (N'intg.v_intg_outbox_admin'),
    -- phase 7 (customer COA)
    (N'coa.t_coa_template'), (N'coa.t_coa_template_item'), (N'coa.t_coa_certificate'), (N'coa.t_coa_certificate_line'),
    (N'coa.v_coa_certificate'), (N'coa.v_coa_certificate_line'), (N'coa.v_coa_certificate_print'), (N'coa.v_coa_lot_candidate'),
    (N'coa.v_coa_template_item'), (N'coa.v_coa_queue_create'), (N'coa.v_coa_queue_review'), (N'coa.v_coa_queue_approve');

DECLARE @label TABLE (column_name sysname PRIMARY KEY, en nvarchar(200) NOT NULL, th nvarchar(200) NOT NULL);
INSERT @label VALUES
    -- common
    (N'is_active',            N'Active',                  N'ใช้งาน'),
    (N'create_by',            N'Created By',              N'ผู้สร้าง'),
    (N'create_date',          N'Created Date',            N'วันที่สร้าง'),
    (N'update_by',            N'Updated By',              N'ผู้แก้ไข'),
    (N'update_date',          N'Updated Date',            N'วันที่แก้ไข'),
    (N'legacy_id',            N'Legacy ID',               N'รหัสระบบเดิม'),
    (N'description',          N'Description',             N'คำอธิบาย'),
    -- uom
    (N'uom_id',               N'UOM ID',                  N'รหัสหน่วย'),
    (N'uom_code',             N'UOM Code',                N'รหัสหน่วยนับ'),
    (N'uom_name',             N'UOM Name',                N'ชื่อหน่วยนับ'),
    (N'uom_class',            N'UOM Class',               N'ประเภทหน่วย'),
    -- partner
    (N'partner_id',           N'Partner',                 N'คู่ค้า'),
    (N'partner_type',         N'Partner Type',            N'ประเภทคู่ค้า'),
    (N'partner_code',         N'Partner Code',            N'รหัสคู่ค้า'),
    (N'partner_name',         N'Partner Name',            N'ชื่อคู่ค้า'),
    (N'parent_partner_id',    N'Parent Partner',          N'คู่ค้าหลัก'),
    (N'address',              N'Address',                 N'ที่อยู่'),
    (N'country_code',         N'Country',                 N'ประเทศ'),
    (N'phone',                N'Phone',                   N'โทรศัพท์'),
    (N'email',                N'Email',                   N'อีเมล'),
    (N'contact',              N'Contact',                 N'ผู้ติดต่อ'),
    -- item
    (N'item_id',              N'Item',                    N'สินค้า'),
    (N'item_number',          N'Item Number',             N'รหัสสินค้า'),
    (N'item_name',            N'Item Name',               N'ชื่อสินค้า'),
    (N'item_alias',           N'Item Alias',              N'ชื่อเรียกอื่น'),
    (N'item_type',            N'Item Type',               N'ประเภทสินค้า'),
    (N'category_code',        N'Category',                N'หมวดหมู่'),
    (N'category_name',        N'Category Name',           N'ชื่อหมวดหมู่'),
    (N'base_uom_id',          N'Base UOM',                N'หน่วยนับหลัก'),
    (N'base_uom_code',        N'Base UOM',                N'หน่วยนับหลัก'),
    (N'shelf_life_days',      N'Shelf Life (days)',       N'อายุการเก็บ (วัน)'),
    (N'has_qc_profile',       N'Has QC Profile',          N'มีข้อมูล QC'),
    -- QC profile
    (N'requires_coa',         N'Requires COA',            N'ต้องตรวจ COA'),
    (N'requires_analysis',    N'Requires Analysis',       N'ต้องวิเคราะห์'),
    (N'coa_format_code',      N'COA Format',              N'รูปแบบ COA'),
    (N'is_allergen',          N'Allergen',                N'สารก่อภูมิแพ้'),
    (N'contains_text',        N'Contains',                N'มีส่วนประกอบของ'),
    (N'may_contain_text',     N'May Contain',             N'อาจมีส่วนประกอบของ'),
    (N'risk_level',           N'Risk Level',              N'ระดับความเสี่ยง'),
    (N'is_fresh_food',        N'Fresh Food',              N'อาหารสด'),
    (N'is_qc_receive_only',   N'QC Receive Only',         N'QC รับอย่างเดียว'),
    (N'is_result_only',       N'Result Only',             N'บันทึกผลอย่างเดียว'),
    (N'has_process_control',  N'Process Control',         N'มี Process Control'),
    (N'requires_bulk_link',   N'Requires Bulk Lot',       N'ต้องอ้างอิง Lot Bulk'),
    -- relation
    (N'parent_item_id',       N'Parent Item',             N'สินค้าหลัก'),
    (N'child_item_id',        N'Child Item',              N'สินค้าย่อย'),
    (N'relation_type',        N'Relation Type',           N'ประเภทความสัมพันธ์'),
    (N'qty_per',              N'Quantity Per',            N'ปริมาณต่อหน่วย'),
    -- location
    (N'location_id',          N'Location',                N'สถานที่'),
    (N'parent_location_id',   N'Parent Location',         N'สถานที่หลัก'),
    (N'location_type',        N'Location Type',           N'ประเภทสถานที่'),
    (N'location_code',        N'Location Code',           N'รหัสสถานที่'),
    (N'location_name',        N'Location Name',           N'ชื่อสถานที่'),
    (N'flow_code',            N'Flow',                    N'กระบวนการ'),
    (N'scope_location_id',    N'Mapped Location',         N'สถานที่ที่กำหนดสิทธิ์'),
    -- equipment
    (N'equipment_id',         N'Equipment',               N'อุปกรณ์'),
    (N'equipment_code',       N'Equipment Code',          N'รหัสอุปกรณ์'),
    (N'equipment_name',       N'Equipment Name',          N'ชื่ออุปกรณ์'),
    (N'equipment_type',       N'Equipment Type',          N'ประเภทอุปกรณ์'),
    (N'serial_number',        N'Serial Number',           N'หมายเลขเครื่อง'),
    -- user profile
    (N'user_id',              N'User',                    N'ผู้ใช้งาน'),
    (N'full_name_th',         N'Full Name (TH)',          N'ชื่อ-นามสกุล (ไทย)'),
    (N'position',             N'Position',                N'ตำแหน่ง'),
    (N'division',             N'Division',                N'ฝ่าย'),
    (N'signature_attachment_id', N'Signature',            N'ลายเซ็น'),
    (N'is_supervisor',        N'Supervisor',              N'หัวหน้างาน'),
    (N'is_section_manager',   N'Section Manager',         N'ผู้จัดการแผนก'),
    (N'is_qmr',               N'QMR',                     N'QMR'),
    -- config
    (N'config_key',           N'Key',                     N'คีย์'),
    (N'config_value',         N'Value',                   N'ค่า'),
    -- workflow (phase 3)
    (N'workflow_id',          N'Workflow',                N'เวิร์กโฟลว์'),
    (N'workflow_code',        N'Workflow Code',           N'รหัสเวิร์กโฟลว์'),
    (N'workflow_name',        N'Workflow Name',           N'ชื่อเวิร์กโฟลว์'),
    (N'workflow_is_active',   N'Workflow Active',         N'เวิร์กโฟลว์ใช้งาน'),
    (N'entity_type',          N'Entity Type',             N'ประเภทเอกสาร'),
    (N'entity_id',            N'Entity ID',               N'รหัสเอกสาร'),
    (N'step_id',              N'Step',                    N'ขั้นตอน'),
    (N'step_seq',             N'Step No.',                N'ลำดับขั้นตอน'),
    (N'step_code',            N'Step Code',               N'รหัสขั้นตอน'),
    (N'step_name',            N'Step Name',               N'ชื่อขั้นตอน'),
    (N'menu_id',              N'Screen',                  N'หน้าจอ'),
    (N'menu_name',            N'Screen Name',             N'ชื่อหน้าจอ'),
    (N'menu_process',         N'Screen Route',            N'เส้นทางหน้าจอ'),
    (N'is_system',            N'System Step',             N'ขั้นตอนอัตโนมัติ'),
    (N'is_final',             N'Final Step',              N'ขั้นตอนสุดท้าย'),
    (N'transition_id',        N'Transition',              N'การเปลี่ยนขั้นตอน'),
    (N'from_step_id',         N'From Step',               N'จากขั้นตอน'),
    (N'from_step_seq',        N'From Step No.',           N'ลำดับขั้นตอนต้นทาง'),
    (N'from_step_code',       N'From Step Code',          N'รหัสขั้นตอนต้นทาง'),
    (N'from_step_name',       N'From Step Name',          N'ชื่อขั้นตอนต้นทาง'),
    (N'to_step_id',           N'To Step',                 N'ไปยังขั้นตอน'),
    (N'to_step_seq',          N'To Step No.',             N'ลำดับขั้นตอนปลายทาง'),
    (N'to_step_code',         N'To Step Code',            N'รหัสขั้นตอนปลายทาง'),
    (N'to_step_name',         N'To Step Name',            N'ชื่อขั้นตอนปลายทาง'),
    (N'to_step_is_final',     N'Ends Workflow',           N'จบเวิร์กโฟลว์'),
    (N'action_code',          N'Action',                  N'การดำเนินการ'),
    (N'guard_code',           N'Guard Rule',              N'เงื่อนไขตรวจสอบ'),
    (N'requires_esign',       N'E-signature',             N'ต้องลงนามอิเล็กทรอนิกส์'),
    (N'is_entry',             N'Entry Action',            N'การดำเนินการเริ่มต้น'),
    (N'action_log_id',        N'Log ID',                  N'รหัสประวัติ'),
    (N'root_receipt_id',      N'Lot Receipt',             N'ใบรับของล็อต'),
    (N'receipt_number',       N'Receipt Number',          N'เลขที่ใบรับ'),
    (N'lot_number',           N'Lot Number',              N'หมายเลขล็อต'),
    (N'action_date',          N'Action Date',             N'วันที่ดำเนินการ'),
    (N'action_result',        N'Result',                  N'ผลการดำเนินการ'),
    (N'result_value',         N'Result Value',            N'ค่าผล'),
    (N'remark',               N'Remark',                  N'หมายเหตุ'),
    (N'action_by',            N'Action By',               N'ผู้ดำเนินการ'),
    (N'action_by_name',       N'Action By Name',          N'ชื่อผู้ดำเนินการ'),
    (N'is_esigned',           N'E-signed',                N'ลงนามแล้ว'),
    (N'esign_attachment_id',  N'E-signature',             N'ลายเซ็นอิเล็กทรอนิกส์'),
    -- lab configuration (phase 4)
    (N'test_method_id',       N'Test Method',             N'วิธีทดสอบ'),
    (N'method_code',          N'Method Code',             N'รหัสวิธีทดสอบ'),
    (N'test_item_name',       N'Test Item',               N'รายการทดสอบ'),
    (N'method_name',          N'Method Reference',        N'วิธีอ้างอิง'),
    (N'method_is_active',     N'Method Active',           N'วิธีทดสอบใช้งาน'),
    (N'analysis_group',       N'Analysis Group',          N'กลุ่มการวิเคราะห์'),
    (N'result_type',          N'Result Type',             N'ประเภทผล'),
    (N'calc_code',            N'Calculation',             N'สูตรคำนวณ'),
    (N'default_uom_id',       N'Default Unit',            N'หน่วยเริ่มต้น'),
    (N'coa_display_name',     N'COA Name',                N'ชื่อบน COA'),
    (N'legacy_method',        N'Legacy Method',           N'วิธีในระบบเดิม'),
    (N'test_parameter_id',    N'Parameter',               N'พารามิเตอร์'),
    (N'parameter_code',       N'Parameter Code',          N'รหัสพารามิเตอร์'),
    (N'parameter_name',       N'Parameter Name',          N'ชื่อพารามิเตอร์'),
    (N'data_type',            N'Data Type',               N'ชนิดข้อมูล'),
    (N'decimal_places',       N'Decimals',                N'ทศนิยม'),
    (N'is_calculated',        N'Calculated',              N'คำนวณอัตโนมัติ'),
    (N'is_result',            N'Result Field',            N'ช่องผล'),
    (N'sort_order',           N'Order',                   N'ลำดับ'),
    (N'legacy_column',        N'Legacy Column',           N'คอลัมน์ในระบบเดิม'),
    (N'frequency_code',       N'Frequency',               N'ความถี่'),
    (N'period_type',          N'Period',                  N'รอบเวลา'),
    (N'n_every',              N'Every n Lots',            N'ทุก n ล็อต'),
    (N'counter_period',       N'Counter Period',          N'รอบนับล็อต'),
    (N'applies_to',           N'Applies To',              N'ใช้กับ'),
    (N'refer_from_first',     N'Refer to First Lot',      N'อ้างอิงผลล็อตแรก'),
    (N'tubes_pattern',        N'Positive Tubes',          N'จำนวนหลอดบวก'),
    (N'mpn_value',            N'MPN',                     N'ค่า MPN'),
    (N'lower_limit',          N'Lower Limit',             N'ขีดจำกัดล่าง'),
    (N'upper_limit',          N'Upper Limit',             N'ขีดจำกัดบน'),
    (N'spec_id',              N'Spec',                    N'สเปก'),
    (N'stage_code',           N'Stage',                   N'ขั้นตอนการผลิต'),
    (N'version_no',           N'Version',                 N'เวอร์ชัน'),
    (N'prefix_limit',         N'Limit Type',              N'ประเภทเกณฑ์'),
    (N'limit_min',            N'Min',                     N'ค่าต่ำสุด'),
    (N'limit_max',            N'Max',                     N'ค่าสูงสุด'),
    (N'limit_text',           N'Standard Text',           N'เกณฑ์ข้อความ'),
    (N'sampling_type',        N'Sampling Type',           N'ประเภทการสุ่มตัวอย่าง'),
    (N'auto_result_text',     N'Auto Result',             N'ผลอัตโนมัติ'),
    (N'test_days',            N'Test Days',               N'จำนวนวันทดสอบ'),
    (N'coa_display',          N'Show on COA',             N'แสดงบน COA'),
    (N'coa_sequence',         N'COA Order',               N'ลำดับบน COA'),
    (N'coa_limit_text',       N'COA Standard',            N'เกณฑ์บน COA'),
    (N'test_report_active',   N'On Test Report',          N'แสดงในรายงานผล'),
    (N'sequence_no',          N'Sequence',                N'ลำดับ'),
    (N'effective_from',       N'Effective From',          N'มีผลตั้งแต่'),
    (N'effective_to',         N'Effective To',            N'สิ้นสุด'),
    (N'is_current',           N'Current Version',         N'เวอร์ชันปัจจุบัน'),
    -- lab execution (phase 5)
    (N'receipt_id',           N'Receipt',                 N'ใบรับ'),
    (N'receipt_status',       N'Receipt Status',          N'สถานะใบรับ'),
    (N'receipt_step_code',    N'Receipt Step',            N'ขั้นตอนใบรับ'),
    (N'receive_date',         N'Receive Date',            N'วันที่รับ'),
    (N'inbound_order_number', N'Inbound Order',           N'เลขที่ใบสั่งรับ'),
    (N'external_lot',         N'Supplier Lot',            N'ล็อตผู้จำหน่าย'),
    (N'qty_received',         N'Quantity',                N'จำนวนที่รับ'),
    (N'mfg_date',             N'Mfg Date',                N'วันที่ผลิต'),
    (N'expiry_date',          N'Expiry Date',             N'วันหมดอายุ'),
    (N'manufacturer_id',      N'Manufacturer',            N'ผู้ผลิต'),
    (N'manufacturer_name',    N'Manufacturer Name',       N'ชื่อผู้ผลิต'),
    (N'line_code',            N'Line',                    N'ไลน์ผลิต'),
    (N'shift_code',           N'Shift',                   N'กะ'),
    (N'parent_receipt_id',    N'Bulk Lot Receipt',        N'ใบรับล็อต Bulk'),
    (N'refer_receipt_id',     N'Refer Lot Receipt',       N'ใบรับล็อตอ้างอิง'),
    (N'sampling_plan_item_id', N'Sampling Point',         N'จุดเก็บตัวอย่าง'),
    (N'seq_in_year',          N'Lot No. in Year',         N'ลำดับล็อตในปี'),
    (N'chk_appearance',       N'Appearance Issue',        N'ลักษณะผิดปกติ'),
    (N'chk_contaminant',      N'Contaminant',             N'พบสิ่งปนเปื้อน'),
    (N'chk_metal',            N'Metal',                   N'พบโลหะ'),
    (N'coa_status',           N'COA Status',              N'สถานะ COA'),
    (N'analysis_status',      N'Analysis Status',         N'สถานะการวิเคราะห์'),
    (N'tests_total',          N'Tests',                   N'จำนวนการทดสอบ'),
    (N'tests_closed',         N'Tests Closed',            N'ทดสอบเสร็จ'),
    (N'tests_failed',         N'Tests Failed',            N'ไม่ผ่าน'),
    (N'is_hold',              N'Hold',                    N'พักไว้'),
    (N'qmr_status',           N'QMR Status',              N'สถานะ QMR'),
    (N'qmr_by',               N'QMR By',                  N'QMR โดย'),
    (N'qmr_date',             N'QMR Date',                N'วันที่ QMR'),
    (N'current_step_id',      N'Current Step',            N'ขั้นตอนปัจจุบัน'),
    (N'legacy_table',         N'Legacy Table',            N'ตารางระบบเดิม'),
    (N'sample_id',            N'Sample',                  N'ตัวอย่าง'),
    (N'sample_number',        N'Sample Number',           N'เลขที่ตัวอย่าง'),
    (N'plate_no',             N'Plate No.',               N'หมายเลขเพลท'),
    (N'qc_center_status',     N'QC Center Status',        N'สถานะ QC Center'),
    (N'scan_by',              N'Scanned By',              N'ผู้สแกน'),
    (N'scan_date',            N'Scan Date',               N'วันที่สแกน'),
    (N'document_review_id',   N'COA Review',              N'การตรวจ COA'),
    (N'review_type',          N'Review Type',             N'ประเภทการตรวจ'),
    (N'review_result',        N'Review Result',           N'ผลการตรวจ'),
    (N'test_id',              N'Test',                    N'การทดสอบ'),
    (N'test_origin',          N'Origin',                  N'ที่มา'),
    (N'retest_of_id',         N'Retest Of',               N'ทดสอบซ้ำของ'),
    (N'refer_test_id',        N'Refer Test',              N'ผลอ้างอิงจาก'),
    (N'result_text',          N'Result Text',             N'ผล (ข้อความ)'),
    (N'result_qualifier',     N'Qualifier',               N'สัญลักษณ์ผล'),
    (N'judgement',            N'Judgement',               N'ผลการตัดสิน'),
    (N'due_date',             N'Due Date',                N'กำหนดเสร็จ'),
    (N'spec_version_no',      N'Spec Version',            N'เวอร์ชันสเปก'),
    (N'test_step_code',       N'Test Step',               N'ขั้นตอนการทดสอบ'),
    (N'trace_key',            N'Key',                     N'คีย์'),
    (N'test_run_id',          N'Test Run',                N'รอบการทดสอบ'),
    (N'run_no',               N'Run No.',                 N'รอบที่'),
    (N'is_repeat',            N'Repeat',                  N'ทดสอบซ้ำ'),
    (N'test_by',              N'Tested By',               N'ผู้ทดสอบ'),
    (N'test_date',            N'Test Date',               N'วันที่ทดสอบ'),
    (N'run_source',           N'Source',                  N'แหล่งข้อมูล'),
    (N'run_status',           N'Run Status',              N'สถานะรอบ'),
    (N'replicate_no',         N'Replicate',               N'ซ้ำที่'),
    (N'value_number',         N'Value',                   N'ค่า'),
    (N'value_text',           N'Value Text',              N'ค่า (ข้อความ)'),
    -- production / outbox (phase 6)
    (N'receive_year',         N'Receive Year',            N'ปีที่รับ'),
    (N'outbox_id',            N'Outbox ID',               N'รหัสรายการส่ง'),
    (N'event_type',           N'Event',                   N'เหตุการณ์'),
    (N'aggregate_id',         N'Reference ID',            N'รหัสอ้างอิง'),
    (N'idempotency_key',      N'Idempotency Key',         N'คีย์ป้องกันส่งซ้ำ'),
    (N'payload_json',         N'Payload',                 N'ข้อมูลที่ส่ง'),
    (N'outbox_status',        N'Send Status',             N'สถานะการส่ง'),
    (N'attempts',             N'Attempts',                N'จำนวนครั้งที่ส่ง'),
    (N'next_attempt_date',    N'Next Attempt',            N'ส่งครั้งถัดไป'),
    (N'last_error',           N'Last Error',              N'ข้อผิดพลาดล่าสุด'),
    (N'sent_date',            N'Sent Date',               N'วันที่ส่งสำเร็จ'),
    (N'age_minutes',          N'Age (min)',               N'อายุรายการ (นาที)'),
    -- customer COA (phase 7)
    (N'template_id',          N'Template ID',             N'รหัสอ้างอิงแม่แบบ'),
    (N'template_code',        N'COA Format',              N'รูปแบบ COA'),
    (N'template_name',        N'Format Name',             N'ชื่อรูปแบบ COA'),
    (N'report_code',          N'Report',                  N'รายงานที่ใช้พิมพ์'),
    (N'customer_id',          N'Customer',                N'ลูกค้า'),
    (N'customer_code',        N'Customer Code',           N'รหัสลูกค้า'),
    (N'customer_name',        N'Customer',                N'ลูกค้า'),
    (N'template_item_id',     N'Template Line ID',        N'รหัสอ้างอิงรายการแม่แบบ'),
    (N'line_type',            N'Line Type',               N'ประเภทรายการ'),
    (N'line_label',           N'Item',                    N'รายการ'),
    (N'line_value',           N'Default Result',          N'ผลเริ่มต้น'),
    (N'spec_text',            N'Standard',                N'เกณฑ์มาตรฐาน'),
    (N'unit_text',            N'Unit',                    N'หน่วย'),
    (N'certificate_id',       N'Certificate ID',          N'รหัสอ้างอิงใบ COA'),
    (N'certificate_number',   N'COA No.',                 N'เลขที่ COA'),
    (N'certificate_status',   N'COA Status',              N'สถานะ COA'),
    (N'certificate_line_key', N'Line Key',                N'รหัสอ้างอิงรายการ'),
    (N'issue_date',           N'Issue Date',              N'วันที่ออก'),
    (N'invoice_no',           N'Invoice No.',             N'เลขที่ใบแจ้งหนี้'),
    (N'packing_size',         N'Packing Size',            N'ขนาดบรรจุ'),
    (N'qty',                  N'Quantity',                N'จำนวน'),
    (N'product_name',         N'Product Name',            N'ชื่อสินค้าบน COA'),
    (N'line_no',              N'No.',                     N'ลำดับ'),
    (N'line_source',          N'Source',                  N'ที่มาของผล'),
    (N'source_receipt_number', N'Source Receipt No.',     N'เลขที่ใบรับที่มาของผล'),
    (N'source_lot_number',    N'Source Lot',              N'ล็อตที่มาของผล'),
    (N'lot_released',         N'Lot Released',            N'ล็อตปล่อยแล้ว'),
    (N'line_count',           N'Lines',                   N'จำนวนรายการ'),
    (N'missing_results',      N'Missing Results',         N'รายการที่ยังไม่มีผล'),
    (N'is_complete',          N'Ready to Submit',         N'พร้อมส่ง'),
    (N'certificates',         N'COAs',                    N'จำนวน COA'),
    (N'default_template_code', N'Default COA Format',     N'รูปแบบ COA เริ่มต้น'),
    (N'reviewed_by',          N'Reviewed By',             N'ผู้ตรวจสอบ'),
    (N'reviewed_date',        N'Reviewed Date',           N'วันที่ตรวจสอบ'),
    (N'approved_by',          N'Approved By',             N'ผู้อนุมัติ'),
    (N'approved_by_name',     N'Approver Name',           N'ชื่อผู้อนุมัติ'),
    (N'approved_date',        N'Approved Date',           N'วันที่อนุมัติ'),
    (N'approve_esign_attachment_id', N'Approval E-signature', N'ลายเซ็นอิเล็กทรอนิกส์ผู้อนุมัติ');

DECLARE @wanted TABLE (resource_group nvarchar(50), resource_name nvarchar(50), PRIMARY KEY (resource_group, resource_name));
INSERT @wanted
SELECT OBJECT_NAME(c.object_id), c.name
FROM @object o
JOIN sys.columns c ON c.object_id = OBJECT_ID(o.object_name)
WHERE c.is_hidden = 0 AND TYPE_NAME(c.system_type_id) <> 'timestamp';

IF EXISTS (SELECT 1 FROM @object WHERE OBJECT_ID(object_name) IS NULL)
BEGIN RAISERROR(N'060_sec_resource: an object in @object does not exist', 16, 1); RETURN; END

DECLARE @missing nvarchar(max) =
    (SELECT STRING_AGG(CAST(x.resource_name AS nvarchar(max)), N', ') WITHIN GROUP (ORDER BY x.resource_name)
     FROM (SELECT DISTINCT w.resource_name FROM @wanted w
           WHERE NOT EXISTS (SELECT 1 FROM @label l WHERE l.column_name = w.resource_name)) x);
IF @missing IS NOT NULL
BEGIN
    PRINT CONCAT(N'columns without label: ', @missing);
    RAISERROR(N'060_sec_resource: some columns have no label - see the list above', 16, 1);
    RETURN;
END

MERGE sec.t_com_resource AS t
USING (
    SELECT w.resource_group, w.resource_name, l.en, l.th
    FROM @wanted w JOIN @label l ON l.column_name = w.resource_name
) AS s
   ON t.app_id = @app_id AND t.platform = 'WEB' AND t.resource_group = s.resource_group AND t.resource_name = s.resource_name
WHEN MATCHED AND (ISNULL(t.resource_en, N'') <> s.en OR ISNULL(t.resource_th, N'') <> s.th OR t.is_active = 0) THEN
    UPDATE SET resource_en = s.en, resource_th = s.th, is_active = 1
WHEN NOT MATCHED THEN
    INSERT (app_id, platform, resource_group, resource_name, resource_en, resource_th, is_active, micro_service_name, create_by)
    VALUES (@app_id, 'WEB', s.resource_group, s.resource_name, s.en, s.th, 1, 'LIMS', N'seed');
