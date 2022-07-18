SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[rp_sick_time_accrual_data_hollywood]
    @P_Client_Sick_Time_Pool_Ids VARCHAR(MAX) ,
    @P_Client_Ids VARCHAR(MAX) ,-- Customer or Client Number
    @P_Invoice_Date_From DATE ,-- invoice date
    @P_Invoice_Date_To DATE ,-- invoice date    
    @P_Ssn_From VARCHAR(50) ,-- SSN
    @P_Ssn_To VARCHAR(50) ,-- SSN,
    @P_Show_SSN BIT ,
    @P_Eor_Id SMALLINT-- peor
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      /*EXECUTE CapsPay.rp_sick_time_accrual_data 
        @P_Client_Ids = '10699', -- varchar(max)
        @P_Invoicedate_From = NULL, -- date
        @P_Invoicedate_To = NULL, -- date
        @P_Ssn_From = '606347599', -- varchar(50)
        @P_Ssn_To = '606347599', -- varchar(50)
        @P_Eor_Id = 1 -- bigint
      */
        IF OBJECT_ID('tempdb..#tmp_employee_sick_time_data') IS NOT NULL
            DROP TABLE #tmp_employee_sick_time_data;

        IF OBJECT_ID('tempdb..#tmp_bal_cap') IS NOT NULL
            DROP TABLE #tmp_bal_cap;

        IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
            DROP TABLE #tmp_client_id;

        IF OBJECT_ID('tempdb..#tmp_client_sick_time_pool_id') IS NOT NULL
            DROP TABLE #tmp_client_sick_time_pool_id;

        DECLARE @Sql NVARCHAR(MAX);

        IF @P_Invoice_Date_From IS NULL
            SET @P_Invoice_Date_From = '2014-01-01';

        IF @P_Invoice_Date_To IS NULL
            SET @P_Invoice_Date_To = FORMAT(GETDATE(), 'yyyy-MM-dd');

        CREATE TABLE #tmp_client_id ( client_id INT );

        SET @Sql = 'INSERT INTO #tmp_client_id Select '
            + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;
		
        CREATE TABLE #tmp_client_sick_time_pool_id
            (
              client_sick_time_pool_id INT
            );

        SET @Sql = 'INSERT INTO #tmp_client_sick_time_pool_id Select '
            + REPLACE(@P_Client_Sick_Time_Pool_Ids, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

        IF OBJECT_ID('tempdb..#tmp_employee_sick_time_data') IS NOT NULL
            DROP TABLE #tmp_employee_sick_time_data;

			 DROP TABLE IF EXISTS #tmp_Hollywood_sick_accrual_rule;
        SELECT sr.Rule_Id
        INTO #tmp_Hollywood_sick_accrual_rule
        FROM CapsPay.Sick_Time_Accrual_Rule sr
        WHERE sr.Rule_Name IN ( 'CA WEST HOLLYWOOD COMPENSATED SICK', 'CA WEST HOLLYWOOD COMPENSATED PTO',
                                'CA WEST HOLLYWOOD UNCOMPENSATED LEAVE'
                              )
              AND sr.Is_Deleted = 0
              AND sr.Is_Active = 1;

        CREATE TABLE #tmp_employee_sick_time_data
            (
              client_id INT ,
              client_sick_time_pool_id INT ,
              eor_employee_id INT ,
              work_state VARCHAR(50) ,
              city VARCHAR(100) ,
              total_worked_hours DECIMAL(18, 6) ,
              total_worked_days INT ,
              total_sick_time_availble DECIMAL(18, 6) ,
              total_sick_time_taken DECIMAL(18, 6) ,
              prev_year_sick_time_available DECIMAL(18, 6) ,
              is_eligible BIT ,
              rule_id INT ,
              last_worked_date DATE ,
              is_pool BIT
            );
	
        INSERT  INTO #tmp_employee_sick_time_data
                SELECT  s_data.Client_Id ,
                        CONVERT(INT, NULL) AS client_sick_time_pool_id ,
                        s_data.Eor_Employee_Id ,
                        s_data.Work_State ,
                        s_data.City ,
                        SUM(s_data.Total_Worked_Hours) AS total_worked_hours ,
                        SUM(s_data.Num_Worked_Days) AS total_worked_days ,
                        SUM(s_data.Total_Sick_Time_Availble) AS total_sick_time_availble ,
                        SUM(s_data.Total_Sick_Time_Taken) total_sick_time_taken ,
                        SUM(s_data.prev_year_sick_time_available) AS prev_year_sick_time_available ,
                        s_data.Is_Eligible ,
                        s_data.rule_id ,
                        s_data.Last_Worked_Date ,
                        0 AS is_pool
                FROM    #tmp_Hollywood_sick_accrual_rule hsr JOIN CapsPay.Sick_Time_Accrual_Processed_Data s_data 
				             ON s_data.rule_id = hsr.Rule_Id
                        INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = s_data.Eor_Employee_Id
                        INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                              AND emp_master.Is_Deleted = 0
                        INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = s_data.Client_Id
                WHERE   emp.Is_Deleted = 0
                        AND cl.Client_Sick_Time_Pool_Id IS NULL
                        AND cl.Is_Deleted = 0
                        AND s_data.is_deleted = 0
                        AND emp.Eor_Id = @P_Eor_Id
                        AND ( ( @P_Client_Ids IS NULL
                                AND @P_Client_Sick_Time_Pool_Ids IS NULL
                              )
                              OR ( cl.Client_Id IN ( SELECT client_id
                                                     FROM   #tmp_client_id ) )
                            )
                        AND ( @P_Ssn_From IS NULL
                              OR ( emp_master.SSN >= @P_Ssn_From
                                   AND emp_master.SSN <= @P_Ssn_To
                                 )
                            )
                        AND s_data.Last_Run_Date > @P_Invoice_Date_From
                        AND s_data.Last_Run_Date <= @P_Invoice_Date_To
                GROUP BY s_data.Client_Id ,
                        s_data.Eor_Employee_Id ,
                        s_data.Work_State ,
                        s_data.City ,
                        s_data.Is_Eligible ,
                        s_data.Last_Run_Date ,
                        s_data.rule_id ,
                        s_data.Last_Worked_Date;
		
        INSERT  INTO #tmp_employee_sick_time_data
                SELECT  CONVERT(INT, NULL) AS client_id ,
                        s_data.Client_Sick_Time_Pool_Id ,
                        s_data.Eor_Employee_Id ,
                        s_data.Work_State ,
                        s_data.City ,
                        SUM(s_data.Total_Worked_Hours) AS total_worked_hours ,
                        SUM(s_data.Num_Worked_Days) AS total_worked_days ,
                        SUM(s_data.Total_Sick_Time_Availble) AS total_sick_time_availble ,
                        SUM(s_data.Total_Sick_Time_Taken) total_sick_time_taken ,
                        SUM(s_data.prev_year_sick_time_available) AS prev_year_sick_time_available ,
                        s_data.Is_Eligible ,
                        s_data.rule_id ,
                        s_data.Last_Worked_Date ,
                        1 AS is_pool
                FROM    #tmp_Hollywood_sick_accrual_rule hsr JOIN CapsPay.Pool_Sick_Time_Accrual_Processed_Data s_data
				                  ON s_data.rule_id = hsr.Rule_Id
                        INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = s_data.Eor_Employee_Id
                        INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                              AND emp_master.Is_Deleted = 0
                WHERE   emp.Is_Deleted = 0
                        AND s_data.is_deleted = 0
                        AND s_data.Client_Sick_Time_Pool_Id IS NOT NULL
                        AND emp.Eor_Id = @P_Eor_Id
                        AND ( ( @P_Client_Ids IS NULL
                                AND @P_Client_Sick_Time_Pool_Ids IS NULL
                              )
                              OR ( s_data.Client_Sick_Time_Pool_Id IN (
                                   SELECT   client_sick_time_pool_id
                                   FROM     #tmp_client_sick_time_pool_id ) )
                            )
                        AND ( @P_Ssn_From IS NULL
                              OR ( emp_master.SSN >= @P_Ssn_From
                                   AND emp_master.SSN <= @P_Ssn_To
                                 )
                            )
                        AND s_data.Last_Run_Date > @P_Invoice_Date_From
                        AND s_data.Last_Run_Date <= @P_Invoice_Date_To
                GROUP BY s_data.Client_Sick_Time_Pool_Id ,
                        s_data.Eor_Employee_Id ,
                        s_data.Work_State ,
                        s_data.City ,
                        s_data.Is_Eligible ,
                        s_data.Last_Run_Date ,
                        s_data.rule_id ,
                        s_data.Last_Worked_Date;


        IF OBJECT_ID('tempdb..#tmp_bal_cap') IS NOT NULL
            DROP TABLE #tmp_bal_cap;
			
        CREATE TABLE #tmp_bal_cap
            (
              client_id INT ,
              client_sick_time_pool_id INT ,
              eor_employee_id INT ,
              available_balance_cap DECIMAL(18, 6) ,
              work_state VARCHAR(50) ,
              rule_id INT ,
              city VARCHAR(100) ,
              is_pool BIT
            );

        INSERT  INTO #tmp_bal_cap
                SELECT    DISTINCT
                        sr.client_id ,
                        sr.client_sick_time_pool_id ,
                        sr.eor_employee_id ,
                        CASE WHEN cesr.Available_Balance_Cap IS NOT NULL
                             THEN cesr.Available_Balance_Cap
                             WHEN csr.Available_Balance_Cap IS NOT NULL
                             THEN csr.Available_Balance_Cap
                             ELSE srle.Available_Balance_Cap
                        END AS available_balance_cap ,
                        sr.work_state ,
                        sr.rule_id ,
                        sr.city ,
                        sr.is_pool
                FROM    #tmp_employee_sick_time_data sr
                        JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.Rule_Id = sr.rule_id
                                                              AND srle.Is_Deleted = 0
                        LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr ON csr.Client_Id = sr.client_id
                                                              AND sr.rule_id = csr.Sick_Time_Rule_Id
                                                              AND csr.Is_Deleted = 0
                                                              AND csr.Is_Active = 1
                                                              AND sr.last_worked_date >= csr.Effective_Date
                        LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual cesr ON cesr.Client_Id = sr.client_id
                                                              AND cesr.Eor_Employee_Id = sr.eor_employee_id
                                                              AND cesr.Is_Deleted = 0
                                                              AND cesr.Sick_Time_Rule_Id = sr.rule_id
                                                              AND cesr.Is_Apply_Sick_Time = 1
                WHERE   sr.is_pool = 0;
				

        INSERT  INTO #tmp_bal_cap
                SELECT    DISTINCT
                        sr.client_id ,
                        sr.client_sick_time_pool_id ,
                        sr.eor_employee_id ,
                        CASE WHEN poolemprule.Pool_Employee_Sick_Time_Accrual_Id IS NOT NULL
						THEN poolemprule.Available_Balance_Cap
						WHEN poolclrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL
                             THEN poolclrule.Available_Balance_Cap
                             ELSE srle.Available_Balance_Cap
                        END AS available_balance_cap ,
                        sr.work_state ,
                        sr.rule_id ,
                        sr.city ,
                        sr.is_pool
                FROM    #tmp_employee_sick_time_data sr
                        JOIN CapsPay.Sick_Time_Accrual_Rule srle ON srle.Rule_Id = sr.rule_id
                                                              AND srle.Is_Deleted = 0
                        LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Rule poolclrule ON poolclrule.Client_Sick_Time_Pool_Id = sr.client_sick_time_pool_id
                                                              AND sr.rule_id = poolclrule.Sick_Time_Rule_Id
                                                              AND poolclrule.Is_Deleted = 0
                                                              AND sr.last_worked_date >= poolclrule.Effective_Date
                                                              AND poolclrule.Sick_Time_Rule_Id = sr.rule_id
															  and poolclrule.Is_Active=1
                        LEFT JOIN CapsPay.Pool_Employee_Sick_Time_Accrual poolemprule ON poolemprule.Client_Sick_Time_Pool_Id = sr.client_sick_time_pool_id
                                                              AND sr.rule_id = poolemprule.Sick_Time_Rule_Id
                                                              AND poolemprule.Is_Deleted = 0
                                                              --AND sr.last_worked_date >= poolemprule.Effective_Date
                                                              AND poolemprule.Sick_Time_Rule_Id = sr.rule_id
															  AND poolemprule.Eor_Employee_Id = sr.eor_employee_id
															  and poolemprule.Is_Apply_Sick_Time=1
                WHERE   sr.is_pool = 1;
				

        SELECT  tmp_sdata.client_id AS clientId ,
                tmp_sdata.client_sick_time_pool_id ,
                tmp_sdata.eor_employee_id AS eorEmployeeId ,
                CASE WHEN ISNULL(@P_Show_SSN, 0) = 0
                     THEN 'xxx-xx-'
                          + CONVERT(VARCHAR(4), RIGHT(emp_master.SSN, 4))
                     ELSE emp_master.SSN
                END AS ssn ,
                tmp_sdata.work_state AS workState ,
                tmp_sdata.city AS city ,
                CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_worked_hours, 2)) AS workedHours ,
                CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_availble,
                                              2)) AS totalHoursAccrued ,
                CONVERT(DECIMAL(18, 2), ROUND(IIF(( ( tmp_sdata.prev_year_sick_time_available
                                                      + tmp_sdata.total_sick_time_availble ) > COALESCE(sick.available_balance_cap,
                                                              0.00)
                                                    AND COALESCE(sick.available_balance_cap,
                                                              0.00) != 0
                                                  ), COALESCE(sick.available_balance_cap,
                                                              0.00)
                                              - tmp_sdata.total_sick_time_taken, tmp_sdata.prev_year_sick_time_available
                                              + tmp_sdata.total_sick_time_availble
                                              - tmp_sdata.total_sick_time_taken),
                                              2)) AS totalSickTimeAvailable ,
                CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_taken,
                                              2)) AS totalSickTimeTaken ,
                CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.prev_year_sick_time_available,
                                              2)) AS remainingSickTime ,
                emp_master.Last_Name AS lastName ,
                emp_master.First_Name AS firstName ,
                cl.Client_Name AS clientName ,
                cl.Am_Customer_Num AS customerNumber ,
                CASE WHEN tmp_sdata.is_eligible = 1 THEN 'Y'
                     ELSE 'N'
                END AS isEligible
        FROM    #tmp_employee_sick_time_data tmp_sdata
                INNER JOIN #tmp_bal_cap sick ON sick.rule_id = tmp_sdata.rule_id
                                                AND sick.eor_employee_id = tmp_sdata.eor_employee_id
                                                AND sick.client_id = tmp_sdata.client_id
                                                AND sick.is_pool = tmp_sdata.is_pool
      -- AND sick.is_deleted = 0
                INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tmp_sdata.eor_employee_id
                LEFT JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                              AND emp_master.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = tmp_sdata.client_id
        WHERE   emp.Is_Deleted = 0
                AND cl.Is_Deleted = 0
                AND tmp_sdata.is_pool = 0
        UNION ALL
        SELECT  tmp_sdata.client_id AS clientId ,
                tmp_sdata.client_sick_time_pool_id ,
                tmp_sdata.eor_employee_id AS eorEmployeeId ,
                CASE WHEN ISNULL(@P_Show_SSN, 0) = 0
                     THEN 'xxx-xx-'
                          + CONVERT(VARCHAR(4), RIGHT(emp_master.SSN, 4))
                     ELSE emp_master.SSN
                END AS ssn ,
                tmp_sdata.work_state AS workState ,
                tmp_sdata.city AS city ,
                CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_worked_hours, 2)) AS workedHours ,
                CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_availble,
                                              2)) AS totalHoursAccrued ,
                CONVERT(DECIMAL(18, 2), ROUND(IIF(( ( tmp_sdata.prev_year_sick_time_available
                                                      + tmp_sdata.total_sick_time_availble ) > COALESCE(sick.available_balance_cap,
                                                              0.00)
                                                    AND COALESCE(sick.available_balance_cap,
                                                              0.00) != 0
                                                  ), COALESCE(sick.available_balance_cap,
                                                              0.00)
                                              - tmp_sdata.total_sick_time_taken, tmp_sdata.prev_year_sick_time_available
                                              + tmp_sdata.total_sick_time_availble
                                              - tmp_sdata.total_sick_time_taken),
                                              2)) AS totalSickTimeAvailable ,
                CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_taken,
                                              2)) AS totalSickTimeTaken ,
                CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.prev_year_sick_time_available,
                                              2)) AS remainingSickTime ,
                emp_master.Last_Name AS lastName ,
                emp_master.First_Name AS firstName ,
                cl_sick_pool.Pool_Name AS clientName ,
                cl_sick_pool.Pool_Name AS customerNumber ,
                CASE WHEN tmp_sdata.is_eligible = 1 THEN 'Y'
                     ELSE 'N'
                END AS isEligible
        FROM    #tmp_employee_sick_time_data tmp_sdata
                INNER JOIN #tmp_bal_cap sick ON sick.rule_id = tmp_sdata.rule_id
                                                AND sick.eor_employee_id = tmp_sdata.eor_employee_id
                                                AND sick.client_sick_time_pool_id = tmp_sdata.client_sick_time_pool_id
                                                AND sick.is_pool = tmp_sdata.is_pool
                INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = tmp_sdata.eor_employee_id
                INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_master ON emp_master.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                              AND emp_master.Is_Deleted = 0
                INNER JOIN CapsPay.Cl_Client_Sick_Time_Pool cl_sick_pool ON cl_sick_pool.Client_Sick_Time_Pool_Id = tmp_sdata.client_sick_time_pool_id
        WHERE   emp.Is_Deleted = 0
                AND tmp_sdata.is_pool = 1
        ORDER BY emp_master.Last_Name ,
                emp_master.First_Name;

        IF OBJECT_ID('tempdb..#tmp_employee_sick_time_data') IS NOT NULL
            DROP TABLE #tmp_employee_sick_time_data;

        IF OBJECT_ID('tempdb..#tmp_bal_cap') IS NOT NULL
            DROP TABLE #tmp_bal_cap;

        IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
            DROP TABLE #tmp_client_id;

        IF OBJECT_ID('tempdb..#tmp_client_sick_time_pool_id') IS NOT NULL
            DROP TABLE #tmp_client_sick_time_pool_id;
    END; 
IF NOT EXISTS(SELECT * FROM CapsPay.Rp_Report WHERE Report_Name IN ('Sick Time Accrual (West Hollywood)','Sick Time Accrual Excel (West Hollywood)') AND Is_Deleted=0)

DECLARE @Report_Name VARCHAR(50)='Sick Time Accrual (West Hollywood)',
        @Report_Code VARCHAR(50)='Sick_Time_Accrual_West_Hollywood',
		@Report_Name_Excel VARCHAR(50)='Sick Time Accrual Excel (West Hollywood)',
        @Report_Code_Excel VARCHAR(50)='Sick_Time_Accrual_Excel_West_Holly'
BEGIN

INSERT INTO CapsPay.Rp_Report
(
    Report_Code,
    Report_Name,
    Is_Usercol,
    Is_Kodak_Report,
    Export_Dir,
    Child_Report_Code,
    Is_Exportpdf,
    Is_Check,
    Is_Run_By_Invoice,
    Is_Run_By_Cpjn,
    Is_Generic_Disk_Export,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By,
    Is_Crystal,
    File_Name,
    Output_File_Name_Style,
    Is_Database_Connection,
    Report_Formats,
    Sproc
)
SELECT  @Report_Code,
    @Report_Name,
    Is_Usercol,
    Is_Kodak_Report,
    Export_Dir,
    Child_Report_Code,
    Is_Exportpdf,
    Is_Check,
    Is_Run_By_Invoice,
    Is_Run_By_Cpjn,
    Is_Generic_Disk_Export,
    Is_Deleted,
    Update_Count,
    GETDATE(),
    10347,
    Is_Crystal,
    'employee_accruals_west_hollywood.jasper',
    Output_File_Name_Style,
    Is_Database_Connection,
    Report_Formats,
    Sproc FROM CapsPay.Rp_Report  WHERE Report_Name='Sick Time Accrual'

	
	INSERT INTO CapsPay.Rp_Report_Param
        ( Report_Id ,
          Param_Id ,
          Display_Order,
          Param_Code ,
          Param_Prompt ,
          Source_Sql ,
          Default_Sql ,
          Is_Required ,
          Is_Ignore_If_Empty ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
SELECT  (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name=@Report_Name) ,
          Param_Id ,
          Display_Order ,
          Param_Code ,
          Param_Prompt ,
          Source_Sql ,
          Default_Sql ,
          Is_Required ,
          Is_Ignore_If_Empty ,
          Is_Deleted ,
          Update_Count ,
          GETDATE() ,
          10347
FROM CapsPay.Rp_Report_Param rp WHERE Report_Id=(SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name='Sick Time Accrual') AND rp.Is_Deleted = 0

------------------insert script for Sick Time Accrual Excel------------------------------------------

INSERT INTO CapsPay.Rp_Report
(
    Report_Code,
    Report_Name,
    Is_Usercol,
    Is_Kodak_Report,
    Export_Dir,
    Child_Report_Code,
    Is_Exportpdf,
    Is_Check,
    Is_Run_By_Invoice,
    Is_Run_By_Cpjn,
    Is_Generic_Disk_Export,
    Is_Deleted,
    Update_Count,
    Updated_On,
    Updated_By,
    Is_Crystal,
    File_Name,
    Output_File_Name_Style,
    Is_Database_Connection,
    Report_Formats,
    Sproc
)
SELECT  @Report_Code_Excel,
    @Report_Name_Excel,
    Is_Usercol,
    Is_Kodak_Report,
    Export_Dir,
    Child_Report_Code,
    Is_Exportpdf,
    Is_Check,
    Is_Run_By_Invoice,
    Is_Run_By_Cpjn,
    Is_Generic_Disk_Export,
    Is_Deleted,
    Update_Count,
    GETDATE(),
    10347,
    Is_Crystal,
    File_Name,
    Output_File_Name_Style,
    Is_Database_Connection,
    Report_Formats,
    'rp_sick_time_accrual_data_excel_west_holly' FROM CapsPay.Rp_Report  WHERE Report_Name='Sick Time Accrual Excel'

	
	INSERT INTO CapsPay.Rp_Report_Param
        ( Report_Id ,
          Param_Id ,
          Display_Order ,
          Param_Code ,
          Param_Prompt ,
          Source_Sql ,
          Default_Sql ,
          Is_Required ,
          Is_Ignore_If_Empty ,
          Is_Deleted ,
          Update_Count ,
          Updated_On ,
          Updated_By
        )
SELECT  (SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name=@Report_Name_Excel) ,
          Param_Id ,
          Display_Order ,
          Param_Code ,
          Param_Prompt ,
          Source_Sql ,
          Default_Sql ,
          Is_Required ,
          Is_Ignore_If_Empty ,
          Is_Deleted ,
          Update_Count ,
          GETDATE() ,
          10347
FROM CapsPay.Rp_Report_Param rp WHERE Report_Id=(SELECT Report_Id FROM CapsPay.Rp_Report WHERE Report_Name='Sick Time Accrual Excel') AND rp.Is_Deleted = 0

END
