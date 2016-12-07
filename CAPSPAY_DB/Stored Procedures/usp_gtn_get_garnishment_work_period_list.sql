SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:	 Patil
-- Create date: 08/09/2016
-- Description: Return all garnishment for the employee for the work period.
-- =============================================

CREATE PROCEDURE [CapsPay].[usp_gtn_get_garnishment_work_period_list]
	@P_Invoice_Group_Id BIGINT,
     @P_Eor_Employee_Id INT,
	@P_Eor_Employee_Garnishment_Id INT 
	
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE  
	   @V_Work_Start_Date  DATE,
	   @V_Work_End_Date    DATE,
	   @V_Week_Start_Day   TINYINT,  
	   @V_Pay_Frequence  VARCHAR(2);

    IF OBJECT_ID('tempdb..#zz_work_period') IS NOT NULL
	   DROP TABLE #zz_work_period

    IF OBJECT_ID('tempdb..#zz_employee_info') IS NOT NULL
	   DROP TABLE #zz_employee_info

    IF OBJECT_ID('tempdb..#zz_garnishment_employee_info') IS NOT NULL
	   DROP TABLE #zz_garnishment_employee_info

    SELECT 
	   sheet.Eor_Employee_Id, 
	   ISNULL(tcg.Work_Start_Date, tcd.G_Date) workStartDate, 
	   ISNULL(tcg.Work_End_Date, tcd.G_Date) AS workEndDate,
	   eo.Pay_Frequency, 
	   cp.Garnishment_Work_Week AS garnishmentWorkWeek
    INTO #zz_employee_info    
    FROM CapsPay.Tc_Timecard_Gross tcg
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
    INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Day_Id = tcg.Timecard_Day_Id AND tch.Timecard_Header_Id = tcd.Timecard_Header_Id AND tcd.Is_Deleted= 0 
    INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = tch.Pay_Sheet_Id
    INNER JOIN CapsPay.Eo_Eor_Employee eo ON eo.Eor_Employee_Id = sheet.Eor_Employee_Id
    INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
    INNER JOIN CapsPay.Cl_Project cp ON cp.Project_Id = ig.Project_Id
    WHERE tcg.Is_Deleted = 0
	   AND tch.Is_Deleted = 0
	   AND sheet.Is_Deleted = 0
	   AND ig.Is_Deleted = 0
	   AND sheet.Invoice_Group_Id =  @P_Invoice_Group_Id
	   AND sheet.Eor_Employee_Id  = @P_Eor_Employee_Id
    --GROUP BY sheet.Eor_Employee_Id, eo.Pay_Frequency;


    SELECT 
	   t1.Eor_Employee_Id, 
	   MIN(t1.workStartDate) AS workStartDate,
	   MAX(t1.workEndDate) AS workEndDate,
	   t1.Pay_Frequency,
	   t1.garnishmentWorkWeek,
	   work_period
    INTO #zz_garnishment_employee_info 
    FROM #zz_employee_info t1
    CROSS APPLY [CapsPay].[fn_get_work_period_list](t1.workStartDate, t1.workEndDate, t1.garnishmentWorkWeek,t1.Pay_Frequency)
    GROUP BY t1.Eor_Employee_Id, 
	   t1.Pay_Frequency,
	   t1.garnishmentWorkWeek,
	   work_period

    SELECT 
	   t1.Eor_Employee_Id AS eorEmployeeId,
	   t1.workStartDate,
	   t1.workEndDate,
	   t1.garnishmentWorkWeek,
	   t1.work_period AS workPeriod,
	   COALESCE(ytd.periodGarnishmentAmount, 0) AS periodGarnishmentAmount
    FROM #zz_garnishment_employee_info t1
    LEFT JOIN ( 
			 SELECT 
				sheet.Eor_Employee_Id, t1.work_period, SUM(pd.Amount) AS periodGarnishmentAmount 
			 FROM CapsPay.Ps_Deduction pd
			 INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Pay_Sheet_Id = pd.Pay_Sheet_Id 
											  AND pd.Eor_Employee_Garnishment_Id = @P_Eor_Employee_Garnishment_Id
			 INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
			 INNER JOIN #zz_garnishment_employee_info t1 ON t1.Eor_Employee_Id = sheet.Eor_Employee_Id 
			 WHERE pd.Is_Deleted = 0
				AND sheet.Is_Deleted = 0 
				AND ig.Is_Deleted = 0
				AND ig.Is_Sent_To_Accounting = 1	
				AND pd.work_period = t1.work_period		  
			 GROUP BY sheet.Eor_Employee_Id, t1.work_period
    ) ytd ON ytd.Eor_Employee_Id = t1.Eor_Employee_Id AND t1.work_period = ytd.work_period
	
END




GO
