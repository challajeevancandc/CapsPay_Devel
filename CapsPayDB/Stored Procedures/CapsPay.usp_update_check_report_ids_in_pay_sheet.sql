CREATE PROCEDURE CapsPay.usp_update_check_report_ids_in_pay_sheet
    @P_Invoice_Group_Id BIGINT,
    @P_Report_Id        INT,
    @P_Report_Group_Id  INT
AS
    BEGIN
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        SET NOCOUNT ON;

        ;WITH paysheets
        AS (   SELECT
                   ig.Pay_Sheet_Id
               FROM
                   CapsPay.Ps_Pay_Sheet ig
               WHERE
                   ig.Invoice_Group_Id = @P_Invoice_Group_Id
                   AND ig.Is_Deleted = 0)
        UPDATE
                ps
        SET
                ps.Report_Id = @P_Report_Id,
                ps.Report_Group_Id = @P_Report_Group_Id
        FROM
                paysheets            p
            JOIN
                CapsPay.Ps_Pay_Sheet ps
                    ON ps.Pay_Sheet_Id = p.Pay_Sheet_Id;
    END;