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

      IF OBJECT_ID('tempdb..#tmp_employee_sick_time_data') IS NOT NULL
        DROP TABLE #tmp_employee_sick_time_data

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
                 s_data.rule_id
      INTO       #tmp_employee_sick_time_data
      FROM       Capspay.Sick_Time_Accrual_Processed_Data s_data
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = s_data.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = s_data.client_id
      WHERE      emp.is_deleted = 0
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
        s_data.rule_id

      SELECT     tmp_sdata.client_id AS clientId,
                 tmp_sdata.eor_employee_id AS eorEmployeeId,
                 emp_master.ssn AS ssn,
                 tmp_sdata.work_state AS workState,
                 tmp_sdata.city AS city,
                 tmp_sdata.total_worked_hours AS workedHours,
                 tmp_sdata.total_sick_time_availble AS totalHoursAccrued,
                 CASE
                   WHEN ISNULL(ce_sick.available_balance_cap, 0) > 0
                        AND ce_sick.available_balance_cap <= (tmp_sdata.prev_year_sick_time_available
                                                              + tmp_sdata.total_sick_time_availble) THEN
                     ce_sick.available_balance_cap - tmp_sdata.total_sick_time_taken
                   WHEN ISNULL(cs_sick.available_balance_cap, 0) > 0
                        AND cs_sick.available_balance_cap <= (tmp_sdata.prev_year_sick_time_available
                                                              + tmp_sdata.total_sick_time_availble) THEN
                     cs_sick.available_balance_cap - tmp_sdata.total_sick_time_taken
                   WHEN ISNULL(sick.available_balance_cap, 0) > 0
                        AND sick.available_balance_cap <= (tmp_sdata.prev_year_sick_time_available
                                                           + tmp_sdata.total_sick_time_availble) THEN
                     sick.available_balance_cap - tmp_sdata.total_sick_time_taken
                   ELSE
                     (tmp_sdata.prev_year_sick_time_available
                      + tmp_sdata.total_sick_time_availble) - tmp_sdata.total_sick_time_taken
                 END AS totalSickTimeAvailable,
                 tmp_sdata.total_sick_time_taken AS totalSickTimeTaken,
                 tmp_sdata.prev_year_sick_time_available AS remainingSickTime,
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
      INNER JOIN CapsPay.Sick_Time_Accrual_Rule sick ON sick.rule_id = tmp_sdata.rule_id
                                                        AND sick.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Sick_Time_Accrual_Rule cs_sick ON cs_sick.sick_time_rule_id = tmp_sdata.rule_id
                                                                  AND cs_sick.client_id = tmp_sdata.client_id
                                                                  AND cs_sick.is_active = 1
                                                                  AND cs_sick.is_deleted = 0
      LEFT JOIN  CapsPay.Client_Employee_Sick_Time_Accrual ce_sick ON ce_sick.sick_time_rule_id = tmp_sdata.rule_id
                                                                      AND ce_sick.eor_employee_id = tmp_sdata.eor_employee_id
                                                                      AND ce_sick.client_id = tmp_sdata.client_id
                                                                      AND ce_sick.is_apply_sick_time = 1
                                                                      AND ce_sick.is_deleted = 0
      INNER JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = tmp_sdata.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master emp_master ON emp_master.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_master.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON cl.client_id = tmp_sdata.client_id
      WHERE      emp.is_deleted = 0
                 AND cl.is_deleted = 0
      ORDER      BY
        emp_master.last_name,
        emp_master.first_name

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_employee_sick_time_data') IS NOT NULL
        DROP TABLE #tmp_employee_sick_time_data;
  END

GO 
