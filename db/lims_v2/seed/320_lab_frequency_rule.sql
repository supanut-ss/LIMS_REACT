/* 320_lab_frequency_rule.sql - test frequency rules (BR-01 / BR-02), idempotent, natural key frequency_code.
   The codes are the legacy frequency_type values (QAQC/QCCenter.aspx.cs, QCFG/QCCenterFG.aspx.cs):
     always                : 1/L, 1/1L, 1/M (Com)
     first lot of a period : 1/Y (year), 1/M (month), 1/W (week = GetWeekOfYear FirstDay/Monday), 1/L* (first lot of the
                             receive day whose lot number ends with 01), 1/D (first lot of the mfg date, Bulk/FG)
                             - the other lots get a refer test with the first lot's result (BR-02)
     every n-th lot        : 1/5L, 1/10L, 1/30L (n-th lot of the year by the year counter, plus the first lot; Bulk/FG)
   counter_period = the lab.t_lab_frequency_counter period the rule reads (lab.fn_lab_period_key);
   the counter scope follows the receipt stage (RM/PM/JP item + partner, Bulk/FG item + location + line). */
SET NOCOUNT ON;

MERGE lab.t_lab_frequency_rule AS t
USING (VALUES
    ('1/L',       'LOT',          NULL, NULL, 'ALL',        0, N'Every lot'),
    ('1/1L',      'LOT',          NULL, NULL, 'ALL',        0, N'Every lot (legacy synonym of 1/L)'),
    ('1/M (Com)', 'LOT',          NULL, NULL, 'ALL',        0, N'Every lot (legacy name; applied like 1/L)'),
    ('1/Y',       'YEAR',         NULL, 'Y',  'ALL',        1, N'First lot of the year; later lots refer to it'),
    ('1/M',       'MONTH',        NULL, 'M',  'ALL',        1, N'First lot of the month; later lots refer to it'),
    ('1/W',       'WEEK',         NULL, 'W',  'ALL',        1, N'First lot of the week (week 1 starts 1 January, weeks start Monday); later lots refer to it'),
    ('1/L*',      'SUPPLIER_DAY', NULL, 'S',  'ALL',        1, N'First lot of the receive day whose lot number ends with 01; later lots of the day refer to it'),
    ('1/D',       'DAY',          NULL, 'D',  'PRODUCTION', 1, N'First lot of the mfg date (Bulk / FG); later lots of the date refer to it'),
    ('1/5L',      'NTH_LOT',      5,    'Y',  'PRODUCTION', 0, N'First lot of the year and every 5th lot (Bulk / FG)'),
    ('1/10L',     'NTH_LOT',      10,   'Y',  'PRODUCTION', 0, N'First lot of the year and every 10th lot (Bulk / FG)'),
    ('1/30L',     'NTH_LOT',      30,   'Y',  'PRODUCTION', 0, N'First lot of the year and every 30th lot (Bulk / FG)')
) AS s (frequency_code, period_type, n_every, counter_period, applies_to, refer_from_first, description)
   ON t.frequency_code = s.frequency_code
WHEN MATCHED AND (t.period_type <> s.period_type OR ISNULL(t.n_every, -1) <> ISNULL(s.n_every, -1)
                  OR ISNULL(t.counter_period, '') <> ISNULL(s.counter_period, '') OR t.applies_to <> s.applies_to
                  OR t.refer_from_first <> s.refer_from_first OR ISNULL(t.description, N'') <> s.description) THEN
    UPDATE SET period_type = s.period_type, n_every = s.n_every, counter_period = s.counter_period, applies_to = s.applies_to,
               refer_from_first = s.refer_from_first, description = s.description, update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (frequency_code, period_type, n_every, counter_period, applies_to, refer_from_first, description, create_by)
    VALUES (s.frequency_code, s.period_type, s.n_every, s.counter_period, s.applies_to, s.refer_from_first, s.description, N'seed');
