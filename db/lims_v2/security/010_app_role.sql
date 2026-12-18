/* =====================================================================================
   security/010_app_role.sql - database role of the application logins (design section 10.1), idempotent.

   lims_app = what BS-API-Secure, BS-API-Core and the LIMS API may do with their SQL login:
     - sec   : read / write / delete / execute (login, tokens, sessions - platform SPs delete old tokens)
     - mst   : read / write / delete / execute (masters are soft-deleted with is_active; link rows are deleted)
     - wf    : read / write / delete / execute on the definitions, but the business audit trail
               wf.t_wf_action_log is append-only: DENY UPDATE, DELETE (INSERT + SELECT only)
     - lab, coa, intg : read / write / execute, no DELETE (GxP records are never physically deleted)
     - rpt   : read / write / delete / execute (aggregates rebuilt by jobs)
     - no DDL, no db_owner, no sa
   Servers: the DBA creates the login + user (Windows or SQL auth, secret outside the repository) and runs
            ALTER ROLE lims_app ADD MEMBER [<app user>];
   LocalDB: the services connect with Windows authentication as the database owner, so the DENY does not apply
            there (dbo bypasses permission checks); tests/wf/020 checks the role with a user WITHOUT LOGIN.
   SQL Server 2022 option (design section 10.3): make wf.t_wf_action_log an append-only ledger table.
   ===================================================================================== */
SET NOCOUNT ON;

IF DATABASE_PRINCIPAL_ID(N'lims_app') IS NULL
    CREATE ROLE lims_app AUTHORIZATION dbo;

GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::sec  TO lims_app;
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::mst  TO lims_app;
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::wf   TO lims_app;
GRANT SELECT, INSERT, UPDATE,         EXECUTE ON SCHEMA::lab  TO lims_app;
GRANT SELECT, INSERT, UPDATE,         EXECUTE ON SCHEMA::coa  TO lims_app;
GRANT SELECT, INSERT, UPDATE,         EXECUTE ON SCHEMA::intg TO lims_app;
GRANT SELECT, INSERT, UPDATE, DELETE, EXECUTE ON SCHEMA::rpt  TO lims_app;

-- append-only business audit trail (DENY wins over the schema GRANT)
DENY UPDATE, DELETE ON OBJECT::wf.t_wf_action_log TO lims_app;

-- spec versions are written only through lab.usp_lab_spec_crud (closes a version, inserts the next; ownership
-- chaining lets the procedure write), so a direct INSERT / UPDATE cannot change a version a test refers to (BR-11)
DENY INSERT, UPDATE ON OBJECT::lab.t_lab_spec TO lims_app;

-- customer COA lines are a snapshot of the lab results, written only by coa.usp_coa_certificate_build and
-- coa.usp_coa_certificate_line_set (ownership chaining); the header stays writable for the workflow, and the triggers
-- TR_t_coa_certificate_immutable / TR_t_coa_certificate_line_immutable freeze both once the certificate is submitted / decided
DENY INSERT, UPDATE ON OBJECT::coa.t_coa_certificate_line TO lims_app;
GO
