/* testdata/mst/010_mst_testdata.sql - DEV demo master data (loaded with Reset-LimsLocalDb.ps1 -WithTestData).
   Invented values in the legacy shape (not copied from LIMS_NK): 10 partners, production warehouses / buildings /
   lines / sampling points, 4 packing machines, 22 items (RM, PM, BULK, FG incl. fresh food and no-bulk-link FG),
   QC profiles, approved suppliers, bulk -> FG links, dev user profiles and data scope. Idempotent (natural keys). */
SET NOCOUNT ON;

/* ---- partners */
MERGE mst.t_mst_partner AS t
USING (VALUES
    ('SUPPLIER',     N'SUP001', N'Siam Spice Trading Co., Ltd.',        'TH'),
    ('SUPPLIER',     N'SUP002', N'Bangkok Flour Mill Co., Ltd.',        'TH'),
    ('SUPPLIER',     N'SUP003', N'Thai Sugar Industry PCL',             'TH'),
    ('SUPPLIER',     N'SUP004', N'Eastern Packaging Co., Ltd.',         'TH'),
    ('SUPPLIER',     N'SUP005', N'Global Flavours Pte. Ltd.',           'SG'),
    ('SUPPLIER',     N'SUP006', N'Fresh Farm Produce Co., Ltd.',        'TH'),
    ('MANUFACTURER', N'MFG001', N'Spice Processing Plant Chiang Mai',   'TH'),
    ('MANUFACTURER', N'MFG002', N'Flavour Works Malaysia Sdn. Bhd.',    'MY'),
    ('CUSTOMER',     N'CUS001', N'Retail Customer A Co., Ltd.',         'TH'),
    ('CUSTOMER',     N'CUS002', N'Export Customer B Inc.',              'JP')
) AS s (partner_type, partner_code, partner_name, country_code)
   ON t.partner_type = s.partner_type AND t.partner_code = s.partner_code
WHEN NOT MATCHED THEN
    INSERT (partner_type, partner_code, partner_name, country_code, create_by)
    VALUES (s.partner_type, s.partner_code, s.partner_name, s.country_code, N'testdata');

UPDATE m SET parent_partner_id = s.partner_id
FROM mst.t_mst_partner m
JOIN (VALUES (N'MFG001', N'SUP001'), (N'MFG002', N'SUP005')) v (mfg, sup) ON m.partner_type = 'MANUFACTURER' AND m.partner_code = v.mfg
JOIN mst.t_mst_partner s ON s.partner_type = 'SUPPLIER' AND s.partner_code = v.sup
WHERE ISNULL(m.parent_partner_id, 0) <> s.partner_id;

/* ---- locations: production warehouses -> buildings -> lines -> sampling points (parents first) */
DECLARE @loc TABLE (seq int PRIMARY KEY, parent_type varchar(10) NULL, parent_code nvarchar(50) NULL,
                    location_type varchar(10), location_code nvarchar(50), location_name nvarchar(200), flow_code varchar(20) NULL);
INSERT @loc VALUES
    (1,  NULL, NULL,              'WH',       N'SP1',        N'Seasoning production 1', 'BULK'),
    (2,  NULL, NULL,              'WH',       N'SP2',        N'Seasoning production 2', 'BULK'),
    (3,  NULL, NULL,              'WH',       N'EX1',        N'Extrusion production 1', 'FG'),
    (4,  'WH', N'SP1',            'BUILDING', N'A',          N'Building A',             NULL),
    (5,  'WH', N'SP2',            'BUILDING', N'B',          N'Building B',             NULL),
    (6,  'WH', N'EX1',            'BUILDING', N'D',          N'Building D',             NULL),
    (7,  'BUILDING', N'A',        'LINE',     N'A-L01',      N'Building A line 1',      NULL),
    (8,  'BUILDING', N'A',        'LINE',     N'A-L02',      N'Building A line 2',      NULL),
    (9,  'BUILDING', N'B',        'LINE',     N'B-L01',      N'Building B line 1',      NULL),
    (10, 'BUILDING', N'D',        'LINE',     N'D-L01',      N'Building D line 1',      NULL),
    (11, 'LINE', N'A-L01',        'POINT',    N'A-L01-P01',  N'Mixer surface',          NULL),
    (12, 'LINE', N'A-L01',        'POINT',    N'A-L01-P02',  N'Filling nozzle',         NULL),
    (13, 'LINE', N'D-L01',        'POINT',    N'D-L01-P01',  N'Conveyor belt',          NULL),
    (14, 'BUILDING', N'A',        'AREA',     N'A-WW',       N'Building A waste water', NULL);

DECLARE @seq int = 1, @max int = (SELECT MAX(seq) FROM @loc);
WHILE @seq <= @max
BEGIN
    INSERT mst.t_mst_location (parent_location_id, location_type, location_code, location_name, flow_code, create_by)
    SELECT p.location_id, l.location_type, l.location_code, l.location_name, l.flow_code, N'testdata'
    FROM @loc l
    LEFT JOIN mst.t_mst_location p ON p.location_type = l.parent_type AND p.location_code = l.parent_code
    WHERE l.seq = @seq
      AND NOT EXISTS (SELECT 1 FROM mst.t_mst_location x WHERE x.location_type = l.location_type AND x.location_code = l.location_code);
    SET @seq += 1;
END

/* ---- packing machines */
INSERT mst.t_mst_equipment (equipment_code, equipment_name, equipment_type, serial_number, location_id, create_by)
SELECT v.code, v.name, 'PACKING_MACHINE', v.serial, l.location_id, N'testdata'
FROM (VALUES (N'PK-A01', N'Packing machine A01', N'SN-A01-2021', N'A-L01'),
             (N'PK-A02', N'Packing machine A02', N'SN-A02-2021', N'A-L02'),
             (N'PK-B01', N'Packing machine B01', N'SN-B01-2022', N'B-L01'),
             (N'PK-D01', N'Packing machine D01', N'SN-D01-2023', N'D-L01')) v (code, name, serial, line)
JOIN mst.t_mst_location l ON l.location_type = 'LINE' AND l.location_code = v.line
WHERE NOT EXISTS (SELECT 1 FROM mst.t_mst_equipment e WHERE e.equipment_code = v.code);

/* ---- items with QC profile flags
   fresh = is_fresh_food (BR-04), bulk_link = requires_bulk_link (BR-08: two FG without bulk link) */
DECLARE @item TABLE (item_number nvarchar(50) PRIMARY KEY, item_name nvarchar(500), item_type varchar(10), uom varchar(20),
                     shelf int, requires_coa bit, allergen bit, fresh bit, bulk_link bit, risk varchar(20), process_control bit);
INSERT @item VALUES
    (N'RM-0001', N'Black pepper powder',        'RM',   'KG',  365, 1, 0, 0, 1, 'NORMAL', 0),
    (N'RM-0002', N'Wheat flour',                'RM',   'KG',  180, 1, 1, 0, 1, 'NORMAL', 0),
    (N'RM-0003', N'Refined sugar',              'RM',   'KG',  730, 1, 0, 0, 1, 'LOW',    0),
    (N'RM-0004', N'Garlic powder',              'RM',   'KG',  365, 1, 0, 0, 1, 'NORMAL', 0),
    (N'RM-0005', N'Fresh garlic',               'RM',   'KG',   14, 0, 0, 1, 1, 'NORMAL', 0),
    (N'RM-0006', N'Fresh shallot',              'RM',   'KG',   14, 0, 0, 1, 1, 'NORMAL', 0),
    (N'RM-0007', N'Soy sauce powder',           'RM',   'KG',  365, 1, 1, 0, 1, 'SPECIAL_LOW', 0),
    (N'RM-0008', N'Chicken flavour',            'RM',   'KG',  365, 1, 0, 0, 1, 'NORMAL', 0),
    (N'PM-0001', N'Laminated film 120 mm',      'PM',   'KG',  NULL, 1, 0, 0, 1, 'NORMAL', 0),
    (N'PM-0002', N'Carton box 12 x 500 g',      'PM',   'PCS', NULL, 0, 0, 0, 1, 'LOW',    0),
    (N'PM-0003', N'PE bag 25 kg',               'PM',   'PCS', NULL, 0, 0, 0, 1, 'LOW',    0),
    (N'BK-0001', N'Seasoning bulk spicy',       'BULK', 'KG',   90, 0, 1, 0, 1, 'NORMAL', 1),
    (N'BK-0002', N'Seasoning bulk original',    'BULK', 'KG',   90, 0, 1, 0, 1, 'NORMAL', 1),
    (N'BK-0003', N'Seasoning bulk chicken',     'BULK', 'KG',   90, 0, 0, 0, 1, 'NORMAL', 1),
    (N'BK-0004', N'Extruded base',              'BULK', 'KG',   30, 0, 1, 0, 1, 'NORMAL', 1),
    (N'FG-0001', N'Spicy seasoning 500 g',      'FG',   'PACK', 365, 0, 1, 0, 1, 'NORMAL', 1),
    (N'FG-0002', N'Spicy seasoning 1 kg',       'FG',   'PACK', 365, 0, 1, 0, 1, 'NORMAL', 1),
    (N'FG-0003', N'Original seasoning 500 g',   'FG',   'PACK', 365, 0, 1, 0, 1, 'NORMAL', 1),
    (N'FG-0004', N'Chicken seasoning 500 g',    'FG',   'PACK', 365, 0, 0, 0, 1, 'NORMAL', 1),
    (N'FG-0005', N'Extruded snack 60 g',        'FG',   'PACK', 180, 0, 1, 0, 1, 'NORMAL', 1),
    (N'FG-0006', N'Repacked pepper 100 g',      'FG',   'PACK', 365, 0, 0, 0, 0, 'NORMAL', 0),
    (N'FG-0007', N'Repacked sugar 1 kg',        'FG',   'PACK', 730, 0, 0, 0, 0, 'LOW',    0);

INSERT mst.t_mst_item (item_number, item_name, item_type, base_uom_id, shelf_life_days, create_by)
SELECT i.item_number, i.item_name, i.item_type, u.uom_id, i.shelf, N'testdata'
FROM @item i JOIN mst.t_mst_uom u ON u.uom_code = i.uom
WHERE NOT EXISTS (SELECT 1 FROM mst.t_mst_item x WHERE x.item_number = i.item_number);

INSERT mst.t_mst_item_qc_profile (item_id, requires_coa, requires_analysis, is_allergen, risk_level, is_fresh_food,
                                  has_process_control, requires_bulk_link, create_by)
SELECT m.item_id, i.requires_coa, 1, i.allergen, i.risk, i.fresh, i.process_control, i.bulk_link, N'testdata'
FROM @item i JOIN mst.t_mst_item m ON m.item_number = i.item_number
WHERE NOT EXISTS (SELECT 1 FROM mst.t_mst_item_qc_profile p WHERE p.item_id = m.item_id);

/* ---- approved suppliers per RM / PM */
INSERT mst.t_mst_item_partner (item_id, partner_id, create_by)
SELECT m.item_id, p.partner_id, N'testdata'
FROM (VALUES (N'RM-0001', N'SUP001'), (N'RM-0001', N'SUP005'), (N'RM-0002', N'SUP002'), (N'RM-0003', N'SUP003'),
             (N'RM-0004', N'SUP001'), (N'RM-0005', N'SUP006'), (N'RM-0006', N'SUP006'), (N'RM-0007', N'SUP005'),
             (N'RM-0008', N'SUP005'), (N'PM-0001', N'SUP004'), (N'PM-0002', N'SUP004'), (N'PM-0003', N'SUP004')) v (item, sup)
JOIN mst.t_mst_item m ON m.item_number = v.item
JOIN mst.t_mst_partner p ON p.partner_type = 'SUPPLIER' AND p.partner_code = v.sup
WHERE NOT EXISTS (SELECT 1 FROM mst.t_mst_item_partner x WHERE x.item_id = m.item_id AND x.partner_id = p.partner_id);

/* ---- bulk -> FG */
INSERT mst.t_mst_item_relation (parent_item_id, child_item_id, relation_type, qty_per, create_by)
SELECT b.item_id, f.item_id, 'BULK_FG', v.qty, N'testdata'
FROM (VALUES (N'BK-0001', N'FG-0001', 0.5), (N'BK-0001', N'FG-0002', 1.0), (N'BK-0002', N'FG-0003', 0.5),
             (N'BK-0003', N'FG-0004', 0.5), (N'BK-0004', N'FG-0005', 0.06)) v (bulk_item, fg_item, qty)
JOIN mst.t_mst_item b ON b.item_number = v.bulk_item
JOIN mst.t_mst_item f ON f.item_number = v.fg_item
WHERE NOT EXISTS (SELECT 1 FROM mst.t_mst_item_relation x
                  WHERE x.parent_item_id = b.item_id AND x.child_item_id = f.item_id AND x.relation_type = 'BULK_FG');

/* ---- dev users (created by Set-LimsDevSecurity.ps1): profile + data scope */
INSERT mst.t_mst_user_profile (user_id, full_name_th, position, is_supervisor, is_qmr, create_by)
SELECT u.user_id, CONCAT(N'ผู้ทดสอบ ', ug.name), ug.name,
       CASE WHEN ug.name LIKE N'%SUPERVISOR' THEN 1 ELSE 0 END, CASE WHEN ug.name = N'QMR' THEN 1 ELSE 0 END, N'testdata'
FROM sec.t_com_user u
JOIN sec.t_com_user_group ug ON ug.user_group_id = u.user_group_id
WHERE u.user_id LIKE N'dev[_]%'
  AND NOT EXISTS (SELECT 1 FROM mst.t_mst_user_profile p WHERE p.user_id = u.user_id);

INSERT mst.t_mst_user_location (user_id, location_id, create_by)
SELECT v.user_id, l.location_id, N'testdata'
FROM (VALUES
    (N'dev_wh_receiver',     'WH', N'RM'), (N'dev_wh_receiver', 'WH', N'PM'),
    (N'dev_wh_supervisor',   'WH', N'RM'), (N'dev_wh_supervisor', 'WH', N'PM'), (N'dev_wh_supervisor', 'WH', N'JP'),
    (N'dev_prod_receiver',   'WH', N'SP1'),
    (N'dev_prod_supervisor', 'WH', N'SP1'), (N'dev_prod_supervisor', 'WH', N'SP2'), (N'dev_prod_supervisor', 'WH', N'EX1'),
    (N'dev_sw_receiver',     'BUILDING', N'A'),
    (N'dev_sw_supervisor',   'BUILDING', N'A'), (N'dev_sw_supervisor', 'BUILDING', N'D')
) v (user_id, location_type, location_code)
JOIN mst.t_mst_location l ON l.location_type = v.location_type AND l.location_code = v.location_code
WHERE EXISTS (SELECT 1 FROM sec.t_com_user u WHERE u.user_id = v.user_id)
  AND NOT EXISTS (SELECT 1 FROM mst.t_mst_user_location x WHERE x.user_id = v.user_id AND x.location_id = l.location_id);
