SET QUOTED_IDENTIFIER ON;
GO

SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_unfinalize_invoice_group]
    @P_Invoice_Group_Id VARCHAR(MAX),
    @P_User_Id INT,
    @P_Rows_Updated INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    DECLARE @Sql NVARCHAR(MAX);
    DROP TABLE IF EXISTS #tmp_invoice_group_id;
    CREATE TABLE #tmp_invoice_group_id
    (
        invoice_group_id BIGINT
    );

    SET @Sql = N'INSERT INTO #tmp_invoice_group_id Select ' + REPLACE(@P_Invoice_Group_Id, ',', ' UNION ALL Select ');

    EXEC sp_executesql @Sql;

    DECLARE @V_Is_Finalized SMALLINT;
    DECLARE @V_Error_Msg VARCHAR(100);
    DECLARE @V_Bank_Check_Rows INT;
    DECLARE @V_Payment_Rows INT;
    DECLARE @V_Ig_Rows INT;
    DECLARE @V_Garn_Credit_Rows INT;
    DECLARE @V_Mtf_Credit_Rows INT;
    DECLARE @V_Tot_Rows INT;
    DECLARE @V_Paysheet_Rows INT;
    --DECLARE @V_inv_total INT

    BEGIN TRANSACTION UNFINALIZED;

    BEGIN TRY
        IF @P_Invoice_Group_Id IS NULL
           OR @P_User_Id IS NULL
        BEGIN
            SET @P_Rows_Updated = -1;

            RETURN;
        END;

        SET @P_Rows_Updated = 0;
        SET @V_Is_Finalized = 0;

        IF EXISTS
        (
            SELECT 1
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN #tmp_invoice_group_id tmp
                    ON tmp.invoice_group_id = ig.Invoice_Group_Id
            WHERE ig.Is_Finalized = 0
        )
        BEGIN
            SET @P_Rows_Updated = -1;

            SELECT @V_Error_Msg = CONCAT('Cannot unfinalize Invoice Group ', MAX(ig.Invoice_Group_Id))
            FROM CapsPay.Pr_Invoice_Group ig
                INNER JOIN #tmp_invoice_group_id tmp
                    ON tmp.invoice_group_id = ig.Invoice_Group_Id
            WHERE ig.Is_Finalized = 0;

            RETURN;
        END;

        exec capspay.usp_sick_time_process_Chicago @P_Invoice_Group_Id , @P_User_Id, 1
        exec capspay.usp_sick_time_process_west_hollywood @P_Invoice_Group_Id , @P_User_Id, 1
        exec capspay.usp_sick_time_process  @P_Invoice_Group_Id , @P_User_Id, 1
        exec capspay.usp_general_sick_time @P_Invoice_Group_Id , @P_User_Id, 1
        exec capspay.usp_general_pool_sick_time @P_Invoice_Group_Id , @P_User_Id, 1
        
        UPDATE CapsPay.Pa_Batch
        SET Batch_Status = 'Invoiced',
            Updated_By = @P_User_Id
        FROM CapsPay.Pa_Batch pb
            INNER JOIN CapsPay.Pr_Invoice inv
                ON inv.Invoice_Id = pb.Invoice_Id
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = inv.Invoice_Group_Id
        WHERE pb.Is_Deleted = 0
              AND inv.Is_Deleted = 0;

        UPDATE CapsPay.Aa_Bank_Check_Num_Audit
        SET Is_Deleted = 1,
            Updated_By = @P_User_Id
        FROM CapsPay.Aa_Bank_Check_Num_Audit bank_audit
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = bank_audit.Invoice_Group_Id;

        SET @V_Bank_Check_Rows = @@ROWCOUNT;

        UPDATE CapsPay.Ps_Payment
        SET Is_Deleted = 1
        FROM CapsPay.Ps_Payment pp
            INNER JOIN CapsPay.Ps_Pay_Sheet ps
                ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id
                   AND ps.Is_Deleted = 0
                   AND pp.Payment_Status != 'V'
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = ps.Invoice_Group_Id
        WHERE pp.Is_Deleted = 0;

        SET @V_Payment_Rows = @@ROWCOUNT;

        UPDATE ps
        SET ps.Check_Number = NULL
        FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = ps.Invoice_Group_Id
        WHERE ps.Is_Deleted = 0;

        SET @V_Paysheet_Rows = @@ROWCOUNT;

        UPDATE CapsPay.Pr_Invoice_Group
        SET Is_Finalized = 0,
            Finalized_Date = NULL,
            Is_Check_Numbers_Assigned = 0,
            Is_Checks_Printed = 0,
            Is_On_Hold = 1,
            Updated_On = GETDATE(),
            Updated_By = @P_User_Id,
            Checks_Printed_On = NULL,
            Dd_Effective_Date = NULL,
            Process_Status = NULL,
            Invoice_Rpt_Name = NULL,
            Approval_Status = NULL,
            Is_Auto_Mode = 0,
       Auto_Fields_Updated_On = NULL,
            Auto_Fields_Updated_By = NULL,
            Is_Ready_To_Print = 0,
            Bank_Id = NULL,
            Is_Approved = 0,
            Approved_on = NULL,
            Approved_By = NULL,
            Is_Invoice_Total_Mismatch = 0,
            Is_Net_Calc_Error = 0
        FROM CapsPay.Pr_Invoice_Group ig
            INNER JOIN #tmp_invoice_group_id tmp
                ON ig.Invoice_Group_Id = tmp.invoice_group_id
        WHERE Is_Finalized = 1;

        SET @V_Ig_Rows = @@ROWCOUNT;


        -- Delete Garnishment Credits as IG has been unfinalized
        UPDATE CapsPay.Eo_Eor_Employee_Garnishment_Credit
        SET Is_Deleted = 1,
            Updated_On = GETDATE(),
            Updated_By = @P_User_Id
        FROM CapsPay.Eo_Eor_Employee_Garnishment_Credit eor_gar_cred
            INNER JOIN CapsPay.Ps_Pay_Sheet sheet
                ON sheet.Pay_Sheet_Id = eor_gar_cred.Pay_Sheet_Id
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = sheet.Invoice_Group_Id;

		UPDATE sick_ps
		  SET    sick_ps.is_deleted = 1,
			  sick_ps.updated_by = @P_User_Id,
			  sick_ps.updated_On = GETDATE()
		  FROM CapsPay.Ps_Pay_Sheet ps
            INNER JOIN #tmp_invoice_group_id ig
                ON ig.invoice_group_id = ps.Invoice_Group_Id		  
		  INNER JOIN Capspay.Sick_Time_Pay_Sheet sick_ps
				 ON ps.pay_sheet_id = sick_ps.pay_sheet_id
		  WHERE  sick_ps.is_deleted = 0
		  and ps.Is_Deleted = 0;

        IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
            DROP TABLE #tmp_minor_trust_fund_credit;

        SET @V_Tot_Rows = @V_Payment_Rows + @V_Ig_Rows + @V_Bank_Check_Rows + @V_Paysheet_Rows;
        --+ @V_inv_total
        SET @P_Rows_Updated = @V_Tot_Rows;
        COMMIT TRANSACTION UNFINALIZED;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION UNFINALIZED;
        THROW;
    END CATCH;
END;
GO