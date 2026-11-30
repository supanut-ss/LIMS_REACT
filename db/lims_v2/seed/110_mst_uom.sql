/* 110_mst_uom.sql - units of measure (idempotent, natural key uom_code).
   PROVISIONAL list: the legacy t_lims_uom (9 rows) on 10.10.60.117 is not reachable now. These are the units the
   lab forms and specs of the design use; phase 11 ETL maps the legacy units onto uom_code and adds the missing ones. */
SET NOCOUNT ON;

MERGE mst.t_mst_uom AS t
USING (VALUES
    ('KG',     N'Kilogram',                  'MASS'),
    ('G',      N'Gram',                      'MASS'),
    ('MG',     N'Milligram',                 'MASS'),
    ('L',      N'Litre',                     'VOLUME'),
    ('ML',     N'Millilitre',                'VOLUME'),
    ('PCS',    N'Piece',                     'COUNT'),
    ('PACK',   N'Pack',                      'COUNT'),
    ('BOX',    N'Box',                       'COUNT'),
    ('%',      N'Percent',                   'CONC'),
    ('PPM',    N'Parts per million',         'CONC'),
    ('CFU/G',  N'Colony forming units per g', 'CONC'),
    ('CFU/ML', N'Colony forming units per ml','CONC'),
    ('MPN/G',  N'Most probable number per g','CONC'),
    ('PH',     N'pH',                        'CONC')
) AS s (uom_code, uom_name, uom_class)
   ON t.uom_code = s.uom_code
WHEN MATCHED AND (t.uom_name <> s.uom_name OR ISNULL(t.uom_class, '') <> s.uom_class) THEN
    UPDATE SET uom_name = s.uom_name, uom_class = s.uom_class, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (uom_code, uom_name, uom_class, is_active, create_by) VALUES (s.uom_code, s.uom_name, s.uom_class, 1, N'seed');
