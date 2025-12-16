SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[usp_post_gtn_by_invg] @P_Invoice_Group_Id       BIGINT,
                                                  @P_Is_Finalize            BIT,
                                                  @P_User_Id                INT,
                                                  @P_Return_Code            INT OUTPUT,
                                                  @P_Error_Message          VARCHAR(255) OUTPUT,
                                                  @P_Is_Check_Printing      INT = 0,
                                                  @P_IsAdjust_Taxes_Billing INT = 0
AS
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
  BEGIN
      DECLARE @V_Missing_Workers_Comp_Tc_Count INT= 0;
      DECLARE @V_Missing_Workers_Comp_Setup_Count INT= 0;
      DECLARE @V_Missing_Handling_Fee_Tc_Count INT= 0;
      DECLARE @V_Missing_Medicare_Tc_Count INT= 0;
	  DECLARE @V_Multiple_State_Mtf_Tc_Count INT= 0;
      DECLARE @V_Incorrect_Employee_Id_Count INT= 0;
      DECLARE @V_Incorrect_Net INT= 0;
      DECLARE @V_Corp_Employees_With_401k_Deductions INT= 0;
      DECLARE @V_Previous_Year INT= 0;
      DECLARE @V_Eor_Status VARCHAR(20)= 'Open';
	  DECLARE @V_Eor_W2_Last_Work_Date DATE;
      DECLARE @V_Total_Net_Amount DECIMAL(18, 2)= 0;
      DECLARE @V_Missing_Canada_Deductions INT= 0;
      DECLARE @V_Show_Id_Xxxxx INT= 0;
      DECLARE @V_Batch_Type VARCHAR(20)= 'CREW';
      DECLARE @V_Corp_Has_401k INT = 0;
      DECLARE @V_Reissue_Batch BIT = 0;
	    DECLARE @V_Geocode_missing BIT = 0;
	    DECLARE @V_Payment_Unmapped BIT = 0;
      DECLARE @V_FICA_limit_exceeded BIT = 0;
      

      SELECT TOP 1 @V_Reissue_Batch = 1
      FROM   CapsPay.Pr_Invoice_Group ig WITH (NOLOCK)
      JOIN   CapsPay.Pr_Invoice inv WITH (NOLOCK) ON inv.invoice_group_id = ig.invoice_group_id
                                                     AND inv.is_deleted = 0
      JOIN   CapsPay.Pa_Batch pb WITH (NOLOCK) ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
      WHERE  ig.invoice_group_id = @P_Invoice_Group_Id
             AND pb.batch_type = 'Reissue-Checks'

      IF @P_IsAdjust_Taxes_Billing IS NULL
        SET @P_IsAdjust_Taxes_Billing = 0;

      SET @P_Return_Code = 0;
      SET @P_Error_Message = '';

      BEGIN TRY
          -- Zero net check with garnishment
          IF @P_Is_Check_Printing = 0
              OR @P_IsAdjust_Taxes_Billing = 1
            BEGIN
		
		EXEC CapsPay.usp_Insert_Data_Eor_Tax  @P_Invoice_Group_Id -- bigint
    
		EXEC CapsPay.usp_update_invoice_net @P_Invoice_Group_Id;

		EXEC CapsPay.usp_update_invoice_total @P_Invoice_Group_Id;

	DECLARE @netamount DECIMAL(18,2) = (SELECT Net_Amount FROM CapsPay.Pr_Invoice_Group WITH (NOLOCK) WHERE Invoice_Group_Id=@P_Invoice_Group_Id);

	UPDATE pb SET pb.Is_Do_Not_Display_Checks=1, pb.ECAD=NULL
	FROM CapsPay.Pr_Invoice_Group ig
	JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
	JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
	WHERE ig.Is_Deleted=0 AND ig.Invoice_Group_Id=@P_Invoice_Group_Id AND @netamount=0
	AND pb.Batch_Type IN ('Adjustment','Reissue-Checks');

                IF @P_IsAdjust_Taxes_Billing = 0
                  BEGIN
						IF OBJECT_ID('tempdb..#tmp_garn_amnts') IS NOT NULL
                        DROP TABLE #tmp_garn_amnts;				
						IF OBJECT_ID('tempdb..#tmp_employee_wc_billed') IS NOT NULL
                        DROP TABLE #tmp_employee_wc_billed;
						IF OBJECT_ID('tempdb..#tmp_employee_gross') IS NOT NULL
                        DROP TABLE #tmp_employee_gross;

                      SELECT     tch.timecard_header_id,
                                 SUM(isnull(garn.amount, 0)) AS garnishmentAmount
                      INTO       #tmp_garn_amnts
                      FROM       CapsPay.Ps_Deduction garn
                      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON isnull(ps.pay_sheet_id, 0) = garn.pay_sheet_id
                                                            AND ps.is_deleted = 0
                      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                   AND tch.is_deleted = 0
                      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                 AND garn.is_deleted = 0
                                 AND garn.eor_employee_garnishment_id IS NOT NULL
                      GROUP      BY
                        tch.timecard_header_id;

                      --update tc_billing_deduction
                      UPDATE tc_bill_ded
                      SET    tc_bill_ded.Amount = isnull(tc_bill_ded.amount, 0)
                                                  + isnull(ps_ded.garnishmentamount, 0)
                      FROM   CapsPay.Tc_Timecard_Billing_Deduction tc_bill_ded
                             JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_bill_ded.timecard_header_id
                                                                    AND tch.is_deleted = 0
                             JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND ps.is_deleted = 0
                             JOIN #tmp_garn_amnts ps_ded ON ps_ded.timecard_header_id = tc_bill_ded.timecard_header_id
                             JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON isnull(tc_ded.timecard_header_id, 0) = tch.timecard_header_id
                                                                          AND tc_ded.is_deleted = 0
                                                                          AND tc_ded.is_zero_net = 1
                                                                          AND tc_ded.deduction_type_id = tc_bill_ded.deduction_type_id
                      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tc_bill_ded.is_deleted = 0;

                      --update tc_deduction
                      UPDATE tc_ded
                      SET    tc_ded.Amount = isnull(tc_ded.amount, 0) - isnull(ps_ded.garnishmentamount, 0)
                      FROM   CapsPay.Tc_Timecard_Deduction tc_ded
                             JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                    AND tch.is_deleted = 0
                             JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                             AND ps.is_deleted = 0
                             JOIN #tmp_garn_amnts ps_ded ON ps_ded.timecard_header_id = tc_ded.timecard_header_id
                      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tc_ded.is_deleted = 0
                             AND tc_ded.is_zero_net = 1;

                      -- For Adjustments
                      IF OBJECT_ID('tempdb..#tmp_garn_adjustments') IS NOT NULL
                        DROP TABLE #tmp_garn_adjustments;

                      SELECT     SUM(isnull(garn.amount, 0)) AS garnishmentAmount,
                                 tch.timecard_header_id
                      INTO       #tmp_garn_adjustments
                      FROM       CapsPay.Tc_Timecard_Header tch
                      INNER JOIN Capspay.Tc_Timecard_Header tch_adj_from ON tch_adj_from.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                            AND tch_adj_from.is_deleted = 0
                      INNER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                               AND tcha.is_deleted = 0
                                                                               AND tcha.is_force_garnishments_refund = 0
                      INNER JOIN CapsPay.Ps_Deduction garn ON garn.pay_sheet_id = tch_adj_from.pay_sheet_id
                                                              AND garn.is_deleted = 0
                      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                            AND ps.is_deleted = 0
                      WHERE      ps.invoice_group_id = @P_Invoice_Group_Id
                                 AND tch.is_deleted = 0
                                 AND garn.eor_employee_garnishment_id IS NOT NULL
                      GROUP      BY
                        tch.timecard_header_id;

                      UPDATE tc_ded
                      SET    tc_ded.Amount = CASE
                                               WHEN tc_ded.amount > 0 THEN
                                                 isnull(tc_ded.amount, 0) - isnull(ps_ded.garnishmentamount, 0) -- positive TC
                                               WHEN tc_ded.amount < 0 THEN
                                                 isnull(tc_ded.amount, 0)
                                                 + isnull(ps_ded.garnishmentamount, 0) -- negative TC
                                             END
                      FROM   CapsPay.Tc_Timecard_Deduction tc_ded
                             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                          AND tch.is_deleted = 0
                             INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                                   AND ps.is_deleted = 0
                             JOIN #tmp_garn_adjustments ps_ded ON ps_ded.timecard_header_id = tc_ded.timecard_header_id
                      WHERE  ps.invoice_group_id = @P_Invoice_Group_Id
                             AND tc_ded.is_deleted = 0
                             AND tc_ded.deduction_type_id = 1139; -- Offset deductions only
                  END;
            END;

          IF @P_IsAdjust_Taxes_Billing = 0
            BEGIN
                -- POST GTN validations 
                IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
                  DROP TABLE #tmp_gross_lines;

                SELECT     @V_Batch_Type = MAX(pb.batch_type)
                FROM       Capspay.Pa_Batch pb
                INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_id = pb.invoice_id
                WHERE      pb.is_deleted = 0
                           AND inv.is_deleted = 0
                           AND inv.invoice_group_id = @P_Invoice_Group_Id;

                SELECT *
                INTO   #tmp_gross_lines
                FROM   (--Gross
                      							
													SELECT tch.Timecard_Header_Id,
								   COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id) AS contract_id,
								   ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) AS union_local_id,
								   COALESCE(tcg.Location_Id, tcd.Location_Id, tch.Location_Id) AS location_id,
								   COALESCE(tcg.Project_Location_Id, tcd.Project_Location_Id, tch.Project_Location_Id) AS project_location_id,
								   COALESCE(tcg.Occupation_Id, tcd.Occupation_Id, tch.Occupation_Id) AS occupation_id,
								   ISNULL(tcg.Schedule_Occupation_Id, tcd.Schedule_Occupation_Id) AS schedule_occupation_id,
								   tcg.Work_Start_Date,
								   tcg.Work_State,
								   tcg.G_Gross AS pay_amount,
								   tcg.Pay_Type_Id,
								   tcg.Is_Taxable,
								   tcg.Is_Compable,
								   tcg.Is_Feesable,
								   tcg.is_worked_hours AS is_worked_hours,
								   ISNULL(proj.Is_Exclude_From_WComp_Validation, 0) AS isExcludeFromWCompValidation,
								   tcg.Pay_Type,
								   tcg.Pay_Type_Code,
								   'Gross' AS showdescription,
								   inv.Invoice_Group_Id,
								   tch.Eor_Employee_Id,
								   COALESCE(proj.Wc_Group_Id, cl.Wc_Group_Id) AS wcGroupId,
								   proj.Contract_Type_Id AS Contract_Type_Id,
								   cl.Is_Force_Wc_On_Res AS isForceWCOnRes,
								   ps.Eor_Employee_Address_Res_Id,
								   loc.Country,
								   sched_occ.Wcomp_Type_Code,
								   ps.Employee_Type_Id,
								   1 AS Is_Wc_Setup_Misssing,
								   ps.Ssn,
								   ps.Last_Name,
								   ps.First_Name
                       FROM       Capspay.Tc_Timecard_Header tch ( NOLOCK )
                       INNER JOIN Capspay.Tc_Timecard_Day tcd ( NOLOCK ) ON tcd.timecard_header_id = tch.timecard_header_id
                                                                            AND tcd.is_deleted = 0
                       INNER JOIN CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                              AND tcg.timecard_day_id = tcd.timecard_day_id
                                                                              AND tcg.is_deleted = 0
                       INNER JOIN Capspay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                       INNER JOIN CapsPay.Cl_Project proj ( NOLOCK ) ON proj.Project_Id = pb.Project_Id
															AND proj.Is_Deleted = 0
                       INNER JOIN Capspay.Cl_Client cl ( NOLOCK ) ON cl.client_id = proj.client_id
                                                                     AND cl.is_deleted = 0
					   INNER JOIN Capspay.Pr_Invoice inv ( NOLOCK ) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
                       INNER JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK) ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
					                                                  AND ps.Is_Deleted=0
					   JOIN CapsPay.Hg_Schedule_Occupation sched_occ  ON sched_occ.Schedule_Occupation_Id = tcg.schedule_occupation_id
					                                                  AND sched_occ.Is_Deleted=0
                       INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id=tcg.location_id
					                                                  AND loc.Is_Deleted=0
                       WHERE      tch.is_deleted = 0
                                  AND inv.invoice_group_id = @P_Invoice_Group_Id
                       UNION ALL
                       --Hour card expenses with no timecard day
												  SELECT tch.Timecard_Header_Id,
								   ISNULL(tcg.Contract_Id, tch.Contract_Id) AS contract_id,
								   ISNULL(tcg.Union_Local_Id, tch.Union_Local_Id) AS union_local_id,
								   ISNULL(tcg.Location_Id, tch.Location_Id) AS location_id,
								   ISNULL(tcg.Project_Location_Id, tch.Project_Location_Id) AS project_location_id,
								   COALESCE(tcg.Occupation_Id, tch.Occupation_Id) AS occupation_id,
								   tcg.Schedule_Occupation_Id,
								   tcg.Work_Start_Date,
								   tcg.Work_State,
								   tcg.G_Gross AS pay_amount,
								   tcg.Pay_Type_Id,
								   tcg.Is_Taxable,
								   tcg.Is_Compable,
								   tcg.Is_Feesable,
								   tcg.is_worked_hours AS is_worked_hours,
								   ISNULL(proj.Is_Exclude_From_WComp_Validation, 0) AS isExcludeFromWCompValidation,
								   tcg.Pay_Type,
								   tcg.Pay_Type_Code,
								   'Gross' AS showdescription,
								   inv.Invoice_Group_Id,
								   tch.Eor_Employee_Id,
								   COALESCE(proj.Wc_Group_Id, cl.Wc_Group_Id) AS wcGroupId,
								   proj.Contract_Type_Id AS Contract_Type_Id,
								   cl.Is_Force_Wc_On_Res AS isForceWCOnRes,
								   ps.Eor_Employee_Address_Res_Id,
								   loc.Country,
								   sched_occ.Wcomp_Type_Code,
								   ps.Employee_Type_Id,
								   1 AS Is_Wc_Setup_Misssing,
								   ps.Ssn,
								   ps.Last_Name,
								   ps.First_Name
                       FROM       Capspay.Tc_Timecard_Header tch ( NOLOCK )
                       INNER JOIN CapsPay.vw_tc_timecard_gross tcg ( NOLOCK ) ON tcg.timecard_header_id = tch.timecard_header_id
                                                                              AND tcg.is_deleted = 0
                       INNER JOIN Capspay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                       INNER JOIN Capspay.Cl_Project proj ( NOLOCK ) ON proj.project_id = pb.project_id
                                                                        AND proj.is_deleted = 0
                       INNER JOIN Capspay.Cl_Client cl ( NOLOCK ) ON cl.client_id = proj.client_id
                                                                     AND cl.is_deleted = 0
                       INNER JOIN Capspay.Pr_Invoice inv ( NOLOCK ) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
					  INNER JOIN CapsPay.Ps_Pay_Sheet ps ( NOLOCK ) ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
					                                                   AND ps.Is_Deleted=0
					   JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = tcg.schedule_occupation_id
					                                                  AND sched_occ.Is_Deleted=0
                       INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id=tcg.location_id
					                                                  AND loc.Is_Deleted=0
                       WHERE      tch.is_deleted = 0
                                  AND tcg.timecard_day_id IS NULL
                                  AND inv.invoice_group_id = @P_Invoice_Group_Id
                       --Expenses
                       UNION ALL
												  SELECT tch.Timecard_Header_Id,
								   tch.Contract_Id,
								   tch.Union_Local_Id,
								   ISNULL(tce.Location_Id, tch.Location_Id) AS Location_id,
								   ISNULL(tce.Project_Location_Id, tch.Project_Location_Id) AS project_location_id,
								   tch.Occupation_Id,
								   tce.Schedule_Occupation_Id,
								   tce.Expense_Date,
								   tce.Work_State AS work_state,
								   tce.Expense_Amount AS pay_amount,
								   tce.Pay_Type_Id,
								   tce.Is_Taxable,
								   tce.Is_Compable AS is_compable,
								   tce.Is_Feesable AS is_feesable,
								   tce.is_worked_hours AS is_worked_hours,
								   ISNULL(proj.Is_Exclude_From_WComp_Validation, 0) AS isExcludeFromWCompValidation,
								   NULL AS Pay_Type,
								   NULL AS Pay_Type_Code,
								   'Expense' AS showdescription,
								   inv.Invoice_Group_Id,
								   tch.Eor_Employee_Id,
								   COALESCE(proj.Wc_Group_Id, cl.Wc_Group_Id) AS wcGroupId,
								   proj.Contract_Type_Id AS Contract_Type_Id,
								   cl.Is_Force_Wc_On_Res AS isForceWCOnRes,
								   ps.Eor_Employee_Address_Res_Id,
								   loc.Country,
								   sched_occ.Wcomp_Type_Code,
								   ps.Employee_Type_Id,
								   1 AS Is_Wc_Setup_Misssing,
								   ps.Ssn,
								   ps.Last_Name,
								   ps.First_Name
                       FROM       Capspay.Tc_Timecard_Header tch ( NOLOCK )
                       INNER JOIN CapsPay.vw_tc_expense tce ( NOLOCK ) ON tce.timecard_header_id = tch.timecard_header_id
                                                                       AND tce.is_deleted = 0
                       INNER JOIN Capspay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
                                                                    AND pb.is_deleted = 0
                       INNER JOIN CapsPay.Cl_Project proj ( NOLOCK ) ON proj.Project_Id = pb.Project_Id
															AND proj.Is_Deleted = 0
                       INNER JOIN Capspay.Cl_Client cl ( NOLOCK ) ON cl.client_id = proj.client_id
                                                                     AND cl.is_deleted = 0
					   INNER JOIN Capspay.Pr_Invoice inv ( NOLOCK ) ON inv.invoice_id = pb.invoice_id
                                                                       AND inv.is_deleted = 0
                       INNER JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)  ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
					                                                   AND ps.Is_Deleted=0
					   JOIN CapsPay.Hg_Schedule_Occupation sched_occ  ON sched_occ.Schedule_Occupation_Id = tce.schedule_occupation_id
					                                                  AND sched_occ.Is_Deleted=0
                       INNER JOIN CapsPay.Su_Location loc  ON loc.Location_Id=isnull(tce.location_id, tch.location_id) 
					                                                    AND loc.Is_Deleted=0
                       WHERE      tch.is_deleted = 0
                                  AND isnull(tch.timecard_type_id, 0) != 5
                                  AND inv.invoice_group_id = @P_Invoice_Group_Id
                        --Other Pay
                        UNION ALL
												   SELECT tch.Timecard_Header_Id,
								   tch.Contract_Id,
								   tch.Union_Local_Id,
								   tch.Location_Id,
								   tch.Project_Location_Id,
								   tch.Occupation_Id,
								   tco.Schedule_Occupation_Id,
								   tco.Other_Pay_Date,
								   tco.Work_State AS work_state,
								   tco.Other_Pay_Total_Gross AS pay_amount,
								   tco.Pay_Type_Id,
								   Is_Taxable AS is_taxable,
								   Is_Compable AS is_compable,
								   Is_Feesable AS is_feesable,
								   tco.is_worked_hours AS is_worked_hours,
								   ISNULL(proj.Is_Exclude_From_WComp_Validation, 0) AS isExcludeFromWCompValidation,
								   NULL AS Pay_Type,
								   NULL AS Pay_Type_Code,
								   'OtherPay' AS showdescription,
								   inv.Invoice_Group_Id,
								   tch.Eor_Employee_Id,
								   COALESCE(proj.Wc_Group_Id, cl.Wc_Group_Id) AS wcGroupId,
								   proj.Contract_Type_Id AS Contract_Type_Id,
								   cl.Is_Force_Wc_On_Res AS isForceWCOnRes,
								   ps.Eor_Employee_Address_Res_Id,
								   loc.Country,
								   sched_occ.Wcomp_Type_Code,
								   ps.Employee_Type_Id,
								   1 AS Is_Wc_Setup_Misssing,
								   ps.Ssn,
								   ps.Last_Name,
								   ps.First_Name
                        FROM       Capspay.Tc_Timecard_Header tch ( NOLOCK )
                        INNER JOIN CapsPay.vw_Tc_Other_Pay tco ( NOLOCK ) ON tco.timecard_header_id = tch.timecard_header_id
                                                                          AND tco.is_deleted = 0
                        INNER JOIN Capspay.Pa_Batch pb ( NOLOCK ) ON pb.batch_id = tch.batch_id
                                                                     AND pb.is_deleted = 0
                        INNER JOIN Capspay.Cl_Project proj ( NOLOCK ) ON proj.project_id = pb.project_id
                                                                         AND proj.is_deleted = 0
                        INNER JOIN Capspay.Cl_Client cl ( NOLOCK ) ON cl.client_id = proj.client_id
                                                                      AND cl.is_deleted = 0
                        INNER JOIN Capspay.Pr_Invoice inv ( NOLOCK ) ON inv.invoice_id = pb.invoice_id
                                                                        AND inv.is_deleted = 0
                        INNER JOIN CapsPay.Ps_Pay_Sheet ps ( NOLOCK ) ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
					                                                  AND ps.Is_Deleted=0
					   JOIN CapsPay.Hg_Schedule_Occupation sched_occ   ON sched_occ.Schedule_Occupation_Id = tco.schedule_occupation_id
					                                                  AND sched_occ.Is_Deleted=0
                       INNER JOIN CapsPay.Su_Location loc   ON loc.Location_Id= tch.location_id
					   AND loc.Is_Deleted=0
                        WHERE      tch.is_deleted = 0
                                   AND isnull(tch.timecard_type_id, 0) != 5
                                   AND inv.invoice_group_id = @P_Invoice_Group_Id) AS a;

                CREATE INDEX Ix_#tmp_gross_lines_timecard_header_id
                  ON #tmp_gross_lines(timecard_header_id);

                CREATE INDEX Ix_#tmp_gross_lines_location_id
                  ON #tmp_gross_lines(location_id);

                CREATE INDEX Ix_#tmp_gross_lines_project_location_id
                  ON #tmp_gross_lines(project_location_id);

                        DROP TABLE IF EXISTS #emp;
                        SELECT DISTINCT
                                Eor_Employee_Id
                        INTO #emp
                        FROM #tmp_gross_lines tcg
                        WHERE EXISTS
                        (
                            SELECT 1
                            FROM CapsPay.Pr_Invoice_Group ig
                                JOIN CapsPay.Ps_Pay_Sheet ps
                                    ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                        AND ps.eor_employee_id = tcg.eor_employee_id
                                        AND ps.Is_Deleted = 0
                                JOIN CapsPay.Tc_Timecard_Header tch
                                    ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                        AND tch.Is_Deleted = 0
                                JOIN CapsPay.Ps_Eor_Tax tax
                                    ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                        AND tax.Is_Deleted = 0
                            WHERE ig.Invoice_Group_Id = @P_Invoice_Group_Id
                                    AND tax.Tax_Type_Id = 4528
                                    AND tax.Amount > 0
                        );
                        DROP TABLE IF EXISTS #taxoverwithheldlist;
                        SELECT DISTINCT PS.Ssn,
                                PS.First_Name,
                                PS.Last_Name,
							                  ps.Eor_Employee_Id,
								                taxlocals.taxlimit
                                INTO #taxoverwithheldlist
                        FROM #emp emp 
                            JOIN CapsPay.Ps_Pay_Sheet PS 
                                ON ps.eor_employee_id = emp.eor_employee_id 
                                   AND ps.is_deleted = 0              
                            JOIN CapsPay.Pr_Invoice_Group ig
                                ON ig.Invoice_Group_Id = PS.Invoice_Group_Id
                                    AND ig.Is_Deleted = 0
                            JOIN CapsPay.Aa_Eor_Status eorstatus
                                ON eorstatus.Eor_Year = PS.Pay_Year
                                    AND eorstatus.Eor_Id = ig.Eor_Id
                            JOIN CapsPay.Tc_Timecard_Header tch
                                ON tch.Pay_Sheet_Id = PS.Pay_Sheet_Id
                                    AND tch.Is_Deleted = 0
                            JOIN CapsPay.Ps_Eor_Tax tax
                                ON tax.Timecard_Header_Id = tch.Timecard_Header_Id
                                    AND tax.Is_Deleted = 0
                            JOIN CapsPay.Symmetry_Taxes_Tax_Locals taxlocals
                                ON taxlocals.uTaxID = tax.Tax_Type
                                    AND YEAR(taxlocals.taxEffectiveDate) = PS.Pay_Year
                        WHERE ISNULL(eorstatus.Eor_Status,'') != 'Closed'
                                AND tax.Tax_Type_Id = 4528
                                AND PS.Is_Deleted = 0
						                    AND ig.is_finalized = 1
                        GROUP BY PS.Ssn,
                                 PS.First_Name,
                                 PS.Last_Name,
								                 ps.Eor_Employee_Id,
								                 taxlocals.taxlimit
                        HAVING SUM(tax.Amount) > taxlocals.taxlimit
                        ORDER BY PS.Eor_Employee_Id;

				IF EXISTS (SELECT 1 FROM #taxoverwithheldlist)
					BEGIN
				 INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT  DISTINCT
                             NULL AS Invoice_id,
                             NULL AS Invoice_sheet_id,
                            'GTN' AS Message_type,
						    CONCAT('xxx-xx-',RIGHT(twhl.ssn,4), ' - ', twhl.first_name, ' ',twhl.last_name,' Eor Employee Id(',CONVERT(VARCHAR(50), twhl.eor_employee_id),') is exceeding the FICA YTD limit.') AS [Message],
                            0 AS Deleted,
                            GETDATE() AS Created_on,
                            @P_User_Id AS Created_by,
                            @P_Invoice_Group_Id,
                           'E' AS Severity
				FROM #taxoverwithheldlist twhl;
              SELECT  @V_FICA_limit_exceeded = @@ROWCOUNT;
				   END;

           DROP TABLE IF EXISTS #tmp_employee_sui_state

                CREATE TABLE #tmp_employee_sui_state
                  (
                     eor_employee_id INT,
                     sui_state       VARCHAR(10)
                  );

                --For PAI, non US employees Sui State for workers comp validation below.
                INSERT INTO #tmp_employee_sui_state
                SELECT     DISTINCT
                           w4fed.eor_employee_id,
                           w4fed.sui_state

                FROM       Capspay.Eo_Eor_Employee_W4_Fed w4fed
                INNER JOIN (SELECT     w4fed.eor_employee_id,
                                       MAX(w4fed.effective_date) AS w4fed_effective_date
                            FROM       #tmp_gross_lines tcg
                            INNER JOIN Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tch.is_deleted = 0
                            INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                                                                      AND Emp.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp.eor_employee_id = Emp_addr.eor_employee_id
                                                                                   AND Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
                                                                                   AND Emp_addr.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
                                                                               AND w4fed.is_deleted = 0
                            WHERE      isnull(emp_addr.country, '') != 'USA'
                                       AND isnull(emp_addr.state, '') = ''
                            GROUP      BY
                             w4fed.eor_employee_id) AS max_w4fed ON max_w4fed.eor_employee_id = w4fed.eor_employee_id
                                                                    AND w4fed.is_deleted = 0
                                                                    AND max_w4fed.w4fed_effective_date = w4fed.effective_date;

                CREATE INDEX Ix_#tmp_employee_sui_state
                  ON #tmp_employee_sui_state(eor_employee_id)
                  INCLUDE(Sui_state);

				
				DROP TABLE IF EXISTS #tmp_Wc_sui_state

                CREATE TABLE #tmp_Wc_sui_state
                  (
                     eor_employee_id INT,
                     sui_state       VARCHAR(10)
                  );

                --For PAI, non US employees Sui State for workers comp validation below.
                INSERT INTO #tmp_Wc_sui_state
                SELECT     DISTINCT
                           w4fed.eor_employee_id,
                           w4fed.sui_state

                FROM       Capspay.Eo_Eor_Employee_W4_Fed w4fed
                INNER JOIN (SELECT     w4fed.eor_employee_id,
                                       MAX(w4fed.effective_date) AS w4fed_effective_date
                            FROM       #tmp_gross_lines tcg
                            INNER JOIN Capspay.Tc_Timecard_Header tch ON tcg.timecard_header_id = tch.timecard_header_id
                                                                         AND tch.is_deleted = 0
                            INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                  AND ps.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                                                                      AND Emp.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp.eor_employee_id = Emp_addr.eor_employee_id
                                                                                   AND Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
                                                                                   AND Emp_addr.is_deleted = 0
                            INNER JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
                                                                               AND w4fed.is_deleted = 0
                            WHERE      isnull(emp_addr.country, '') != 'USA'
                                       AND isnull(emp_addr.state, '') = ''
                            GROUP      BY
                             w4fed.eor_employee_id) AS max_w4fed ON max_w4fed.eor_employee_id = w4fed.eor_employee_id
                                                                    AND w4fed.is_deleted = 0
                                                                    AND max_w4fed.w4fed_effective_date = w4fed.effective_date;       

		        UPDATE tcg
							SET tcg.Is_Wc_Setup_Misssing = 0
							FROM #tmp_gross_lines tcg
							WHERE ISNULL(tcg.wcGroupId,0)=0

											UPDATE tcg
							SET tcg.Is_Wc_Setup_Misssing = 0
							FROM #tmp_gross_lines tcg
								INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr
									ON tcg.Eor_Employee_Id = emp_addr.Eor_Employee_Id
									   AND emp_addr.Eor_Employee_Address_Id = tcg.Eor_Employee_Address_Res_Id
									   AND emp_addr.Is_Deleted = 0
								INNER JOIN CapsPay.Cf_Wc_Group wcg
									ON wcg.Wc_Group_Id = tcg.wcGroupId
									   AND wcg.Is_Exclude_Corp = 0
									   AND wcg.Is_Active = 1
									   AND wcg.Is_Deleted = 0
								INNER JOIN CapsPay.Cf_Wc_State wcstate
									ON wcg.Wc_Group_Id = wcstate.Wc_Group_Id
									   --AND tcg.Work_State = wcstate.State
									   AND wcstate.Is_Deleted = 0
									   AND COALESCE(wcstate.Is_Employee_Workers_Comp, 0) = 0
								INNER JOIN CapsPay.Cf_Wc_Code wccode
									ON wccode.Wc_Code_Id = wcstate.Wc_Code_Id
									   AND wccode.Is_Deleted = 0
								INNER JOIN CapsPay.Ax_Work_Comp_Def wcdef
									ON tcg.Contract_Type_Id = wcdef.Contract_Type_Id
									   AND tcg.Wcomp_Type_Code = wcdef.Work_Comp_Type
									   AND wcdef.Is_Deleted = 0
								INNER JOIN CapsPay.Ax_Work_Comp_Mapping wcmap
									ON wcmap.Am_Wcomp_Code = CONCAT(wccode.Wc_Code, ISNULL(wcstate.sub_wc_code, ''))
									   AND wcdef.Ax_Work_Comp_Def_Id = wcmap.Ax_Work_Comp_Def_Id
									   --AND tcg.Work_State = wcmap.State
									   AND wcmap.Is_Deleted = 0
								LEFT JOIN #tmp_Wc_sui_state sui_state
									ON sui_state.eor_employee_id = tcg.Eor_Employee_Id
							WHERE tcg.Is_Compable = 1
								  AND tcg.Employee_Type_Id != 2
                  AND tcg.Is_Wc_Setup_Misssing = 1
								  AND wcstate.State = CASE
														  WHEN tcg.Country = 'US'
															   AND ISNULL(tcg.isForceWCOnRes, 0) = 1 THEN
															  emp_addr.State
														  WHEN tcg.Country = 'US'
															   AND ISNULL(tcg.isForceWCOnRes, 0) = 0 THEN
															  tcg.Work_State
														  ELSE
															  COALESCE(emp_addr.State, sui_state.sui_state, tcg.Work_State)
													  END;


							INSERT INTO CapsPay.Pr_Invoice_Messages
							(
								Invoice_Id,
								Invoice_Sheet_Id,
								Message_Type,
								[Message],
								Is_Deleted,
								Created_On,
								Created_By,
								Invoice_Group_Id,
								Severity
							)
							SELECT DISTINCT
								   NULL AS Invoice_Id,
								   NULL AS Invoice_Sheet_Id,
								   'GTN' AS Message_Type,
								   CONCAT('xxx-xx-',RIGHT(tcg.ssn,4), ' - ', tcg.first_name, ' ', tcg.last_name,' Workers compensation setup is missing for this state ', CASE
														  WHEN tcg.Country = 'US'
															   AND ISNULL(tcg.isForceWCOnRes, 0) = 1 THEN
															  emp_addr.State
														  WHEN tcg.Country = 'US'
															   AND ISNULL(tcg.isForceWCOnRes, 0) = 0 THEN
															  tcg.Work_State
														  ELSE
															  COALESCE(emp_addr.State, sui_state.sui_state, tcg.Work_State)
													  END) AS [Message],
								   0 AS Is_Deleted,
								   GETDATE(),
								   @P_User_Id,
								   @P_Invoice_Group_Id,
								   'E' AS Severity
							FROM #tmp_gross_lines tcg
              		INNER JOIN CapsPay.Eo_Eor_Employee_Address emp_addr
									ON tcg.Eor_Employee_Id = emp_addr.Eor_Employee_Id
									   AND emp_addr.Eor_Employee_Address_Id = tcg.Eor_Employee_Address_Res_Id
									   AND emp_addr.Is_Deleted = 0
                                  	LEFT JOIN #tmp_Wc_sui_state sui_state
									ON sui_state.eor_employee_id = tcg.Eor_Employee_Id
							WHERE tcg.Is_Wc_Setup_Misssing = 1
								  AND NOT EXISTS
							(
								SELECT 1
								FROM CapsPay.Pr_Invoice_Messages pr
								WHERE pr.Invoice_Group_Id = @P_Invoice_Group_Id
									  AND pr.Message = CONCAT('xxx-xx-',RIGHT(tcg.ssn,4), ' - ', tcg.first_name, ' ', tcg.last_name,' Workers compensation setup is missing for this state ', CASE
														  WHEN tcg.Country = 'US'
															   AND ISNULL(tcg.isForceWCOnRes, 0) = 1 THEN
															  emp_addr.State
														  WHEN tcg.Country = 'US'
															   AND ISNULL(tcg.isForceWCOnRes, 0) = 0 THEN
															  tcg.Work_State
														  ELSE
															  COALESCE(emp_addr.State, sui_state.sui_state, tcg.Work_State)
													  END)
									  AND pr.Is_Deleted = 0
							);

                SELECT @V_Missing_Workers_Comp_Setup_Count = @@ROWCOUNT;


                SELECT     Ps.eor_employee_id,
                          CASE
                             WHEN Loc.country = 'US'  AND isnull(cl.Is_Force_Wc_On_Res,0) = 1 THEN
                               Emp_addr.state 
							               WHEN Loc.country = 'US' AND isnull(cl.Is_Force_Wc_On_Res,0) = 0 THEN 
						                   Tcg.work_state
                             ELSE
                               COALESCE(Emp_addr.state, sui_state.sui_state, tcg.work_state)
                          END AS Work_state,
                           Tch.timecard_header_id,
                           SUM(Tcg.pay_amount) AS Gross_amount,
						   tcg.isExcludeFromWCompValidation
                INTO       #tmp_employee_gross
                FROM       Capspay.Ps_Pay_Sheet ps
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN #tmp_gross_lines tcg ON Tcg.timecard_header_id = Tch.timecard_header_id AND tcg.is_worked_hours=1
                INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                          AND Ig.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                                                          AND Emp.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp.eor_employee_id = Emp_addr.eor_employee_id
                                                                       AND Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
                                                                       AND Emp_addr.is_deleted = 0
                INNER JOIN Capspay.Cl_Client cl ON Cl.client_id = Ig.client_id
                                                   AND Cl.is_deleted = 0
                INNER JOIN Capspay.Cf_Wc_Group wcg ON Wcg.wc_group_id = tcg.wcGroupId
                                                      AND Wcg.is_deleted = 0
                INNER JOIN Capspay.Cf_Wc_State wcst ON Wcst.wc_group_id = Wcg.wc_group_id
                                                       AND Wcst.is_deleted = 0
                INNER JOIN Capspay.Cf_Wc_Code cfc ON Cfc.wc_code_id = Wcst.wc_code_id
                                                     AND Cfc.is_deleted = 0
                INNER JOIN Capspay.Su_Location loc ON Loc.location_id = Tcg.location_id
                                                      AND Loc.is_deleted = 0
                LEFT JOIN  #tmp_employee_sui_state sui_state ON sui_state.eor_employee_id = ps.eor_employee_id
                WHERE      Ps.is_deleted = 0
                           AND Ps.invoice_group_id = @P_Invoice_Group_Id
                           AND Tcg.is_compable = 1
                           AND NOT EXISTS (SELECT     Sched_occ.schedule_occupation_id
                                           FROM       Capspay.Ps_Pay_Sheet ps
                                           INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                           INNER JOIN Capspay.Em_Occupation occ ON Occ.occupation_id = Tch.occupation_id
                                           INNER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Occ.schedule_occupation_id = Sched_occ.schedule_occupation_id
                                           WHERE      Tch.is_deleted = 0
                                                      AND Ps.is_deleted = 0
                                                      AND Ps.invoice_group_id = @P_Invoice_Group_Id
                                                      AND (Sched_occ.wcomp_type_code LIKE '%NC%'
                                                            OR Sched_occ.wcomp_type_code LIKE '%NO WC'
                                                            OR Sched_occ.wcomp_type_code = 'NONE'))
                GROUP      BY
                  Ps.eor_employee_id,
                  Tch.timecard_header_id,
				  tcg.isExcludeFromWCompValidation,
                  CASE
                      WHEN Loc.country = 'US'  AND isnull(cl.Is_Force_Wc_On_Res,0) = 1 THEN
                           Emp_addr.state 
							        WHEN Loc.country = 'US' AND isnull(cl.Is_Force_Wc_On_Res,0) = 0 THEN 
						               Tcg.work_state
                      ELSE
                      COALESCE(Emp_addr.state, sui_state.sui_state, tcg.work_state)
                  END
                HAVING
                  SUM(Tcg.pay_amount) > 1;

                SELECT     Ps.eor_employee_id,
                           CASE
                             WHEN isnull(cl.Is_Force_Wc_On_Res,0) = 1 THEN
								               Emp_addr.state 
					                   WHEN isnull(cl.Is_Force_Wc_On_Res,0) = 0 THEN 
                               Tcb.work_state
                             ELSE
                               COALESCE(Emp_addr.state, sui_state.sui_state, tcb.work_state)
                           END AS Work_state
                INTO       #tmp_employee_wc_billed
                FROM       Capspay.Ps_Pay_Sheet ps
                INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = Ps.eor_employee_id
                INNER JOIN Capspay.Eo_Eor_Employee_Address emp_addr ON Emp.eor_employee_id = Emp_addr.eor_employee_id
                                                                       AND Emp_addr.is_deleted = 0
                                                                       AND Emp_addr.eor_employee_address_id = Ps.eor_employee_address_res_id
                INNER JOIN Capspay.Pr_Invoice_Group ig ON Ig.invoice_group_id = Ps.invoice_group_id
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                INNER JOIN Capspay.Tc_Timecard_Billing_Workers_Comp tcb ON Tcb.timecard_header_id = Tch.timecard_header_id
                                                                           AND Tcb.is_deleted = 0
				INNER JOIN Capspay.Cl_Client cl on cl.client_id = ig.client_id and cl.is_deleted = 0	
                LEFT JOIN  #tmp_employee_sui_state sui_state ON sui_state.eor_employee_id = ps.eor_employee_id
                WHERE      Ps.is_deleted = 0
                           AND Emp.is_deleted = 0
                           AND Ig.is_deleted = 0
                           AND Tch.is_deleted = 0
                           AND Ps.invoice_group_id = @P_Invoice_Group_Id
                           AND Tcb.wc_code_id IS NOT NULL
                GROUP      BY
                  Ps.eor_employee_id,
                  CASE
                    WHEN isnull(cl.Is_Force_Wc_On_Res,0) = 1 THEN
					            Emp_addr.state 
				          	WHEN isnull(cl.Is_Force_Wc_On_Res,0) = 0 THEN 
                      Tcb.work_state
                    ELSE
                      COALESCE(Emp_addr.state, sui_state.sui_state, tcb.work_state)
                  END;

                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT     NULL AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           concat(Emp_m.ssn, ' - ', Emp_m.first_name, ' ', Emp_m.last_name, ' no Workers Comp billed for state ', T1.work_state) AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           @P_Invoice_Group_Id,
                           'E' AS Severity
                FROM       #tmp_employee_gross t1
                INNER JOIN Capspay.Eo_Eor_Employee emp ON Emp.eor_employee_id = T1.eor_employee_id
                INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                   AND Emp_m.is_deleted = 0
                LEFT JOIN  #tmp_employee_wc_billed t2 ON T2.eor_employee_id = T1.eor_employee_id
                                                         AND T2.work_state = T1.work_state
                WHERE      Emp.is_deleted = 0
                           AND T2.work_state IS NULL
                           AND @V_Reissue_Batch = 0
						   AND t1.isExcludeFromWCompValidation = 0;

                SELECT @V_Missing_Workers_Comp_Tc_Count = @@ROWCOUNT;


                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT     NULL AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           concat(ps.ssn, ' - ', ps.first_name, ' ', ps.last_name, ' Eor Employee Id('+CONVERT(VARCHAR(50),tch.eor_employee_id)+') does not match with Paysheet(',+CONVERT(VARCHAR(50),ps.Eor_Employee_Id))+')' AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           @P_Invoice_Group_Id,
                           'E' AS Severity
                FROM       CapsPay.Ps_Pay_Sheet ps
				INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND tch.Is_Deleted=0
                WHERE      ps.Is_Deleted=0 AND ps.Eor_Employee_Id!=tch.Eor_Employee_Id AND ps.Invoice_Group_Id=@P_Invoice_Group_Id

				SET @V_Incorrect_Employee_Id_Count=@@ROWCOUNT;

                --Show ID XXXXX - timecard deductions
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT     inv.invoice_id AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           concat('Batch # ', CONVERT(VARCHAR, pb.batch_id), ', Timecard Header # ', CONVERT(VARCHAR, tch.timecard_header_id), ' has Show ID as ', tc_ded.tk2_val) AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           @P_Invoice_Group_Id,
                           'E' AS Severity
                FROM       Capspay.Pr_Invoice inv
                INNER JOIN Capspay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                  AND pb.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                             AND tch.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                   AND tc_ded.is_deleted = 0
                WHERE      inv.invoice_group_id = @P_Invoice_Group_Id
                           AND tc_ded.tk2_val LIKE '%X%';

                SELECT @V_Show_Id_Xxxxx = @@ROWCOUNT;


----Logic to handle Missing Payment types on the Timecard Gross records

				  INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT       NULL AS Invoice_id,
                             NULL AS Invoice_sheet_id,
                            'GTN' AS Message_type,
						    CONCAT('Timecard header # ', CONVERT(VARCHAR, tcg.timecard_header_id), ' has a row of pay with an unmapped pay-type on ', tcg.work_start_date),
                            0 AS Deleted,
                            GETDATE() AS Created_on,
                            @P_User_Id AS Created_by,
                            @P_Invoice_Group_Id,
                           'E' AS Severity
              from #tmp_gross_lines tcg
              WHERE tcg.invoice_group_id = @P_Invoice_Group_Id
              AND (isnull(tcg.pay_type,'') = '' or isnull(tcg.pay_type_code,'') = '')
			        AND tcg.showdescription='Gross'



                SELECT @V_Payment_Unmapped = @@ROWCOUNT;

                --
                -- Check Handling Fees applied to each Employee (unless no feesable gross, zero rate, or adjustment) 
                --
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT          NULL AS Invoice_id,
                                NULL AS Invoice_sheet_id,
                                'GTN' AS Message_type,
                                Emp_m.ssn + ' - ' + MAX(Emp_m.first_name) + ' '
                                + MAX(Emp_m.last_name)
                                + ' no Handling Fee applied' AS [Message],
                                0 AS Deleted,
                                GETDATE() AS Created_on,
                                @P_User_Id AS Created_by,
                                Ig.invoice_group_id,
                                'W' AS Severity
                FROM            Capspay.Pr_Invoice_Group ig
                INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                           AND Ps.is_deleted = 0
                                                           AND Ig.invoice_group_id = @P_Invoice_Group_Id
                INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                          AND Inv.is_deleted = 0
                INNER JOIN      Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
                                                       AND Pb.is_deleted = 0
                LEFT OUTER JOIN Capspay.Pa_Batch_Fee pb_fee ON Pb.batch_id = Pb_fee.batch_id
                                                               AND Pb_fee.is_flat_fee_for_batch = 0
                                                               AND Pb_fee.is_deleted = 0
                INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.batch_id = Pb.batch_id
                                                                  AND Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                  AND Tch.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                              AND Tcha.is_deleted = 0
                                                                              AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                              AND (COALESCE(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                                    OR Tcha.is_adjust_billing = 1)
                INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                           AND Proj.is_deleted = 0
                INNER JOIN      Capspay.Cl_Client cl ON Proj.client_id = Cl.client_id
                                                        AND Cl.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                        AND Tcg.is_feesable = 1
                INNER JOIN      Capspay.Su_Location loc ON Tcg.location_id = Loc.location_id
                                                           AND Loc.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON Tch.eor_employee_id = Emp.eor_employee_id
                                                               AND Cl.eor_id = Emp.eor_id
                                                               AND Emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                        AND Emp_m.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Billing_Fee bill ON Tch.timecard_header_id = Bill.timecard_header_id
                                                                        AND Bill.is_deleted = 0
                                                                        AND Bill.fee_type_id <> 1807 -- Remove Postage #5596
                LEFT OUTER JOIN Capspay.Cl_Client_Fee cfee ON Bill.fee_type_id = Cfee.fee_type_id
                                                              AND Cl.client_id = Cfee.client_id
                                                              AND Cfee.is_deleted = 0
                LEFT OUTER JOIN Capspay.Cf_Fee_Type ftype ON Bill.fee_type_id = Ftype.fee_type_id
                                                             AND SUBSTRING(Ftype.fee_type, 1, 2) = 'HF'
                                                             AND Ftype.is_deleted = 0
                                                             AND (Cfee.fee_type_id IS NULL
                                                                   OR COALESCE(Cfee.rate, 0.00) = 0
                                                                   OR Ftype.fee_type_id IS NULL)
                WHERE           Ig.is_deleted = 0
                                AND Pb.batch_type != 'Accr-Payout'
                                AND Pb.batch_type != 'Adjustment'
                                AND Pb.batch_type != 'FeeOnly'
                                AND Pb.batch_type != 'Reissue-Checks'
                GROUP           BY
                  Emp_m.ssn,
                  Ig.invoice_group_id,
                  ps.pay_sheet_id
                HAVING
                  SUM(COALESCE(Tcg.pay_amount, 0.00)) > 0.25
                  AND SUM(COALESCE(Bill.amount, 0.00)) = 0;

                SELECT @V_Missing_Handling_Fee_Tc_Count = @@ROWCOUNT;





                -- Check for Non Corp / Non Medi Exempt Employees that don't have any Medicare
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT          NULL AS Invoice_id,
                                NULL AS Invoice_sheet_id,
                                'GTN' AS Message_type,
                                MAX(Emp_m.ssn) + ' - ' + MAX(Emp_m.first_name)
                                + ' ' + MAX(Emp_m.last_name)
                                + ' does not have any Medicare' AS [Message],
                                0 AS Deleted,
                                GETDATE() AS Created_on,
                                @P_User_Id AS Created_by,
                                Ig.invoice_group_id,
                                'E' AS Severity
                FROM            Capspay.Pr_Invoice_Group ig
                INNER JOIN      Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                                        AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                        AND Cl.is_deleted = 0
                                                        AND Ig.is_deleted = 0
                INNER JOIN      Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                           AND Ps.is_deleted = 0
                INNER JOIN      Capspay.Pr_Invoice inv ON Ig.invoice_group_id = Inv.invoice_group_id
                                                          AND Inv.is_deleted = 0
                INNER JOIN      Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                  AND Tch.is_deleted = 0
                LEFT OUTER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tch.timecard_header_id = Tcha.timecard_header_id
                                                                              AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                              AND COALESCE(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                              AND Tcha.is_deleted = 0
                INNER JOIN      #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                        AND Tcg.is_taxable = 1
                INNER JOIN      Capspay.Cl_Project_Location proj_loc ON Tcg.project_location_id = Proj_loc.project_location_id
                INNER JOIN      Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                       AND Pb.is_deleted = 0
                INNER JOIN      Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                           AND Proj.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                               AND Ig.eor_id = Emp.eor_id
                                                               AND Emp.is_deleted = 0
                INNER JOIN      Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                        AND Emp_m.is_deleted = 0
                INNER JOIN      Capspay.Aa_Employee_Type emp_type ON Emp.employee_type_id = Emp_type.employee_type_id
                                                                     AND Emp_type.employee_type_id != 2
                                                                     AND Emp_type.is_exempt_medi = 0
                                                                     AND Emp_type.is_deleted = 0
                LEFT OUTER JOIN Capspay.Ps_Eor_Tax tax ON Tax.timecard_header_id = Tch.timecard_header_id
                                                          AND Tax.tax_type_id = 4530 -- Employee Medi
                                                          AND Tax.is_deleted = 0
                WHERE           Ig.is_deleted = 0
                                AND (Proj_loc.country = 'US'
                                      OR Emp_m.citizen_status = 'C'
                                      OR Emp_m.citizen_status = 'G')
                GROUP           BY
                  Emp_m.ssn,
                  Ig.invoice_group_id,
                  ps.pay_sheet_id
                HAVING
                  SUM(COALESCE(Tax.amount, 0.00)) = 0.00
                  AND (SUM(COALESCE(Tax.taxable_amount, 0.00)) > 0.00
                        OR SUM(Tax.taxable_amount) IS NULL)
                  AND SUM(Tcg.pay_amount) > 0.25;

                SET @V_Missing_Medicare_Tc_Count = CASE
                                                     WHEN @@ROWCOUNT < 0 THEN
                                                       0
                                                     ELSE
                                                       @@ROWCOUNT
                                                   END;

                -- Check for multiple MTFs for a State
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT     NULL AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           MAX(Emp_m.ssn) + ' - ' + MAX(Emp_m.first_name)
                           + ' ' + MAX(Emp_m.last_name)
                           + ' has multiple MTFs for State '
                           + MAX(Mtf.state)
                           + ' , delete all but one for each State and re-run' AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           Ig.invoice_group_id,
                           'E' AS Severity
                FROM       Capspay.Pr_Invoice_Group ig
                INNER JOIN Capspay.Cl_Client cl ON Ig.client_id = Cl.client_id
                                                   AND Ig.invoice_group_id = @P_Invoice_Group_Id
                                                   AND Cl.is_deleted = 0
                                                   AND Ig.is_deleted = 0
                INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                                      AND Ps.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                             AND Tch.is_deleted = 0
                INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tch.timecard_header_id = Tcha.timecard_header_id
                                                                         AND isnull(Tcha.is_negative_adjustment, 0) = 0
                                                                         AND COALESCE(Tch.timecard_header_adjusted_from_id, 0) = 0
                                                                         AND Tcha.is_deleted = 0
                INNER JOIN #tmp_gross_lines tcg ON Tch.timecard_header_id = Tcg.timecard_header_id
                                                   AND Tcg.is_taxable = 1
                INNER JOIN Capspay.Cl_Project_Location proj_loc ON Tcg.project_location_id = Proj_loc.project_location_id
                INNER JOIN Capspay.Pa_Batch pb ON Tch.batch_id = Pb.batch_id
                                                  AND Pb.is_deleted = 0
                INNER JOIN Capspay.Cl_Project proj ON Pb.project_id = Proj.project_id
                                                      AND Proj.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                                          AND Ig.eor_id = Emp.eor_id
                                                          AND Emp.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee_Master emp_m ON Emp_m.eor_employee_master_id = Emp.eor_employee_master_id
                                                                   AND Emp_m.is_deleted = 0
                INNER JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund mtf ON Emp.eor_employee_id = Mtf.eor_employee_id
                                                                           AND Mtf.is_active = 1
                                                                           AND Mtf.is_deleted = 0
                WHERE      Ig.is_deleted = 0
                GROUP      BY
                  Emp_m.ssn,
                  Mtf.state,
                  Ig.invoice_group_id,
                  ps.pay_sheet_id
                HAVING
                  COUNT(DISTINCT Mtf.eor_employee_minor_trust_fund_id) > 1;

                SET @V_Multiple_State_Mtf_Tc_Count = CASE
                                                       WHEN @@ROWCOUNT < 0 THEN
                                                         0
                                                       ELSE
                                                         @@ROWCOUNT
                                                     END;
				
				
				--#8749 Geocode missing in employee address
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
					SELECT NULL AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           concat('xxx-xx-',RIGHT(ps.ssn,4), ' - ', ps.first_name, ' ', ps.last_name, ' -  Geocode is missing in employee address. Please save employee address.') AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           @P_Invoice_Group_Id,
                           'E' AS Severity
					FROM CapsPay.Ps_Pay_Sheet ps
					JOIN CapsPay.Eo_Eor_Employee_Address paddr ON paddr.Eor_Employee_Address_Id = ps.Eor_Employee_Address_Res_Id AND paddr.Is_Deleted=0
					WHERE ps.Is_Deleted=0 AND ISNULL(paddr.Addr_Geocode,'') ='' AND ps.Employee_Type_Id!=2 AND ps.Invoice_Group_Id=@P_Invoice_Group_Id
          and paddr.country='US'

                SET @V_Geocode_missing = CASE WHEN @@ROWCOUNT < 0 THEN
                                                         0
                                                       ELSE
                                                         @@ROWCOUNT
                                                     END;
                      INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
					SELECT DISTINCT NULL AS Invoice_id,
                           NULL AS Invoice_sheet_id,
                           'GTN' AS Message_type,
                           CONCAT('xxx-xx-',RIGHT(empm.ssn,4), ' - ', empm.first_name, ' ', empm.last_name, ' Employee not added to vacation accrual policy') AS [Message],
                           0 AS Deleted,
                           GETDATE() AS Created_on,
                           @P_User_Id AS Created_by,
                           @P_Invoice_Group_Id,
                           'W' AS Severity
FROM
        CapsPay.Ps_Pay_Sheet ps
    JOIN
        CapsPay.Pr_Invoice_Group           ing
            ON ps.Invoice_Group_Id          = ing.Invoice_Group_Id
               AND  ing.Is_Deleted   = 0
    JOIN
        CapsPay.Cl_Client         cl
            ON cl.Client_Id      = ing.Client_Id
               AND  cl.Is_Deleted = 0
   JOIN CapsPay.Eo_Eor_Employee emp
   ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
   AND emp.Is_Deleted=0
   JOIN CapsPay.Eo_Eor_Employee_Master empm
   ON empm.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
   AND empm.Is_Deleted=0
WHERE ps.Invoice_Group_Id=@P_Invoice_Group_Id
AND ps.Is_Deleted=0 and 
        NOT EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Vacation_Accrual_Employee vacemp
        WHERE
            vacemp.Eor_Employee_Id = ps.Eor_Employee_Id
            AND vacemp.Client_Id   = cl.Client_Id
            AND vacemp.Is_Deleted  = 0
    )
        AND EXISTS
    (
        SELECT
            1
        FROM
            CapsPay.Vacation_Accrual vacacc
        WHERE
            cl.Client_Id        = vacacc.Client_Id
            AND vacacc.Is_Deleted = 0
            AND vacacc.Is_Active  = 1
    )
    AND NOT EXISTS (
        SELECT 1
        FROM CapsPay.Pr_Invoice_Messages m
        WHERE m.Invoice_Group_Id = @P_Invoice_Group_Id
          AND m.Message_Type = 'GTN'
          AND m.Is_Deleted = 0
          AND m.[Message] = CONCAT('xxx-xx-',RIGHT(empm.ssn,4), ' - ', empm.first_name, ' ', empm.last_name, ' Employee not added to vacation accrual policy')
          )

	INSERT INTO CapsPay.Pr_Invoice_Messages
    (
        Invoice_Id,
        Invoice_Sheet_Id,
        Message_Type, -- AS Process_Type,
        [Message],    -- AS compute_msg,
        Is_Deleted,   -- AS Deleted,
        Created_On,
        Created_By,
        Invoice_Group_Id,
        Severity
    )
            SELECT DISTINCT 
                    NULL               AS Invoice_id,
                    NULL               AS Invoice_sheet_id,
                    'GTN'              AS Message_type,
                        CONCAT(
           'XXX-XX-', RIGHT(ps.Ssn, 4), ' - ', ps.First_Name, ' ', ps.Last_Name,
        ' (EOR Employee Id ', ps.Eor_Employee_Id, ') ',
        'Tax Override amount (', ISNULL(tco.Tax_Override_Amount,0.00), ') ',
        'is LESS than GTN calculated tax (',  ISNULL(tco.Calculated_Tax,0.00), ') ',IIF(ISNULL(pt.State,'')!='','for State: ',' '), ISNULL(pt.State,'')
    )            AS [Message],
                    0                  AS Deleted,
                    GETDATE()          AS Created_on,
                    @P_User_Id         AS Created_by,
                    @P_Invoice_Group_Id,
                    'W'                AS Severity
            FROM
                    CapsPay.Pr_Invoice_Group   ig
                JOIN
                    CapsPay.Pr_Invoice         inv
                        ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                           AND inv.Is_Deleted = 0
                JOIN
                    CapsPay.Pa_Batch           pb
                        ON pb.Invoice_Id = inv.Invoice_Id
                           AND pb.Is_Deleted = 0
                JOIN
                    CapsPay.Tc_Timecard_Header tch
                        ON tch.Batch_Id = pb.Batch_Id
                           AND tch.Is_Deleted = 0
                JOIN
                    CapsPay.Tc_Tax_Override    tco
                        ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tco.Is_Deleted = 0
                JOIN
                    CapsPay.Ps_Pay_Sheet       ps
                        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                           AND ps.Is_Deleted = 0
                JOIN
                    CapsPay.Pr_Tax_Type        pt
                        ON pt.Tax_Type_Id = tco.Tax_Type_Id
                           AND pt.Is_Deleted = 0
            WHERE
                    ig.Invoice_Group_Id = @P_Invoice_Group_Id
                    AND tco.Tax_Override_Amount IS NOT NULL
                    AND tco.Tax_Override_Amount < tco.Calculated_Tax
					AND NOT EXISTS (
        SELECT 1
        FROM CapsPay.Pr_Invoice_Messages m
        WHERE m.Invoice_Group_Id = @P_Invoice_Group_Id
          AND m.Message_Type = 'GTN'
          AND m.Is_Deleted = 0
          AND m.[Message] = CONCAT(
                'XXX-XX-', RIGHT(ps.Ssn, 4), ' - ', ps.First_Name, ' ', ps.Last_Name,
                ' (EOR Employee Id ', ps.Eor_Employee_Id, ') ',
                'Tax Override amount (', ISNULL(tco.Tax_Override_Amount,0.00), ') ',
                'is LESS than GTN calculated tax (', ISNULL(tco.Calculated_Tax,0.00), ') ',
                IIF(ISNULL(pt.State,'')!='','for State: ',' '), ISNULL(pt.State,'')
          )
    );

INSERT INTO CapsPay.Pr_Invoice_Messages
    (
        Invoice_Id,
        Invoice_Sheet_Id,
        Message_Type, -- AS Process_Type,
        [Message],    -- AS compute_msg,
        Is_Deleted,   -- AS Deleted,
        Created_On,
        Created_By,
        Invoice_Group_Id,
        Severity
    )
            SELECT DISTINCT
                    NULL               AS Invoice_id,
                    NULL               AS Invoice_sheet_id,
                    'GTN'              AS Message_type,
                    CONCAT(
        'XXX-XX-', RIGHT(ps.Ssn, 4), ' - ', ps.First_Name, ' ', ps.Last_Name,
        ' (EOR Employee Id ', ps.Eor_Employee_Id, ') ',
        'Tax Override amount (', ISNULL(tco.Tax_Override_Amount,0.00), ') ',
        'is entered but GTN calculated tax is 0 ',IIF(ISNULL(pt.State,'')!='','for State: ',' '), ISNULL(pt.State,'')
    )            AS [Message],
                    0                  AS Deleted,
                    GETDATE()          AS Created_on,
                    @P_User_Id         AS Created_by,
                    @P_Invoice_Group_Id,
                    'W'                AS Severity
            FROM
                    CapsPay.Pr_Invoice_Group   ig
                JOIN
                    CapsPay.Pr_Invoice         inv
                        ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                           AND inv.Is_Deleted = 0
                JOIN
                    CapsPay.Pa_Batch           pb
                        ON pb.Invoice_Id = inv.Invoice_Id
                           AND pb.Is_Deleted = 0
                JOIN
                    CapsPay.Tc_Timecard_Header tch
                        ON tch.Batch_Id = pb.Batch_Id
                           AND tch.Is_Deleted = 0
                JOIN
                    CapsPay.Tc_Tax_Override    tco
                        ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                           AND tco.Is_Deleted = 0
                JOIN
                    CapsPay.Ps_Pay_Sheet       ps
                        ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                           AND ps.Is_Deleted = 0
                JOIN
                    CapsPay.Pr_Tax_Type        pt
                        ON pt.Tax_Type_Id = tco.Tax_Type_Id
                           AND pt.Is_Deleted = 0
            WHERE
                    ig.Invoice_Group_Id = @P_Invoice_Group_Id
                    AND ISNULL(tco.Tax_Override_Amount, 0) > 0
                    AND ISNULL(tco.Calculated_Tax, 0) = 0
					AND NOT EXISTS (
        SELECT 1
        FROM CapsPay.Pr_Invoice_Messages m
        WHERE m.Invoice_Group_Id = @P_Invoice_Group_Id
          AND m.Message_Type = 'GTN'
          AND m.Is_Deleted = 0
          AND m.[Message] = CONCAT(
        'XXX-XX-', RIGHT(ps.Ssn, 4), ' - ', ps.First_Name, ' ', ps.Last_Name,
        ' (EOR Employee Id ', ps.Eor_Employee_Id, ') ',
        'Tax Override amount (', ISNULL(tco.Tax_Override_Amount,0.00), ') ',
        'is entered but GTN calculated tax is 0 ',IIF(ISNULL(pt.State,'')!='','for State: ',' '), ISNULL(pt.State,'')
    )
    );


                -- Check for bad net amounts
                INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
                SELECT          NULL AS Invoice_id,
                                NULL AS Invoice_sheet_id,
                                'GTN' AS Message_type,
                                CASE
                                  WHEN ps_net_amount != pp_amount THEN
                                    Pay.ssn + ' - ' + Pay.payee + ' check amount of '
                                    + CONVERT(VARCHAR, pp_amount)
                                    + ' does not match pay sheet net of '
                                    + CONVERT(VARCHAR, ps_net_amount)
                                  ELSE
                                    Pay.ssn + ' - ' + Pay.payee + ' check amount of '
                                    + CONVERT(VARCHAR, ps_net_amount)
                                    + ' does not match calculated net of '
                                    + CONVERT(VARCHAR, ( pcg_pay_amount - tax_amount - ded_amount - COALESCE(garn_amount, 0) - COALESCE(garn_credit_amount, 0) ))
                                END AS [Message],
                                0 AS Deleted,
                                GETDATE() AS Created_on,
                                @P_User_Id AS Created_by,
                                Pay.invoice_group_id,
                                'E' AS Severity
                FROM            (
                                --show the payments
                                SELECT          Ps.invoice_group_id,
                                                Ps.pay_sheet_id,
                                                Ps.eor_employee_id,
                                                Ps.payee,
                                                Ps.ssn,
                                                Ps.net_amount AS Ps_net_amount,
                                                SUM(Pp.amount) AS Pp_amount
                                 FROM            Capspay.Ps_Pay_Sheet ps
                                 LEFT OUTER JOIN Capspay.Ps_Payment pp ON Ps.pay_sheet_id = Pp.pay_sheet_id --
                                 INNER JOIN      Capspay.Eo_Eor_Employee emp ON Ps.eor_employee_id = Emp.eor_employee_id
                                 WHERE           Ps.invoice_group_id = @P_Invoice_Group_Id
                                                 AND Pp.is_deleted = 0
                                                 AND Ps.is_deleted = 0
                                                 AND COALESCE(Pp.payment_status, '') != 'V'
                                 GROUP           BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee,
                                  Ps.ssn,
                                  Ps.net_amount) pay
                INNER JOIN      (
                                --show the paycard-gross
                                SELECT          Ps.invoice_group_id,
                                                Ps.pay_sheet_id,
                                                Ps.eor_employee_id,
                                                Ps.payee,
                                                ROUND(SUM(Pc.pay_amount), 2) AS Pcg_pay_amount
                                 FROM            Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                                   AND Tch.is_deleted = 0
                                 INNER JOIN      #tmp_gross_lines pc ON Pc.timecard_header_id = Tch.timecard_header_id
                                 LEFT OUTER JOIN Capspay.Cl_Project_Location proj_loc ON Proj_loc.project_location_id = Pc.project_location_id
                                 LEFT OUTER JOIN Capspay.Em_Occupation occ ON Pc.occupation_id = Occ.occupation_id
                                 LEFT OUTER JOIN Capspay.Hg_Schedule_Occupation sched_occ ON Sched_occ.schedule_occupation_id = isnull(Pc.schedule_occupation_id, Occ.schedule_occupation_id)
                                 LEFT OUTER JOIN Capspay.Hg_Contract cont ON Cont.contract_id = Pc.contract_id
                                 LEFT OUTER JOIN Capspay.Ax_Union_Local un ON Un.union_local_id = Pc.union_local_id
                                 INNER JOIN      Capspay.Pr_Pay_Type pt ON Pt.pay_type_id = Pc.pay_type_id
                                 WHERE           Ps.invoice_group_id = @P_Invoice_Group_Id
                                                 AND Ps.is_deleted = 0
                                 GROUP           BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) pcg ON Pay.pay_sheet_id = pcg.pay_sheet_id
                INNER JOIN      (
                                --show totals for taxes
                                SELECT          Ps.invoice_group_id,
                                                Ps.pay_sheet_id,
                                                Ps.eor_employee_id,
                                                Ps.payee,
                                                SUM(Et.amount) AS Tax_amount
                                 FROM            Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN      Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                                   AND Tch.is_deleted = 0
                                 INNER JOIN      Capspay.Ps_Eor_Tax et ON Et.timecard_header_id = Tch.timecard_header_id
                                                                          AND Et.is_deleted = 0
                                 INNER JOIN      Capspay.Pr_Tax_Type tt ON Tt.tax_type_id = Et.tax_type_id
                                 LEFT OUTER JOIN Capspay.Sys_Security_User usr ON Usr.security_user_id = Et.updated_by
                                 WHERE           Ps.invoice_group_id = @P_Invoice_Group_Id
                                                 AND Ps.is_deleted = 0
                                                 AND Et.is_employee_tax = 1
                                 GROUP           BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) tax ON Pay.pay_sheet_id = Tax.pay_sheet_id
                INNER JOIN      (
                                --show the timecard deductions
                                SELECT     Ps.invoice_group_id,
                                           Ps.pay_sheet_id,
                                           Ps.eor_employee_id,
                                           Ps.payee,
                                           SUM(Tb.amount) AS Ded_amount
                                 FROM       Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN Capspay.Tc_Timecard_Header tch ON Tch.pay_sheet_id = Ps.pay_sheet_id
                                                                              AND Tch.is_deleted = 0
                                 INNER JOIN Capspay.Tc_Timecard_Deduction tb ON Tb.timecard_header_id = Tch.timecard_header_id
                                                                                AND Tb.is_deleted = 0
                                 WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                                            AND tb.eor_employee_garnishment_id IS NULL
                                            AND Ps.is_deleted = 0
                                 GROUP      BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) ded ON Pay.pay_sheet_id = Ded.pay_sheet_id
                LEFT OUTER JOIN (
                                --show the garnishment deductions
                                SELECT     Ps.invoice_group_id,
                                           Ps.pay_sheet_id,
                                           Ps.eor_employee_id,
                                           Ps.payee,
                                           SUM(Pd.amount) AS Garn_amount
                                 FROM       Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN Capspay.Ps_Deduction pd ON Pd.pay_sheet_id = Ps.pay_sheet_id
                                                                       AND Pd.is_deleted = 0
                                                                       AND (Pd.eor_employee_garnishment_id IS NOT NULL
                                                                             OR Pd.eor_employee_minor_trust_fund_id IS NOT NULL)
                                 WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                                            AND Ps.is_deleted = 0
                                 GROUP      BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) garn ON Pay.pay_sheet_id = Garn.pay_sheet_id
                LEFT OUTER JOIN (
                                --show the garnishment credits
                                SELECT     Ps.invoice_group_id,
                                           Ps.pay_sheet_id,
                                           Ps.eor_employee_id,
                                           Ps.payee,
                                           SUM(Pd.amount) AS garn_credit_amount
                                 FROM       Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN Capspay.Eo_Eor_Employee_Garnishment_Credit pd ON Pd.pay_sheet_id = Ps.pay_sheet_id
                                                                                             AND Pd.is_deleted = 0
                                 WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                                            AND Ps.is_deleted = 0
                                 GROUP      BY
                                  Ps.invoice_group_id,
                                  Ps.pay_sheet_id,
                                  Ps.eor_employee_id,
                                  Ps.payee) garn_credit ON Pay.pay_sheet_id = garn_credit.pay_sheet_id
                LEFT OUTER JOIN (SELECT     current_idpay_sheet AS pay_sheet_id,
                                            SUM(Ps.net_amount) AS Ps_orig_net_amount
                                 FROM       Capspay.Ps_Pay_Sheet ps
                                 INNER JOIN (SELECT     DISTINCT
                                                        Ps.pay_sheet_id AS Current_idpay_sheet,
                                                        Tcho.pay_sheet_id AS Void_net_idpay_sheet
                                             FROM       Capspay.Ps_Pay_Sheet ps
                                             INNER JOIN Capspay.Tc_Timecard_Header tch ON Ps.pay_sheet_id = Tch.pay_sheet_id
                                                                                          AND Tch.is_deleted = 0
                                             INNER JOIN Capspay.Tc_Timecard_Header_Adjustment tcha ON Tcha.timecard_header_id = Tch.timecard_header_id
                                                                                                      AND Tcha.is_deleted = 0
                                                                                                      AND Tcha.void_type = 'Void'
                                             INNER JOIN Capspay.Tc_Timecard_Header tcho ON Tcho.timecard_header_id = Tch.timecard_header_adjusted_from_id
                                                                                           AND Tcho.is_deleted = 0
                                             WHERE      Ps.invoice_group_id = @P_Invoice_Group_Id
                                                        AND Ps.is_deleted = 0) psv ON Ps.pay_sheet_id = Psv.void_net_idpay_sheet
                                                                                      AND Ps.is_deleted = 0
                                 GROUP      BY
                                  current_idpay_sheet) void_net ON Pay.pay_sheet_id = Void_net.pay_sheet_id
                WHERE           ps_net_amount != pp_amount;

                --OR (ps_net_amount != CASE
                --                       WHEN @V_Batch_Type = 'Adjustment' THEN
                --                         (pcg_pay_amount - tax_amount - ded_amount - COALESCE(garn_amount, 0) - COALESCE(garn_credit.garn_credit_amount, 0) -- + COALESCE(ps_orig_net_amount, 0)
                --                         )
                --                       ELSE
                --                         (pcg_pay_amount - tax_amount - ded_amount - COALESCE(garn_amount, 0) + COALESCE(garn_credit.garn_credit_amount, 0) + COALESCE(ps_orig_net_amount, 0)
                --                         )
                --                     END)
                SET @V_Incorrect_Net = CASE
                                         WHEN @@ROWCOUNT < 0 THEN
                                           0
                                         ELSE
                                           @@ROWCOUNT
                                       END;

                -- check whether corp employee has 401k deductions
                -- Ticket #1531
                /*SELECT     @V_Corp_Employees_With_401k_Deductions = COUNT(*)
FROM       Capspay.Tc_Timecard_Deduction ded
INNER JOIN Capspay.Tc_Timecard_Header tch ON Ded.timecard_header_id = Tch.timecard_header_id
                             AND Tch.is_deleted = 0
INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ps.pay_sheet_id = Tch.pay_sheet_id
                      AND Ps.is_deleted = 0
INNER JOIN Capspay.Pr_Deduction_Type pr ON Ded.deduction_type_id = Pr.deduction_type_id
                           AND Pr.is_deleted = 0
                           AND Ded.is_deleted = 0
WHERE      Pr.description LIKE '%401%'
AND Ps.employee_type_id = 2
AND Ps.invoice_group_id = @P_Invoice_Group_Id

IF @V_Corp_Employees_With_401k_Deductions > 0
BEGIN
SET @P_Return_Code = -1
SET @P_Error_Message = 'Corp employees can not have 401K Deductions. please unconsolidate and rerun invoices. '

RETURN;
END*/
INSERT INTO Capspay.Pr_Invoice_Messages
                            (invoice_id,
                             invoice_sheet_id,
                             message_type,-- AS Process_Type,
                             [message],-- AS compute_msg,
                             is_deleted,-- AS Deleted,
                             created_on,
                             created_by,
                             invoice_group_id,
                             severity)
							SELECT
								NULL               AS Invoice_id,
								NULL               AS Invoice_sheet_id,
								'GTN'              AS Message_type,
								CONCAT(
											'Corp employees can not have 401K Deductions. please unconsolidate and rerun invoices. for Invoice Group ',
											CONVERT(VARCHAR, @P_Invoice_Group_Id)
										)            AS [Message],
								0                  AS Deleted,
								GETDATE()          AS Created_on,
								@P_User_Id         AS Created_by,
								@P_Invoice_Group_Id,
								'E'                AS Severity
							WHERE
								EXISTS
								(
									SELECT
											1
									FROM
											CapsPay.Ps_Pay_Sheet          ps
										INNER JOIN
											CapsPay.Tc_Timecard_Header    tch
												ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
													AND tch.Is_Deleted = 0
										INNER JOIN
											CapsPay.Tc_Timecard_Deduction ded
												ON ded.Timecard_Header_Id = tch.Timecard_Header_Id
													AND ded.Is_Deleted = 0
										INNER JOIN
											CapsPay.Pr_Deduction_Type     pr
												ON ded.Deduction_Type_Id = pr.Deduction_Type_Id
													AND pr.Is_Deleted = 0
													AND ded.Is_Deleted = 0
									WHERE
											pr.Description LIKE '%401%'
											AND ded.Is_Not_Taken = 0
											AND ps.Employee_Type_Id = 2
											AND ps.Invoice_Group_Id = @P_Invoice_Group_Id
											AND ps.Is_Deleted=0
								);

                SET @V_Corp_Has_401k = CASE
                                         WHEN @@ROWCOUNT < 0 THEN
                                           0
                                         ELSE
                                           @@ROWCOUNT
                                       END;

                -- If any errors, return -1
                --
                -- Don't include Fee count in the check below as it is a Warning only
                --
                IF (isnull(@V_Missing_Workers_Comp_Tc_Count, 0)
			    	+ISNULL(@V_Missing_Workers_Comp_Setup_Count,0)
                    + isnull(@V_Missing_Medicare_Tc_Count, 0)
                    + isnull(@V_Multiple_State_Mtf_Tc_Count, 0)
                    + isnull(@V_Incorrect_Net, 0)
                    + isnull(@V_Missing_Canada_Deductions, 0)
                    + isnull(@V_Show_Id_Xxxxx, 0)
                    + isnull(@V_Corp_Has_401k, 0)
					          + ISNULL(@V_Incorrect_Employee_Id_Count,0)
					          + ISNULL(@V_Geocode_missing,0)
					          + ISNULL(@V_Payment_Unmapped,0)
                    + ISNULL(@V_FICA_limit_exceeded, 0)
					         ) > 0				
                  BEGIN
                      SET @P_Return_Code = -1;
                      SET @P_Error_Message = 'Post GTN Validation Error.';

                      RETURN;
                  END;


				------------------------------------------------------------------------------------
				-- If any adjustment is 'REISSUE_CHECK_PRIOR', set prior-year/pre-close flags
				------------------------------------------------------------------------------------
				UPDATE invg
				SET    is_prior_year_w2          = 1,
					   is_adjusted_pre_close_w2  = 1
				FROM CapsPay.Pr_Invoice_Group AS invg
				JOIN CapsPay.Ps_Pay_Sheet     AS ps  ON ps.invoice_group_id = invg.invoice_group_id AND ps.is_deleted = 0
				JOIN CapsPay.Tc_Timecard_Header AS tch ON tch.pay_sheet_id = ps.pay_sheet_id AND tch.is_deleted = 0
				JOIN CapsPay.Tc_Timecard_Header_Adjustment AS tcha
					  ON tcha.timecard_header_id = tch.timecard_header_id AND tcha.is_deleted = 0
				WHERE tcha.adjustment_type = 'REISSUE_CHECK_PRIOR'
				  AND invg.Invoice_Group_Id = @P_Invoice_Group_Id;
                --Year End Process for W2 Adjustments
                -- Check for w2 adjustments
                -- check for eor taxes 

				-- =================================================================================
				-- Year End Process for W2 Adjustments — MOVED OUT to separate procedure
				-- =================================================================================
				DECLARE @rc_apply INT, @msg_apply VARCHAR(255);

				EXEC CapsPay.usp_update_year_end_date
						@P_Invoice_Group_Id = @P_Invoice_Group_Id,
						@P_Return_Code      = @rc_apply OUTPUT,
						@P_Error_Message    = @msg_apply OUTPUT;

				IF @rc_apply = -1
				BEGIN
					SET @P_Return_Code   = -1;
					SET @P_Error_Message = @msg_apply;
					RETURN;
				END


                IF @P_Is_Finalize IS NOT NULL
                   AND @P_Is_Finalize = 1
                  BEGIN
                      IF OBJECT_ID('tempdb..#zz_eor_employee_deduction') IS NOT NULL
                        DROP TABLE #zz_eor_employee_deduction;

                      SELECT     DISTINCT
                                 eor_ded.eor_employee_id,
                                 MIN(eor_ded.eor_employee_deduction_id) AS Eor_Employee_Deduction_Id
                      INTO       #zz_eor_employee_deduction
                      FROM       Capspay.Pr_Invoice_Group ig
                      INNER JOIN Capspay.Ps_Pay_Sheet ps ON ps.invoice_group_id = ig.invoice_group_id
                                                            AND ps.is_deleted = 0
                      INNER JOIN Capspay.Eo_Eor_Employee_Deduction eor_ded ON eor_ded.eor_employee_id = ps.eor_employee_id
                                                                              AND eor_ded.invoice_group_id = @P_Invoice_Group_Id
                      -- AND eor_ded.is_deleted = 1
                      INNER JOIN Capspay.Pr_Deduction_Type pr ON eor_ded.deduction_type_id = pr.deduction_type_id
                                                                 AND pr.is_deleted = 0
                      INNER JOIN Capspay.Su_Lookup su ON pr.deduction_type = su.value
                                                         AND su.lookup_name = 'DEDUCTION_TYPE_AUTO_RECOUP'
                                                         AND su.is_deleted = 0
                      WHERE      ig.invoice_group_id = @P_Invoice_Group_Id
                                 AND ig.is_finalized = 1
                      GROUP      BY
                        eor_ded.eor_employee_id;

                      UPDATE Capspay.Eo_Eor_Employee_Deduction
                      SET    is_deleted = 0,
                             updated_on = GETDATE(),
                             updated_by = @P_User_Id
                      FROM   Capspay.Eo_Eor_Employee_Deduction eor_ded,
                             #zz_eor_employee_deduction zz
                      WHERE  eor_ded.eor_employee_deduction_id = zz.eor_employee_deduction_id
                             AND eor_ded.is_deleted = 1;
                  END;

                RETURN;
            END;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;
  END;
GO