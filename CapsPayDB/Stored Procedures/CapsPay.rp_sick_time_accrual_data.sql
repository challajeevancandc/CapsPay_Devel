SET ANSI_NULLS ON

GO

SET QUOTED_IDENTIFIER ON

GO

CREATE PROCEDURE [CapsPay].[rp_sick_time_accrual_data] @P_Client_Ids        VARCHAR(MAX),-- Customer or Client Number
                                                       @P_Invoice_Date_From DATE,-- invoice date
                                                       @P_Invoice_Date_To   DATE,-- invoice date    
                                                       @P_Ssn_From          VARCHAR(50),-- SSN
                                                       @P_Ssn_To            VARCHAR(50),-- SSN
                                                       @P_Eor_Id            SMALLINT-- peor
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
        DROP TABLE #tmp_employee_sick_time_data

      IF OBJECT_ID('tempdb..#tmp_bal_cap') IS NOT NULL
        DROP TABLE #tmp_bal_cap

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      DECLARE @Sql NVARCHAR(MAX);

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

      SELECT     tmp_sdata.client_id AS clientId,
                 tmp_sdata.eor_employee_id AS eorEmployeeId,
                 emp_master.ssn AS ssn,
                 tmp_sdata.work_state AS workState,
                 tmp_sdata.city AS city,
                 CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_worked_hours, 2)) AS workedHours,
                 CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_availble, 2)) AS totalHoursAccrued,
                 CONVERT(DECIMAL(18, 2), ROUND(IIF(((tmp_sdata.prev_year_sick_time_available
                                                     + tmp_sdata.total_sick_time_availble) > COALESCE(sick.available_balance_cap, 0.00)
                                                    AND COALESCE(sick.available_balance_cap, 0.00) != 0), COALESCE(sick.available_balance_cap, 0.00) - tmp_sdata.total_sick_time_taken,
                                               tmp_sdata.prev_year_sick_time_available
                                               + tmp_sdata.total_sick_time_availble -
                                               tmp_sdata.total_sick_time_taken), 2)) AS totalSickTimeAvailable,
                 CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_taken, 2)) AS totalSickTimeTaken,
                 CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.prev_year_sick_time_available, 2)) AS remainingSickTime,
                 emp_master.last_name AS lastName,
                 emp_master.first_name AS firstName,
                 cl.client_name AS clientName,
                 cl.am_customer_num AS customerNumber,
                 CASE
                   WHEN tmp_sdata.is_eligible = 1 THEN
                     'Y'
                   ELSE
                     'N'
                 END AS isEligible
      FROM       #tmp_employee_sick_time_data tmp_sdata
      INNER JOIN #tmp_bal_cap sick ON sick.rule_id = tmp_sdata.rule_id
                                      AND sick.eor_employee_id = tmp_sdata.eor_employee_id
                                      AND sick.client_id = tmp_sdata.client_id
									  AND sick.is_pool = tmp_sdata.is_pool
      -- AND sick.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tmp_sdata.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = tmp_sdata.client_id
      WHERE      emp.is_deleted = 0
                 AND cl.is_deleted = 0 AND tmp_sdata.is_pool=0
	  UNION ALL
      SELECT     tmp_sdata.client_id AS clientId,
                 tmp_sdata.eor_employee_id AS eorEmployeeId,
                 emp_master.ssn AS ssn,
                 tmp_sdata.work_state AS workState,
                 tmp_sdata.city AS city,
                 CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_worked_hours, 2)) AS workedHours,
                 CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_availble, 2)) AS totalHoursAccrued,
                 CONVERT(DECIMAL(18, 2), ROUND(IIF(((tmp_sdata.prev_year_sick_time_available
                                                     + tmp_sdata.total_sick_time_availble) > COALESCE(sick.available_balance_cap, 0.00)
                                                    AND COALESCE(sick.available_balance_cap, 0.00) != 0), COALESCE(sick.available_balance_cap, 0.00) - tmp_sdata.total_sick_time_taken,
                                               tmp_sdata.prev_year_sick_time_available
                                               + tmp_sdata.total_sick_time_availble -
                                               tmp_sdata.total_sick_time_taken), 2)) AS totalSickTimeAvailable,
                 CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.total_sick_time_taken, 2)) AS totalSickTimeTaken,
                 CONVERT(DECIMAL(18, 2), ROUND(tmp_sdata.prev_year_sick_time_available, 2)) AS remainingSickTime,
                 emp_master.last_name AS lastName,
                 emp_master.first_name AS firstName,
                 cl_sick_pool.Pool_Name AS clientName,
                 cl_sick_pool.Pool_Name AS customerNumber,
                 CASE
                   WHEN tmp_sdata.is_eligible = 1 THEN
                     'Y'
                   ELSE
                     'N'
                 END AS isEligible
      FROM       #tmp_employee_sick_time_data tmp_sdata
      INNER JOIN #tmp_bal_cap sick ON sick.rule_id = tmp_sdata.rule_id
                                      AND sick.eor_employee_id = tmp_sdata.eor_employee_id
                                      AND sick.client_id = tmp_sdata.client_id
									  AND sick.is_pool = tmp_sdata.is_pool
      -- AND sick.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tmp_sdata.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN CapsPay.Cl_Client_Sick_Time_Pool cl_sick_pool ON cl_sick_pool.Client_Sick_Time_Pool_Id=tmp_sdata.Client_Id
      WHERE      emp.is_deleted = 0
                 AND cl_sick_pool.is_deleted = 0 AND tmp_sdata.is_pool=1
      ORDER      BY
        emp_master.last_name,
        emp_master.first_name

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_employee_sick_time_data') IS NOT NULL
        DROP TABLE #tmp_employee_sick_time_data;
  END 
