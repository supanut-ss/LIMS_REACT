/* 130_mst_config.sql - settings in mst.t_com_config (idempotent, natural key config_key).
   Only keys that the core needs and whose value is known are seeded; an existing value is NOT overwritten (it may
   have been changed on a screen), only a missing key is added and the description kept current.
   No secrets here (design: secrets live in the service configuration / secret store).

   Running-number definitions RUNNING.<type> (format of mst.usp_mst_running_next):
     the legacy generators build  <prefix> + yyyyMMdd + <zero padded counter> + <suffix>, reset per day
     (usp_inbound_generate_running_order, usp_bulk_receive_generate_running, usp_sw_*_generate_running);
     prefixes come from t_wms_rule PREFIX_*_FOR_RUNNING on .117, not reachable now. The masks below keep that
     shape with PROVISIONAL prefixes - confirm prefix and width with legacy before the module phase goes live
     (receipt / sample: phase 5, sampling plan: phase 8, certificate: phase 7). */
SET NOCOUNT ON;

MERGE mst.t_com_config AS t
USING (VALUES
    ('RUNNING.RECEIPT',       N'RC{yyyy}{MM}{dd}{0000}', N'Lab receipt number (lab.t_lab_receipt.receipt_number) - PROVISIONAL prefix, daily reset'),
    ('RUNNING.SAMPLE',        N'SM{yyyy}{MM}{dd}{0000}', N'Sample number (lab.t_lab_sample.sample_number) - PROVISIONAL prefix, daily reset'),
    ('RUNNING.SAMPLING_PLAN', N'SP{yyyy}{MM}{dd}{000}',  N'Sampling plan number (lab.t_lab_sampling_plan.plan_number) - PROVISIONAL prefix, daily reset'),
    ('RUNNING.CERTIFICATE',   N'COA{yyyy}{MM}{0000}',    N'Customer COA number (coa.t_coa_certificate.certificate_number) - PROVISIONAL prefix, monthly reset')
) AS s (config_key, config_value, description)
   ON t.config_key = s.config_key
WHEN MATCHED AND ISNULL(t.description, N'') <> s.description THEN
    UPDATE SET description = s.description, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (config_key, config_value, description, create_by) VALUES (s.config_key, s.config_value, s.description, N'seed');
