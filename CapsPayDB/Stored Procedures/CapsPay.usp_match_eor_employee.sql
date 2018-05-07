CREATE PROCEDURE [CapsPay].[usp_match_eor_employee]
    @P_Batch_Id BIGINT,
    @P_Old_Project_Employee_Id INT,
    @P_Old_Client_Employee_Id INT,
    @P_New_Project_Employee_Id INT,
	@P_Timecard_Header_Id BIGINT,
    @P_User_Id INT
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @V_Project_Employee_Count INT = 0;
        DECLARE @V_Cient_Employee_Count INT = 0;
        DECLARE @V_Cient_Employee_Id INT = 0;
        DECLARE @V_Eor_Employee_Id INT = 0;
    
        IF OBJECT_ID('tempdb..#tmp_tch') IS NOT NULL
            DROP TABLE #tmp_tch;

        IF OBJECT_ID('tempdb..#tmp_tcd') IS NOT NULL
            DROP TABLE #tmp_tcd;

        IF OBJECT_ID('tempdb..#tmp_tcg') IS NOT NULL
            DROP TABLE #tmp_tcg;

	   
        IF OBJECT_ID('tempdb..#tmp_tch_old') IS NOT NULL
            DROP TABLE #tmp_tch_old;

	   
        IF OBJECT_ID('tempdb..#tmp_new_proj_employee_details') IS NOT NULL
            DROP TABLE #tmp_new_proj_employee_details;

    -- reading old TCG details
        SELECT  tcg.Timecard_Gross_Id,
                tcg.Project_Employee_Id,
                tcg.Occupation_Id,
                tcg.Schedule_Occupation_Id
        INTO    #tmp_tcg
        FROM    CapsPay.Tc_Timecard_Gross tcg
                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
				LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tchadj ON tchadj.Timecard_Header_Id = tch.Timecard_Header_Id 
				AND tchadj.Is_Deleted=0 AND tchadj.Is_Negative_Adjustment=0
        WHERE   tcg.Is_Deleted = 0
                AND tch.Is_Deleted = 0
                AND tch.Batch_Id = @P_Batch_Id
                AND tch.Project_Employee_Id = @P_Old_Project_Employee_Id;

    -- reading old TCD details
        SELECT  tcd.Timecard_Day_Id,
                tcd.Occupation_Id,
                eo.Schedule_Occupation_Id
        INTO    #tmp_tcd
        FROM    CapsPay.Tc_Timecard_Day tcd
                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcd.Timecard_Header_Id
				LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tchadj ON tchadj.Timecard_Header_Id = tch.Timecard_Header_Id 
				AND tchadj.Is_Deleted=0 AND tchadj.Is_Negative_Adjustment=0
                INNER JOIN CapsPay.Em_Occupation eo ON eo.Occupation_Id = tcd.Occupation_Id
        WHERE   tcd.Is_Deleted = 0
                AND tch.Is_Deleted = 0
                AND eo.Is_Deleted = 0
                AND tch.Batch_Id = @P_Batch_Id
                AND tch.Project_Employee_Id = @P_Old_Project_Employee_Id;

    -- reading old TCH details
        SELECT  tch.Timecard_Header_Id,
                tch.Project_Employee_Id,
                tch.Occupation_Id,
                eo.Schedule_Occupation_Id,
                tch.Eor_Employee_Id
        INTO    #tmp_tch
        FROM    CapsPay.Tc_Timecard_Header tch
		        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tchAdj ON tchAdj.Timecard_Header_Id = tch.Timecard_Header_Id 
				                                                          AND tchadj.Is_Negative_Adjustment=0 AND tchadj.Is_Deleted=0 
                INNER JOIN CapsPay.Em_Occupation eo ON eo.Occupation_Id = tch.Occupation_Id
        WHERE   tch.Is_Deleted = 0
                AND eo.Is_Deleted = 0
                AND tch.Batch_Id = @P_Batch_Id
                AND tch.Project_Employee_Id = @P_Old_Project_Employee_Id;

    -- Create temporary indexes

        CREATE INDEX #tmp_tcg ON #tmp_tcg(Timecard_Gross_Id);

        CREATE INDEX #tmp_tcd ON #tmp_tcd(Timecard_Day_Id);

        CREATE INDEX #tmp_tch ON #tmp_tch(Timecard_Header_Id);

    -- New project employee details
        SELECT  epe.Project_Employee_Id,
                eo.Occupation_Id,
                eo.Schedule_Occupation_Id,
                em.Eor_Employee_Id
        INTO    #tmp_new_proj_employee_details
        FROM    CapsPay.Em_Project_Employee epe
                INNER JOIN CapsPay.Em_Employee em ON em.Employee_Id = epe.Employee_Id
                INNER JOIN CapsPay.Em_Occupation eo ON eo.Project_Employee_Id = epe.Project_Employee_Id
        WHERE   epe.Is_Deleted = 0
                AND em.Is_Deleted = 0
                AND eo.Is_Deleted = 0
                AND epe.Project_Employee_Id = @P_New_Project_Employee_Id;

    -- TCH update 
        UPDATE  #tmp_tch
        SET     Project_Employee_Id = t2.Project_Employee_Id,
                Occupation_Id = t2.Occupation_Id,
                Eor_Employee_Id = t2.Eor_Employee_Id
        FROM    #tmp_tch t1
                INNER JOIN #tmp_new_proj_employee_details t2 ON t2.Schedule_Occupation_Id = t1.Schedule_Occupation_Id;

        UPDATE  CapsPay.Tc_Timecard_Header
        SET     Project_Employee_Id = t2.Project_Employee_Id,
                Occupation_Id = t2.Occupation_Id,
                Eor_Employee_Id = t2.Eor_Employee_Id
        FROM    CapsPay.Tc_Timecard_Header tch
                INNER JOIN #tmp_tch t2 ON t2.Timecard_Header_Id = tch.Timecard_Header_Id
				LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcadj ON tcadj.Timecard_Header_Id = tch.Timecard_Header_Id 
				AND tcadj.Is_Deleted=0 AND tcadj.Is_Negative_Adjustment=0

    -- TCD update
        UPDATE  #tmp_tcd
        SET     Occupation_Id = t2.Occupation_Id
        FROM    #tmp_tcd t1
                INNER JOIN #tmp_new_proj_employee_details t2 ON t2.Schedule_Occupation_Id = t1.Schedule_Occupation_Id;

        UPDATE  CapsPay.Tc_Timecard_Day
        SET     Occupation_Id = t2.Occupation_Id
        FROM    CapsPay.Tc_Timecard_Day tcd
                INNER JOIN #tmp_tcd t2 ON t2.Timecard_Day_Id = tcd.Timecard_Day_Id;


    -- TCG update
        UPDATE  #tmp_tcg
        SET     Project_Employee_Id = t2.Project_Employee_Id,
                Occupation_Id = t2.Occupation_Id,
                Schedule_Occupation_Id = t2.Schedule_Occupation_Id
        FROM    #tmp_tcg t1
                INNER JOIN #tmp_new_proj_employee_details t2 ON t2.Schedule_Occupation_Id = t1.Schedule_Occupation_Id;

        UPDATE  CapsPay.Tc_Timecard_Gross
        SET     Project_Employee_Id = t2.Project_Employee_Id,
                Occupation_Id = t2.Occupation_Id,
                Schedule_Occupation_Id = t2.Schedule_Occupation_Id
        FROM    CapsPay.Tc_Timecard_Gross tcg
                INNER JOIN #tmp_tcg t2 ON t2.Timecard_Gross_Id = tcg.Timecard_Gross_Id;

    -- Read old TCs with old Client Emp
        SELECT    DISTINCT
                tch.Timecard_Header_Id,
                proj_emp.Project_Employee_Id
        INTO    #tmp_tch_old
        FROM    CapsPay.Em_Employee emp WITH ( NOLOCK )
                INNER JOIN CapsPay.Em_Project_Employee proj_emp WITH ( NOLOCK ) ON proj_emp.Employee_Id = emp.Employee_Id
                                                              AND proj_emp.Is_Deleted = 0
                INNER JOIN CapsPay.Tc_Timecard_Header tch WITH ( NOLOCK ) ON tch.Project_Employee_Id = proj_emp.Project_Employee_Id
                                                              AND tch.Is_Deleted = 0 
				LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tchadj ON tchadj.Timecard_Header_Id = tch.Timecard_Header_Id
				                                              AND tchadj.Is_Deleted=0 AND tchadj.Is_Negative_Adjustment=0
        WHERE   emp.Employee_Id = @P_Old_Client_Employee_Id
				AND tch.Batch_Id = @P_Batch_Id
				AND tch.Timecard_Header_Id = @P_Timecard_Header_Id
                AND emp.Is_Deleted = 0;

     -- update other Timecards with old Client Emp

        IF OBJECT_ID('tempdb..#tmp_tch_old') IS NOT NULL
            SET @V_Eor_Employee_Id = ( SELECT DISTINCT
                                                Eor_Employee_Id
                                       FROM     #tmp_new_proj_employee_details WITH ( NOLOCK )
                                       WHERE    Project_Employee_Id = @P_New_Project_Employee_Id
                                     );

        UPDATE  CapsPay.Tc_Timecard_Header
        SET     Eor_Employee_Id = @V_Eor_Employee_Id
		        --Project_Employee_Id = @P_New_Project_Employee_Id
        FROM    CapsPay.Tc_Timecard_Header tch
		        LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcj ON tcj.Timecard_Header_Id = tch.Timecard_Header_Id
				                                                    AND tcj.Is_Negative_Adjustment=0 AND tcj.Is_Deleted=0
                INNER JOIN #tmp_tch_old tto ON tto.Timecard_Header_Id = tch.Timecard_Header_Id
                                               AND tch.Is_Deleted = 0 AND tch.Batch_Id=@P_Batch_Id; 

    -- update other project employee with old Client Emp

        IF OBJECT_ID('tempdb..#tmp_tch_old') IS NOT NULL
            SET @V_Cient_Employee_Id = ( SELECT DISTINCT
                                                Employee_Id
                                         FROM   CapsPay.Em_Project_Employee
                                                WITH ( NOLOCK )
                                         WHERE  Is_Deleted = 0
                                                AND Project_Employee_Id = @P_New_Project_Employee_Id
                                       );

		UPDATE  CapsPay.Em_Project_Employee
        SET     Employee_Id = @V_Cient_Employee_Id
        FROM    CapsPay.Em_Project_Employee prj_emp
                INNER JOIN #tmp_tch_old tto ON prj_emp.Project_Employee_Id = tto.Project_Employee_Id 
        WHERE   prj_emp.Is_Deleted = 0;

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

    END;


GO