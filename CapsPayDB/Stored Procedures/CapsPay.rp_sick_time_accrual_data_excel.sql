SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[rp_sick_time_accrual_data_excel] @P_Client_Ids        VARCHAR(MAX),-- Client Number
                                                             @P_Invoice_Date_From DATE,-- invoice date
                                                             @P_Invoice_Date_To   DATE,-- invoice date    
                                                             @P_Ssn_From          VARCHAR(50),-- SSN
                                                             @P_Ssn_To            VARCHAR(50),-- SSN
                                                             @P_Rpt_Fmt           VARCHAR(10),-- Report Format
                                                             @P_User_Id           INT,-- USER ID 
                                                             @P_Eor_Id            SMALLINT-- peor
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      /*EXECUTE CapsPay.rp_sick_time_accrual_data_excel 
        @P_Client_Ids = '10699', -- varchar(max)
        @P_Invoice_Date_From = NULL, -- date
        @P_Invoice_Date_To = NULL, -- date
        @P_Ssn_From = '606347599', -- varchar(50)
        @P_Ssn_To = '606347599', -- varchar(50)
        @P_Rpt_Fmt = 'CSV', -- varchar(10)
        @P_User_Id = 6737, -- int
        @P_Eor_Id = 1 -- smallint*/
      IF OBJECT_ID('tempdb..#tmp_employee_sick_time_data') IS NOT NULL
        DROP TABLE #tmp_employee_sick_time_data

      IF OBJECT_ID('tempdb..#tmp_bal_cap') IS NOT NULL
        DROP TABLE #tmp_bal_cap

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      DECLARE @Sql NVARCHAR(MAX);
      DECLARE @Field_Delimiter VARCHAR(2)=','

      IF @P_Invoice_Date_From IS NULL
        SET @P_Invoice_Date_From = '2014-01-01'

      IF @P_Invoice_Date_To IS NULL
        SET @P_Invoice_Date_To = FORMAT(GETDATE(), 'yyyy-MM-dd')

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Ids, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      SELECT     s_data.client_id,
                 s_data.eor_employee_id,
                 s_data.work_state,
                 s_data.city,
                 SUM(s_data.total_worked_hours) AS total_worked_hours,
                 SUM(s_data.num_worked_days) AS total_worked_days,
                 SUM(s_data.total_sick_time_availble) AS total_sick_time_availble,
                 SUM(s_data.total_sick_time_taken) total_sick_time_taken,
                 SUM(s_data.prev_year_sick_time_available) AS prev_year_sick_time_available,
                 s_data.is_eligible,
                 s_data.rule_id,
                 s_data.last_worked_date,
				 0 AS is_pool
      INTO       #tmp_employee_sick_time_data
      FROM       Capspay.Sick_Time_Accrual_Processed_Data s_data
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = s_data.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = s_data.client_id
      WHERE      emp.is_deleted = 0 and cl.Client_Sick_Time_Pool_Id IS NULL
                 AND cl.is_deleted = 0
                 AND s_data.is_deleted = 0
                 AND emp.eor_id = @P_Eor_Id
                 AND (@P_Client_Ids IS NULL
                       OR (cl.client_id IN (SELECT client_id
                                            FROM   #tmp_client_id)))
                 AND (@P_Ssn_From IS NULL
                       OR (emp_master.ssn >= @P_Ssn_From
                           AND emp_master.ssn <= @P_Ssn_To))
                 AND s_data.last_run_date > @P_Invoice_Date_From
                 AND s_data.last_run_date <= @P_Invoice_Date_To
      GROUP      BY
        s_data.client_id,
        s_data.eor_employee_id,
        s_data.work_state,
        s_data.city,
        s_data.is_eligible,
        s_data.last_run_date,
        s_data.rule_id,
        s_data.last_worked_date

	  INSERT INTO #tmp_employee_sick_time_data
      SELECT     s_data.Client_Sick_Time_Pool_Id,
                 s_data.eor_employee_id,
                 s_data.work_state,
                 s_data.city,
                 SUM(s_data.total_worked_hours) AS total_worked_hours,
                 SUM(s_data.num_worked_days) AS total_worked_days,
                 SUM(s_data.total_sick_time_availble) AS total_sick_time_availble,
                 SUM(s_data.total_sick_time_taken) total_sick_time_taken,
                 SUM(s_data.prev_year_sick_time_available) AS prev_year_sick_time_available,
                 s_data.is_eligible,
                 s_data.rule_id,
                 s_data.last_worked_date,
				 1 AS is_pool      
      FROM       Capspay.Pool_Sick_Time_Accrual_Processed_Data s_data
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = s_data.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client_Sick_Time_Pool cl_sick_pool ON cl_sick_pool.Client_Sick_Time_Pool_Id = s_data.Client_Sick_Time_Pool_Id	  
      WHERE      emp.is_deleted = 0
                 --AND cl.is_deleted = 0
                 AND s_data.is_deleted = 0
                 AND emp.eor_id = @P_Eor_Id
                 AND (@P_Client_Ids IS NULL
                       OR (cl_sick_pool.Client_Sick_Time_Pool_Id IN (SELECT client_id
                                            FROM   #tmp_client_id)))
                 AND (@P_Ssn_From IS NULL
                       OR (emp_master.ssn >= @P_Ssn_From
                           AND emp_master.ssn <= @P_Ssn_To))
                 AND s_data.last_run_date > @P_Invoice_Date_From
                 AND s_data.last_run_date <= @P_Invoice_Date_To
      GROUP      BY
        s_data.Client_Sick_Time_Pool_Id,
        s_data.eor_employee_id,
        s_data.work_state,
        s_data.city,
        s_data.is_eligible,
        s_data.last_run_date,
        s_data.rule_id,
        s_data.last_worked_date

      SELECT    DISTINCT
                sr.client_id,
                sr.eor_employee_id,
                CASE
				  WHEN cesr.available_balance_cap IS NOT NULL THEN
                    cesr.available_balance_cap
                  WHEN csr.available_balance_cap IS NOT NULL THEN
                    csr.available_balance_cap
                  ELSE
                    srle.available_balance_cap
                END AS available_balance_cap,
                sr.work_state,
                sr.rule_id,
                sr.city,
				sr.is_pool
      INTO      #tmp_bal_cap
      FROM      #tmp_employee_sick_time_data sr
      JOIN      CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = sr.rule_id
                                                       AND srle.is_deleted = 0
      LEFT JOIN CapsPay.Client_Sick_Time_Accrual_Rule csr ON csr.client_id = sr.client_id
                                                             AND sr.rule_id = csr.sick_time_rule_id
                                                             AND csr.is_deleted = 0
                                                             AND csr.is_active = 1
                                                             AND sr.last_worked_date >= csr.effective_date
      LEFT JOIN CapsPay.Client_Employee_Sick_Time_Accrual cesr ON cesr.client_id = sr.client_id
                                                                  AND cesr.eor_employee_id = sr.eor_employee_id
                                                                  AND cesr.is_deleted = 0
                                                                  AND cesr.sick_time_rule_id = sr.rule_id
                                                                  AND cesr.is_apply_sick_time = 1
	  WHERE sr.is_pool=0

      INSERT INTO      #tmp_bal_cap
	  SELECT    DISTINCT
                sr.client_id,
                sr.eor_employee_id,
                CASE
                  WHEN poolclrule.Pool_Sick_Time_Accrual_Rule_Id IS NOT NULL THEN poolclrule.Available_Balance_Cap
                  ELSE
                    srle.available_balance_cap
                END AS available_balance_cap,
                sr.work_state,
                sr.rule_id,
                sr.city,
				sr.is_pool      
      FROM      #tmp_employee_sick_time_data sr
      JOIN      CapsPay.Sick_Time_Accrual_Rule srle ON srle.rule_id = sr.rule_id
                                                       AND srle.is_deleted = 0
      LEFT JOIN CapsPay.Cl_Client cl ON cl.Client_Id = sr.Client_Id AND cl.Is_Deleted=0
	  LEFT JOIN CapsPay.Cl_Client_Sick_Time_Pool clpool ON clpool.Client_Sick_Time_Pool_Id=cl.Client_Sick_Time_Pool_Id AND clpool.Is_Deleted=0 AND clpool.Eor_Id=cl.Eor_Id AND clpool.Is_Active=1
	  LEFT JOIN CapsPay.Pool_Sick_Time_Accrual_Rule poolclrule ON poolclrule.Client_Sick_Time_Pool_Id = sr.Client_Id AND poolclrule.Is_Active=1 AND sr.rule_id=poolclrule.Sick_Time_Rule_Id AND poolclrule.Is_Deleted=0	  AND sr.last_worked_date >= poolclrule.effective_date
	  AND poolclrule.Sick_Time_Rule_Id=sr.rule_id
	  WHERE sr.is_pool=1

      CREATE TABLE #tresult
        (
           id                     INT IDENTITY,
           clientid               VARCHAR(100),
           eoremployeeid          VARCHAR(100),
           ssn                    VARCHAR(10),
           workstate              VARCHAR(50),
           city                   VARCHAR(100),
           workedhours            VARCHAR(100),
           totalhoursaccrued      VARCHAR(100),
           totalsicktimeavailable VARCHAR(100),
           totalsicktimetaken     VARCHAR(100),
           remainingsicktime      VARCHAR(100),
           lastname               VARCHAR(45),
           firstname              VARCHAR(45),
           clientname             VARCHAR(100),
           customernumber         VARCHAR(15),
           iseligible             VARCHAR(15)
        )

      INSERT INTO #tresult
      SELECT 'clientId',
             'eorEmployeeId',
             'SSN',
             'State',
             'City',
             'Current Year Worked Hours',
             'Current Year Hours Accrued',
             'Total SickTime Available',
             'Currrent Year Total SickTime Taken',
             'Prior Year Carryover',
             'Last Name',
             'First Name',
             'Client Name',
             'customerNumber',
             'Is Elgible'

      INSERT INTO #tresult
      SELECT     s_data.client_id AS clientId,
                 s_data.eor_employee_id AS eorEmployeeId,
                 emp_master.ssn AS ssn,
                 s_data.work_state AS workState,
                 s_data.city AS city,
                 s_data.total_worked_hours AS workedHours,
                 s_data.total_sick_time_availble AS totalHoursAccrued,
                 IIF(((s_data.prev_year_sick_time_available
                       + s_data.total_sick_time_availble) > COALESCE(sick.available_balance_cap, 0.00)
                      AND COALESCE(sick.available_balance_cap, 0.00) != 0), COALESCE(sick.available_balance_cap, 0.00) - s_data.total_sick_time_taken,
                 s_data.prev_year_sick_time_available
                 + s_data.total_sick_time_availble - s_data.total_sick_time_taken)
                 AS totalSickTimeAvailable,
                 s_data.total_sick_time_taken AS totalSickTimeTaken,
                 s_data.prev_year_sick_time_available AS remainingSickTime,
                 emp_master.last_name AS lastName,
                 emp_master.first_name AS firstName,
                 cl.client_name AS clientName,
                 cl.am_customer_num AS customerNumber,
                 CASE
                   WHEN s_data.is_eligible = 1 THEN
                     'Y'
                   ELSE
                     'N'
                 END AS isEligible
      FROM       #tmp_employee_sick_time_data s_data
      INNER JOIN CapsPay.#tmp_Bal_Cap sick ON sick.rule_id = s_data.rule_id
                                              AND sick.eor_employee_id = s_data.eor_employee_id
                                              AND sick.client_id = s_data.client_id
											  AND sick.is_pool = s_data.is_pool
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = s_data.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = s_data.client_id
      WHERE      emp.is_deleted = 0 AND s_data.is_pool=0
                 AND cl.is_deleted = 0
	  UNION ALL
      SELECT     s_data.client_id AS clientId,
                 s_data.eor_employee_id AS eorEmployeeId,
                 emp_master.ssn AS ssn,
                 s_data.work_state AS workState,
                 s_data.city AS city,
                 s_data.total_worked_hours AS workedHours,
                 s_data.total_sick_time_availble AS totalHoursAccrued,
                 IIF(((s_data.prev_year_sick_time_available
                       + s_data.total_sick_time_availble) > COALESCE(sick.available_balance_cap, 0.00)
                      AND COALESCE(sick.available_balance_cap, 0.00) != 0), COALESCE(sick.available_balance_cap, 0.00) - s_data.total_sick_time_taken,
                 s_data.prev_year_sick_time_available
                 + s_data.total_sick_time_availble - s_data.total_sick_time_taken)
                 AS totalSickTimeAvailable,
                 s_data.total_sick_time_taken AS totalSickTimeTaken,
                 s_data.prev_year_sick_time_available AS remainingSickTime,
                 emp_master.last_name AS lastName,
                 emp_master.first_name AS firstName,
                 cl_sick_pool.Pool_Name AS clientName,
                 cl_sick_pool.Pool_Name AS customerNumber,
                 CASE
                   WHEN s_data.is_eligible = 1 THEN
                     'Y'
                   ELSE
                     'N'
                 END AS isEligible
      FROM       #tmp_employee_sick_time_data s_data
      INNER JOIN CapsPay.#tmp_Bal_Cap sick ON sick.rule_id = s_data.rule_id
                                              AND sick.eor_employee_id = s_data.eor_employee_id
                                              AND sick.client_id = s_data.client_id
											  AND sick.is_pool = s_data.is_pool
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = s_data.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client_Sick_Time_Pool cl_sick_pool ON cl_sick_pool.Client_Sick_Time_Pool_Id=s_data.Client_Id
      WHERE      emp.is_deleted = 0 AND s_data.is_pool=1
                 AND cl_sick_pool.is_deleted = 0
      ORDER      BY
        emp_master.last_name,
        emp_master.first_name

      SELECT CONCAT(ssn, @Field_Delimiter, lastname, @Field_Delimiter, firstname, @Field_Delimiter, workstate, @Field_Delimiter, city, @Field_Delimiter, workedhours, @Field_Delimiter,
             totalhoursaccrued,
                    @Field_Delimiter, totalsicktimetaken, @Field_Delimiter, remainingsicktime, @Field_Delimiter, totalsicktimeavailable, @Field_Delimiter, iseligible, @Field_Delimiter,
                    REPLACE(clientname, ',', ' '))
      FROM   #tresult
      ORDER  BY
        id

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_employee_sick_time_data') IS NOT NULL
        DROP TABLE #tmp_employee_sick_time_data;

      IF OBJECT_ID('tempdb..#tresult') IS NOT NULL
        DROP TABLE #tresult;
  END 
