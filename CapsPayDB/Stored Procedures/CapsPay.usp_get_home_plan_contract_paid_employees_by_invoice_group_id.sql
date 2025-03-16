SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_home_plan_contract_paid_employees_by_invoice_group_id
    (@P_Invoice_Group_Ids VARCHAR(MAX))
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @sql NVARCHAR(MAX);

        SET @P_Invoice_Group_Ids = 'Select ' + REPLACE(@P_Invoice_Group_Ids, ',', ' UNION ALL SELECT ');

        DROP TABLE IF EXISTS #invoicegroups;
        CREATE TABLE #invoicegroups
            (
                Invoice_Group_Id BIGINT
            );

        SET @sql = N'INSERT INTO #invoicegroups (Invoice_Group_Id)' + @P_Invoice_Group_Ids;

        SELECT  DISTINCT
                ps.Eor_Employee_Id AS eorEmployeeId,
                tcg.Union_Local_Id AS unionLocalId,
                cont.Contract_Id   AS contractId
        FROM
                #invoicegroups             igs
            JOIN
                CapsPay.Ps_Pay_Sheet       ps
                    ON ps.Invoice_Group_Id = igs.Invoice_Group_Id
            JOIN
                CapsPay.Pr_Invoice_Group   ig WITH (NOLOCK)
                    ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                       AND ig.Is_Deleted = 0
            JOIN
                CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                       AND tch.Is_Deleted = 0
            JOIN
                CapsPay.Tc_Timecard_Gross  tcg WITH (NOLOCK)
                    ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                       AND tcg.Is_Deleted = 0
            JOIN
                CapsPay.Hg_Contract        cont WITH (NOLOCK)
                    ON cont.Contract_Id = tcg.Contract_Id
                       AND cont.Is_Deleted = 0
        WHERE
                ig.Is_Sent_To_Accounting = 1
                AND ISNULL(cont.Is_Home_Plan, 0) = 1
                AND ps.Is_Deleted = 0;
    END;