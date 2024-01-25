SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

ALTER PROCEDURE CapsPay.usp_get_process_payroll_details @P_Batch_Id BIGINT
AS
----DECLARE @P_Batch_Id BIGINT = 1477002;
--CapsPay.usp_get_process_payroll_details @P_Batch_Id =1477002
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    BEGIN TRY

        IF ISNULL(@P_Batch_Id, 0) = 0
            RETURN;

        SELECT DISTINCT TOP 5
               pb.Batch_Id AS batchId,
               tcd.G_Guarantee_Hours AS guaranteeHours,
               tch.Guarantee_Days AS guaranteeDays,
               tch.Tc_Automation_Tracking_Id AS headerItemId,
               hire_loc.Hire_Location_Id AS hireLocationId,
               tch.Pay_Rate AS negotiatedRate,
               tch.Is_Pay_Premium_Ot AS isPayPremiumOt,
               proj.Project_Id AS projectId,
               tch.Timecard_Header_Id AS timecardHeaderId,
               tcg.Work_Start_Date AS workStartDate,
               tcg.Work_End_Date AS workEndDate,
               emp.Eor_Employee_Id AS eorEmployeeId,
               emp_type.Employee_Type_Id AS employeeTypeId,
               RIGHT(mas.SSN, 4) AS ssn,
               occ.Occupation_Id AS occupationId,
               sched_occ.Description AS occDesc,
               sched_occ.Occ_Code AS occCode,
               pb.Notes AS notes,
               tch.Rate_Units AS rateUnit,
               tcg.Union_Local_Id AS unionLocalId,
               tcg.Union_Id AS unionId,
               loc.Location_Id AS locationId,
               loc.Loc_Code AS locCode,
               loc.Loc_Name AS locName,
               sched.Is_Hide_Drive_Time AS driveTime,
               tcg.G_Gross AS gross,
               tcd.G_Guarantee_Hours AS guaranteeHours,
               tcd.G_Is_Apply_Grace_Period_1 AS isApplyGracePeriod1,
               tcd.G_Is_Apply_Grace_Period_2 AS isApplyGracePeriod2,
               tcd.G_Is_Apply_Wrap_Period AS isApplyWrapPeriod,
               tcd.G_Is_Half_Day AS isHalfDay,
               tcd.G_Is_Ndb AS isNdb,
               G_Is_Walking_M1 AS isWalkingMeal1,
               tcd.Pay_Rate AS rate,
               tcd.Tk1_Val AS tk1Value,
               tcd.Tk2_Val AS tk2Value,
               tcd.Tk3_Val AS tk3Value,
               tcd.Tk4_Val AS tk4Value,
               tcd.Tk5_Val AS tk5Value,
               tcd.Tk6_Val AS tk6Value,
               tcd.Tk7_Val AS tk7Value,
               tcd.Tk8_Val AS tk8Value,
               tcd.Tk9_Val AS tk9Value,
               tcd.Tk10_Val AS tk10Value,
               tcd.G_Unpaid_Travel_Hours_From AS unPaidTravelHoursFrom,
               tcd.G_Unpaid_Travel_Hours_To AS unPaidTravelHoursTo,
               tcd.G_Date AS gridDate,
               tcg.Work_State AS workState,
               tcd.Occupation_Id AS additionalJobTitle,
               tcd.Schedule_Occupation_Id AS dayScheduleOccupationId,
               tcd.Location_Id AS additionalLocationId,
               tcd.Project_Location_Id AS additionalProjectLocationId,
               tcd.G_Time_In AS timeIn,
               tcd.G_Time_Out AS [timeOut],
               tcd.G_Time_M1_Out AS meal1TimeOut,
               tcd.G_Time_M1_In AS meal1TimeIn,
               tcd.G_Time_M2_Out AS meal2TimeOut,
               tcd.G_Time_M2_In AS meal2TimeIn,
               tch.Timecard_Type_Id AS timecardTypeId,
               tcd.Work_Status AS workStatus,
               tcd.G_Work_Zone AS workZone,
               tce.Expense_Date AS expenseDate,
               exp_def.Expense_Definition_Id AS expenseDefId,
               exp_def.Expense_Name AS expenseName,
               tce.Expense_Quantity AS expenseQuantity,
               tce.Expense_Rate AS expenseRate,
               tce.Tk1_Val AS expenseTK1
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
            --INNER JOIN CapsPay.Hg_Contract_Work_Location proj_loc
            --              ON proj_loc.Location_Id = tcd.Location_Id
            --                 AND proj_loc.Is_Deleted = 0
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
            LEFT JOIN CapsPay.Su_Work_Zone wz
                ON wz.Contract_Type_Id = proj.Contract_Type_Id
                   AND wz.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Work_Status ws
                ON ws.Contract_Type_Id = proj.Contract_Type_Id
                   AND ws.Is_Deleted = 0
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
            LEFT JOIN CapsPay.Hg_Schedule sched
                ON sched_occ.Schedule_Id = sched.Schedule_Id
                   AND sched.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND pb.Is_Deleted = 0
              AND
              (
                  @P_Batch_Id IS NULL
                  OR pb.Batch_Id = @P_Batch_Id
              );

    END TRY
    BEGIN CATCH
        THROW;
    END CATCH;
END;
