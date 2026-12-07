/* 070_sec_barcode_fg.sql - QR format of the FG pallet / carton label checked at FG receive (BR-08), idempotent.
   sec.t_com_barcode_format (platform table, separator '|'; data_type 1 STRING, 2 DECIMAL, 3 DATE, 4 TIME).
   Legacy (Production/FGReceive.aspx.cs txtQrscan_TextEnterChanged) splits the QR into exactly 12 fields, e.g.
     202210250016|JP(FG)|RetortNo.1|F059|2510221102|24/10/2022|24/11/2024|1Pouch|Chemical||102|1
   and compares inbound order, warehouse, line, item, lot, packing machine and shift with the receipt.
   tag_function = LIMS_FG_QR (the platform mobile SP lists only its own WCS functions; the LIMS API reads this one).
   Natural key: tag_function + tag_sequence. */
SET NOCOUNT ON;

MERGE sec.t_com_barcode_format AS t
USING (VALUES
    (1,  'inbound_order_number', 1, NULL,         'YES'),
    (2,  'warehouse',            1, NULL,         'YES'),
    (3,  'line',                 1, NULL,         'YES'),
    (4,  'item_number',          1, NULL,         'YES'),
    (5,  'lot_number',           1, NULL,         'YES'),
    (6,  'mfg_date',             3, N'dd/MM/yyyy', 'YES'),
    (7,  'expiry_date',          3, N'dd/MM/yyyy', 'YES'),
    (8,  'amount',               1, NULL,         'NO'),
    (9,  'analysis',             1, NULL,         'NO'),
    (10, 'packing_machine',      1, NULL,         'NO'),
    (11, 'bulk_lot_number',      1, NULL,         'NO'),
    (12, 'shift',                1, NULL,         'YES')
) AS s (tag_sequence, tag_name, data_type, format, required)
   ON t.tag_function = 'LIMS_FG_QR' AND t.tag_sequence = s.tag_sequence
WHEN MATCHED AND (ISNULL(t.tag_name, '') <> s.tag_name OR ISNULL(t.data_type, -1) <> s.data_type OR ISNULL(t.format, N'') <> ISNULL(s.format, N'')
                  OR ISNULL(t.required, N'') <> s.required OR t.is_active <> N'YES') THEN
    UPDATE SET tag_name = s.tag_name, data_type = s.data_type, format = s.format, required = s.required, is_active = N'YES',
               update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (tag_function, tag_name, tag_sequence, data_type, format, required, is_active, create_by, create_date)   -- no default on create_date in the WCS copy
    VALUES ('LIMS_FG_QR', s.tag_name, s.tag_sequence, s.data_type, s.format, s.required, N'YES', N'seed', GETDATE());
