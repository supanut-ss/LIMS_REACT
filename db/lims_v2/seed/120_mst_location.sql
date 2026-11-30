/* 120_mst_location.sql - warehouses that carry a legacy flow (idempotent, natural key location_type + location_code).
   These are the wh_id values the legacy code hard-codes (design section 4: 'RM' / 'PM' / 'JP' / 'JP(FG)');
   their behaviour now comes from flow_code. The other legacy warehouses (t_wms_wh has 11 rows: SP1, SP2, SP3, EX1,
   EX2 ... map to buildings A, B, SP3, D, E in the legacy reports) and all buildings / lines / points are loaded by
   the phase 11 ETL - until then the DEV test data provides examples. Names are provisional. */
SET NOCOUNT ON;

MERGE mst.t_mst_location AS t
USING (VALUES
    ('WH', N'RM',     N'RM warehouse',     'RM'),
    ('WH', N'PM',     N'PM warehouse',     'PM'),
    ('WH', N'JP',     N'JP warehouse',     'JP'),
    ('WH', N'JP(FG)', N'JP FG warehouse',  'JP(FG)')
) AS s (location_type, location_code, location_name, flow_code)
   ON t.location_type = s.location_type AND t.location_code = s.location_code
WHEN MATCHED AND (ISNULL(t.flow_code, '') <> s.flow_code OR t.is_active = 0) THEN
    UPDATE SET flow_code = s.flow_code, is_active = 1, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (parent_location_id, location_type, location_code, location_name, flow_code, is_active, create_by)
    VALUES (NULL, s.location_type, s.location_code, s.location_name, s.flow_code, 1, N'seed');
