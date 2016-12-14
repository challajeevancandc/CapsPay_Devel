SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		Patil
-- Create date: 08/06/2016
-- Description:	Update new proejct employee to the TCH, TCD AND TCH
-- =============================================
CREATE PROCEDURE [CapsPay].[usp_match_eor_employee]	
	@P_Batch_Id BIGINT,
	@P_Old_Project_Employee_Id INT,
	@P_Old_Client_Employee_Id INT,
     @P_New_Project_Employee_Id INT,	
	@P_User_Id      INT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	SET NOCOUNT ON;
     SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @V_Project_Employee_Count INT = 0;
	DECLARE @V_Cient_Employee_Count INT = 0;
    
    IF OBJECT_ID('tempdb..#zz_tch') IS NOT NULL
	   DROP TABLE #zz_tch

    IF OBJECT_ID('tempdb..#zz_tcd') IS NOT NULL
	   DROP TABLE #zz_tcd

    IF OBJECT_ID('tempdb..#zz_tcg') IS NOT NULL
	   DROP TABLE #zz_tcg

    -- TCG details
    SELECT tcg.Timecard_Gross_Id, tcg.Project_Employee_Id, tcg.Occupation_Id, tcg.Schedule_Occupation_Id
    INTO #zz_tcg
    FROM CapsPay.Tc_Timecard_Gross tcg
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
    WHERE tcg.Is_Deleted = 0
    AND tch.Is_Deleted = 0
    AND tch.Batch_Id = @P_Batch_Id
    AND tch.Project_Employee_Id = @P_Old_Project_Employee_Id;

    -- TCD details
    SELECT tcd.Timecard_Day_Id, tcd.Occupation_Id, eo.Schedule_Occupation_Id
    INTO #zz_tcd
    FROM CapsPay.Tc_Timecard_Day tcd
    INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
    INNER JOIN CapsPay.Em_Occupation eo ON eo.Occupation_Id = tcd.Occupation_Id
    WHERE tcd.Is_Deleted = 0
    AND tch.Is_Deleted = 0
    AND eo.Is_Deleted = 0
    AND tch.Batch_Id = @P_Batch_Id
    AND tch.Project_Employee_Id = @P_Old_Project_Employee_Id;

    -- TCH details
    SELECT tch.Timecard_Header_Id, tch.Project_Employee_Id, tch.Occupation_Id, eo.Schedule_Occupation_Id, tch.Eor_Employee_Id
    INTO #zz_tch
    FROM CapsPay.Tc_Timecard_Header tch 
    INNER JOIN CapsPay.Em_Occupation eo ON eo.Occupation_Id = tch.Occupation_Id
    WHERE tch.Is_Deleted = 0
    AND eo.Is_Deleted = 0
    AND tch.Batch_Id = @P_Batch_Id
    AND tch.Project_Employee_Id = @P_Old_Project_Employee_Id;

    -- Create temporary indexes

    CREATE INDEX #tmp_tcg ON #zz_tcg(Timecard_Gross_Id)

    CREATE INDEX #tmp_tcd ON #zz_tcd(Timecard_Day_Id)

    CREATE INDEX #tmp_tch ON #zz_tch(Timecard_Header_Id)

    -- New project employee details
    SELECT 
    epe.Project_Employee_Id, eo.Occupation_Id, eo.Schedule_Occupation_Id, em.Eor_Employee_Id
    INTO #new_proj_employee_details
    FROM CapsPay.Em_Project_Employee epe
    INNER JOIN CapsPay.Em_Employee em ON em.Employee_Id = epe.Employee_Id
    INNER JOIN CapsPay.Em_Occupation eo ON eo.Project_Employee_Id = epe.Project_Employee_Id
    WHERE epe.Is_Deleted = 0 AND em.Is_Deleted = 0
    AND eo.Is_Deleted = 0
    AND epe.Project_Employee_Id = @P_New_Project_Employee_Id;

    -- TCH update 
    UPDATE #zz_tch
    SET Project_Employee_Id = t2.Project_Employee_Id,
	   Occupation_Id = t2.Occupation_Id,
	   Eor_Employee_Id = t2.Eor_Employee_Id
    FROM #zz_tch t1 
    INNER JOIN #new_proj_employee_details t2 ON t2.Schedule_Occupation_Id = t1.Schedule_Occupation_Id

    UPDATE CapsPay.Tc_Timecard_Header
    SET Project_Employee_Id = t2.Project_Employee_Id,
	   Occupation_Id = t2.Occupation_Id,
	   Eor_Employee_Id = t2.Eor_Employee_Id 
    FROM CapsPay.Tc_Timecard_Header tch
    INNER JOIN #zz_tch t2 ON t2.Timecard_Header_Id = tch.Timecard_Header_Id

    -- TCD update
    UPDATE #zz_tcd
    SET Occupation_Id = t2.Occupation_Id
    FROM #zz_tcd t1 
    INNER JOIN #new_proj_employee_details t2 ON t2.Schedule_Occupation_Id = t1.Schedule_Occupation_Id

    UPDATE CapsPay.Tc_Timecard_Day
    SET Occupation_Id = t2.Occupation_Id	   
    FROM CapsPay.Tc_Timecard_Day tcd
    INNER JOIN #zz_tcd t2 ON t2.Timecard_Day_Id = tcd.Timecard_Day_Id


    -- TCG update
    UPDATE #zz_tcg
    SET Project_Employee_Id = t2.Project_Employee_Id,
	   Occupation_Id = t2.Occupation_Id,
	   Schedule_Occupation_Id = t2.Schedule_Occupation_Id
    FROM #zz_tcg t1 
    INNER JOIN #new_proj_employee_details t2 ON t2.Schedule_Occupation_Id = t1.Schedule_Occupation_Id

    UPDATE CapsPay.Tc_Timecard_Gross
    SET Project_Employee_Id = t2.Project_Employee_Id,
	   Occupation_Id = t2.Occupation_Id,
	   Schedule_Occupation_Id = t2.Schedule_Occupation_Id   
    FROM CapsPay.Tc_Timecard_Gross tcg
    INNER JOIN #zz_tcg t2 ON t2.Timecard_Gross_Id = tcg.Timecard_Gross_Id

    -- Ticket #1995 
    -- Delete old client employee/project employee/Occupation
    -- AS match functionality keeping old records as duplicates

    UPDATE  CapsPay.Em_Occupation
    SET     Is_Deleted = 1
    FROM    CapsPay.Em_Occupation occ
            INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Project_Employee_Id = occ.Project_Employee_Id
                                                          --AND epe.Is_Deleted = 0
            INNER JOIN CapsPay.Em_Employee emp ON emp.Employee_Id = epe.Employee_Id
                                                 -- AND emp.Is_Deleted = 0
    WHERE   epe.Project_Employee_Id = @P_Old_Project_Employee_Id
            AND occ.Is_Deleted = 0
            AND emp.Eor_Employee_Id IS NULL;   

    UPDATE  CapsPay.Em_Project_Employee
    SET     Is_Deleted = 1
    FROM    CapsPay.Em_Project_Employee epe
            INNER JOIN CapsPay.Em_Employee emp ON emp.Employee_Id = epe.Employee_Id
                                                  --AND emp.Is_Deleted = 0
    WHERE   epe.Project_Employee_Id = @P_Old_Project_Employee_Id
            AND epe.Is_Deleted = 0
            AND emp.Eor_Employee_Id IS NULL;  

    UPDATE  CapsPay.Em_Employee
    SET     Is_Deleted = 1
    WHERE   Employee_Id = @P_Old_Client_Employee_Id
            AND Eor_Employee_Id IS NULL;

END


GO