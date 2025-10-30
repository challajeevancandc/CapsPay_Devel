SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE PROCEDURE CapsPay.usp_get_timecard_details_by_batchId
    @P_Timecard_Header_Id BIGINT,
    @P_Output_Id TINYINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @P_Output_Id = 1
    BEGIN

        SELECT DISTINCT
               tch.Batch_Id AS batchId,
               CASE
                   WHEN pb.Batch_Status LIKE '%-ING' THEN
                       'Submitted'
                   WHEN ig.Is_Finalized IS NULL THEN
                       pb.Batch_Status
                   WHEN ig.Is_Finalized = 0 THEN
                       'Pre-Invoiced'
                   WHEN ig.Is_Sent_To_Accounting = 1 THEN
                       'Sent to GL'
                   WHEN ig.Is_Ready_To_Print = 1 THEN
                       'READY TO PRINT'
                   WHEN ig.Is_Checks_Printed = 1 THEN
                       'Invoiced-cp'
                   WHEN ig.Is_Finalized = 1 THEN
                       'Invoiced'
                   ELSE
                       ig.Status
               END AS batchStatus,
               tch.Guarantee_Hours AS guaranteeHours,
               tch.Guarantee_Days AS guaranteeDays,
               tch.Tc_Automation_Tracking_Id AS headerItemId,
               hire_loc.Hire_Location_Id AS hireLocationId,
               hire_loc.Hire_Location_Name AS hireLocationName,
			   hire_loc.Hire_Location_Code AS hireLocationCode,
               CONVERT(DECIMAL(16, 2), tch.Pay_Rate) AS negotiationRate,
               CONVERT(DECIMAL(16, 2), tcd.Pay_Rate) AS dayNegotiationRate,
               tch.Is_Pay_Premium_Ot AS isPayPremiumOt,
               proj.Project_Id AS projectId,
               tch.Timecard_Header_Id AS timecardHeaderId,
               tcd.Timecard_Day_Id AS timecardDayId,
               tch.Start_Of_Week AS startOfWeek,
               tch.Eor_Employee_Id AS eorEmployeeId,
               emp_type.Employee_Type_Id AS employeeTypeId,
               emp_type.Employee_Type AS employeeType,
               emp.Eor_Id AS eorId,
               sched_occ_header.Description AS occDesc,
               sched_occ_header.Occ_Code AS occCode,
               sched_occ.Description AS dayOccDesc,
               sched_occ.Occ_Code AS dayOccCode,
               stxt.Comment AS notes,
               tch.Rate_Units AS rateUnit,
               tch.Union_Local_Id AS unionLocalId,
               un.Union_Id AS unionId,
               un.Description AS unionDescription,
               tcd.G_Guarantee_Hours AS dayGuaranteeHours,
               tcd.G_Is_Apply_Grace_Period_1 AS isApplyGracePeriod1,
               tcd.G_Is_Apply_Grace_Period_2 AS isApplyGracePeriod2,
               tcd.G_Is_Apply_Wrap_Period AS isApplyWrapPeriod,
               tcd.G_Is_Half_Day AS isHalfDay,
               tcd.G_Is_Ndb AS isNdb,
               tcd.G_Time_Ndb_In AS ndbIn,
               tcd.G_Time_Ndb_Out AS ndbOut,
               tcd.G_Is_Walking_M1 AS isWalkingMeal1,
               tcd.G_Is_Walking_M2 AS isWalkingMeal2,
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
               tch.Project_Location_Id AS projectLocationId,
               loc_tch.Loc_Name AS projectLocationName,
               tcd.Project_Location_Id AS dayProjectLocationId,
               ISNULL(proj_loc.State, loc.Loc_State) AS dayworkLocation,
               loc.Loc_Name AS dayProjectLocationName,
               tcd.G_Time_In AS timeIn,
               tcd.G_Time_Out AS [timeOut],
               tcd.G_Time_M1_Out AS meal1TimeOut,
               tcd.G_Time_M1_In AS meal1TimeIn,
               tcd.G_Time_M2_Out AS meal2TimeOut,
               tcd.G_Time_M2_In AS meal2TimeIn,
               tch.Timecard_Type_Id AS timecardTypeId,
               tcd.Work_Status AS workStatus,
               tcd.G_Work_Zone AS workZone,
               tch.Is_Cfwt_Exempt AS isCfwtExempt,
               tcd.G_Travel_Hours AS travelHours,
               ISNULL(tch.Is_Calc_Error,0) AS isCalcError,
			   ISNULL(tcd.G_Is_Holiday,0) AS  isHoliday,
               tcd.G_Is_On_Prod AS isOnProd,
			   CONCAT(
                                  IIF(ISNULL(usr.Last_Name, '') = '',
                                      '',
                                      IIF(ISNULL(usr.First_Name, '') = '', usr.Last_Name, CONCAT(usr.Last_Name, ' , '))),
                                  ISNULL(usr.First_Name, '')
                     ) AS updatedBy,
			  tch.Updated_On AS updatedOn,
               ttt.Timecard_Type as timecardType
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.Pa_Batch pb
                ON pb.Batch_Id = tch.Batch_Id
                   AND pb.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Pr_Invoice inv
                ON pb.Invoice_Id = inv.Invoice_Id
                   AND inv.Is_Deleted = 0
            LEFT OUTER JOIN CapsPay.Pr_Invoice_Group ig
                ON ig.Invoice_Group_Id = inv.Invoice_Group_Id
                   AND ig.Is_Deleted = 0
            INNER JOIN CapsPay.Tc_Timecard_Day tcd
                ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tcd.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project proj
                ON pb.Project_Id = proj.Project_Id
                   AND proj.Is_Deleted = 0
            LEFT JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = tcd.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Location loc
                --  ON loc.Location_Id = tcd.Location_Id
                ON proj_loc.Location_Id = loc.Location_Id
                   AND loc.Is_Deleted = 0
                   AND proj_loc.Project_Id = proj.Project_Id
            INNER JOIN CapsPay.Su_Location loc_tch
                ON loc_tch.Location_Id = tch.Location_Id
                   AND loc_tch.Is_Deleted = 0
            LEFT JOIN CapsPay.Eo_Eor_Employee emp
                ON emp.Eor_Employee_Id = tch.Eor_Employee_Id
                   AND emp.Is_Deleted = 0
            LEFT JOIN CapsPay.Aa_Employee_Type emp_type
                ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
                   AND emp_type.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Occupation occ_header
                ON tch.Occupation_Id = occ_header.Occupation_Id
                   AND occ_header.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ
                ON tcd.Schedule_Occupation_Id = sched_occ.Schedule_Occupation_Id
                   AND sched_occ.Is_Deleted = 0
            INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ_header
                ON occ_header.Schedule_Occupation_Id = sched_occ_header.Schedule_Occupation_Id
                   AND sched_occ_header.Is_Deleted = 0
            INNER JOIN CapsPay.Ax_Union_Local un
                ON un.Union_Local_Id = tch.Union_Local_Id
                   AND un.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Hire_Location hire_loc
                ON hire_loc.Hire_Location_Id = tch.Hire_Location_Id
                   AND hire_loc.Is_Deleted = 0
            LEFT JOIN CapsPay.Su_Text stxt
                ON stxt.Parent_Key = tch.Timecard_Header_Id
                   AND stxt.Is_Deleted = 0
			LEFT OUTER JOIN Capspay.Sys_Security_User usr
				ON tch.Updated_By = usr.security_user_id
            LEFT OUTER JOIN Capspay.Tc_Timecard_Type ttt
                    on ttt.Timecard_Type_Id = tch.Timecard_Type_Id
        WHERE tch.Is_Deleted = 0
              AND tch.Timecard_Header_Id = @P_Timecard_Header_Id;
    END;
    IF @P_Output_Id = 2
    BEGIN
        SELECT DISTINCT
               tch.Timecard_Header_Id AS timecardHeaderId,
               tce.Timecard_Expense_Id AS timecardExpenseId,
               tch.Batch_Id AS batchId,
               tce.Expense_Date AS expenseDate,
               exp_def.Expense_Definition_Id AS expenseDefId,
               exp_def.Expense_Name AS expenseName,
               tce.Expense_Quantity AS expenseQuantity,
               tce.Expense_Rate AS expenseRate,
               tce.Tk1_Val AS expenseTK1,
               tce.Project_Location_Id AS projectLocationId,
               loc.Loc_Name AS projectLocationName,
			   tce.Expense_Amount AS expenseTotal,
			   tce.Rental_Days AS rentalDays,
			   tce.Expense_Tracking_Id AS expenseItemId
        FROM CapsPay.Tc_Timecard_Header tch
            INNER JOIN CapsPay.Tc_Expense tce
                ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                   AND tce.Is_Deleted = 0
            INNER JOIN CapsPay.As_Expense_Definition exp_def
                ON exp_def.Expense_Definition_Id = tce.Expense_Definition_Id
                   AND exp_def.Is_Deleted = 0
            INNER JOIN CapsPay.Cl_Project_Location proj_loc
                ON proj_loc.Project_Location_Id = tce.Project_Location_Id
                   AND proj_loc.Is_Deleted = 0
            INNER JOIN CapsPay.Su_Location loc
                ON loc.Location_Id = proj_loc.Location_Id
                   AND loc.Is_Deleted = 0
        WHERE tch.Is_Deleted = 0
              AND tch.Timecard_Header_Id = @P_Timecard_Header_Id;
    END;
END;