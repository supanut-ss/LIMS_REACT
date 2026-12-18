/* lab.fn_lab_result_text - the result of a test as printed text: the text result when there is one, else the
   qualifier and the number ('<' 10 -> '< 10', 'ND' -> 'ND'). NULL when the test has no result. Not schema-bound (see 060). */
CREATE OR ALTER FUNCTION lab.fn_lab_result_text
    (@in_vchQualifier varchar(5), @in_decValue decimal(18, 6), @in_vchText nvarchar(100))
RETURNS nvarchar(200)
AS
BEGIN
    RETURN CASE
        WHEN NULLIF(LTRIM(RTRIM(@in_vchText)), N'') IS NOT NULL THEN @in_vchText
        WHEN @in_decValue IS NOT NULL
             THEN CONCAT(NULLIF(@in_vchQualifier, '') + N' ', lab.fn_lab_number_text(@in_decValue))
        WHEN @in_vchQualifier IN ('ND', 'TNTC') THEN CAST(@in_vchQualifier AS nvarchar(200))
        ELSE NULL END;
END
GO
