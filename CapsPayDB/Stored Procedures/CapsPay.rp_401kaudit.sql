SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_401kaudit] @P_Office_Id      VARCHAR(MAX),-- office 
										  @P_Client_Id      VARCHAR(MAX),-- Customer or Client Number
										  @P_Invoice_From     BIGINT,-- Invoice number
										  @P_Invoice_To       BIGINT,-- Invoice number
										  @P_Job_Id         VARCHAR(MAX),-- Job number
										  @P_Batch_From       BIGINT,-- Transaction or Batch number
										  @P_Batch_To         BIGINT,-- Transaction or Batch number
										  @P_Invoice_Date_From DATE,-- invoice date
										  @P_Invoice_Date_To   DATE,-- invoice date
										  @P_Due_Date_From     DATE,-- Due Date
										  @P_Due_Date_To       DATE,-- Due Date
										  @P_Check_Date_From   DATE,-- Deposit Check date
										  @P_Check_Date_To     DATE,-- Deposit Check date    
										  @P_Year             VARCHAR(4),-- Tax year selection  

                                     -- Regular parameters
	                                      @P_Sort_By           VARCHAR(50),-- Sort by
										  @P_Eor              BIGINT,-- peor
										  @P_User_Id           BIGINT,-- User running report
										  @P_Print_Params      SMALLINT -- Report parameters
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


      DECLARE @ParamStr VARCHAR(8000)
	  DECLARE @Sql NVARCHAR(Max)

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Office_Id = NULL
            SET @P_Client_Id = 'RIPC01'
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Job_Id = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoice_Date_From = '2016-01-01'
            SET @P_Invoice_Date_To = '2016-07-31'
            SET @P_Due_Date_From = NULL
            SET @P_Due_Date_To = NULL
            SET @P_Check_Date_From = NULL
            SET @P_Check_Date_To = NULL
            SET @P_Year = NULL
            SET @P_Sort_By = 1
            SET @P_Eor = 1
            SET @P_User_Id = '1368'

        END

      -- Drop temp tables
      IF OBJECT_ID('tempdb..#tYTD401K') IS NOT NULL
        DROP TABLE #tYTD401K

      IF OBJECT_ID('tempdb..#tYTDGross') IS NOT NULL
        DROP TABLE #tYTDGross

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tFinal

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id
	  
	  IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

	  IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id

	  -- --------------------------------------
	  -- Find Clients and projects
	  -- --------------------------------------

	  CREATE TABLE #tmp_office_id
	    (
	       office_id INT
	    )
	  IF @P_Office_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_office_id Select '
	           + REPLACE(@P_Office_Id, ',', ' UNION ALL Select ')
/*Test Comments*/
	  EXEC sp_executesql 
	    @Sql
		END

	  CREATE TABLE #tmp_job_id
	    (
	       project_id INT
	    )
	  IF @P_Job_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_job_id Select '
	           + REPLACE(@P_Job_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END

	  CREATE TABLE #tmp_client_id
	    (
	       client_id INT
	    )
	  IF @P_Client_Id IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_client_id Select '
	           + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END

      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------

      SET @ParamStr = ''

	  IF @P_Client_Id IS NOT NULL
		SET @ParamStr = concat(@ParamStr, 'Client #: ', (SELECT     CONVERT(VARCHAR(Max), clc.am_customer_num) + ', '
                                     FROM      CapsPay.cl_client clc
									 INNER JOIN #tmp_Client_id	on clc.Client_Id = #tmp_Client_id.Client_Id
                                     FOR Xml Path('')))

      IF @P_Eor IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Corp: ', (SELECT corp_name
                                                               FROM   CapsPay.Aa_Eor
                                                               WHERE  Eor_Id = @P_Eor), ';    ')

      IF @P_Office_Id IS NOT NULL        
            SET @ParamStr = concat(@ParamStr, 'Office: ', (select (SELECT     CONVERT(VARCHAR(Max), axo.process_center_name) + ', '
                                     FROM      CapsPay.Ax_Office axo
									 INNER JOIN #tmp_office_id	on axo.Office_Id = #tmp_office_Id.office_id
                                     FOR Xml Path('')) as office_name))


      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice #: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Job_Id IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Job #: ', (select (SELECT     CONVERT(VARCHAR(Max), clp.Job_Number) + ', '
                                     FROM      CapsPay.cl_Project clp
									 INNER JOIN #tmp_job_id	on clp.Project_Id = #tmp_job_id.project_id
                                     FOR Xml Path('')) as job_name))
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Batch #: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', format(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_Invoice_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Due_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Due Date: ', format(CONVERT(DATE, @P_Due_Date_From), 'MM/dd/yyyy'))

            IF @P_Due_Date_To IS NOT NULL
               AND @P_Due_Date_To != @P_Due_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_Due_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Check_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Check Date: ', format(CONVERT(DATE, @P_Check_Date_From), 'MM/dd/yyyy'))

            IF @P_Check_Date_To IS NOT NULL
               AND @P_Check_Date_To != @P_Check_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @P_Check_Date_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Year IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Tax Year: ', @P_Year)
      ELSE
        SET @ParamStr = concat(@ParamStr, ';    ')

      IF @P_Sort_By IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Sort By: ', @P_Sort_By)
      ELSE
        SET @ParamStr = concat(@ParamStr, ';    ')



      -- amounts per project.
      CREATE TABLE #tYTD401K
        (
           idPay_sheet    BIGINT,
           idEor_employee BIGINT,
           deduction_type VARCHAR(50),
           cd001lab       VARCHAR(25),
           nd001ytd       DECIMAL(16, 2)
        )

      INSERT INTO #tYTD401K
                  (idPay_sheet,
                   idEor_employee,
                   deduction_type,
                   cd001lab,
                   nd001ytd) -- employee ytd 401k amount
      SELECT pps.Pay_Sheet_Id AS idpay_sheet,
             eorem.Eor_Employee_Id AS ideor_employee,
             pdt.deduction_type,
             CASE pdt.description
               WHEN '401K' THEN
                 'YTD 401K Deferral'
               ELSE
                 'YTD 401K Deferral'
             END AS cd001lab,
             SUM(CASE pdt.description
                   WHEN '401K' THEN
                     isnull(amount, 0)
                   ELSE
                     0
                 END) AS nd001ytd
      FROM   CapsPay.Tc_Timecard_Deduction ttd
             INNER JOIN CapsPay.Pr_Deduction_Type pdt ON ttd.Deduction_Type_Id = pdt.Deduction_Type_Id
                                                 AND ttd.Is_Deleted = 0
                                                 AND ttd.is_not_taken = 0
                                                 AND pdt.Is_Deleted = 0
                                                 AND deduction_type LIKE '401K%'
             INNER JOIN CapsPay.Tc_Timecard_Header tth ON ttd.Timecard_Header_Id = tth.Timecard_Header_Id
                                                  AND tth.Is_Deleted = 0
             LEFT JOIN CapsPay.Ps_Pay_Sheet pps ON tth.Pay_Sheet_Id = pps.Pay_Sheet_Id
                                           AND pps.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee eorem ON pps.Eor_Employee_Id = eorem.Eor_Employee_Id
                                                 AND eorem.Is_Deleted = 0
      WHERE  pps.pay_year = isnull(@P_Year, pps.pay_year)
      -- AND eorem.ideor_employee = 638070    
      GROUP  BY
        pps.Pay_Sheet_Id,
        eorem.Eor_Employee_Id,
        pdt.deduction_type,
        CASE pdt.description
          WHEN '401K' THEN
            'YTD 401K Deferral'
          ELSE
            'YTD 401K Deferral'
        END

      -- amounts per employee.
      CREATE TABLE #tYTDGross
        (
           idClient       BIGINT,
           idproject      BIGINT,
           idEor_employee BIGINT,
           last_work_date DATE,
           total_hours    DECIMAL(16, 2),
           taxable_wages  DECIMAL(16, 2)
        )

      INSERT INTO #tYTDGross
                  (idClient,
                   idproject,
                   idEor_employee,
                   last_work_date,
                   total_hours,
                   taxable_wages)
      SELECT Client_Id AS idclient,
			 Project_Id as idproject,
			 Eor_Employee_Id as ideor_employee,
			 MAX(Work_End_Date) as last_work_date,
			 sum(total_hours) as total_hours,
			 SUM(taxable_Wages) as taxable_wages
	  FROM
	  (
	  SELECT proj.Client_Id,
			 batch.Project_Id,
			 paysht.Eor_Employee_Id,
			 max(gross.work_end_date) AS work_end_date,
			 SUM(gross.G_Hours) AS total_hours,
			 SUM(gross.G_Gross) as taxable_wages
	  FROM	 CapsPay.Tc_Timecard_Gross gross
			 INNER JOIN CapsPay.Tc_Timecard_Header tched	on gross.Timecard_Header_Id = tched.Timecard_Header_Id
															and tched.Is_Deleted = 0
															and gross.Is_Deleted = 0
			 INNER JOIN CapsPay.Pr_Pay_Type payType			on gross.Pay_Type_Id = payType.Pay_Type_Id	
															AND payType.Is_Taxable = 1
			 INNER JOIN CapsPay.Ps_Pay_Sheet paysht			on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
															AND paysht.Is_Deleted = 0
			 INNER JOIN CapsPay.Pa_Batch batch				ON tched.Batch_Id = batch.Batch_Id		
															AND batch.Is_Deleted = 0
			 INNER JOIN CapsPay.Cl_Project proj				on batch.Project_Id = proj.Project_Id
	  WHERE paysht.pay_year = ISNULL(@P_Year, paysht.pay_year)
	  GROUP BY
			proj.Client_Id,
			 batch.Project_Id,
			 paysht.Eor_Employee_Id
	  UNION ALL
	  SELECT proj.Client_Id,
			 batch.Project_Id,
			 paysht.Eor_Employee_Id,
			 max(expense.Expense_Date) AS work_end_date,
			 1 AS total_hours,
			 SUM(expense.Expense_Amount) as taxable_wages
	  FROM	 CapsPay.Tc_Expense expense
			 INNER JOIN CapsPay.Tc_Timecard_Header tched	on expense.Timecard_Header_Id = tched.Timecard_Header_Id
															and tched.Is_Deleted = 0
															and expense.Is_Deleted = 0
			 INNER JOIN CapsPay.Pr_Pay_Type payType			on expense.Pay_Type_Id = payType.Pay_Type_Id	
															AND payType.Is_Taxable = 1
			 INNER JOIN CapsPay.Ps_Pay_Sheet paysht			on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
															AND paysht.Is_Deleted = 0
			 INNER JOIN CapsPay.Pa_Batch batch				ON tched.Batch_Id = batch.Batch_Id		
															AND batch.Is_Deleted = 0
			 INNER JOIN CapsPay.Cl_Project proj				on batch.Project_Id = proj.Project_Id
	  WHERE paysht.pay_year = ISNULL(@P_Year, paysht.pay_year)
	  GROUP BY
			proj.Client_Id,
			 batch.Project_Id,
			 paysht.Eor_Employee_Id
	  UNION ALL
	  SELECT proj.Client_Id,
			 batch.Project_Id,
			 paysht.Eor_Employee_Id,
			 max(other.Other_Pay_Date) AS work_end_date,
			 1 AS total_hours,
			 SUM(other.Other_Pay_Total_Gross) as taxable_wages
	  FROM	 CapsPay.Tc_Other_Pay other
			 INNER JOIN CapsPay.Tc_Timecard_Header tched	on other.Timecard_Header_Id = tched.Timecard_Header_Id
															and tched.Is_Deleted = 0
															and other.Is_Deleted = 0
			 INNER JOIN CapsPay.Pr_Pay_Type payType			on other.Pay_Type_Id = payType.Pay_Type_Id	
															AND payType.Is_Taxable = 1
			 INNER JOIN CapsPay.Ps_Pay_Sheet paysht			on tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
															AND paysht.Is_Deleted = 0
			 INNER JOIN CapsPay.Pa_Batch batch				ON tched.Batch_Id = batch.Batch_Id		
															AND batch.Is_Deleted = 0
			 INNER JOIN CapsPay.Cl_Project proj				on batch.Project_Id = proj.Project_Id
	  WHERE paysht.pay_year = ISNULL(@P_Year, paysht.pay_year)
	  GROUP BY
			proj.Client_Id,
			 batch.Project_Id,
			 paysht.Eor_Employee_Id)zz
	  GROUP BY Client_Id,
			   Project_Id,
			   Eor_Employee_Id

			 
 

      -- Create table tWorking
      CREATE TABLE #tWorking
        (
           ccustno        VARCHAR(25),
           ccompany       VARCHAR(100),
           cjobname       VARCHAR(50),
           cempname       VARCHAR(50),
           cssn           VARCHAR(15),
           cfedid         VARCHAR(20),
           cempno         VARCHAR(20),
           cempyco        VARCHAR(50),
           dbirth         DATE,
           dhire          DATE,
           idpay_sheet    BIGINT,
           idEor_employee INT,
           ideor          TINYINT,
           idProject      INT,
           idClient       INT,
           -- additional columns for AM variables    
           AM_cReportUser VARCHAR(50),
           AM_cCompany    VARCHAR(100),
           AM_cTitle      VARCHAR(50),
           paramStr       VARCHAR(255),
           invoice_num    VARCHAR(10)
        )

      INSERT INTO #tWorking
                  (ccustno,
                   ccompany,
                   cjobname,
                   cempname,
                   cssn,
                   cfedid,
                   cempyco,
                   cempno,
                   dbirth,
                   dhire,
                   idpay_sheet,
                   idEor_employee,
                   ideor,
                   idProject,
                   idClient,
                   -- additional columns for AM variables
                   AM_cReportUser,
                   AM_cCompany,
                   AM_cTitle,
                   paramStr,
                   invoice_num)
      SELECT DISTINCT
             clc.am_customer_num AS ccustno,
             clc.client_name AS company,
             clp.proj_name AS cjobname,
             concat(mast.last_name, ', ', mast.first_name, ', ', mast.middle_initial) AS cempname,
             concat('xxx', '-', 'xx', '-', isnull(right(mast.ssn,4), 'xxxx')) AS cssn,
             eorloc.fed_id AS cfedid,
             eorloc.corp_name AS cempyco,
             em.am_employee_num AS cempno,
             mast.birth_date AS dbirth,
             eorem.Eor_Hire_Date AS dhire,
             pps.Pay_Sheet_Id,
             eorem.Eor_Employee_Id,
             prig.Eor_Id,
             clp.Project_Id,
             clc.Client_Id,
             -- additional columns for AM variables
             concat(isnull(ss_user.first_Name, ''), ' ', isnull(ss_user.last_name, '')) AS AM_cReportUser,
             eor.corp_name AS AM_cCompany,
             '401K Audit Report' AS AM_cTitle,
             CASE
               WHEN @P_Print_Params = 1 THEN
                 @ParamStr
               ELSE
                 ''
             END AS paramStr,
             pri.invoice_num
      FROM   CapsPay.Pr_Invoice_Group prig
             INNER JOIN CapsPay.Pr_Invoice pri ON prig.Invoice_Group_Id = pri.Invoice_Group_Id
                                          AND pri.Is_Deleted = 0
                                          AND prig.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch pab ON pri.Invoice_Id = pab.Invoice_Id
                                        AND pab.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Client clc ON prig.Client_Id = clc.Client_Id
             INNER JOIN CapsPay.Cl_Project clp ON prig.Project_Id = clp.Project_Id
             INNER JOIN CapsPay.Ps_Pay_Sheet pps ON prig.Invoice_Group_Id = pps.Invoice_Group_Id
                                            AND pps.Is_Deleted = 0
             INNER JOIN CapsPay.Em_Project_Employee proj_emp ON pps.Project_Employee_Id = proj_emp.Project_Employee_Id
                                                        AND proj_emp.Is_Deleted = 0
             INNER JOIN CapsPay.Em_Employee em ON proj_emp.Employee_Id = em.Employee_Id
             INNER JOIN CapsPay.Eo_Eor_Employee eorem ON pps.Eor_Employee_Id = eorem.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast		on eorem.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.Aa_Employee_Type emp_type ON eorem.Employee_Type_Id = emp_type.Employee_Type_Id
             LEFT OUTER JOIN CapsPay.Eo_Eor_Loan_Out_Corp eorloc ON eorem.Eor_Loan_Out_Corp_Id = eorloc.Eor_Loan_Out_Corp_Id
                                                            AND eorloc.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Eor eor ON prig.Eor_Id = eor.Eor_Id
                                     AND eor.Is_Deleted = 0
             LEFT JOIN CapsPay.Ax_Office axo ON pab.Office_Id = axo.Office_Id
                                        AND axo.Is_Deleted = 0
             LEFT JOIN CapsPay.Sys_Security_User ss_user ON ss_user.Security_User_Id = @P_User_Id
      WHERE  prig.Eor_Id = @P_Eor
			 AND ( @P_Office_Id IS NULL
                              OR (axo.Office_Id IN (SELECT *
                                                       FROM   #tmp_office_id)) )
             AND ( @P_Client_Id IS NULL
                              OR (clc.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
             AND pri.invoice_num BETWEEN isnull(@P_Invoice_From, pri.invoice_num) AND isnull(@P_Invoice_To, pri.invoice_num)
			 AND ( @P_Job_Id IS NULL
                              OR (clp.Project_Id IN (SELECT *
                                                       FROM   #tmp_job_id)) )
             AND pab.Batch_Id BETWEEN isnull(@P_Batch_From, pab.Batch_Id) AND isnull(@P_Batch_To, pab.Batch_Id)
             AND prig.pay_date BETWEEN isnull(@P_Invoice_Date_From, prig.pay_date) AND isnull(@P_Invoice_Date_To, prig.pay_date)
             AND prig.due_date BETWEEN isnull(@P_Due_Date_From, prig.due_date) AND isnull(@P_Due_Date_To, prig.due_date)
             AND pps.pay_date BETWEEN isnull(@P_Check_Date_From, pps.pay_date) AND isnull(@P_Check_Date_To, pps.pay_date)
             AND pps.pay_year = isnull(@P_Year, pps.pay_year)

      -- Create final report table
      CREATE TABLE #tFinal
        (
           ccustno        VARCHAR(25),
           ccompany       VARCHAR(100),
           cjobname       VARCHAR(50),
           cempname       VARCHAR(50),
           cssn           VARCHAR(15),
           cfedid         VARCHAR(25),
           cempyco        VARCHAR(50),
           cempno         VARCHAR(25),
           dbirth         DATE,
           dhire          DATE,
           dworkend       DATE,
           cp001lab       VARCHAR(25),
           np001units     DECIMAL(16, 2),
           nmediytd       DECIMAL(16, 2),
           nfwtytd        DECIMAL(16, 2),
           cd001lab       VARCHAR(25),
           nd001ytd       DECIMAL(16, 2),
           -- additional columns for AM variables
           AM_cReportUser VARCHAR(50),
           AM_cCompany    VARCHAR(100),
           AM_cTitle      VARCHAR(50),
           paramStr       VARCHAR(255),
           -- additional columns for sorting internal to stored procedure    
           invoice_num    VARCHAR(10)
        )

      INSERT INTO #tFinal
                  (ccustno,
                   ccompany,
                   cjobname,
                   cempname,
                   cssn,
                   cfedid,
                   cempyco,
                   cempno,
                   dbirth,
                   dhire,
                   dworkend,
                   cp001lab,
                   np001units,
                   nmediytd,
                   nfwtytd,
                   cd001lab,
                   nd001ytd,
                   -- additional columns for AM variables
                   AM_cReportUser,
                   AM_cCompany,
                   AM_cTitle,
                   paramStr,
                   -- additional columns for sorting internal to stored procedure    
                   invoice_num)
      SELECT tw.ccustno,
             tw.ccompany,
             tw.cjobname,
             tw.cempname,
             tw.cssn,
             tw.cfedid,
             tw.cempyco,
             NULL AS cempno,
             tw.dbirth,
             tw.dhire,
             tg.last_work_date AS dworkend,
             'Total Hours' AS cp001lab,
             tg.total_hours AS np001units,
             tg.taxable_wages AS nmediytd,
             (tg.taxable_wages - isnull(tk.nd001ytd, 0)) AS nfwtytd,
             isnull(tk.cd001lab, 'YTD 401K Deferral'),
             isnull(tk.nd001ytd, 0),
             -- additional columns for AM variables
             tw.AM_cReportUser,
             tw.AM_cCompany,
             tw.AM_cTitle,
             tw.paramStr,
             -- additional columns for sorting internal to stored procedure    
             tw.invoice_num
      FROM   #tWorking tw
             INNER JOIN #tYTDGross tg ON tw.idEor_employee = tg.idEor_employee
             LEFT JOIN #tYTD401K tk ON tw.idEor_employee = tk.idEor_employee

      SELECT *
      FROM   #tFinal
      ORDER  BY
        ccompany,
        cempname

      IF OBJECT_ID('tempdb..#tYTD401K') IS NOT NULL
        DROP TABLE #tYTD401K

      IF OBJECT_ID('tempdb..#tYTDGross') IS NOT NULL
        DROP TABLE #tYTDGross

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tFinal

	  IF OBJECT_ID('tempdb..#tmp_office_id') IS NOT NULL
        DROP TABLE #tmp_office_id

	  IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id
  END 





