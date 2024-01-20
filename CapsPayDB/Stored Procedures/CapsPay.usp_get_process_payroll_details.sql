SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_process_payroll_details @P_Batch_Id BIGINT
AS
--DECLARE @P_Batch_Id BIGINT = 1477002;
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY


        IF ISNULL(@P_Batch_Id, 0) = 0
            RETURN;

        SELECT DISTINCT TOP 5
               pb.Batch_Id AS BatchId,
               tcd.G_Guarantee_Hours AS GuaranteeHours,
               tch.Guarantee_Days AS GuaranteeDays,
               tch.Tc_Automation_Tracking_Id AS HeaderItemId,
               hire_loc.Hire_Location_Id AS HireLocationId,
               --interface_id,
               tch.Pay_Rate AS NegotiatedRate,
               tch.Is_Pay_Premium_Ot AS PayPremiumOverTime,
               --pb.Payroll_batch_Id,
               proj.Project_Id AS PayrollProjectId,
               --PayrollReferenceId,
               tch.Timecard_Header_Id AS TimecardId,
               tcg.Work_Start_Date AS WorkStartDate,
               tcg.Work_End_Date AS WorkEndDate,
               proj_loc.Zip AS Zipcode,
               emp.Eor_Employee_Id AS EorEmployeeId,
               cl_emp.Employee_Id AS EmployeeId,
               emp_type.Employee_Type_Id AS EmployeeTypeId,
               RIGHT(mas.SSN, 4) AS Last4SSN,
               --PayrollReferenceId,
               --Code,
               occ.Occupation_Id AS OccupationId,
               sched_occ.Description AS OriginalValue,
               sched_occ.Occ_Code AS MappedValue,
               --PayrollReferenceId,
               -- cont.Notes,
               --CreationTime,
               --CreatorUserId,
               tch.Rate_Units AS RateUnit,
               tcg.Union_Local_Id AS UnionLocalId,
               tcg.Union_Id AS UnionId,
               loc.Location_Id AS LocationId,
               loc.Loc_Code AS LocCode,
               loc.Loc_Name AS LocName,
               sched.Is_Hide_Drive_Time AS DriveTime,
               tcg.G_Gross AS Gross,
               tcd.G_Guarantee_Hours AS GuaranteedHours,
               tcd.G_Is_Apply_Grace_Period_1 AS IsGraceMeal1,
               tcd.G_Is_Apply_Grace_Period_2 AS IsGraceMeal2,
               tcd.G_Is_Apply_Wrap_Period AS IsGraceWrap,
               tcd.G_Is_Half_Day AS IsHalfDay,
               tcd.G_Is_Ndb AS IsNDB,
               G_Is_Walking_M1 AS IsWalkingMeal,
               -- LineItemId,
               pb.Notes AS Notes,
               --PayrollReferenceId,
               tcd.Pay_Rate AS Rate,
               Tks.Set_Name AS [SET],
               --SuggestedRate,
               tcd.Tk1_Val AS Tk1Value,
               tcd.Tk2_Val AS Tk2Value,
               tcd.Tk3_Val AS Tk3Value,
               tcd.Tk4_Val AS Tk4Value,
               tcd.Tk5_Val AS Tk5Value,
               tcd.Tk6_Val AS Tk6Value,
               tcd.Tk7_Val AS Tk7Value,
               tcd.Tk8_Val AS Tk8Value,
               tcd.Tk9_Val AS Tk9Value,
               tcd.Tk10_Val AS Tk10Value,
               tcd.G_Unpaid_Travel_Hours_From AS UnPaidTravelHoursFrom,
               tcd.G_Unpaid_Travel_Hours_To AS UnPaidTravelHoursTo,
               loc.City AS WorkCity,
               tcd.G_Date AS WorkDate,
               tcg.Work_State AS WorkState,
               --AccountingFields,
               --AdditionalJobTitle,
               --AdditionalLocation,
               tcd.G_Time_In AS TimeIn,
               tcd.G_Time_Out AS TimeOut,
               tch.Timecard_Type_Id AS TimecardTimeType,
               tcd.Work_Status AS WorkStatus,
               tcd.G_Work_Zone AS WorkZone,
               tce.Expense_Date AS ExpenseDate,
               exp_def.Expense_Definition_Id AS ExpenseDefId,
               exp_def.Expense_Name AS ExpenseName,
               tce.Expense_Quantity AS ExpenseQuantity,
               tce.Expense_Rate AS ExpenseRate,
               tce.Tk1_Val AS ExpenseTK1
        --ReimbursementItemId
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Gross tcg
                ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcg.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON pb.Project_Id = proj.Project_Id
                   AND proj.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Id = proj.Project_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
            INNER JOIN CapsPay.As_Expense_Definition exp_def
                ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
            INNER JOIN CapsPay.Em_Project_Employee proj_emp
                ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                   AND proj_emp.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Employee cl_emp
                ON proj_emp.Employee_Id = cl_emp.Employee_Id
                   AND cl_emp.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = cl_emp.Eor_Employee_Id
                   AND emp.Is_Deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee_Master mas
                ON mas.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                   AND mas.Is_Deleted = 0
            INNER JOIN CapsPay.Aa_Employee_Type emp_type
                ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
            LEFT JOIN CapsPay.Em_Occupation occ
                ON tch.Occupation_Id = occ.Occupation_Id
                   AND occ.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON occ.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Hire_Location hire_loc
                ON proj_emp.Hire_Location_Id = hire_loc.Hire_Location_Id
            LEFT JOIN CapsPay.Su_Location loc
                ON pb.Location_Id = loc.Location_Id
                   AND loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Tracking_Key_Set Tks
                ON proj.Tracking_Key_Set_Id = Tks.Tracking_Key_Set_Id
                   AND Tks.Is_Deleted = 0
            LEFT JOIN CapsPay.Hg_Schedule sched
                ON sched_occ.Schedule_Id = sched.Schedule_Id
                   AND sched.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND pb.Is_Deleted = 0
              AND
              (
                  @P_Batch_Id = 0
                  OR pb.Batch_Id = @P_Batch_Id
              );

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
