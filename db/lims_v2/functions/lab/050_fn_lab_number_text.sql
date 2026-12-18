/* lab.fn_lab_number_text - a decimal(18,6) result / limit as printed text without trailing zeros
   (12.500000 -> 12.5, 3.000000 -> 3, 10000.000000 -> 10000, -0.050000 -> -0.05). NULL stays NULL.
   One expression (zeros -> blanks, RTRIM, back; the same for the decimal point), so SQL Server 2019 inlines it. */
CREATE OR ALTER FUNCTION lab.fn_lab_number_text (@in_decValue decimal(18, 6))
RETURNS nvarchar(40)
WITH SCHEMABINDING
AS
BEGIN
    RETURN CAST(REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(40), @in_decValue), '0', ' ')), ' ', '0'), '.', ' ')), ' ', '.')
                AS nvarchar(40));
END
GO
