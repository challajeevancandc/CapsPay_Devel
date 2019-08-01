CREATE PROCEDURE [CapsPay].[rp_vendor_deduction] @P_Client_Id       VARCHAR(MAX),
                                                @P_Project_Id      VARCHAR(MAX),
                                                @P_Vendor_Code     VARCHAR(MAX),
                                                @P_Check_Date_From DATE,
                                                @P_Check_Date_To   DATE,
                                                @P_Aggregate_BY    VARCHAR(10)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Sql NVARCHAR(MAX);

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

	  IF OBJECT_ID('tempdb..#tmp_vendor_code') IS NOT NULL
        DROP TABLE #tmp_vendor_code
                   

      SET @P_Check_Date_To=isnull(@P_Check_Date_To, @P_Check_Date_From);

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_vendor_code
        (
           vendor_no VARCHAR(50)
        )

      SET @Sql='INSERT INTO #tmp_vendor_code Select '
               + REPLACE(@P_Vendor_Code, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      SELECT ven.vendor_name,
             dtype.deduction_type,
             ps.Last_Name + ', ' + ps.First_Name AS employeeName,
             CONVERT(VARCHAR(10), ps.pay_date, 101)AS checkDate,
             ps.check_number,
             cl.client_name,
             proj.proj_name,
             timecard_ded.amount,
             CASE
               WHEN @P_Aggregate_By = 'Vendor' THEN
                 ven.vendor_name             
               WHEN @P_Aggregate_By = 'Client' THEN
                 cl.client_name
               ELSE
                 proj.proj_name
             END AS Aggregate_by,
             @P_Aggregate_By AS Aggregate_by_header
      FROM   CapsPay.Tc_Timecard_Deduction timecard_ded
      JOIN   CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = timecard_ded.timecard_header_id
                                              AND tch.is_deleted = 0
      JOIN   CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                   AND pb.is_deleted = 0
      JOIN   CapsPay.Cl_Project proj ON proj.project_id = pb.project_id
                                       AND proj.is_deleted = 0
      JOIN   CapsPay.Cl_Client cl ON cl.client_id = proj.client_id
                                    AND cl.is_deleted = 0
      JOIN   CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                       AND ps.is_deleted = 0
      JOIN   CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                             AND invg.is_deleted = 0
      JOIN   CapsPay.Pr_Vendor ven ON ven.pr_vendor_id = timecard_ded.pr_vendor_id
                                     AND ven.is_deleted = 0
      JOIN   CapsPay.Pr_Deduction_Type dtype ON dtype.deduction_type_id = timecard_ded.deduction_type_id
                                               AND dtype.is_deleted = 0
      WHERE  timecard_ded.is_deleted = 0
             AND invg.is_sent_to_accounting = 1
             AND dtype.is_agent_fee = 1
             AND (@P_Client_Id IS NULL
                          OR (Cl.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
             AND (@P_Project_Id IS NULL
                   OR (Proj.project_id IN (SELECT *
                                                         FROM   #tmp_project_id)))
             AND (@P_Vendor_Code IS NULL
				   OR (ven.Pr_Vendor_Id IN (SELECT *
                                                          FROM   #tmp_vendor_code)))
             AND (@P_Check_Date_From IS NULL
                   OR ps.pay_date BETWEEN @P_Check_Date_From AND @P_Check_Date_To)
      ORDER  BY
        Aggregate_by,
		employeeName,
		check_number,
		checkDate

	
      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id

	  IF OBJECT_ID('tempdb..#tmp_vendor_code') IS NOT NULL
        DROP TABLE #tmp_vendor_code
  END 
