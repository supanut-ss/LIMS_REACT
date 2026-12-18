/* lab.fn_lab_spec_limit_text - the standard of a spec as printed text (legacy usp_lims_get_coa_list: prefix + standard,
   or "min - max"). Used when the spec has no coa_limit_text of its own.
     BETWEEN            -> '<min> - <max>'
     <, <=              -> '<prefix> <max>'        >, >= -> '<prefix> <min>'
     =                  -> limit_text, else min
     ND                 -> limit_text, else 'Not detected'
     NONE, TEXT, NULL   -> limit_text
   A prefix whose number is missing falls back to limit_text. Not schema-bound, so the helper it calls can be altered. */
CREATE OR ALTER FUNCTION lab.fn_lab_spec_limit_text
    (@in_vchPrefix varchar(20), @in_decMin decimal(18, 6), @in_decMax decimal(18, 6), @in_vchText nvarchar(100))
RETURNS nvarchar(200)
AS
BEGIN
    RETURN CASE
        WHEN @in_vchPrefix = 'BETWEEN' AND @in_decMin IS NOT NULL AND @in_decMax IS NOT NULL
             THEN CONCAT(lab.fn_lab_number_text(@in_decMin), N' - ', lab.fn_lab_number_text(@in_decMax))
        WHEN @in_vchPrefix IN ('<', '<=') AND @in_decMax IS NOT NULL
             THEN CONCAT(@in_vchPrefix, N' ', lab.fn_lab_number_text(@in_decMax))
        WHEN @in_vchPrefix IN ('>', '>=') AND @in_decMin IS NOT NULL
             THEN CONCAT(@in_vchPrefix, N' ', lab.fn_lab_number_text(@in_decMin))
        WHEN @in_vchPrefix = '=' THEN COALESCE(@in_vchText, lab.fn_lab_number_text(@in_decMin))
        WHEN @in_vchPrefix = 'ND' THEN COALESCE(@in_vchText, N'Not detected')
        ELSE @in_vchText END;
END
GO
