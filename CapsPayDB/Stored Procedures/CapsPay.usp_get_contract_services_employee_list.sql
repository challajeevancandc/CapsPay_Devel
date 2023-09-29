SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO
CREATE PROCEDURE [CapsPay].[usp_get_contract_services_employee_list]
    @P_SSN_From VARCHAR(50),
    @P_SSN_To VARCHAR(50),
    @P_Work_Date_From VARCHAR(50),
    @P_Work_Date_To VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    SELECT DISTINCT
           un.Union_Id AS unionId,
           sched_occ.Description AS description,
           NULL AS classification,
           sched_occ.Occ_Code AS occCode,
           proj.Proj_Name AS projectName,
           cl.Client_Name AS clientName,
           unContBenefit.Production_Code AS productionType,
           signtry.Signatory_Id AS Issignatory,
           loc.Loc_Name AS worklocation,
           hire_loc.Hire_Location_Name AS hireLocation,
           tcg.Actual_Work_Hours AS actualWorkHours
    FROM CapsPay.Tc_Timecard_Header tch (NOLOCK)
        INNER JOIN CapsPay.vw_Consol_Gross tcg (NOLOCK)
            ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
               AND tcg.Is_Deleted = 0
        INNER JOIN CapsPay.Pa_Batch pb (NOLOCK)
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project proj (NOLOCK)
            ON proj.Project_Id = pb.Project_Id
               AND proj.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Project cp
            ON pb.Project_Id = cp.Project_Id
               AND cp.Is_Deleted = 0
        INNER JOIN CapsPay.Cl_Client cl (NOLOCK)
            ON cl.Client_Id = proj.Client_Id
        INNER JOIN CapsPay.Em_Occupation occ (NOLOCK)
            ON occ.Occupation_Id = tcg.Occupation_Id
               AND occ.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ (NOLOCK)
            ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
               AND sched_occ.Is_Deleted = 0
        INNER JOIN CapsPay.Hg_Schedule sched (NOLOCK)
            ON sched.Schedule_Id = sched_occ.Schedule_Id
               AND sched.Is_Deleted = 0
        LEFT JOIN CapsPay.Hg_Union_Contract_Benefit_Group unContBenefit
            ON unContBenefit.Union_Contract_Id = sched.Union_Contract_Id
        LEFT JOIN CapsPay.Cl_Project_Location proj_loc (NOLOCK)
            ON proj_loc.Project_Location_Id = tch.Project_Location_Id
               AND proj_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Location loc (NOLOCK)
            ON loc.Location_Id = proj_loc.Location_Id
               AND loc.Is_Deleted = 0
        INNER JOIN CapsPay.Su_Hire_Location hire_loc
            ON hire_loc.Hire_Location_Id = proj.Hire_Location_Id
               AND hire_loc.Is_Deleted = 0
        INNER JOIN CapsPay.Ax_Union_Local un (NOLOCK)
            ON un.Union_Local_Id = tcg.Union_Local_Id
               AND un.Is_Deleted = 0
        INNER JOIN CapsPay.Ps_Pay_Sheet ps (NOLOCK)
            ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
               AND ps.Is_Deleted = 0
        LEFT JOIN CapsPay.Aa_Signatory signtry
            ON signtry.Signatory_Number = cp.Signatory_Number
               AND signtry.Eor_Id = cl.Eor_Id
               AND signtry.Is_Deleted = 0
    WHERE tch.Is_Deleted = 0
          AND
          (
              @P_Work_Date_From IS NULL
              OR tcg.Work_Start_Date
          BETWEEN @P_Work_Date_From AND @P_Work_Date_To
          )
          AND
          (
              @P_SSN_From IS NULL
              OR (ps.Ssn
          BETWEEN @P_SSN_From AND @P_SSN_To
                 )
          );
END;

GO

