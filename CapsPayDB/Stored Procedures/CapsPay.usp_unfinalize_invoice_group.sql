SET Quoted_identifier ON

GO

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[usp_unfinalize_invoice_group] @P_Invoice_Group_Id VARCHAR(Max),
                                                          @P_User_Id          INT,
                                                          @P_Rows_Updated     INT Output
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Sql NVARCHAR(Max);

      CREATE TABLE #tmp_invoice_group_id
        (
           invoice_group_id BIGINT
        )

      SET @Sql='INSERT INTO #tmp_invoice_group_id Select '
               + REPLACE(@P_Invoice_Group_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      DECLARE @V_Is_Finalized SMALLINT
      DECLARE @V_Error_Msg VARCHAR(100)
      DECLARE @V_Bank_Check_Rows INT
      DECLARE @V_Payment_Rows INT
      DECLARE @V_Ig_Rows INT
      DECLARE @V_Garn_Credit_Rows INT
      DECLARE @V_Mtf_Credit_Rows INT
      DECLARE @V_Tot_Rows INT
	  DECLARE @V_Paysheet_Rows INT
	  --DECLARE @V_inv_total INT

      BEGIN Try
          IF @P_Invoice_Group_Id IS NULL
              OR @P_User_Id IS NULL
            BEGIN
                SET @P_Rows_Updated = -1

                RETURN
            END

          SET @P_Rows_Updated = 0
          SET @V_Is_Finalized = 0

          IF EXISTS(SELECT     1
                    FROM       Capspay.Pr_Invoice_Group ig
                    INNER JOIN #tmp_invoice_group_id tmp ON tmp.invoice_group_id = ig.invoice_group_id
                    WHERE      ig.is_finalized = 0)
            BEGIN
                SET @P_Rows_Updated = -1

                SELECT     @V_Error_Msg = concat('Cannot unfinalize Invoice Group ', MAX(ig.invoice_group_id))
                FROM       Capspay.Pr_Invoice_Group ig
                INNER JOIN #tmp_invoice_group_id tmp ON tmp.invoice_group_id = ig.invoice_group_id
                WHERE      ig.is_finalized = 0

                RETURN
            END

          UPDATE Capspay.Pa_Batch
          SET    batch_status = 'Invoiced',
                 updated_by = @P_User_Id
          FROM   Capspay.Pa_Batch pb
                 INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                 INNER JOIN #tmp_invoice_group_id ig ON ig.invoice_group_id = inv.invoice_group_id
          WHERE  pb.is_deleted = 0
                 AND inv.is_deleted = 0

          UPDATE Capspay.Aa_Bank_Check_Num_Audit
          SET    is_deleted = 1,
                 updated_by = @P_User_Id
          FROM   Capspay.Aa_Bank_Check_Num_Audit bank_audit
                 INNER JOIN #tmp_invoice_group_id ig ON ig.invoice_group_id = bank_audit.invoice_group_id

          SET @V_Bank_Check_Rows = @@ROWCOUNT

          UPDATE Capspay.Ps_Payment
          SET    is_deleted = 1
          FROM   Capspay.Ps_Payment pp
                 INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                                       AND ps.is_deleted = 0
                                                       AND pp.payment_status != 'V'
                 INNER JOIN #tmp_invoice_group_id ig ON ig.invoice_group_id = ps.invoice_group_id
          WHERE  pp.is_deleted = 0

          SET @V_Payment_Rows = @@ROWCOUNT
		  
          UPDATE ps
          SET    ps.Check_Number=NULL
          FROM   Capspay.Ps_Pay_Sheet ps
                 INNER JOIN #tmp_invoice_group_id ig ON ig.invoice_group_id = ps.invoice_group_id
          WHERE  ps.is_deleted = 0

          SET @V_Paysheet_Rows = @@ROWCOUNT

          UPDATE Capspay.Pr_Invoice_Group
          SET    is_finalized = 0,
                 finalized_date = NULL,
                 is_check_numbers_assigned = 0,
                 is_checks_printed = 0,
                 is_on_hold = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id,
				 checks_printed_on= NULL,
				 dd_effective_date = NULL,
				 Process_Status = NULL,
				 Invoice_Rpt_Name = NULL,
				 Approval_Status=NULL,
				 Check_Print_Date=NULL,
				 Is_Auto_Mode=0,
				 Auto_Fields_Updated_On=NULL,
				 Auto_Fields_Updated_By=NULL,
				 Is_Ready_To_Print=0,
				 Bank_Id=NULL,
				 is_Approved=0,
				 Approved_on=NULL,
				 Approved_By=NULL,
				  Is_Invoice_Total_Mismatch=0,
				  is_net_calc_error=0
          FROM   Capspay.Pr_Invoice_Group ig
                 INNER JOIN #tmp_invoice_group_id tmp ON ig.invoice_group_id = tmp.invoice_group_id
          WHERE  is_finalized = 1

          SET @V_Ig_Rows = @@ROWCOUNT
		  
		  --UPDATE unfin_igt
    --   SET    is_deleted = 1
	   --FROM   Capspay.Invoice_Group_Totals unfin_igt
    --   WHERE  Invoice_Group_Id = @P_Invoice_Group_Id
		  --AND Is_Deleted=0

		  --SET @V_inv_total =@@ROWCOUNT
         
	


DROP TABLE IF EXISTS #histmaxrecord;
SELECT
        cl.Client_Id,
        ps.Eor_Employee_Id,
        MAX(histemp.Last_Paysheet_Id)     AS Last_Paysheet_Id,
        MAX(histemp.Record_Inserted_Date) AS Record_Inserted_Date
INTO    #histmaxrecord
FROM
        #tmp_invoice_group_id          ig
    JOIN
        CapsPay.Pr_Invoice_Group       ing
            ON ing.Invoice_Group_Id          = ig.invoice_group_id
               AND  ing.Is_Deleted           = 0
    JOIN
        CapsPay.Cl_Client              cl
            ON cl.Is_Deleted                 = 0
    JOIN
        CapsPay.Ps_Pay_Sheet           ps
            ON ps.Invoice_Group_Id           = ing.Invoice_Group_Id
               AND  ps.Is_Deleted            = 0
    JOIN
        HIST.Vacation_Accrual_Employee histemp
            ON histemp.Eor_Employee_Id       = ps.Eor_Employee_Id
               AND  histemp.Client_Id        = cl.Client_Id
               AND  histemp.Last_Paysheet_Id = ps.Pay_Sheet_Id
GROUP BY
        cl.Client_Id,
        ps.Eor_Employee_Id;




UPDATE
        vacemp
SET
        vacemp.Worked_Hours = vacemp.Worked_Hours - (vacemp.Worked_Hours - histemp.Worked_Hours),
        vacemp.Vacation_Accrued = vacemp.Vacation_Accrued - (vacemp.Vacation_Accrued - histemp.Vacation_Accrued),
        vacemp.Vacation_Taken = vacemp.Vacation_Taken - (vacemp.Vacation_Taken - histemp.Vacation_Taken)
FROM
        #tmp_invoice_group_id             ig
    JOIN
        CapsPay.Pr_Invoice_Group          ing
            ON ing.Invoice_Group_Id              = ig.invoice_group_id
               AND  ing.Is_Deleted               = 0
    JOIN
        CapsPay.Ps_Pay_Sheet              ps
            ON ps.Invoice_Group_Id               = ing.Invoice_Group_Id
               AND  ps.Is_Deleted                = 0
    JOIN
        CapsPay.Cl_Client                 cl
            ON cl.Client_Id                      = ing.Client_Id
               AND  cl.Is_Deleted                = 0
    JOIN
        CapsPay.Vacation_Accrual_Employee vacemp
            ON vacemp.Client_Id                  = cl.Client_Id
               AND  vacemp.Eor_Employee_Id       = ps.Eor_Employee_Id
               --AND vacemp.Last_Paysheet_Id=ps.Pay_Sheet_Id
               AND  vacemp.Is_Deleted            = 0
    JOIN
        #histmaxrecord                    histmax
            ON histmax.Client_Id                 = vacemp.Client_Id
               AND  histmax.Eor_Employee_Id      = vacemp.Eor_Employee_Id
    JOIN
        HIST.Vacation_Accrual_Employee    histemp
            ON histemp.Eor_Employee_Id           = ps.Eor_Employee_Id
               AND  histemp.Eor_Employee_Id      = histmax.Eor_Employee_Id
               AND  histemp.Client_Id            = histmax.Client_Id
               AND  histemp.Last_Paysheet_Id     = histmax.Last_Paysheet_Id
               AND  histemp.Record_Inserted_Date = histmax.Record_Inserted_Date
WHERE
        NOT EXISTS
    (
        SELECT
            1
        FROM
            HIST.Vacation_Accrual_Employee hisemp
        WHERE
            vacemp.Last_Paysheet_Id    = hisemp.Last_Paysheet_Id
            AND vacemp.Client_Id       = hisemp.Client_Id
            AND vacemp.Eor_Employee_Id = hisemp.Eor_Employee_Id
    );


UPDATE
        vacemp
SET
        vacemp.Worked_Hours = 0,
        vacemp.Vacation_Accrued = 0,
        vacemp.Vacation_Taken = 0,
        vacemp.Is_Eligible = 0
FROM
        #tmp_invoice_group_id             ig
    JOIN
        CapsPay.Pr_Invoice_Group          ing
            ON ing.Invoice_Group_Id        = ig.invoice_group_id
               AND  ing.Is_Deleted         = 0
    JOIN
        CapsPay.Ps_Pay_Sheet              ps
            ON ps.Invoice_Group_Id         = ing.Invoice_Group_Id
               AND  ps.Is_Deleted          = 0
    JOIN
        CapsPay.Cl_Client                 cl
            ON cl.Client_Id                = ing.Client_Id
               AND  cl.Is_Deleted          = 0
    JOIN
        CapsPay.Vacation_Accrual_Employee vacemp
            ON vacemp.Client_Id            = cl.Client_Id
               AND  vacemp.Eor_Employee_Id = ps.Eor_Employee_Id
               AND  vacemp.Is_Deleted      = 0
WHERE
        NOT EXISTS
    (
        SELECT
            1
        FROM
            HIST.Vacation_Accrual_Employee hisemp
        WHERE
            vacemp.Vacation_Accrual_Employee_Id = hisemp.Vacation_Accrual_Employee_Id
            AND vacemp.Client_Id                = hisemp.Client_Id
            AND vacemp.Eor_Employee_Id          = hisemp.Eor_Employee_Id
    );




          -- Delete Garnishment Credits as IG has been unfinalized
          UPDATE Capspay.Eo_Eor_Employee_Garnishment_Credit
          SET    is_deleted = 1,
                 updated_on = GETDATE(),
                 updated_by = @P_User_Id
          FROM   Capspay.Eo_Eor_Employee_Garnishment_Credit eor_gar_cred
                 INNER JOIN Capspay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = eor_gar_cred.pay_sheet_id
                 INNER JOIN #tmp_invoice_group_id ig ON ig.invoice_group_id = sheet.invoice_group_id

          -- Delete MTF Credits as IG has been unfinalized
          --IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
          --  DROP TABLE #tmp_minor_trust_fund_credit
          --SELECT     eor_mtf_cred.eor_employee_minor_trust_fund_credit_id
          --INTO       #tmp_minor_trust_fund_credit
          --FROM       Capspay.Pr_Invoice_Group ig
          --INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
          --                                      AND ps.is_deleted = 0
          --INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund eor_mtf ON eor_mtf.eor_employee_id = ps.eor_employee_id
          --                                                               AND eor_mtf.is_deleted = 0
          --INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit eor_mtf_cred ON eor_mtf_cred.eor_employee_minor_trust_fund_id = eor_mtf.eor_employee_minor_trust_fund_id
          --                                                                           AND eor_mtf_cred.invoice_group_id = Ig.invoice_group_id
          --                                                                           AND eor_mtf_cred.is_deleted = 0
          --WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
          --UPDATE Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit
          --SET    is_deleted = 1,
          --       updated_on = GETDATE(),
          --       updated_by = @P_User_Id
          --FROM   Capspay.Eo_Eor_Employee_Minor_Trust_Fund_Credit eor_mtf_cred
          --       INNER JOIN #tmp_minor_trust_fund_credit mtf_cred ON mtf_cred.eor_employee_minor_trust_fund_credit_id = eor_mtf_cred.eor_employee_minor_trust_fund_credit_id
          --SET @V_Mtf_Credit_Rows = @@ROWCOUNT
          IF OBJECT_ID('tempdb..#tmp_minor_trust_fund_credit') IS NOT NULL
            DROP TABLE #tmp_minor_trust_fund_credit

          SET @V_Tot_Rows = @V_Payment_Rows + @V_Ig_Rows
                            + @V_Bank_Check_Rows+@V_Paysheet_Rows
							--+ @V_inv_total
          SET @P_Rows_Updated = @V_Tot_Rows
		  


		  IF EXISTS
(
    SELECT 1
    FROM #tmp_invoice_group_id ig
        INNER JOIN CapsPay.Pr_Invoice inv
            ON ig.invoice_group_id = inv.Invoice_Group_Id
               AND inv.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb
            ON inv.Invoice_Id = pb.Invoice_Id
               AND pb.Is_Deleted = 0
    WHERE pb.Batch_Type = 'PensionOnly'
)
BEGIN

    DECLARE @P_Row_Count_Op INT;
    EXEC CapsPay.usp_unconsol_invoice_group @P_Invoice_Group_Id = @P_Invoice_Group_Id, -- bigint
                                            @P_User_Id = @P_User_Id,                   -- int
                                            @P_Row_Count_Op = @P_Row_Count_Op OUTPUT;  -- int
END;
 END Try

      BEGIN Catch
          THROW 1, @V_Error_Msg, 1;
      END Catch;
  END

Go 
