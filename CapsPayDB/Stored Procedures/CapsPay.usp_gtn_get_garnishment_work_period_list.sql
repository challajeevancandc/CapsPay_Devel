SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

-- =============================================
-- Author:	 Patil
-- Create date: 08/09/2016
-- Description: Return all garnishment for the employee for the work period.
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_gtn_get_garnishment_work_period_list] @P_Invoice_Group_Id            BIGINT,
                                                                      @P_Eor_Employee_Id             INT,
                                                                      @P_Eor_Employee_Garnishment_Id INT
AS
  BEGIN
      -- SET NOCOUNT ON added to prevent extra result sets from
      -- interfering with SELECT statements.
	  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SET NOCOUNT ON;

      DECLARE
        @V_Work_Start_Date DATE,
        @V_Work_End_Date   DATE,
        @V_Week_Start_Day  TINYINT,
        @V_Pay_Frequence   VARCHAR(2);

      IF OBJECT_ID('tempdb..#zz_work_period') IS NOT NULL
        DROP TABLE #zz_work_period

      IF OBJECT_ID('tempdb..#zz_employee_info') IS NOT NULL
        DROP TABLE #zz_employee_info

      IF OBJECT_ID('tempdb..#zz_garnishment_employee_info') IS NOT NULL
        DROP TABLE #zz_garnishment_employee_info

      SELECT     sheet.eor_employee_id,
                 ISNULL(tcg.work_start_date, tcd.g_date) workStartDate,
                 ISNULL(tcg.work_end_date, tcd.g_date) AS workEndDate,
                 COALESCE(IIF(ISNULL(tch.pay_freq,'')='',NULL,tch.pay_freq), IIF(tch.timecard_type_id = 5, NULL,cp.pay_frequency), eo.pay_frequency) as pay_frequency,
                 cp.garnishment_work_week AS garnishmentWorkWeek
      INTO       #zz_employee_info
      FROM       CapsPay.vw_tc_timecard_gross tcg
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
      INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcg.timecard_day_id
                                                AND tch.timecard_header_id = tcd.timecard_header_id
                                                AND tcd.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = tch.pay_sheet_id
      INNER JOIN CapsPay.Eo_Eor_Employee eo ON eo.eor_employee_id = sheet.eor_employee_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = sheet.invoice_group_id
      INNER JOIN CapsPay.Cl_Project cp ON cp.project_id = ig.project_id
      WHERE      tcg.is_deleted = 0
                 AND tch.is_deleted = 0
                 AND sheet.is_deleted = 0
                 AND ig.is_deleted = 0
                 AND sheet.invoice_group_id = @P_Invoice_Group_Id
                 AND sheet.eor_employee_id = @P_Eor_Employee_Id

      --GROUP BY sheet.Eor_Employee_Id, eo.Pay_Frequency;
      SELECT      t1.eor_employee_id,
                  MIN(t1.workstartdate) AS workStartDate,
                  MAX(t1.workenddate) AS workEndDate,
                  t1.pay_frequency,
                  t1.garnishmentworkweek,
                  work_period
      INTO        #zz_garnishment_employee_info
      FROM        #zz_employee_info t1
      CROSS APPLY [CapsPay].[fn_get_work_period_list](t1.workstartdate, t1.workenddate, t1.garnishmentworkweek, t1.pay_frequency)
      GROUP       BY
        t1.eor_employee_id,
        t1.pay_frequency,
        t1.garnishmentworkweek,
        work_period

      SELECT    t1.eor_employee_id AS eorEmployeeId,
                t1.workstartdate,
                t1.workenddate,
                t1.garnishmentworkweek,
                t1.work_period AS workPeriod,
                COALESCE(ytd.periodgarnishmentamount, 0) AS periodGarnishmentAmount
      FROM      #zz_garnishment_employee_info t1
      LEFT JOIN (SELECT     sheet.eor_employee_id,
                            t1.work_period,
                            SUM(pd.amount + ISNULL(tcd.amount, 0)) AS periodGarnishmentAmount
                 FROM       CapsPay.Ps_Deduction pd
                 INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.pay_sheet_id = pd.pay_sheet_id
                                                          AND pd.eor_employee_garnishment_id = @P_Eor_Employee_Garnishment_Id
                 INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = sheet.invoice_group_id
                 INNER JOIN #zz_garnishment_employee_info t1 ON t1.eor_employee_id = sheet.eor_employee_id
                 LEFT JOIN  (SELECT ded.amount,
                                    garn.eor_employee_id,
                                    ded.timecard_deduction_id
                             FROM   CapsPay.Tc_Timecard_Deduction ded
                             JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = ded.timecard_header_id
                                                                      AND tch.is_deleted = 0
                             JOIN   CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                  AND tcha.is_deleted = 0
                             JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                           AND pb.is_deleted = 0
                             JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                               AND ps.is_deleted = 0
                             JOIN   CapsPay.Eo_Eor_Employee_Garnishment garn ON garn.eor_employee_garnishment_id = ded.eor_employee_garnishment_id
                                                                                AND garn.is_deleted = 0
							JOIN CapsPay.Pr_Garnishment_Type garn_type ON garn_type.Garnishment_Type_Id = garn.Garnishment_Type_Id
																AND garn_type.Is_Deleted = 0
							WHERE  ded.eor_employee_garnishment_id = @P_Eor_Employee_Garnishment_Id
                                    AND ps.invoice_group_id = @P_Invoice_Group_Id
                                    AND ded.is_deleted = 0
                                    AND garn_type.Garnishment_Type IN ('SUPPORT','IRS_LEVY','CHILD_SUPPORT','SPOUSE_SUPPORT')
                                    AND ded.note LIKE 'System Generated 1-Time Offsetting Deduction for Garnishment for Invoice Group%'
                                    AND pb.batch_type = 'Adjustment'
                                    AND tcha.adjustment_type != 'CREDIT_DEBIT') AS tcd ON tcd.eor_employee_id = sheet.eor_employee_id
                 WHERE      pd.is_deleted = 0
                            AND sheet.is_deleted = 0
                            AND ig.is_deleted = 0
                            AND (ig.is_check_numbers_assigned = 1
                                  OR sheet.invoice_group_id = @P_Invoice_Group_Id)
                            AND pd.work_period = t1.work_period
                 GROUP      BY
                  sheet.eor_employee_id,
                  t1.work_period) ytd ON ytd.eor_employee_id = t1.eor_employee_id
                                         AND t1.work_period = ytd.work_period
  END

GO 
