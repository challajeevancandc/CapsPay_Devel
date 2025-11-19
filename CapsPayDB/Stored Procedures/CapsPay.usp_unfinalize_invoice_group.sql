SET QUOTED_IDENTIFIER ON
GO

SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[usp_unfinalize_invoice_group] @P_Invoice_Group_Id VARCHAR(MAX),
                                                          @P_User_Id          INT,
                                                          @P_Rows_Updated     INT OUTPUT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Sql NVARCHAR(MAX);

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

			BEGIN TRANSACTION UNFINALIZED;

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
         
	
	--SELECT

	DECLARE @recordexist TINYINT = 0;

SELECT
        @recordexist = 1
FROM
    #tmp_invoice_group_id ig
	JOIN
        CapsPay.Ps_Pay_Sheet              ps
		ON ps.Invoice_Group_Id = ig.invoice_group_id
		AND ps.is_deleted=0
	JOIN	CapsPay.Vacation_Accrual_Employee vacemp
        ON   ps.Pay_Sheet_Id    = vacemp.Last_Paysheet_Id
               AND  vacemp.Is_Deleted = 0
			   AND vacemp.Is_Exclude_From_Calculation=0

DROP TABLE IF EXISTS #band;
        SELECT
                vacacc.Client_Id,
                vacemp.Eor_Employee_Id,
                CASE
				     WHEN (vacacc.Band5_Duration = 0
                         OR( vacacc.Band5_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())))
                         AND vacacc.Band4_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
						 and ISNULL(vacacc.Band5_Accrual_Rate,0)>0
                        THEN
                        5
                    WHEN (vacacc.Band4_Duration = 0
                         OR ( vacacc.Band4_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())))
                         AND vacacc.Band3_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
						 and ISNULL(vacacc.Band4_Accrual_Rate,0)>0
                        THEN
                        4
                    WHEN (vacacc.Band3_Duration = 0
                         OR ( vacacc.Band3_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())))
                         AND vacacc.Band2_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
						 and ISNULL(vacacc.Band3_Accrual_Rate,0)>0
                        THEN
                        3
                    WHEN (vacacc.Band2_Duration = 0
                         OR ( vacacc.Band2_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())))
                         AND vacacc.Band1_Duration < DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())
						 and ISNULL(vacacc.Band2_Accrual_Rate,0)>0
                        THEN
                        2
                    WHEN (vacacc.Band1_Duration = 0
                         OR ( vacacc.Band1_Duration >= DATEDIFF(DAY, vacemp.Hire_Date, GETDATE())))
						 and ISNULL(vacacc.Band1_Accrual_Rate,0)>0
                        THEN
                        1
                    ELSE
                        5
                END   AS band,
                vacacc.Wait_Period,
                vacemp.Hire_Date
        INTO    #band
        FROM CapsPay.Vacation_Accrual_Employee vacemp

            JOIN
                CapsPay.Vacation_Accrual          vacacc
                    ON vacacc.Client_Id       = vacemp.Client_Id
                       AND  vacacc.Is_Active  = 1
                       AND  vacacc.Is_Deleted = 0
					   AND  vacemp.Is_Exclude_From_Calculation=0
        DROP TABLE IF EXISTS #vaccdetails;
        SELECT
                b.Client_Id,
                b.Eor_Employee_Id,
                b.band,
               CONVERT(DECIMAL(18, 6), 
        ISNULL(CASE 
        WHEN b.band = 1 AND vaccacc.Is_Override = 0 THEN vaccacc.Band1_Accrual_Rate
        WHEN b.band = 2 AND vaccacc.Is_Override = 0 THEN vaccacc.Band2_Accrual_Rate
        WHEN b.band = 3 AND vaccacc.Is_Override = 0 THEN vaccacc.Band3_Accrual_Rate
        WHEN b.band = 4 AND vaccacc.Is_Override = 0 THEN vaccacc.Band4_Accrual_Rate
		WHEN b.band = 5 AND vaccacc.Is_Override = 0 THEN vaccacc.Band5_Accrual_Rate
        WHEN b.band = 1 AND vaccacc.Is_Override = 1 THEN vaccacc.Band1_Override_Accrual_Rate
        WHEN b.band = 2 AND vaccacc.Is_Override = 1 THEN vaccacc.Band2_Override_Accrual_Rate
        WHEN b.band = 3 AND vaccacc.Is_Override = 1 THEN vaccacc.Band3_Override_Accrual_Rate
        WHEN b.band = 4 AND vaccacc.Is_Override = 1 THEN vaccacc.Band4_Override_Accrual_Rate
		WHEN b.band = 5 AND vaccacc.Is_Override = 1 THEN vaccacc.Band5_Override_Accrual_Rate
    END,0.0) 
              )AS AccrualRate,                               
			  
                CONVERT(   DECIMAL(18, 6), CASE
                                               WHEN b.band = 1
                                                   THEN
                                                   vaccacc.Band1_Max_Accrual_Hours
                                               WHEN b.band = 2
                                                   THEN
                                                   vaccacc.Band2_Max_Accrual_Hours
                                               WHEN b.band = 3
                                                   THEN
                                                   vaccacc.Band3_Max_Accrual_Hours
                                               WHEN b.band = 4
                                                   THEN
                                                   vaccacc.Band4_Max_Accrual_Hours
                                              WHEN b.band =5
                                                   THEN
                                                   vaccacc.Band5_Max_Accrual_Hours
                                           END
                       ) AS MaxAccrualHours,
                vaccacc.Wait_Period,
                b.Hire_Date				
        INTO    #vaccdetails
        FROM
                #band                    b
            JOIN
                CapsPay.Vacation_Accrual vaccacc
                    ON vaccacc.Client_Id       = b.Client_Id
                       AND  vaccacc.Is_Deleted = 0
                       AND  vaccacc.Is_Active  = 1;

IF (@recordexist = 1)
    BEGIN

    --    UPDATE
    --            vacemp
    --    SET    
    --            vacemp.Worked_Hours = vacemp.Worked_Hours - vacemp.Paysheet_Hours,
    --            vacemp.Vacation_Accrued = IIF(ISNULL(vacemp.Is_Front_Loaded,0)=1 AND vacemp.Front_Load_Hours>0,vacemp.Front_Load_Hours,

				--CASE WHEN ((vacemp.Vacation_Accrued+ vacemp.excess_hours)-vacemp.Paysheet_Accrued))>cal.MaxAccrualHours

				--THEN cal.MaxAccrualHours
				--ELSE
                
				--((vacemp.Vacation_Accrued+ vacemp.excess_hours) -vacemp.Paysheet_Accrued)),				
    --            vacemp.Vacation_Taken = vacemp.Vacation_Taken - vacemp.Paysheet_Taken,
				--vacemp.Excess_Hours=vacemp.Excess_Hours-vacemp.Paysheet_Accrued,
				--vacemp.Paysheet_Hours=0,
				--vacemp.Paysheet_Accrued=0,
				--vacemp.Paysheet_Taken=0,
    --            vacemp.Updated_By = @P_User_Id,
    --            vacemp.Updated_On = GETDATE()

	/*
	--- vaction accrued   : IF vacation accrued > max accrual hrs -->> vacation accrued - vaction taken 
						IF vacation accrued = max accrual hrs -->> vacation accrued - ( excess hours - Paysheet accrued)
						ELSE  vacation accrued -  Paysheet accrued

--- Excess Hours   =   IF excess hours > 0 -->>  Excess Hours - (Paysheet accrued - paysheet taken)
	
	*/

UPDATE vacemp
SET vacemp.Worked_Hours = vacemp.Worked_Hours - histemp.Paysheet_Hours,
    vacemp.Vacation_Accrued = CASE
        /* 1. Front-loaded override */
        WHEN ISNULL(vacemp.Is_Front_Loaded, 0) = 1
             AND vacemp.Front_Load_Hours > 0
            THEN vacemp.Front_Load_Hours
        /* 2. No paysheet activity */
        WHEN histemp.Paysheet_Accrued = 0
             AND histemp.Paysheet_Taken = 0
            THEN vacemp.Vacation_Accrued
			
			        /* 3. Excess hours exceed paysheet delta */
        WHEN vacemp.Excess_Hours > 0
             AND vacemp.Excess_Hours > (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
            THEN vacemp.Vacation_Accrued
			
        /* 4. Excess < paysheet delta, result < max cap */
        WHEN vacemp.Excess_Hours > 0
             AND vacemp.Excess_Hours < (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
             AND (
                    vacemp.Vacation_Accrued + vacemp.Excess_Hours 
                    - vacemp.Vacation_Taken 
                    - (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
                 ) < cal.MaxAccrualHours
            THEN
                vacemp.Vacation_Accrued
                + vacemp.Excess_Hours
                - histemp.Paysheet_Accrued
				
        /* 5. Excess < paysheet delta, result equals max cap */
        WHEN vacemp.Excess_Hours > 0
             AND vacemp.Excess_Hours < (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
             AND (
                    vacemp.Vacation_Accrued + vacemp.Excess_Hours 
                    - vacemp.Vacation_Taken 
                    - (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
                 ) = cal.MaxAccrualHours
            THEN cal.MaxAccrualHours
			
        /* 6. Excess < paysheet delta (alternate calc) */
        WHEN vacemp.Excess_Hours > 0
             AND vacemp.Excess_Hours < (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
             AND (
                    vacemp.Vacation_Accrued + vacemp.Excess_Hours
                    - (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
                 ) < cal.MaxAccrualHours
            THEN
                vacemp.Vacation_Accrued
                + vacemp.Excess_Hours
                - (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
				
        /* 7. Vacation accrued exceeds max cap + paysheet taken */
        WHEN vacemp.Excess_Hours > 0
             AND vacemp.Vacation_Accrued > (cal.MaxAccrualHours + histemp.Paysheet_Taken)
            THEN vacemp.Vacation_Accrued - histemp.Paysheet_Taken
			
        /* 8. Vacation accrued equals max cap + paysheet taken */
        WHEN vacemp.Vacation_Accrued = (cal.MaxAccrualHours + histemp.Paysheet_Taken)
            THEN vacemp.Vacation_Accrued - (histemp.Paysheet_Accrued - vacemp.Excess_Hours)
			
        /* 9. Default calculation */
        ELSE vacemp.Vacation_Accrued - histemp.Paysheet_Accrued
                              END,
    vacemp.Excess_Hours = CASE
                              WHEN vacemp.Vacation_Accrued = (cal.MaxAccrualHours + histemp.Paysheet_Taken) THEN
                                  vacemp.Excess_Hours
                                  - (vacemp.Vacation_Accrued + vacemp.Excess_Hours
                                     - (cal.MaxAccrualHours + histemp.Paysheet_Taken)
                                    )
                              WHEN vacemp.Vacation_Accrued > (cal.MaxAccrualHours + histemp.Paysheet_Taken) THEN
                                  vacemp.Excess_Hours - (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
                              ELSE
                                  vacemp.Excess_Hours
                          END,
    vacemp.Vacation_Taken = vacemp.Vacation_Taken - histemp.Paysheet_Taken,
    vacemp.Updated_By = @P_User_Id,
    vacemp.Updated_On = GETDATE(),
    vacemp.Last_Paysheet_Id = histemp.Last_Paysheet_Id,
    vacemp.Paysheet_Hours = 0,
    vacemp.Paysheet_Accrued = 0,
    vacemp.Paysheet_Taken = 0
FROM CapsPay.Vacation_Accrual_Employee vacemp
    JOIN #histVacation_Accrual_Employee histemp
        ON histemp.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id
           AND vacemp.Is_Deleted = 0
           AND vacemp.Is_Exclude_From_Calculation = 0
    JOIN #vaccdetails cal
        ON cal.Client_Id = vacemp.Client_Id
           AND cal.Eor_Employee_Id = vacemp.Eor_Employee_Id;

    END;

ELSE
    BEGIN
        DROP TABLE IF EXISTS #maxVacation_Accrual_Employee;
        SELECT
                vacemp.Vacation_Accrual_Employee_Id,
                ps.Pay_Sheet_Id,
                MAX(vacemp.Record_Inserted_Date) AS Record_Inserted_Date
        INTO    #maxVacation_Accrual_Employee
FROM
    #tmp_invoice_group_id ig
	JOIN
        CapsPay.Ps_Pay_Sheet              ps
		ON ps.Invoice_Group_Id = ig.invoice_group_id
		AND ps.is_deleted=0
	JOIN	HIST.Vacation_Accrual_Employee vacemp
        ON   ps.Pay_Sheet_Id    = vacemp.Last_Paysheet_Id
               AND  vacemp.Is_Deleted = 0
			   
        GROUP BY
                vacemp.Vacation_Accrual_Employee_Id,
                ps.Pay_Sheet_Id;

        DROP TABLE IF EXISTS #histVacation_Accrual_Employee;
        SELECT
                vacemp.Vacation_Accrual_Employee_Id,
				vacemp.Last_Paysheet_Id,
                vacemp.Paysheet_Hours,
                vacemp.Paysheet_Accrued,
                vacemp.Paysheet_Taken,
				vacemp.excess_hours
        INTO    #histVacation_Accrual_Employee
        FROM
                #maxVacation_Accrual_Employee  ps
            JOIN
                HIST.Vacation_Accrual_Employee vacemp
                    ON vacemp.Last_Paysheet_Id                  = ps.Pay_Sheet_Id
                       AND  vacemp.Record_Inserted_Date         = ps.Record_Inserted_Date
                       AND  vacemp.Vacation_Accrual_Employee_Id = ps.Vacation_Accrual_Employee_Id
                       AND  vacemp.Is_Deleted                   = 0;
					   

            UPDATE vacemp
            SET vacemp.Worked_Hours = vacemp.Worked_Hours - histemp.Paysheet_Hours,
                vacemp.Vacation_Accrued = CASE
                                              WHEN ISNULL(vacemp.Is_Front_Loaded, 0) = 1
                                                   AND vacemp.Front_Load_Hours > 0 THEN
                                                  vacemp.Front_Load_Hours
                                              WHEN vacemp.Excess_Hours > 0.00
                                                   AND vacemp.Vacation_Accrued > (cal.MaxAccrualHours + histemp.Paysheet_Taken) THEN
                                                  vacemp.Vacation_Accrued - histemp.Paysheet_Taken
                                              WHEN vacemp.Excess_Hours > 0.00
                                                   AND vacemp.Vacation_Accrued = (cal.MaxAccrualHours + histemp.Paysheet_Taken) THEN
                                                  vacemp.Vacation_Accrued - (histemp.Paysheet_Accrued - vacemp.Excess_Hours)
                                              WHEN vacemp.Vacation_Accrued = (cal.MaxAccrualHours + histemp.Paysheet_Taken) THEN
                                                  vacemp.Vacation_Accrued - (histemp.Paysheet_Accrued - vacemp.Excess_Hours)
                                              ELSE
                                                  vacemp.Vacation_Accrued - histemp.Paysheet_Accrued
                                          END,
                vacemp.Excess_Hours = CASE
                                          WHEN vacemp.Vacation_Accrued = (cal.MaxAccrualHours + histemp.Paysheet_Taken) THEN
                                              vacemp.Excess_Hours
                                              - (vacemp.Vacation_Accrued + vacemp.Excess_Hours
                                                 - (cal.MaxAccrualHours + histemp.Paysheet_Taken)
                                                )
                                          WHEN vacemp.Vacation_Accrued > (cal.MaxAccrualHours + histemp.Paysheet_Taken) THEN
                                              vacemp.Excess_Hours - (histemp.Paysheet_Accrued - histemp.Paysheet_Taken)
                                          ELSE
                                              vacemp.Excess_Hours
                                      END,
                vacemp.Vacation_Taken = vacemp.Vacation_Taken - histemp.Paysheet_Taken,
                vacemp.Updated_By = @P_User_Id,
                vacemp.Updated_On = GETDATE(),
                vacemp.Last_Paysheet_Id = histemp.Last_Paysheet_Id,
                vacemp.Paysheet_Hours = 0,
                vacemp.Paysheet_Accrued = 0,
                vacemp.Paysheet_Taken = 0
            FROM CapsPay.Vacation_Accrual_Employee vacemp
                JOIN #histVacation_Accrual_Employee histemp
                    ON histemp.Vacation_Accrual_Employee_Id = vacemp.Vacation_Accrual_Employee_Id
                       AND vacemp.Is_Deleted = 0
                       AND vacemp.Is_Exclude_From_Calculation = 0
                JOIN #vaccdetails cal
                    ON cal.Client_Id = vacemp.Client_Id
                       AND cal.Eor_Employee_Id = vacemp.Eor_Employee_Id;

    END;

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

COMMIT TRANSACTION UNFINALIZED;
 END Try

      BEGIN CATCH       
        ROLLBACK TRANSACTION UNFINALIZED;
		THROW;
      END Catch;
  END
go
