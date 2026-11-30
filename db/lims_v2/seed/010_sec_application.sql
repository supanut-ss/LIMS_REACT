/* 010_sec_application.sql - LIMS application row in sec.t_com_application (idempotent).
   The license fields (license_key, application_of_use, application_expire) are encrypted by BS-API-Secure
   and are not stored in the repository: a new row gets the placeholder 'NOT-SET', so nobody can log in
   until the license is issued:
     - LocalDB:  db/lims_v2/scripts/Set-LimsDevSecurity.ps1 (called by Reset-LimsLocalDb.ps1)
     - servers:  issued by the platform administrator through BS-API-Secure (application/register). */
SET NOCOUNT ON;

MERGE sec.t_com_application AS t
USING (VALUES (N'LIMS', N'Laboratory Information Management System V2', N'QA/QC', N'LIMS team', 'INTERNAL'))
      AS s (application_name, description, application_owner, application_contact, license_type)
   ON t.application_name = s.application_name
WHEN MATCHED AND (ISNULL(t.description, N'') <> s.description OR ISNULL(t.application_owner, N'') <> s.application_owner
                  OR ISNULL(t.application_contact, N'') <> s.application_contact OR t.license_type <> s.license_type) THEN
    UPDATE SET description = s.description, application_owner = s.application_owner,
               application_contact = s.application_contact, license_type = s.license_type,
               update_by = N'seed', update_date = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (application_name, description, application_of_use, application_owner, application_contact,
            application_expire, license_type, license_date, license_key, is_active, access_failed_count_limit, create_by)
    VALUES (s.application_name, s.description, 'NOT-SET', s.application_owner, s.application_contact,
            'NOT-SET', s.license_type, GETDATE(), 'NOT-SET', 1, 5, N'seed');
