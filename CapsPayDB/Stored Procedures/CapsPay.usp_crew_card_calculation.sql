SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON

GO

CREATE PROCEDURE [CapsPay].[usp_crew_card_calculation]
(@P_Timecard_Header_Id INT)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    BEGIN TRY
        BEGIN TRAN ins;

		---calculating presumed Salary and Actual gross for comparison---
        
DROP TABLE IF EXISTS #tmppresumedSalary;

SELECT tch.Timecard_Header_Id AS timecardHeaderId,
       tcd.Timecard_Day_Id AS timecardDayId,
       tcd.Work_Status AS workStatus,
       SUM(tcg.G_Gross) AS gross,
       tcg.Work_Start_Date AS workStartDate,
       MAX(scale_rate.Presumed_Salary) AS presumedSalary
INTO #tmppresumedSalary
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    INNER JOIN CapsPay.Hg_Scale_Rate scale_rate
        ON tcg.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
           AND scale_rate.Is_Deleted = 0
WHERE tch.Timecard_Header_Id = @P_Timecard_Header_Id
      AND tch.Is_Deleted = 0
      AND tcg.Pay_Type_Code NOT LIKE 'fr-%'
      AND scale_rate.Scale_Rate_Id =
      (
          SELECT TOP (1)
                 t2.Scale_Rate_Id
          FROM CapsPay.Hg_Scale_Rate t2
          WHERE t2.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                AND t2.Is_Deleted = 0
                AND t2.Effective_Date <= ISNULL(tcg.Work_Start_Date, tcd.G_Date)
          ORDER BY t2.Effective_Date DESC,
                   t2.Updated_On DESC,
                   t2.Scale_Rate_Id DESC
      )
GROUP BY tch.Timecard_Header_Id,
         tcd.Timecard_Day_Id,
         tcd.Work_Status,
         tcg.Work_Start_Date;


		 --IF gross Is less then presumed Salary---

DROP TABLE IF EXISTS #tcglesser;
SELECT tcg.Timecard_Gross_Id,
       tcg.Timecard_Header_Id,
       tcg.Timecard_Day_Id,
       tcg.Tk1_Val,
       tcg.Tk2_Val,
       tcg.Tk3_Val,
       tcg.Tk4_Val,
       tcg.Tk5_Val,
       tcg.Tk6_Val,
       tcg.Tk7_Val,
       tcg.Tk8_Val,
       tcg.Tk9_Val,
       tcg.Tk10_Val,
       tcg.Pay_Type_Code,
       tcg.Pay_Type,
       tcg.G_Mp1units,
       tcg.G_Mp2units,
       tcg.G_Is_Force,
       tcg.G_Calc_Pay_Rate,
       tcg.G_Mult,
       tcg.G_Hours,
       tcg.G_Gross,
       tcg.Is_Actual_Work,
       tcg.Is_Pensionable,
       tcg.Is_Compable,
       tcg.Is_Billable,
       tcg.Is_Holidayable,
       tcg.Is_Vacationable,
       tcg.Is_Taxable,
       tcg.G_Pension_Hours,
       tcg.Is_From_Calc,
       tcg.Schedule_Occupation_Id,
       tcg.Tc_Fringe_Payout_Id,
       tcg.Tc_Timecard_Day_Hnw_Payout_Id,
       tcg.Is_Deleted,
       tcg.Update_Count,
       tcg.Updated_On,
       tcg.Updated_By,
       tcg.Temp_Id,
       tcg.Hourly_Scale_Rate,
       tcg.Benefit_Hourly_Scale_Rate,
       tcg.Pay_Type_Id,
       tcg.Scale,
       tcg.Job_Gl,
       tcg.Proj_Gl,
       tcg.Work_Div,
       tcg.Work_Dept,
       tcg.Is_Hide_Rate,
       tcg.Is_Override_Sick_Time_Hours,
       tcg.Sick_Time_Hours,
       tcg.Is_Override_Pay_Amount,
       tcg.Work_State,
       tcg.Actual_Work_Hours,
       tcg.Sort_Order,
       tcg.Is_Multiple,
       tcg.Is_Usage,
       tcg.Exp_Mask,
       tcg.Exp_Mask_Corp,
       tcg.Is_Commissionable,
       tcg.Is_Expense,
       tcg.Is_Feesable,
       tcg.Is_Misc,
       tcg.Is_Other_Pay,
       tcg.Is_Supplemental_Pay,
       tcg.Rev_Mask,
       tcg.Rev_Mask_Corp,
       tcg.Client_Prod_Job_Num_Id,
       tcg.Voucher_Number,
       tcg.Work_Zone,
       tcg.Work_Status,
       tcg.Work_Day_Num,
       tcg.Is_On_Prod,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       tcg.Pay_Rate,
       tcg.Hourly_Pay_Rate,
       tcg.Hourly_Ot_Rate,
       tcg.Geocode,
       tcg.Project_Employee_Id,
       tcg.Contract_Id,
       tcg.Union_Local_Id,
       tcg.Union_Id,
       tcg.Project_Location_Id,
       tcg.Expense_Location,
       tcg.Occupation_Id,
       tcg.Location_Id,
       tcg.Is_Split,
       tcg.Is_Pay_Type_Sick_Time_Accrual,
       tcg.is_worked_hours,
       tcg.G_Pension_Gross,
       tcg.G_Pension_Units,
       tcg.Is_Cfwt_Exempt,
       tcg.Created_On,
       tcg.Is_Sick_Pay
INTO #tcglesser
FROM #tmppresumedSalary t
    INNER JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = t.timecardDayId
           AND tcg.Is_Deleted = 0
WHERE   t.presumedSalary >= t.gross
      AND t.workStatus = 'shoot';

	  ---Updating Timecard Gross Table----
UPDATE tcg
SET tcg.Is_Deleted = 1
FROM #tcglesser t
    INNER JOIN CapsPay.Tc_Timecard_Gross tcg
        ON t.Timecard_Gross_Id = tcg.Timecard_Gross_Id;


DROP TABLE IF EXISTS #mingrossrecordlesser;
SELECT tmp.timecardHeaderId,
       tmp.timecardDayId,
       tmp.workStatus,
       tmp.gross,
       tmp.workStartDate,
       tmp.presumedSalary,
       MIN(t.Timecard_Gross_Id) AS Timecard_Gross_Id
INTO #mingrossrecordlesser
FROM #tmppresumedSalary tmp
    INNER JOIN #tcglesser t
        ON t.Timecard_Day_Id = tmp.timecardDayId
GROUP BY tmp.timecardHeaderId,
         tmp.timecardDayId,
         tmp.workStatus,
         tmp.gross,
         tmp.workStartDate,
         tmp.presumedSalary;

		 --IF gross Is less greater than presumed Salary---

DROP TABLE IF EXISTS #tcggreater;
SELECT tcg.Timecard_Gross_Id,
       tcg.Timecard_Header_Id,
       tcg.Timecard_Day_Id,
       tcg.Tk1_Val,
       tcg.Tk2_Val,
       tcg.Tk3_Val,
       tcg.Tk4_Val,
       tcg.Tk5_Val,
       tcg.Tk6_Val,
       tcg.Tk7_Val,
       tcg.Tk8_Val,
       tcg.Tk9_Val,
       tcg.Tk10_Val,
       tcg.Pay_Type_Code,
       tcg.Pay_Type,
       tcg.G_Mp1units,
       tcg.G_Mp2units,
       tcg.G_Is_Force,
       tcg.G_Calc_Pay_Rate,
       tcg.G_Mult,
       tcg.G_Hours,
       tcg.G_Gross,
       tcg.Is_Actual_Work,
       tcg.Is_Pensionable,
       tcg.Is_Compable,
       tcg.Is_Billable,
       tcg.Is_Holidayable,
       tcg.Is_Vacationable,
       tcg.Is_Taxable,
       tcg.G_Pension_Hours,
       tcg.Is_From_Calc,
       tcg.Schedule_Occupation_Id,
       tcg.Tc_Fringe_Payout_Id,
       tcg.Tc_Timecard_Day_Hnw_Payout_Id,
       tcg.Is_Deleted,
       tcg.Update_Count,
       tcg.Updated_On,
       tcg.Updated_By,
       tcg.Temp_Id,
       tcg.Hourly_Scale_Rate,
       tcg.Benefit_Hourly_Scale_Rate,
       tcg.Pay_Type_Id,
       tcg.Scale,
       tcg.Job_Gl,
       tcg.Proj_Gl,
       tcg.Work_Div,
       tcg.Work_Dept,
       tcg.Is_Hide_Rate,
       tcg.Is_Override_Sick_Time_Hours,
       tcg.Sick_Time_Hours,
       tcg.Is_Override_Pay_Amount,
       tcg.Work_State,
       tcg.Actual_Work_Hours,
       tcg.Sort_Order,
       tcg.Is_Multiple,
       tcg.Is_Usage,
       tcg.Exp_Mask,
       tcg.Exp_Mask_Corp,
       tcg.Is_Commissionable,
       tcg.Is_Expense,
       tcg.Is_Feesable,
       tcg.Is_Misc,
       tcg.Is_Other_Pay,
       tcg.Is_Supplemental_Pay,
       tcg.Rev_Mask,
       tcg.Rev_Mask_Corp,
       tcg.Client_Prod_Job_Num_Id,
       tcg.Voucher_Number,
       tcg.Work_Zone,
       tcg.Work_Status,
       tcg.Work_Day_Num,
       tcg.Is_On_Prod,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       tcg.Pay_Rate,
       tcg.Hourly_Pay_Rate,
       tcg.Hourly_Ot_Rate,
       tcg.Geocode,
       tcg.Project_Employee_Id,
       tcg.Contract_Id,
       tcg.Union_Local_Id,
       tcg.Union_Id,
       tcg.Project_Location_Id,
       tcg.Expense_Location,
       tcg.Occupation_Id,
       tcg.Location_Id,
       tcg.Is_Split,
       tcg.Is_Pay_Type_Sick_Time_Accrual,
       tcg.is_worked_hours,
       tcg.G_Pension_Gross,
       tcg.G_Pension_Units,
       tcg.Is_Cfwt_Exempt,
       tcg.Created_On,
       tcg.Is_Sick_Pay
INTO #tcggreater
FROM #tmppresumedSalary t
    INNER JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = t.timecardDayId
           AND tcg.Is_Deleted = 0
WHERE t.presumedSalary < t.gross
      AND t.workStatus = 'shoot';

UPDATE tcg
SET tcg.Is_Deleted = 1
FROM #tcggreater t
    INNER JOIN CapsPay.Tc_Timecard_Gross tcg
        ON t.Timecard_Gross_Id = tcg.Timecard_Gross_Id;


DROP TABLE IF EXISTS #mingrossrecordgreater;
SELECT tmp.timecardHeaderId,
       tmp.timecardDayId,
       tmp.workStatus,
       tmp.gross,
       tmp.workStartDate,
       tmp.presumedSalary,
       MIN(t.Timecard_Gross_Id) AS Timecard_Gross_Id
INTO #mingrossrecordgreater
FROM #tmppresumedSalary tmp
    INNER JOIN #tcggreater t
        ON t.Timecard_Day_Id = tmp.timecardDayId
GROUP BY tmp.timecardHeaderId,
         tmp.timecardDayId,
         tmp.workStatus,
         tmp.gross,
         tmp.workStartDate,
         tmp.presumedSalary;



DROP TABLE IF EXISTS #greatertimecardgross;
SELECT t.Timecard_Header_Id,
       t.Timecard_Day_Id,
       t.Tk1_Val,
       t.Tk2_Val,
       t.Tk3_Val,
       t.Tk4_Val,
       t.Tk5_Val,
       t.Tk6_Val,
       t.Tk7_Val,
       t.Tk8_Val,
       t.Tk9_Val,
       t.Tk10_Val,
       'REG' AS Pay_Type_Code,
       38 AS Pay_Type,
       0 AS G_Mp1units,
       0 AS G_Mp2units,
       0 AS G_Is_Force,
       (m.gross - m.presumedSalary) AS G_Calc_Pay_Rate,
       (pay.Scale * 100) AS G_Mult,
       1 AS G_Hours,
       (m.gross - m.presumedSalary) AS G_Gross,
       pay.is_worked_hours AS Is_Actual_Work,
       pay.Is_Fringeable AS Is_Pensionable,
       pay.Is_Compable,
       0 AS Is_Billable,
       pay.Is_Holiday AS Is_Holidayable,
       pay.Is_Vacation AS Is_Vacationable,
       pay.Is_Taxable,
       t.G_Pension_Hours,
       t.Is_From_Calc,
       t.Schedule_Occupation_Id,
       t.Tc_Fringe_Payout_Id,
       t.Tc_Timecard_Day_Hnw_Payout_Id,
       0 AS Is_Deleted,
       0 AS Update_Count,
       GETDATE() AS Updated_On,
       t.Updated_By,
       t.Temp_Id,
       t.Hourly_Scale_Rate,
       t.Benefit_Hourly_Scale_Rate,
       t.Pay_Type_Id,
       t.Scale,
       t.Job_Gl,
       t.Proj_Gl,
       t.Work_Div,
       t.Work_Dept,
       t.Is_Hide_Rate,
       t.Is_Override_Sick_Time_Hours,
       t.Sick_Time_Hours,
       t.Is_Override_Pay_Amount,
       t.Work_State,
       t.Actual_Work_Hours,
       t.Sort_Order,
       t.Is_Multiple,
       t.Is_Usage,
       t.Exp_Mask,
       t.Exp_Mask_Corp,
       t.Is_Commissionable,
       t.Is_Expense,
       t.Is_Feesable,
       t.Is_Misc,
       t.Is_Other_Pay,
       t.Is_Supplemental_Pay,
       t.Rev_Mask,
       t.Rev_Mask_Corp,
       t.Client_Prod_Job_Num_Id,
       t.Voucher_Number,
       t.Work_Zone,
       t.Work_Status,
       t.Work_Day_Num,
       t.Is_On_Prod,
       t.Work_Start_Date,
       t.Work_End_Date,
       t.Pay_Rate,
       t.Hourly_Pay_Rate,
       t.Hourly_Ot_Rate,
       t.Geocode,
       t.Project_Employee_Id,
       t.Contract_Id,
       t.Union_Local_Id,
       t.Union_Id,
       t.Project_Location_Id,
       t.Expense_Location,
       t.Occupation_Id,
       t.Location_Id,
       t.Is_Split,
       t.Is_Pay_Type_Sick_Time_Accrual,
       t.is_worked_hours,
       t.G_Pension_Gross,
       t.G_Pension_Units,
       t.Is_Cfwt_Exempt,
       GETDATE() AS Created_On,
       pay.Is_Sick_Pay
INTO #greatertimecardgross
FROM #tmppresumedSalary tmp
    INNER JOIN #tcggreater t
        ON t.Timecard_Day_Id = tmp.timecardDayId
    INNER JOIN #mingrossrecordgreater m
        ON m.Timecard_Gross_Id = t.Timecard_Gross_Id
    INNER JOIN CapsPay.Pr_Pay_Type pay
        ON pay.Pay_Type = '38'
           AND pay.Is_Deleted = 0;

		   		 --NON-SHOOT day logic---
DROP TABLE IF EXISTS #tmppresumedSalary;

SELECT tch.Timecard_Header_Id AS timecardHeaderId,
       tcd.Timecard_Day_Id AS timecardDayId,
       tcd.Work_Status AS workStatus,
       SUM(tcg.G_Gross) AS gross,
       tcg.Work_Start_Date AS workStartDate,
       MAX(scale_rate.Presumed_Salary) AS presumedSalary
INTO #tmppresumedSalary
FROM CapsPay.Tc_Timecard_Header tch
    JOIN CapsPay.Tc_Timecard_Day tcd
        ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcd.Is_Deleted = 0
    JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
           AND tcg.Timecard_Header_Id = tch.Timecard_Header_Id
           AND tcg.Is_Deleted = 0
    INNER JOIN CapsPay.Hg_Scale_Rate scale_rate
        ON tcg.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
           AND scale_rate.Is_Deleted = 0
WHERE tch.Timecard_Header_Id = 9632070
      AND tch.Is_Deleted = 0
      AND tcg.Pay_Type_Code NOT LIKE 'fr-%'
      AND scale_rate.Scale_Rate_Id =
      (
          SELECT TOP (1)
                 t2.Scale_Rate_Id
          FROM CapsPay.Hg_Scale_Rate t2
          WHERE t2.Schedule_Occupation_Id = scale_rate.Schedule_Occupation_Id
                AND t2.Is_Deleted = 0
                AND t2.Effective_Date <= ISNULL(tcg.Work_Start_Date, tcd.G_Date)
          ORDER BY t2.Effective_Date DESC,
                   t2.Updated_On DESC,
                   t2.Scale_Rate_Id DESC
      )
GROUP BY tch.Timecard_Header_Id,
         tcd.Timecard_Day_Id,
         tcd.Work_Status,
         tcg.Work_Start_Date;


DROP TABLE IF EXISTS #tmpnonshootday;
SELECT tcg.Timecard_Gross_Id,
       tcg.Timecard_Header_Id,
       tcg.Timecard_Day_Id,
       tcg.Tk1_Val,
       tcg.Tk2_Val,
       tcg.Tk3_Val,
       tcg.Tk4_Val,
       tcg.Tk5_Val,
       tcg.Tk6_Val,
       tcg.Tk7_Val,
       tcg.Tk8_Val,
       tcg.Tk9_Val,
       tcg.Tk10_Val,
       tcg.Pay_Type_Code,
       tcg.Pay_Type,
       tcg.G_Mp1units,
       tcg.G_Mp2units,
       tcg.G_Is_Force,
       tcg.G_Calc_Pay_Rate,
       tcg.G_Mult,
       tcg.G_Hours,
       tcg.G_Gross,
       tcg.Is_Actual_Work,
       tcg.Is_Pensionable,
       tcg.Is_Compable,
       tcg.Is_Billable,
       tcg.Is_Holidayable,
       tcg.Is_Vacationable,
       tcg.Is_Taxable,
       tcg.G_Pension_Hours,
       tcg.Is_From_Calc,
       tcg.Schedule_Occupation_Id,
       tcg.Tc_Fringe_Payout_Id,
       tcg.Tc_Timecard_Day_Hnw_Payout_Id,
       tcg.Is_Deleted,
       tcg.Update_Count,
       tcg.Updated_On,
       tcg.Updated_By,
       tcg.Temp_Id,
       tcg.Hourly_Scale_Rate,
       tcg.Benefit_Hourly_Scale_Rate,
       tcg.Pay_Type_Id,
       tcg.Scale,
       tcg.Job_Gl,
       tcg.Proj_Gl,
       tcg.Work_Div,
       tcg.Work_Dept,
       tcg.Is_Hide_Rate,
       tcg.Is_Override_Sick_Time_Hours,
       tcg.Sick_Time_Hours,
       tcg.Is_Override_Pay_Amount,
       tcg.Work_State,
       tcg.Actual_Work_Hours,
       tcg.Sort_Order,
       tcg.Is_Multiple,
       tcg.Is_Usage,
       tcg.Exp_Mask,
       tcg.Exp_Mask_Corp,
       tcg.Is_Commissionable,
       tcg.Is_Expense,
       tcg.Is_Feesable,
       tcg.Is_Misc,
       tcg.Is_Other_Pay,
       tcg.Is_Supplemental_Pay,
       tcg.Rev_Mask,
       tcg.Rev_Mask_Corp,
       tcg.Client_Prod_Job_Num_Id,
       tcg.Voucher_Number,
       tcg.Work_Zone,
       tcg.Work_Status,
       tcg.Work_Day_Num,
       tcg.Is_On_Prod,
       tcg.Work_Start_Date,
       tcg.Work_End_Date,
       tcg.Pay_Rate,
       tcg.Hourly_Pay_Rate,
       tcg.Hourly_Ot_Rate,
       tcg.Geocode,
       tcg.Project_Employee_Id,
       tcg.Contract_Id,
       tcg.Union_Local_Id,
       tcg.Union_Id,
       tcg.Project_Location_Id,
       tcg.Expense_Location,
       tcg.Occupation_Id,
       tcg.Location_Id,
       tcg.Is_Split,
       tcg.Is_Pay_Type_Sick_Time_Accrual,
       tcg.is_worked_hours,
       tcg.G_Pension_Gross,
       tcg.G_Pension_Units,
       tcg.Is_Cfwt_Exempt,
       tcg.Created_On,
       tcg.Is_Sick_Pay
INTO #tmpnonshootday
FROM #tmppresumedSalary t
    INNER JOIN CapsPay.Tc_Timecard_Gross tcg
        ON tcg.Timecard_Day_Id = t.timecardDayId
           AND tcg.Is_Deleted = 0
WHERE t.workStatus <> 'shoot';


	  ---Updating Timecard Gross Table for non shoot day ----
UPDATE tcg
SET tcg.Is_Deleted = 1
FROM #tmpnonshootday t
    INNER JOIN CapsPay.Tc_Timecard_Gross tcg
        ON t.Timecard_Gross_Id = tcg.Timecard_Gross_Id;


		
DROP TABLE IF EXISTS #mingrossrecordnonshootday;
SELECT tmp.timecardHeaderId,
       tmp.timecardDayId,
       tmp.workStatus,
       tmp.gross,
       tmp.workStartDate,
       tmp.presumedSalary,
       MIN(t.Timecard_Gross_Id) AS Timecard_Gross_Id
INTO #mingrossrecordnonshootday
FROM #tmppresumedSalary tmp
    INNER JOIN #tmpnonshootday t
        ON t.Timecard_Day_Id = tmp.timecardDayId
GROUP BY tmp.timecardHeaderId,
         tmp.timecardDayId,
         tmp.workStatus,
         tmp.gross,
         tmp.workStartDate,
         tmp.presumedSalary;

		 DROP TABLE IF EXISTS #nonshootdaygross;
SELECT t.Timecard_Header_Id,
       t.Timecard_Day_Id,
       t.Tk1_Val,
       t.Tk2_Val,
       t.Tk3_Val,
       t.Tk4_Val,
       t.Tk5_Val,
       t.Tk6_Val,
       t.Tk7_Val,
       t.Tk8_Val,
       t.Tk9_Val,
       t.Tk10_Val,
       'REG' AS Pay_Type_Code,
       38 AS Pay_Type,
       0 AS G_Mp1units,
       0 AS G_Mp2units,
       0 AS G_Is_Force,
       m.gross  AS G_Calc_Pay_Rate,
       (pay.Scale * 100) AS G_Mult,
       1 AS G_Hours,
       m.gross AS G_Gross,
       pay.is_worked_hours AS Is_Actual_Work,
       pay.Is_Fringeable AS Is_Pensionable,
       pay.Is_Compable,
       0 AS Is_Billable,
       pay.Is_Holiday AS Is_Holidayable,
       pay.Is_Vacation AS Is_Vacationable,
       pay.Is_Taxable,
       t.G_Pension_Hours,
       t.Is_From_Calc,
       t.Schedule_Occupation_Id,
       t.Tc_Fringe_Payout_Id,
       t.Tc_Timecard_Day_Hnw_Payout_Id,
       0 AS Is_Deleted,
       0 AS Update_Count,
       GETDATE() AS Updated_On,
       t.Updated_By,
       t.Temp_Id,
       t.Hourly_Scale_Rate,
       t.Benefit_Hourly_Scale_Rate,
       t.Pay_Type_Id,
       t.Scale,
       t.Job_Gl,
       t.Proj_Gl,
       t.Work_Div,
       t.Work_Dept,
       t.Is_Hide_Rate,
       t.Is_Override_Sick_Time_Hours,
       t.Sick_Time_Hours,
       t.Is_Override_Pay_Amount,
       t.Work_State,
       t.Actual_Work_Hours,
       t.Sort_Order,
       t.Is_Multiple,
       t.Is_Usage,
       t.Exp_Mask,
       t.Exp_Mask_Corp,
       t.Is_Commissionable,
       t.Is_Expense,
       t.Is_Feesable,
       t.Is_Misc,
       t.Is_Other_Pay,
       t.Is_Supplemental_Pay,
       t.Rev_Mask,
       t.Rev_Mask_Corp,
       t.Client_Prod_Job_Num_Id,
       t.Voucher_Number,
       t.Work_Zone,
       t.Work_Status,
       t.Work_Day_Num,
       t.Is_On_Prod,
       t.Work_Start_Date,
       t.Work_End_Date,
       t.Pay_Rate,
       t.Hourly_Pay_Rate,
       t.Hourly_Ot_Rate,
       t.Geocode,
       t.Project_Employee_Id,
       t.Contract_Id,
       t.Union_Local_Id,
       t.Union_Id,
       t.Project_Location_Id,
       t.Expense_Location,
       t.Occupation_Id,
       t.Location_Id,
       t.Is_Split,
       t.Is_Pay_Type_Sick_Time_Accrual,
       t.is_worked_hours,
       t.G_Pension_Gross,
       t.G_Pension_Units,
       t.Is_Cfwt_Exempt,
       GETDATE() AS Created_On,
       pay.Is_Sick_Pay
INTO #nonshootdaygross
FROM #tmppresumedSalary tmp
    INNER JOIN #tmpnonshootday t
        ON t.Timecard_Day_Id = tmp.timecardDayId
    INNER JOIN #mingrossrecordnonshootday m
        ON m.Timecard_Gross_Id = t.Timecard_Gross_Id
    INNER JOIN CapsPay.Pr_Pay_Type pay
        ON pay.Pay_Type = '38'
           AND pay.Is_Deleted = 0;

		

		   --inserting records into Timecard Gross for both shoot and non shoot day--

INSERT INTO CapsPay.Tc_Timecard_Gross
(
    Timecard_Header_Id,
    Timecard_Day_Id,
    Tk1_Val,
    Tk2_Val,
    Tk3_Val,
    Tk4_Val,
    Tk5_Val,
    Tk6_Val,
    Tk7_Val,
    Tk8_Val,
    Tk9_Val,
    Tk10_Val,
    Pay_Type_Code,
    Pay_Type,
    G_Mp1units,
    G_Mp2units,
    G_Is_Force,
    G_Calc_Pay_Rate,
    G_Mult,
    G_Hours,
    G_Gross,
    Is_Actual_Work,
    Is_Pensionable,
    Is_Compable,
    Is_Billable,
    Is_Holidayable,
    Is_Vacationable,
    Is_Taxable,
    G_Pension_Hours,
    Is_From_Calc,
    Schedule_Occupation_Id,
    Tc_Fringe_Payout_Id,
    Tc_Timecard_Day_Hnw_Payout_Id,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By,
    Temp_Id,
    Hourly_Scale_Rate,
    Benefit_Hourly_Scale_Rate,
    Pay_Type_Id,
    Scale,
    Job_Gl,
    Proj_Gl,
    Work_Div,
    Work_Dept,
    Is_Hide_Rate,
    Is_Override_Sick_Time_Hours,
    Sick_Time_Hours,
    Is_Override_Pay_Amount,
    Work_State,
    Actual_Work_Hours,
    Sort_Order,
    Is_Multiple,
    Is_Usage,
    Exp_Mask,
    Exp_Mask_Corp,
    Is_Commissionable,
    Is_Expense,
    Is_Feesable,
    Is_Misc,
    Is_Other_Pay,
    Is_Supplemental_Pay,
    Rev_Mask,
    Rev_Mask_Corp,
    Client_Prod_Job_Num_Id,
    Voucher_Number,
    Work_Zone,
    Work_Status,
    Work_Day_Num,
    Is_On_Prod,
    Work_Start_Date,
    Work_End_Date,
    Pay_Rate,
    Hourly_Pay_Rate,
    Hourly_Ot_Rate,
    Geocode,
    Project_Employee_Id,
    Contract_Id,
    Union_Local_Id,
    Union_Id,
    Project_Location_Id,
    Expense_Location,
    Occupation_Id,
    Location_Id,
    Is_Split,
    Is_Pay_Type_Sick_Time_Accrual,
    is_worked_hours,
    G_Pension_Gross,
    G_Pension_Units,
    Is_Cfwt_Exempt,
    Created_On,
    Is_Sick_Pay
)
SELECT t.Timecard_Header_Id,
       t.Timecard_Day_Id,
       t.Tk1_Val,
       t.Tk2_Val,
       t.Tk3_Val,
       t.Tk4_Val,
       t.Tk5_Val,
       t.Tk6_Val,
       t.Tk7_Val,
       t.Tk8_Val,
       t.Tk9_Val,
       t.Tk10_Val,
       'REG' AS Pay_Type_Code,
       pay.Pay_Type,
       0 AS G_Mp1units,
       0 AS G_Mp2units,
       0 AS G_Is_Force,
       t.G_Calc_Pay_Rate,
       (pay.Scale * 100) AS G_Mult,
       12 AS G_Hours,
       (pay.Scale * 12 * t.G_Calc_Pay_Rate) AS G_Gross,
       pay.is_worked_hours AS Is_Actual_Work,
       pay.Is_Fringeable AS Is_Pensionable,
       pay.Is_Compable,
       0 AS Is_Billable,
       pay.Is_Holiday AS Is_Holidayable,
       pay.Is_Vacation AS Is_Vacationable,
       pay.Is_Taxable,
       t.G_Pension_Hours,
       t.Is_From_Calc,
       t.Schedule_Occupation_Id,
       t.Tc_Fringe_Payout_Id,
       t.Tc_Timecard_Day_Hnw_Payout_Id,
       0 AS Is_Deleted,
       0 AS Update_Count,
       GETDATE() AS Updated_On,
       t.Updated_By,
       t.Temp_Id,
       t.Hourly_Scale_Rate,
       t.Benefit_Hourly_Scale_Rate,
       t.Pay_Type_Id,
       t.Scale,
       t.Job_Gl,
       t.Proj_Gl,
       t.Work_Div,
       t.Work_Dept,
       t.Is_Hide_Rate,
       t.Is_Override_Sick_Time_Hours,
       t.Sick_Time_Hours,
       t.Is_Override_Pay_Amount,
       t.Work_State,
       t.Actual_Work_Hours,
       t.Sort_Order,
       t.Is_Multiple,
       t.Is_Usage,
       t.Exp_Mask,
       t.Exp_Mask_Corp,
       t.Is_Commissionable,
       t.Is_Expense,
       t.Is_Feesable,
       t.Is_Misc,
       t.Is_Other_Pay,
       t.Is_Supplemental_Pay,
       t.Rev_Mask,
       t.Rev_Mask_Corp,
       t.Client_Prod_Job_Num_Id,
       t.Voucher_Number,
       t.Work_Zone,
       t.Work_Status,
       t.Work_Day_Num,
       t.Is_On_Prod,
       t.Work_Start_Date,
       t.Work_End_Date,
       t.Pay_Rate,
       t.Hourly_Pay_Rate,
       t.Hourly_Ot_Rate,
       t.Geocode,
       t.Project_Employee_Id,
       t.Contract_Id,
       t.Union_Local_Id,
       t.Union_Id,
       t.Project_Location_Id,
       t.Expense_Location,
       t.Occupation_Id,
       t.Location_Id,
       t.Is_Split,
       t.Is_Pay_Type_Sick_Time_Accrual,
       t.is_worked_hours,
       t.G_Pension_Gross,
       t.G_Pension_Units,
       t.Is_Cfwt_Exempt,
       GETDATE() AS Created_On,
       pay.Is_Sick_Pay
FROM #tmppresumedSalary tmp
    INNER JOIN #tcglesser t
        ON t.Timecard_Day_Id = tmp.timecardDayId
    INNER JOIN #mingrossrecord m
        ON m.Timecard_Gross_Id = t.Timecard_Gross_Id
    INNER JOIN CapsPay.Pr_Pay_Type pay
        ON pay.Pay_Type = '10'
           AND pay.Is_Deleted = 0
UNION ALL
SELECT Timecard_Header_Id,
       Timecard_Day_Id,
       Tk1_Val,
       Tk2_Val,
       Tk3_Val,
       Tk4_Val,
       Tk5_Val,
       Tk6_Val,
       Tk7_Val,
       Tk8_Val,
       Tk9_Val,
       Tk10_Val,
       Pay_Type_Code,
       Pay_Type,
       G_Mp1units,
       G_Mp2units,
       G_Is_Force,
       G_Calc_Pay_Rate,
       G_Mult,
       G_Hours,
       G_Gross,
       Is_Actual_Work,
       Is_Pensionable,
       Is_Compable,
       Is_Billable,
       Is_Holidayable,
       Is_Vacationable,
       Is_Taxable,
       G_Pension_Hours,
       Is_From_Calc,
       Schedule_Occupation_Id,
       Tc_Fringe_Payout_Id,
       Tc_Timecard_Day_Hnw_Payout_Id,
       Is_Deleted,
       Update_Count,
       Updated_On,
       Updated_By,
       Temp_Id,
       Hourly_Scale_Rate,
       Benefit_Hourly_Scale_Rate,
       Pay_Type_Id,
       Scale,
       Job_Gl,
       Proj_Gl,
       Work_Div,
       Work_Dept,
       Is_Hide_Rate,
       Is_Override_Sick_Time_Hours,
       Sick_Time_Hours,
       Is_Override_Pay_Amount,
       Work_State,
       Actual_Work_Hours,
       Sort_Order,
       Is_Multiple,
       Is_Usage,
       Exp_Mask,
       Exp_Mask_Corp,
       Is_Commissionable,
       Is_Expense,
       Is_Feesable,
       Is_Misc,
       Is_Other_Pay,
       Is_Supplemental_Pay,
       Rev_Mask,
       Rev_Mask_Corp,
       Client_Prod_Job_Num_Id,
       Voucher_Number,
       Work_Zone,
       Work_Status,
       Work_Day_Num,
       Is_On_Prod,
       Work_Start_Date,
       Work_End_Date,
       Pay_Rate,
       Hourly_Pay_Rate,
       Hourly_Ot_Rate,
       Geocode,
       Project_Employee_Id,
       Contract_Id,
       Union_Local_Id,
       Union_Id,
       Project_Location_Id,
       Expense_Location,
       Occupation_Id,
       Location_Id,
       Is_Split,
       Is_Pay_Type_Sick_Time_Accrual,
       is_worked_hours,
       G_Pension_Gross,
       G_Pension_Units,
       Is_Cfwt_Exempt,
       Created_On,
       Is_Sick_Pay
FROM #greatertimecardgross
UNION ALL
SELECT t.Timecard_Header_Id,
       t.Timecard_Day_Id,
       t.Tk1_Val,
       t.Tk2_Val,
       t.Tk3_Val,
       t.Tk4_Val,
       t.Tk5_Val,
       t.Tk6_Val,
       t.Tk7_Val,
       t.Tk8_Val,
       t.Tk9_Val,
       t.Tk10_Val,
       'REG' AS Pay_Type_Code,
       10 AS Pay_Type,
       0 AS G_Mp1units,
       0 AS G_Mp2units,
       0 AS G_Is_Force,
       (m.gross - t.G_Gross) / 12 AS G_Calc_Pay_Rate,
       (pay.Scale * 100) AS G_Mult,
       12 AS G_Hours,
       (m.gross - t.G_Gross) AS G_Gross,
       pay.is_worked_hours AS Is_Actual_Work,
       pay.Is_Fringeable AS Is_Pensionable,
       pay.Is_Compable,
       0 AS Is_Billable,
       pay.Is_Holiday AS Is_Holidayable,
       pay.Is_Vacation AS Is_Vacationable,
       pay.Is_Taxable,
       t.G_Pension_Hours,
       t.Is_From_Calc,
       t.Schedule_Occupation_Id,
       t.Tc_Fringe_Payout_Id,
       t.Tc_Timecard_Day_Hnw_Payout_Id,
       0 AS Is_Deleted,
       0 AS Update_Count,
       GETDATE() AS Updated_On,
       t.Updated_By,
       t.Temp_Id,
       t.Hourly_Scale_Rate,
       t.Benefit_Hourly_Scale_Rate,
       t.Pay_Type_Id,
       t.Scale,
       t.Job_Gl,
       t.Proj_Gl,
       t.Work_Div,
       t.Work_Dept,
       t.Is_Hide_Rate,
       t.Is_Override_Sick_Time_Hours,
       t.Sick_Time_Hours,
       t.Is_Override_Pay_Amount,
       t.Work_State,
       t.Actual_Work_Hours,
       t.Sort_Order,
       t.Is_Multiple,
       t.Is_Usage,
       t.Exp_Mask,
       t.Exp_Mask_Corp,
       t.Is_Commissionable,
       t.Is_Expense,
       t.Is_Feesable,
       t.Is_Misc,
       t.Is_Other_Pay,
       t.Is_Supplemental_Pay,
       t.Rev_Mask,
       t.Rev_Mask_Corp,
       t.Client_Prod_Job_Num_Id,
       t.Voucher_Number,
       t.Work_Zone,
       t.Work_Status,
       t.Work_Day_Num,
       t.Is_On_Prod,
       t.Work_Start_Date,
       t.Work_End_Date,
       t.Pay_Rate,
       t.Hourly_Pay_Rate,
       t.Hourly_Ot_Rate,
       t.Geocode,
       t.Project_Employee_Id,
       t.Contract_Id,
       t.Union_Local_Id,
       t.Union_Id,
       t.Project_Location_Id,
       t.Expense_Location,
       t.Occupation_Id,
       t.Location_Id,
       t.Is_Split,
       t.Is_Pay_Type_Sick_Time_Accrual,
       t.is_worked_hours,
       t.G_Pension_Gross,
       t.G_Pension_Units,
       t.Is_Cfwt_Exempt,
       GETDATE() AS Created_On,
       pay.Is_Sick_Pay
FROM #tmppresumedSalary tmp
    INNER JOIN #greatertimecardgross t
        ON t.Timecard_Day_Id = tmp.timecardDayId
    INNER JOIN #mingrossrecordgreater m
        ON m.timecardDayId = t.Timecard_Day_Id
    INNER JOIN CapsPay.Pr_Pay_Type pay
        ON pay.Pay_Type = '10'
           AND pay.Is_Deleted = 0;
UNION ALL	
SELECT 
      Timecard_Header_Id, 
	  Timecard_Day_Id, 
	  Tk1_Val, 
	  Tk2_Val, 
	  Tk3_Val, 
	  Tk4_Val, 
	  Tk5_Val, 
	  Tk6_Val, 
	  Tk7_Val, 
	  Tk8_Val, 
	  Tk9_Val, 
	  Tk10_Val, 
	  Pay_Type_Code, 
	  Pay_Type, 
	  G_Mp1units, 
	  G_Mp2units, 
	  G_Is_Force, 
	  G_Calc_Pay_Rate, 
	  G_Mult, 
	  G_Hours, 
	  G_Gross, 
	  Is_Actual_Work, 
	  Is_Pensionable, 
	  Is_Compable, 
	  Is_Billable, 
	  Is_Holidayable, 
	  Is_Vacationable, 
	  Is_Taxable, 
	  G_Pension_Hours, 
	  Is_From_Calc, 
	  Schedule_Occupation_Id, 
	  Tc_Fringe_Payout_Id, 
	  Tc_Timecard_Day_Hnw_Payout_Id, 
	  Is_Deleted, 
	  Update_Count, 
	  Updated_On, 
	  Updated_By, 
	  Temp_Id, 
	  Hourly_Scale_Rate, 
	  Benefit_Hourly_Scale_Rate, 
	  Pay_Type_Id, Scale, 
	  Job_Gl, 
	  Proj_Gl, 
	  Work_Div, 
	  Work_Dept, 
	  Is_Hide_Rate, 
	  Is_Override_Sick_Time_Hours, 
	  Sick_Time_Hours, 
	  Is_Override_Pay_Amount, 
	  Work_State, 
	  Actual_Work_Hours, 
	  Sort_Order, 
	  Is_Multiple, 
	  Is_Usage, 
	  Exp_Mask, 
	  Exp_Mask_Corp, 
	  Is_Commissionable, 
	  Is_Expense, 
	  Is_Feesable, 
	  Is_Misc, 
	  Is_Other_Pay, 
	  Is_Supplemental_Pay, 
	  Rev_Mask, 
	  Rev_Mask_Corp, 
	  Client_Prod_Job_Num_Id, 
	  Voucher_Number, 
	  Work_Zone, 
	  Work_Status, 
	  Work_Day_Num, 
	  Is_On_Prod, 
	  Work_Start_Date, 
	  Work_End_Date, 
	  Pay_Rate, 
	  Hourly_Pay_Rate, 
	  Hourly_Ot_Rate, 
	  Geocode, 
	  Project_Employee_Id, 
	  Contract_Id, 
	  Union_Local_Id, 
	  Union_Id, 
	  Project_Location_Id, 
	  Expense_Location, 
	  Occupation_Id, 
	  Location_Id, 
	  Is_Split, 
	  Is_Pay_Type_Sick_Time_Accrual, 
	  is_worked_hours, 
	  G_Pension_Gross, 
	  G_Pension_Units, 
	  Is_Cfwt_Exempt, 
	  Created_On, 
	  Is_Sick_Pay 
FROM #nonshootdaygross
		    


        COMMIT TRAN ins;
    END TRY
    BEGIN CATCH
        ROLLBACK TRAN ins;
        THROW;
    END CATCH;

	--DROP Temp TABLE
	DROP TABLE IF EXISTS #tmppresumedSalary;
	DROP TABLE IF EXISTS #mingrossrecord;
	DROP TABLE IF EXISTS #tcglesser;
	DROP TABLE IF EXISTS #greatertimecardgross;
	DROP TABLE IF EXISTS #mingrossrecordgreater;
	DROP TABLE IF EXISTS #tmppresumedSalary;
	DROP TABLE IF EXISTS #tmpnonshootday;
	DROP TABLE IF EXISTS #mingrossrecordnonshootday;
	DROP TABLE IF EXISTS #nonshootdaygross;

END;
