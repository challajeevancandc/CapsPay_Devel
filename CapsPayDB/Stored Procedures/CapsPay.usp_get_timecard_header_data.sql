SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO

CREATE PROCEDURE [CapsPay].[usp_get_timecard_header_data] @P_timecardHeaderId BIGINT
AS
     SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	BEGIN

    ;WITH importFileReference
     AS (SELECT fip.File_Reference_Id,
                fip.Batch_Id
         FROM CapsPay.File_Input fip
             JOIN CapsPay.Tc_Timecard_Header tch
                 ON tch.Batch_Id = fip.Batch_Id
                    AND tch.Is_Deleted = 0
         WHERE tch.Timecard_Header_Id = @P_timecardHeaderId
               AND fip.File_Type = 'EXCEL_IMPORTS'
               AND fip.File_Reference_Id IS NOT NULL
               AND fip.Is_Deleted = 0
         ORDER BY fip.Created_On DESC OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY),
          projectEmployee
     AS (SELECT tch.Timecard_Header_Id,
                proj_emp.Project_Employee_Id,
                proj_emp.Hire_Location_Id,
                proj_emp.Wcomp_Type_Code,
                proj_emp.Employee_Id,
                proj_emp.Project_Id,
                proj_emp.Is_Pay_To_Agent,
                proj_emp.Agent_Id
         FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
             INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH (NOLOCK)
                 ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
         WHERE tch.Is_Deleted = 0
               AND proj_emp.Is_Deleted = 0
               AND tch.Timecard_Header_Id = @P_timecardHeaderId),
          emEmployee
     AS (SELECT tch.Timecard_Header_Id,
                proj_emp.Project_Employee_Id,
                cl_emp.Employee_Id,
                cl_emp.Last_Name,
                cl_emp.First_Name,
                cl_emp.Ssn,
                cl_emp.Client_Employee_Alternate_Id,
                cl_emp.Client_Id,
                cl_emp.Eor_Employee_Id
         FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
             INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH (NOLOCK)
                 ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
             INNER JOIN CapsPay.Em_Employee cl_emp WITH (NOLOCK)
                 ON proj_emp.Employee_Id = cl_emp.Employee_Id
         WHERE tch.Is_Deleted = 0
               AND proj_emp.Is_Deleted = 0
               AND cl_emp.Is_Deleted = 0
               AND tch.Timecard_Header_Id = @P_timecardHeaderId),
          emOccupation
     AS (SELECT tch.Timecard_Header_Id,
                proj_emp.Project_Employee_Id,
                occ.Occupation_Id,
                COALESCE(tch.Pay_Rate, occ.Pay_Rate) AS payRate,
                COALESCE(tch.Rate_Units, occ.Rate_Units) AS rateUnit,
                COALESCE(tch.Hourly_Pay_Rate, occ.Hourly_Pay_Rate) AS hourlyPayRate,
                occ.Schedule_Occupation_Id
         FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
             INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH (NOLOCK)
                 ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
             INNER JOIN CapsPay.Em_Employee cl_emp WITH (NOLOCK)
                 ON proj_emp.Employee_Id = cl_emp.Employee_Id
             INNER JOIN CapsPay.Em_Occupation occ WITH (NOLOCK)
                 ON tch.Occupation_Id = occ.Occupation_Id
         WHERE tch.Is_Deleted = 0
               AND proj_emp.Is_Deleted = 0
               AND cl_emp.Is_Deleted = 0
               AND occ.Is_Deleted = 0
               AND tch.Timecard_Header_Id = @P_timecardHeaderId),
          scheduleOccupation
     AS (SELECT tch.Timecard_Header_Id AS timecardHeaderId,
                proj_emp.Project_Employee_Id,
                sched_occ.Schedule_Occupation_Id,
                sched_occ.Occ_Code AS occupationCode,
                sched_occ.[Description],
                sched_occ.Schedule_Id,
                sched_occ.Occ_Code,
                sched_occ.Description
         FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
             INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH (NOLOCK)
                 ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
             INNER JOIN CapsPay.Em_Employee cl_emp WITH (NOLOCK)
                 ON proj_emp.Employee_Id = cl_emp.Employee_Id
             INNER JOIN CapsPay.Em_Occupation occ WITH (NOLOCK)
                 ON tch.Occupation_Id = occ.Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK)
                 ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
         WHERE tch.Is_Deleted = 0
               AND proj_emp.Is_Deleted = 0
               AND cl_emp.Is_Deleted = 0
               AND occ.Is_Deleted = 0
               AND sched_occ.Is_Deleted = 0
               AND tch.Timecard_Header_Id = @P_timecardHeaderId),
          schedule
     AS (SELECT tch.Timecard_Header_Id AS timecardHeaderId,
                proj_emp.Project_Employee_Id,
                sched.Schedule_Id,
                sched.Union_Contract_Id
         FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
             INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH (NOLOCK)
                 ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
             INNER JOIN CapsPay.Em_Employee cl_emp WITH (NOLOCK)
                 ON proj_emp.Employee_Id = cl_emp.Employee_Id
             INNER JOIN CapsPay.Em_Occupation occ WITH (NOLOCK)
                 ON tch.Occupation_Id = occ.Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK)
                 ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule sched WITH (NOLOCK)
                 ON sched.Schedule_Id = sched_occ.Schedule_Id
         WHERE tch.Is_Deleted = 0
               AND proj_emp.Is_Deleted = 0
               AND cl_emp.Is_Deleted = 0
               AND occ.Is_Deleted = 0
               AND sched_occ.Is_Deleted = 0
               AND sched.Is_Deleted = 0
               AND tch.Timecard_Header_Id = @P_timecardHeaderId),
          hgContract
     AS (SELECT tch.Timecard_Header_Id AS timecardHeaderId,
                proj_emp.Project_Employee_Id,
                cont.Contract_Id,
                cont.Contract_Name
         FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
             INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH (NOLOCK)
                 ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
             INNER JOIN CapsPay.Em_Employee cl_emp WITH (NOLOCK)
                 ON proj_emp.Employee_Id = cl_emp.Employee_Id
             INNER JOIN CapsPay.Em_Occupation occ WITH (NOLOCK)
                 ON tch.Occupation_Id = occ.Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK)
                 ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule sched WITH (NOLOCK)
                 ON sched.Schedule_Id = sched_occ.Schedule_Id
             INNER JOIN CapsPay.Hg_Contract cont WITH (NOLOCK)
                 ON cont.Contract_Id = tch.Contract_Id
                    AND cont.Is_Active = 1
         WHERE tch.Is_Deleted = 0
               AND proj_emp.Is_Deleted = 0
               AND cl_emp.Is_Deleted = 0
               AND occ.Is_Deleted = 0
               AND sched_occ.Is_Deleted = 0
               AND sched.Is_Deleted = 0
               AND cont.Is_Deleted = 0
               AND tch.Timecard_Header_Id = @P_timecardHeaderId),
          unionLocal
     AS (SELECT un.Union_Id,
                un.Union_Local_Id
         FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
             INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH (NOLOCK)
                 ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
             INNER JOIN CapsPay.Em_Employee cl_emp WITH (NOLOCK)
                 ON proj_emp.Employee_Id = cl_emp.Employee_Id
             INNER JOIN CapsPay.Em_Occupation occ WITH (NOLOCK)
                 ON tch.Occupation_Id = occ.Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK)
                 ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule sched WITH (NOLOCK)
                 ON sched.Schedule_Id = sched_occ.Schedule_Id
             INNER JOIN CapsPay.Hg_Contract cont WITH (NOLOCK)
                 ON cont.Contract_Id = tch.Contract_Id
                    AND cont.Is_Active = 1
             INNER JOIN CapsPay.Ax_Union_Local un WITH (NOLOCK)
                 ON tch.Union_Local_Id = un.Union_Local_Id
         WHERE tch.Is_Deleted = 0
               AND proj_emp.Is_Deleted = 0
               AND cl_emp.Is_Deleted = 0
               AND occ.Is_Deleted = 0
               AND sched_occ.Is_Deleted = 0
               AND sched.Is_Deleted = 0
               AND cont.Is_Deleted = 0
               AND un.Is_Deleted = 0
               AND tch.Timecard_Header_Id = @P_timecardHeaderId),
          unionContract
     AS (SELECT un_cont.Union_Contract_Id
         FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
             INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH (NOLOCK)
                 ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
             INNER JOIN CapsPay.Em_Employee cl_emp WITH (NOLOCK)
                 ON proj_emp.Employee_Id = cl_emp.Employee_Id
             INNER JOIN CapsPay.Em_Occupation occ WITH (NOLOCK)
                 ON tch.Occupation_Id = occ.Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ WITH (NOLOCK)
                 ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
             INNER JOIN CapsPay.Hg_Schedule sched WITH (NOLOCK)
                 ON sched.Schedule_Id = sched_occ.Schedule_Id
             INNER JOIN CapsPay.Hg_Contract cont WITH (NOLOCK)
                 ON cont.Contract_Id = tch.Contract_Id
                    AND cont.Is_Active = 1
             INNER JOIN CapsPay.Ax_Union_Local un WITH (NOLOCK)
                 ON tch.Union_Local_Id = un.Union_Local_Id
             INNER JOIN CapsPay.Hg_Union_Contract un_cont WITH (NOLOCK)
                 ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
         WHERE tch.Is_Deleted = 0
               AND proj_emp.Is_Deleted = 0
               AND cl_emp.Is_Deleted = 0
               AND occ.Is_Deleted = 0
               AND sched_occ.Is_Deleted = 0
               AND sched.Is_Deleted = 0
               AND cont.Is_Deleted = 0
               AND un.Is_Deleted = 0
               AND tch.Timecard_Header_Id = @P_timecardHeaderId)


    SELECT tch.Timecard_Header_Id AS timecardHeaderId,
           tch.Timecard_Header_Overriden_From_Id AS timecardHeaderOverridenFromId,
           tch.Batch_Id AS batchId,
           proj.Project_Id AS projectId,
           tch.Project_Employee_Id AS projectEmployeeId,
           tch.Occupation_Id AS occupationId,
           tch.Timecard_Header_Adjusted_From_Id AS timecardHeaderAdjustedFromId,
           tcha.Timecard_Header_Id AS timecardHeaderAdjustmentId,
           tcha.Is_Negative_Adjustment AS isNegativeAdjustment,
           tcha.Is_Adjust_Billing AS isAdjustBilling,
           tcha.Is_Adjust_EOR AS isAdjustEOR,
           tcha.Is_Void_Check AS isVoidCheck,
           tcha.Is_Adjust_Orig_Geocode AS isAdjustOrigGeocode,
           tcha.Is_Adjust_Pending_EOR_Tax AS isAdjustPendingEORTax,
           tch.Resident_Geocode AS residentGeoCode,
           tch.Work_Period_D AS workPeriodD,
           tch.Work_Period_W AS workPeriodW,
           tch.Work_Period_Bw AS workPeriodBw,
           tch.Work_Period_Sm AS workPeriodSm,
           tch.Work_Period_M AS workPeriodM,
           tch.Work_Period_Q AS workPeriodQ,
           tch.Work_Period_Sa AS workPeriodSa,
           tch.Work_Period_A AS workPeriodA,
           tch.Check_Memo AS checkMemo,
           IIF(emp_type.Employee_Type_Id = 2, 1, 0) AS isCorp,
           emp_type.Employee_Type_Id AS employeeTypeId,
           tch.Is_Flagged AS isFlagged,
           cl.Eor_Id AS eorId,
           proj_emp.Project_Id AS projectId,
           proj.Proj_Name AS projectName,
           sched_occ.Schedule_Occupation_Id AS contractUnionScheduleOccupationId,
           sched_occ.Occ_Code AS occupationCode,
           sched_occ.[Description] AS occupationDescription,
           sched.Schedule_Id AS contractUnionScheduleId,
           un_cont.Union_Contract_Id AS contractUnionId,
           cont.Contract_Id AS contractId,
           cont.[Contract_Name] AS contractName,
           proj_emp.Hire_Location_Id AS hireLocationId,
           proj_emp.Wcomp_Type_Code AS wcompTypeCode,
           cl_emp.Employee_Id AS clientEmployeeId,
           cl_emp.Client_Id AS clientId,
           cl_emp.Last_Name AS lastName,
           cl_emp.First_Name AS firstName,
           cl_emp.Ssn AS ssn,
           occ.payRate,
           occ.rateUnit,
           occ.hourlyPayRate,
           COALESCE(tch.Location_Id, pb.Location_Id) AS locationId,
           COALESCE(tch.Project_Location_Id, pb.Project_Location_Id) AS projectLocationId,
           un.Union_Id AS unionId,
           tch.Timecard_Type_Id AS timecardTypeId,
           tch.Prev_Timecard_Type_Id AS prevTypeCardTypeId,
           COALESCE(tch.Start_Of_Week, pb.Work_Start_Date) AS workStartWeek,
           pb.Batch_Status AS batchStatus,
           pb.Batch_Type AS batchType,
           COALESCE(pb.Due_Date, FORMAT(GETDATE(), 'yyyy-MM-dd')) AS dueDate,
           COALESCE(COALESCE(tch.Client_Prod_Job_Num_Id, pb.Client_Prod_Job_Num_Id), 0) AS clientProductionJobNumberId,
           COALESCE(tk_set_proj.Tk1_Name, tk_set.Tk1_Name) AS tk1Name,
           COALESCE(tk_set_proj.Is_Tk1_Allow, tk_set.Is_Tk1_Allow) AS tk1Allow,
           COALESCE(tk_set_proj.Is_Tk1_Req, tk_set.Is_Tk1_Req) AS tk1Req,
           COALESCE(tk_set_proj.Tk2_Name, tk_set.Tk2_Name) AS tk2Name,
           COALESCE(tk_set_proj.Is_Tk2_Allow, tk_set.Is_Tk2_Allow) AS tk2Allow,
           COALESCE(tk_set_proj.Is_Tk2_Req, tk_set.Is_Tk2_Req) AS tk2Req,
           COALESCE(tk_set_proj.Tk3_Name, tk_set.Tk3_Name) AS tk3Name,
           COALESCE(tk_set_proj.Is_Tk3_Allow, tk_set.Is_Tk3_Allow) AS tk3Allow,
           COALESCE(tk_set_proj.Is_Tk3_Req, tk_set.Is_Tk3_Req) AS tk3Req,
           COALESCE(tk_set_proj.Tk4_Name, tk_set.Tk4_Name) AS tk4Name,
           COALESCE(tk_set_proj.Is_Tk4_Allow, tk_set.Is_Tk4_Allow) AS tk4Allow,
           COALESCE(tk_set_proj.Is_Tk4_Req, tk_set.Is_Tk4_Req) AS tk4Req,
           COALESCE(tk_set_proj.Tk5_Name, tk_set.Tk5_Name) AS tk5Name,
           COALESCE(tk_set_proj.Is_Tk5_Allow, tk_set.Is_Tk5_Allow) AS tk5Allow,
           COALESCE(tk_set_proj.Is_Tk5_Req, tk_set.Is_Tk5_Req) AS tk5Req,
           COALESCE(tk_set_proj.Tk6_Name, tk_set.Tk6_Name) AS tk6Name,
           COALESCE(tk_set_proj.Is_Tk6_Allow, tk_set.Is_Tk6_Allow) AS tk6Allow,
           COALESCE(tk_set_proj.Is_Tk6_Req, tk_set.Is_Tk6_Req) AS tk6Req,
           COALESCE(tk_set_proj.Tk7_Name, tk_set.Tk7_Name) AS tk7Name,
           COALESCE(tk_set_proj.Is_Tk7_Allow, tk_set.Is_Tk7_Allow) AS tk7Allow,
           COALESCE(tk_set_proj.Is_Tk7_Req, tk_set.Is_Tk7_Req) AS tk7Req,
           COALESCE(tk_set_proj.Tk8_Name, tk_set.Tk8_Name) AS tk8Name,
           COALESCE(tk_set_proj.Is_Tk8_Allow, tk_set.Is_Tk8_Allow) AS tk8Allow,
           COALESCE(tk_set_proj.Is_Tk8_Req, tk_set.Is_Tk8_Req) AS tk8Req,
           COALESCE(tk_set_proj.Tk9_Name, tk_set.Tk9_Name) AS tk9Name,
           COALESCE(tk_set_proj.Is_Tk9_Allow, tk_set.Is_Tk9_Allow) AS tk9Allow,
           COALESCE(tk_set_proj.Is_Tk9_Req, tk_set.Is_Tk9_Req) AS tk9Req,
           COALESCE(tk_set_proj.Tk10_Name, tk_set.Tk10_Name) AS tk10Name,
           COALESCE(tk_set_proj.Is_Tk10_Allow, tk_set.Is_Tk10_Allow) AS tk10Allow,
           COALESCE(tk_set_proj.Is_Tk10_Req, tk_set.Is_Tk10_Req) AS tk10Req,
           emp_m.Home_Division AS homeDivision,
           emp_m.Home_Department AS homeDepartment,
           tch.Updated_On AS updateDatetime,
           tch.Update_Count AS updateCount,
           tch.Updated_By AS updateUser,
           tch.Created_On AS createdOn,
           cusr.User_Id AS createdId,
           CONCAT(
                     COALESCE(addr.Addr_Line_1, ''),
                     ' ',
                     COALESCE(addr.Addr_Line_2, ''),
                     ' ',
                     COALESCE(addr.City, ''),
                     ' ',
                     COALESCE(addr.State, ''),
                     ' ',
                     COALESCE(addr.Zip, '')
                 ) fullAddress,
           emp_type.Employee_Type AS employeeTypeName,
           eor_loc.Corp_Name AS corporationName,
           tch.Is_Cfwt_Exempt isCfwtExempt,
           pb.Is_Cfwt_Exempt isCfwtExemptForBatch,
           tch.Is_Sick_Time_Accrual AS isSickTimeAccrual,
           proj.Is_Sick_Time_Accrual AS isSickTimeAccrualForBatch,
           sys.User_Id AS userId,
           tch.Eor_Employee_Id AS eorEmployeeId,
           pb.Due_Date AS dueDate,
           tch.Union_Local_Id AS unionLocalId,
           tch.Total_Gross AS totalGross,
           tch.Guarantee_Hours AS guaranteeHours,
           tch.Guarantee_Days AS guaranteeDays,
           tch.Pay_Freq AS payFrequency,
           COALESCE(ag.Agent_Name, empag.Agent_Name, '') AS agentName,
           IIF(ag.Agent_Id IS NOT NULL,
               CONCAT(
                         COALESCE(ag.Addr_Line_1, ''),
                         ' ',
                         COALESCE(ag.Addr_Line_2, ''),
                         ' ',
                         COALESCE(ag.City, ''),
                         ' ',
                         COALESCE(ag.[State], ''),
                         ' ',
                         COALESCE(ag.Zip, '')
                     ),
               CONCAT(
                         COALESCE(empag.Addr_Line_1, ''),
                         ' ',
                         COALESCE(empag.Addr_Line_2, ''),
                         ' ',
                         COALESCE(empag.City, ''),
                         ' ',
                         COALESCE(empag.[State], ''),
                         ' ',
                         COALESCE(empag.Zip, '')
                     )) AS agentAddress,
           tch.Rounded_Gross AS roundedGross,
           tch.Paid_Gross AS paidGross,
           tch.Source AS source,
           tch.Is_Batch_Default AS isBatchDefault,
           ISNULL(tch.Estimated_Gross, 0.00) AS estimatedGross,
           ISNULL(cl_emp.Client_Employee_Alternate_Id, eo_emp_cl.Client_Employee_Alternate_Id) AS clientEmployeeAlternateID,
           imprtFle.File_Reference_Id AS importFileReference
    FROM CapsPay.Tc_Timecard_Header tch WITH (NOLOCK)
        LEFT JOIN projectemployee proj_emp WITH (NOLOCK)
            ON proj_emp.Project_Employee_Id = tch.Project_Employee_Id
        LEFT JOIN ememployee cl_emp WITH (NOLOCK)
            ON proj_emp.Employee_Id = cl_emp.Employee_Id
        LEFT JOIN emoccupation occ WITH (NOLOCK)
            ON tch.Occupation_Id = occ.Occupation_Id
        LEFT JOIN scheduleoccupation sched_occ WITH (NOLOCK)
            ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
        LEFT JOIN schedule sched WITH (NOLOCK)
            ON sched.Schedule_Id = sched_occ.Schedule_Id
        LEFT JOIN hgcontract cont WITH (NOLOCK)
            ON cont.Contract_Id = tch.Contract_Id
        LEFT JOIN unionlocal un WITH (NOLOCK)
            ON tch.Union_Local_Id = un.Union_Local_Id
        LEFT JOIN unioncontract un_cont WITH (NOLOCK)
            ON un_cont.Union_Contract_Id = sched.Union_Contract_Id
        INNER JOIN CapsPay.Pa_Batch pb WITH (NOLOCK)
            ON pb.Batch_Id = tch.Batch_Id
        INNER JOIN CapsPay.Cl_Client cl WITH (NOLOCK)
            ON cl.Client_Id = cl_emp.Client_Id
        LEFT OUTER JOIN CapsPay.Su_Tracking_Key_Set tk_set WITH (NOLOCK)
            ON tk_set.Tracking_Key_Set_Id = cl.Tracking_Key_Set_Id
        INNER JOIN CapsPay.Cl_Project proj WITH (NOLOCK)
            ON proj_emp.Project_Id = proj.Project_Id
        LEFT OUTER JOIN CapsPay.Su_Tracking_Key_Set tk_set_proj WITH (NOLOCK)
            ON proj.Tracking_Key_Set_Id = tk_set_proj.Tracking_Key_Set_Id
        LEFT OUTER JOIN CapsPay.Eo_Eor_Employee emp WITH (NOLOCK)
            ON cl_emp.Eor_Employee_Id = emp.Eor_Employee_Id
        LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Master emp_m WITH (NOLOCK)
            ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
        LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Address addr WITH (NOLOCK)
            ON emp.Eor_Employee_Id = addr.Eor_Employee_Id
               AND addr.Addr_Type = 'P'
               AND addr.Is_Deleted = 0
               AND addr.Is_Latest = 1
               AND addr.Effective_Date =
               (
                   SELECT MAX(Effective_Date)
                   FROM CapsPay.Eo_Eor_Employee_Address addr2 WITH (NOLOCK)
                   WHERE addr2.Eor_Employee_Id = emp.Eor_Employee_Id
                         AND addr2.Addr_Type = 'P'
                         AND addr2.Is_Deleted = 0
                         AND addr2.Is_Latest = 1
               )
        LEFT OUTER JOIN CapsPay.Aa_Employee_Type emp_type WITH (NOLOCK)
            ON emp_type.Employee_Type_Id = emp.Employee_Type_Id
        LEFT OUTER JOIN CapsPay.Sys_Security_User sys WITH (NOLOCK)
            ON sys.Security_User_Id = tch.Updated_By
        LEFT OUTER JOIN CapsPay.Sys_Security_User cusr WITH (NOLOCK)
            ON cusr.Security_User_Id = tch.Created_By
        LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eor_loc WITH (NOLOCK)
            ON eor_loc.Eor_Loan_Out_Corp_Id = emp.Eor_Loan_Out_Corp_Id
        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha
            ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcha.Is_Deleted = 0
        LEFT JOIN CapsPay.Ax_Agent ag
            ON ag.Agent_Id = proj_emp.Agent_Id
               AND ag.Is_Deleted = 0
               AND ag.Is_Active = 1
               AND ISNULL(proj_emp.Is_Pay_To_Agent, 0) = 1
        LEFT JOIN CapsPay.Ax_Agent empag
            ON empag.Agent_Id = emp.Agent_Id
               AND empag.Is_Deleted = 0
               AND empag.Is_Active = 1
               AND ISNULL(emp.Is_Pay_To_Agent, 0) = 1
        LEFT OUTER JOIN CapsPay.Eo_Eor_Employee_Client eo_emp_cl
            ON eo_emp_cl.Eor_Employee_Id = emp.Eor_Employee_Id
               AND eo_emp_cl.Client_Id = cl_emp.Client_Id
               AND eo_emp_cl.Is_Deleted = 0
        LEFT JOIN importFileReference imprtFle
            ON imprtFle.Batch_Id = tch.Batch_Id
    WHERE tch.Is_Deleted = 0
       
          AND tch.Timecard_Header_Id = @P_timecardHeaderId;

END;
GO