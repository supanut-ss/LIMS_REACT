/* lab.fn_lab_period_key - period key of lab.t_lab_frequency_counter (design section 6.2), inline TVF (no scalar UDF).
     Y -> yyyy            M -> yyyy-MM
     W -> yyyy-Www        week = .NET Calendar.GetWeekOfYear(date, CalendarWeekRule.FirstDay, DayOfWeek.Monday) as
                          legacy QCCenter uses it (design decision #3, not ISO): week 1 starts on 1 January, every later
                          week starts on a Monday, so a week never crosses the year (the key year is the date's year)
     D -> yyyy-MM-dd      (caller passes the mfg date - 1/D)
     S -> yyyy-MM-dd      (caller passes the receive date - 1/L*, first lot of the day ending with 01)
   Independent of SET DATEFIRST / language (weekday from the day count since Monday 1900-01-01).
   Usage: SELECT pk.period_key FROM lab.fn_lab_period_key('W', @receive_date) pk;   (unknown period -> NULL) */
CREATE OR ALTER FUNCTION lab.fn_lab_period_key (@in_chPeriod char(1), @in_dtDate date)
RETURNS TABLE
AS
RETURN
SELECT  CAST(CASE @in_chPeriod
                WHEN 'Y' THEN CONVERT(char(4), @in_dtDate, 112)
                WHEN 'M' THEN CONVERT(char(7), @in_dtDate, 120)
                WHEN 'W' THEN CONCAT(YEAR(@in_dtDate), '-W', RIGHT(CONCAT('0', wk.week_no), 2))
                WHEN 'D' THEN CONVERT(char(10), @in_dtDate, 23)
                WHEN 'S' THEN CONVERT(char(10), @in_dtDate, 23)
             END AS varchar(10)) AS period_key,
        wk.week_no
FROM (SELECT (DATEPART(dayofyear, @in_dtDate) - 1
              + DATEDIFF(day, '19000101', DATEFROMPARTS(YEAR(@in_dtDate), 1, 1)) % 7) / 7 + 1 AS week_no) wk;
GO
