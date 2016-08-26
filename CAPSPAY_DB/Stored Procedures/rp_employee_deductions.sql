SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE Procedure [CapsPay].[rp_employee_deductions] @P_Client_Id		   VARCHAR(MAX),
													@P_Project_Id	   VARCHAR(MAX),
													@P_Job_From          VARCHAR(50),
													@P_Job_To            VARCHAR(50),
													@P_SSN_From          VARCHAR(50),
													@P_SSN_To            VARCHAR(50),
													@P_Deduction_Code     VARCHAR(50),
													@P_Batch_From        VARCHAR(50),
													@P_Batch_To          VARCHAR(50),
													@P_Invoice_From      VARCHAR(50),
													@P_Invoice_To        VARCHAR(50),
													@P_Invoice_Group_From VARCHAR(50),
													@P_Invoice_Group_To   VARCHAR(50),
													@P_Invoice_Date_From  VARCHAR(50),
													@P_Invoice_Date_To    VARCHAR(50),
													@P_Year              VARCHAR(50),
													@P_Radio_Button       VARCHAR(50),-- suppress 0 earnings
													@P_Aggregate_By       VARCHAR(50),
													@P_PrintParams       SMALLINT,
													@P_Eor               BIGINT,
													@P_UserID            BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns employee deduction setup and YTD totals
      --
      -- Params:      see above
      --
      -- Test:       
  /* 
EXEC CapsPay.rp_employee_deductions 
  6681,  -- pClient_to VARCHAR(50),
  NULL,  -- pProject_from VARCHAR(50),
  NULL,  -- pJob_from VARCHAR(50),
  NULL,  -- pJob_to VARCHAR(50),
  NULL,  -- pSSN_from VARCHAR(50),
  NULL,  -- pSSN_to VARCHAR(50),
  NULL,  -- pDeductionCode VARCHAR(50),
  NULL,  -- pBatch_from VARCHAR(50),
  NULL,  -- pBatch_to VARCHAR(50),
  NULL,  -- pInvoice_from VARCHAR(50),
  NULL,  -- pInvoice_to VARCHAR(50),
  NULL,  -- pInvoiceGroup_from VARCHAR(50),
  NULL,  -- pInvoiceGroup_to VARCHAR(50),
  '2016-07-01',  -- pInvoiceDate_from VARCHAR(50),
  '2016-07-15',  -- pInvoiceDate_to VARCHAR(50),
  NULL,  -- pYear VARCHAR(50),       
  NULL,  -- pRadioButton VARCHAR(50), -- suppress 0 earnings
  NULL,  -- pAggregateBy VARCHAR(50),
  NULL,  -- pPrintParams SMALLINT,
  1,  -- peor BIGINT,
  6737   -- pUserId BIGINT
  
  */
      -- --------------------------------------------------------------------------------
      --  ---------------------------
      --  Development
      --  ---------------------------
      DECLARE @ParamStr VARCHAR(MAX)
	  DECLARE @Sql			 NVARCHAR(MAX)

      IF isnull(CONVERT(VARCHAR, @P_Eor), '') = '' -- running from CR, not Application
        BEGIN
            SET @P_Client_Id = NULL
            SET @P_Project_Id = NULL
            SET @P_Job_From = NULL
            SET @P_Job_To = NULL
            SET @P_SSN_From = NULL
            SET @P_SSN_To = NULL
            SET @P_Deduction_Code = NULL
            SET @P_Batch_From = NULL
            SET @P_Batch_To = NULL
            SET @P_Invoice_From = NULL
            SET @P_Invoice_To = NULL
            SET @P_Invoice_Date_From = NULL
            SET @P_Invoice_Date_To = NULL
            SET @P_Year = NULL
            SET @P_Radio_Button = NULL
            SET @P_Aggregate_By = 'Employee Number'
            SET @P_Eor = 1
            SET @P_UserID = 8
        END

      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      --  if year is null, set to current year
      IF @P_Year IS NULL
        SET @P_Year = YEAR(GETDATE())

      --  if suppress 0 earnings is null, set it to 'No'
      IF @P_Radio_Button IS NULL
        SET @P_Radio_Button = 'No'

      --  --------------------------
      --  Parameter/criteria string
      --  --------------------------
      SET @ParamStr = ''


      IF @P_Job_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Job: ', @P_Job_From)

            IF @P_Job_To IS NOT NULL
               AND @P_Job_To != @P_Job_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Job_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_SSN_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'SSN: ', @P_SSN_From)

            IF @P_SSN_To IS NOT NULL
               AND @P_SSN_To != @P_SSN_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_SSN_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Deduction_Code IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Deduction: ', @P_Deduction_Code, ';    ')

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Invoice_Group_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Group: ', @P_Invoice_Group_From)

            IF @P_Invoice_Group_To IS NOT NULL
               AND @P_Invoice_Group_To != @P_Invoice_Group_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_Group_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @ParamStr = concat(@ParamStr, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Invoice_Date_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', FORMAT(CONVERT(DATE, @P_Invoice_Date_From), 'MM/dd/yyyy'))

            IF @P_Invoice_Date_To IS NOT NULL
               AND @P_Invoice_Date_To != @P_Invoice_Date_From
              SET @ParamStr = concat(@ParamStr, ' to ', FORMAT(CONVERT(DATE, @P_Invoice_Date_To),  'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @P_Year IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Year: ', @P_Year, ';    ')

      IF @P_Year IS NULL
        SET @ParamStr = concat(@ParamStr, 'Year: ', CAST(YEAR(GETDATE()) AS CHAR), ';    ')

      IF @P_Radio_Button IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Suppress 0 earnings: ', @P_Radio_Button, ';    ')

      IF @P_Aggregate_By IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Aggregate By: ', @P_Aggregate_By, ';    ')

      --  --------------------------
      --  Temp tables 
      --  --------------------------
      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#ded') IS NOT NULL
        DROP TABLE #ded

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport

	  IF OBJECT_ID('tempdb..#tmp_client_Id') IS NOT NULL
        DROP TABLE #tmp_client_Id

	  IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_Id

	  	  -- Load Client and Project Tables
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
	  CREATE TABLE #tmp_project_id
	    (
	       client_id INT
	    )

	  IF @P_Project_Id IS NOT NULL
        BEGIN

	  SET @Sql='INSERT INTO #tmp_client_id Select '
	           + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END


      CREATE TABLE #tmpKeys
        (
           idtable         BIGINT IDENTITY(1, 1),
           ideor_employee  BIGINT,
           ded_category    VARCHAR(20),
           idDeduction     BIGINT,
           ded_class       VARCHAR(50),
           ded_description VARCHAR(50),
           ded_type        VARCHAR(50),
           ded_active      VARCHAR(50),
           ded_amount      DECIMAL(16, 2),
           ded_ytdmin      DECIMAL(16, 2),
           ded_ytdmax      DECIMAL(16, 2),
           ded_limit       DECIMAL(16, 2),
           PRIMARY KEY(idtable),
        )
		CREATE INDEX ix_ideor_employee ON #tmpKeys(ideor_employee)
        CREATE INDEX ix_idDeduction ON #tmpKeys(idDeduction)


      CREATE TABLE #ded
        (
           idtable        BIGINT IDENTITY,
           ideor_employee BIGINT,
           ded_category   VARCHAR(20),
		   ded_class      VARCHAR(50),
           idDeduction    BIGINT,
           ytd_amount     DECIMAL(16, 2),
           PRIMARY KEY(idtable)
        )

      --  --------------------------
      --  Grab all the keys
      --  --------------------------
      --  Regular Deductions
      INSERT INTO #tmpKeys
                  (ideor_employee,
                   ded_category,
                   idDeduction,
                   ded_class,
                   ded_description,
                   ded_type,
                   ded_active,
                   ded_amount,
                   ded_ytdmin,
                   ded_ytdmax,
                   ded_limit)
      SELECT emp_ded.Eor_Employee_Id AS ideor_employee,
             'D',
             emp_ded.Eor_Employee_Deduction_Id AS ideor_employee_deduction,
             MAX(dedType.deduction_type) AS deduction_type,
             MAX(dedType.description) AS description,
             CASE
               WHEN MAX(emp_ded.calc_by) = 'P' THEN
                 '%'
               ELSE
                 '$'
             END,
			 emp_ded.is_active as ded_active,
             MAX(emp_ded.calc_rate) AS ded_amount,
             MAX(emp_ded.net_check_min) AS net_check_min,
             MAX(emp_ded.cap_ytd_amt) AS cap_ytd_amt,
             MAX(emp_ded.cap_lifetime_amt) AS cap_lifetime_amt
      FROM   CapsPay.Eo_Eor_Employee_Deduction emp_ded
             INNER JOIN CapsPay.Pr_Deduction_Type dedType		ON emp_ded.Deduction_Type_Id = dedType.Deduction_Type_Id
																AND dedType.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Deduction_Class dedClass		ON dedType.Deduction_Class_Id = dedClass.Deduction_Class_Id
																AND dedClass.Is_Deleted = 0
             INNER JOIN Capspay.Eo_Eor_Employee eor_emp			ON emp_ded.Eor_Employee_Id = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast		ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.Em_Employee emp					ON eor_emp.Eor_Employee_Id = emp.Eor_Employee_Id
             INNER JOIN CapsPay.Em_Project_Employee proj_emp	ON emp.Employee_Id = proj_emp.Employee_Id
																AND proj_emp.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Project proj					ON proj_emp.Project_Id = proj.Project_Id
																AND proj.Is_Deleted = 0
             INNER JOIN CapsPay.Cl_Client cli					ON proj.Client_Id = cli.Client_Id
																AND cli.Is_Deleted = 0
             LEFT JOIN CapsPay.Tc_Timecard_Header tched			ON proj_emp.Project_Employee_Id = tched.Project_Employee_Id
																AND tched.Is_Deleted = 0
             LEFT JOIN CapsPay.Pa_Batch batch					ON tched.Batch_Id = batch.Batch_Id
																AND batch.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice inv					ON batch.Invoice_Id = inv.Invoice_Id
																AND inv.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice_Group inv_grp			ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																AND inv_grp.Is_Deleted = 0
      WHERE  eor_emp.Eor_Id = @P_Eor
             AND dedClass.description = isnull(@P_Deduction_Code, dedClass.description)
             AND YEAR(emp_ded.effective_date) >= isnull(@P_Year, YEAR(emp_ded.effective_date))
             AND ( @P_Client_Id IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
			 AND ( @P_Project_Id IS NULL
                              OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
             AND proj.job_number >= isnull(@P_Job_From, proj.job_number)
             AND proj.job_number <= isnull(@P_Job_To, proj.job_number)
             AND mast.ssn >= isnull(@P_SSN_From, mast.ssn)
             AND mast.ssn <= isnull(@P_SSN_To, mast.ssn)
             AND batch.Batch_Id >= isnull(@P_Batch_From, batch.Batch_Id)
             AND batch.Batch_Id <= isnull(@P_Batch_To, batch.Batch_Id)
             AND inv.Invoice_Group_Id >= isnull(@P_Invoice_Group_From, inv.Invoice_Group_Id)
             AND inv.Invoice_Group_Id <= isnull(@P_Invoice_Group_To, inv.Invoice_Group_Id)
             AND inv_grp.pay_date >= isnull(@P_Invoice_Date_From, inv_grp.pay_date)
             AND inv_grp.pay_date <= isnull(@P_Invoice_Date_To, inv_grp.pay_date)
             AND inv.invoice_num >= isnull(@P_Invoice_From, inv.invoice_num)
             AND inv.invoice_num <= isnull(@P_Invoice_To, inv.invoice_num)
             AND emp_ded.Is_Deleted = 0
      GROUP  BY
        emp_ded.Eor_Employee_Id,
        emp_ded.Eor_Employee_Deduction_Id,
		emp_ded.is_active;
		
	

      --  Garnishments
      INSERT INTO #tmpKeys
                  (ideor_employee,
                   ded_category,
                   idDeduction,
                   ded_class,
                   ded_description,
                   ded_type,
                   ded_active,
                   ded_amount,
                   ded_ytdmin,
                   ded_ytdmax,
                   ded_limit)
      SELECT empGarn.Eor_Employee_Id AS ideor_employee,
             'G',
             empGarn.Eor_Employee_Garnishment_Id ideor_employee_garnishment,
             MAX(garnType.garnishment_type) AS garnishment_type,
             concat(MAX(garnType.garnishment_type), isnull(concat(' - ', MAX(empGarn.state)), '')),
             'n/a',
			 empGarn.is_active as ded_active,
             MAX(empGarn.pay_period_amt) AS pay_period_amt,
             MAX(empGarn.pay_period_exempt_amt) AS pay_period_exempt_amt,
             MAX(empGarn.final_amt) AS final_amt,
             MAX(empGarn.ccpa_max) AS ccpa_max
      FROM   CapsPay.Eo_Eor_Employee_Garnishment empGarn
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp			ON empGarn.Eor_Employee_Id = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast		ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.Em_Employee emp					ON eor_emp.Eor_Employee_Id = emp.Eor_Employee_Id
             INNER JOIN CapsPay.Em_Project_Employee proj_emp	ON emp.Employee_Id = proj_emp.Employee_Id
             INNER JOIN CapsPay.Cl_Project proj					ON proj_emp.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client cli					ON proj.Client_Id = cli.Client_Id
			 INNER JOIN CapsPay.Pr_Garnishment_Type garnType	ON empGarn.Garnishment_Type_Id = garnType.Garnishment_type_Id	
             LEFT JOIN CapsPay.Tc_Timecard_Header tched			ON proj_emp.Project_Employee_Id = tched.Project_Employee_Id
																AND tched.Is_Deleted = 0
             LEFT JOIN CapsPay.Pa_Batch batch					ON tched.Batch_Id = batch.Batch_Id
																AND batch.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice inv					ON batch.Invoice_Id = inv.Invoice_Id
																AND inv.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice_Group inv_grp			ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																AND inv_grp.Is_Deleted = 0
      WHERE  eor_emp.Eor_Id = @P_Eor
             AND garnType.garnishment_type = isnull(@P_Deduction_Code, garnType.garnishment_type)
             AND YEAR(empGarn.effective_date) <= isnull(@P_Year, YEAR(empGarn.effective_date))
             AND ( @P_Client_Id IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
			 AND ( @P_Project_Id IS NULL
                              OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
             AND proj.job_number >= isnull(@P_Job_From, proj.job_number)
             AND proj.job_number <= isnull(@P_Job_To, proj.job_number)
             AND mast.ssn >= isnull(@P_SSN_From, mast.ssn)
             AND mast.ssn <= isnull(@P_SSN_To, mast.ssn)
             AND batch.Batch_Id >= isnull(@P_Batch_From, batch.Batch_Id)
             AND batch.Batch_Id <= isnull(@P_Batch_To, batch.Batch_Id)
             AND inv.Invoice_Group_Id >= isnull(@P_Invoice_Group_From, inv.Invoice_Group_Id)
             AND inv.Invoice_Group_Id <= isnull(@P_Invoice_Group_To, inv.Invoice_Group_Id)
             AND inv_grp.pay_date >= isnull(@P_Invoice_Date_From, inv_grp.pay_date)
             AND inv_grp.pay_date <= isnull(@P_Invoice_Date_To, inv_grp.pay_date)
             AND inv.invoice_num >= isnull(@P_Invoice_From, inv.invoice_num)
             AND inv.invoice_num <= isnull(@P_Invoice_To, inv.invoice_num)
             AND empGarn.Is_Deleted = 0
      GROUP  BY
        empGarn.Eor_Employee_Id,
        empGarn.Eor_Employee_Garnishment_Id,
		empGarn.is_active;

      --  Trusts
      INSERT INTO #tmpKeys
                  (ideor_employee,
                   ded_category,
                   idDeduction,
                   ded_class,
                   ded_description,
                   ded_type,
                   ded_active,
                   ded_amount,
                   ded_ytdmin,
                   ded_ytdmax,
                   ded_limit)
      SELECT empTrust.Eor_Employee_Id AS ideor_employee,
             'T',
             empTrust.Eor_Employee_Minor_Trust_Fund_Id AS  ideor_employee_minor_trust_fund,
             'Minor Trust',
             COALESCE(MAX(vendor.vendor_name), 'Trust Fund'),
             '%',
			  empTrust.is_active as ded_active,
             MAX(empTrust.withhold_percent) AS withhold_percent,
             MAX(empTrust.minimum_contract) AS minimum_contract,
             0,
             0
      FROM   CapsPay.Eo_Eor_Employee_Minor_Trust_Fund empTrust
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp				ON empTrust.Eor_Employee_Id = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast			ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.Em_Employee emp						ON eor_emp.Eor_Employee_Id = emp.Eor_Employee_Id
             INNER JOIN CapsPay.Em_Project_Employee proj_emp		ON emp.Employee_Id = proj_emp.Employee_Id
             INNER JOIN CapsPay.Cl_Project proj						ON proj_emp.Project_Id = proj.Project_Id
             INNER JOIN CapsPay.Cl_Client cli						ON proj.Client_Id = cli.Client_Id
             LEFT JOIN CapsPay.Pr_Vendor vendor						ON empTrust.Pr_Vendor_Id = vendor.Pr_Vendor_Id
             LEFT JOIN CapsPay.Tc_Timecard_Header tched				ON proj_emp.Project_Employee_Id = tched.Project_Employee_Id
																	AND tched.Is_Deleted = 0
             LEFT JOIN CapsPay.Pa_Batch batch						ON tched.Batch_Id = batch.Batch_Id
																	AND batch.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice inv						ON batch.Invoice_Id = inv.Invoice_Id
																	AND inv.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice_Group inv_grp				ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																	AND inv_grp.Is_Deleted = 0
      WHERE  eor_emp.Eor_Id = @P_Eor
             AND (@P_Deduction_Code = 'Minor Trust'
                   OR @P_Deduction_Code IS NULL)
             AND YEAR(empTrust.effective_date) <= isnull(@P_Year, YEAR(empTrust.effective_date))
             AND ( @P_Client_Id IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
			 AND ( @P_Project_Id IS NULL
                              OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
             AND proj.job_number >= isnull(@P_Job_From, proj.job_number)
             AND proj.job_number <= isnull(@P_Job_To, proj.job_number)
             AND mast.ssn >= isnull(@P_SSN_From, mast.ssn)
             AND mast.ssn <= isnull(@P_SSN_To, mast.ssn)
             AND batch.Batch_Id >= isnull(@P_Batch_From, batch.Batch_Id)
             AND batch.Batch_Id <= isnull(@P_Batch_To, batch.Batch_Id)
             AND inv.Invoice_Group_Id >= isnull(@P_Invoice_Group_From, inv.Invoice_Group_Id)
             AND inv.Invoice_Group_Id <= isnull(@P_Invoice_Group_To, inv.Invoice_Group_Id)
             AND inv_grp.pay_date >= isnull(@P_Invoice_Date_From, inv_grp.pay_date)
             AND inv_grp.pay_date <= isnull(@P_Invoice_Date_To, inv_grp.pay_date)
             AND inv.invoice_num >= isnull(@P_Invoice_From, inv.invoice_num)
             AND inv.invoice_num <= isnull(@P_Invoice_To, inv.invoice_num)
      GROUP  BY
        empTrust.Eor_Employee_Id,
        empTrust.Eor_Employee_Minor_Trust_Fund_Id,
		empTrust.is_active;

      --  --------------------------
      --  Look for YTD amounts 
      --  --------------------------
      --  Regular Deductions
      INSERT #ded
             (ideor_employee,
              ded_category,
			  ded_class,
              idDeduction,
              ytd_amount)
      SELECT #tmpKeys.ideor_employee AS ideor_employee,
             #tmpKeys.ded_category AS ded_category,
			 #tmpKeys.ded_class,
             MAX(#tmpKeys.idDeduction) AS idDeduction,
             SUM(isnull(ded.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Tc_Timecard_Deduction ded			ON #tmpKeys.idDeduction = ded.Eor_Employee_Deduction_Id
																	AND ded.Is_Deleted = 0
																	AND ded.is_not_taken = 0
             LEFT JOIN CapsPay.Tc_Timecard_Header tched				ON ded.Timecard_Header_Id = tched.Timecard_Header_Id
																	AND tched.Is_Deleted = 0
             LEFT JOIN CapsPay.Pa_Batch batch						ON tched.Batch_Id = batch.Batch_Id
																	AND batch.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice inv						ON batch.Invoice_Id = inv.Invoice_Id
																	AND inv.Is_Deleted = 0
             LEFT JOIN CapsPay.Pr_Invoice_Group inv_grp				ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																	AND inv_grp.Is_Deleted = 0
      WHERE  #tmpKeys.ded_category = 'D'
             AND YEAR(inv_grp.pay_date) = @P_Year
	  Group BY #tmpKeys.ideor_employee,
             #tmpKeys.ded_category,
			 #tmpKeys.ded_class;

      --  Garnishments
      INSERT #ded
             (ideor_employee,
              ded_category,
			  ded_class,
              idDeduction,
              ytd_amount)
      SELECT #tmpKeys.ideor_employee		AS ideor_employee,
             #tmpKeys.ded_category			AS ded_category,
			 #tmpKeys.ded_class,
             MAX(#tmpKeys.idDeduction)		AS idDeduction,
             SUM(isnull(ded.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Deduction ded					ON #tmpKeys.idDeduction = ded.Eor_Employee_Garnishment_Id
																	AND ded.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet					ON ded.Pay_Sheet_Id = sheet.Pay_Sheet_Id
																	AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp			ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																	AND inv_grp.Is_Deleted = 0
      WHERE  #tmpKeys.ded_category = 'G'
             AND YEAR(inv_grp.pay_date) = @P_Year
	  Group BY #tmpKeys.ideor_employee,
             #tmpKeys.ded_category,
			 #tmpKeys.ded_class
	  ORDER BY #tmpKeys.ideor_employee,
             #tmpKeys.ded_category

      INSERT #ded
             (ideor_employee,
              ded_category,
			  ded_class,
              idDeduction,
              ytd_amount)
      SELECT #tmpKeys.ideor_employee AS ideor_employee,
             #tmpKeys.ded_category AS ded_category,
			 #tmpKeys.ded_class,
             MAX(#tmpKeys.idDeduction) AS idDeduction,
             SUM(isnull(ded.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Deduction ded					ON #tmpKeys.idDeduction = ded.Eor_Employee_Minor_Trust_Fund_Id 
																	AND ded.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet					ON ded.Pay_Sheet_Id = sheet.Pay_Sheet_Id
																	AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp			ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																	AND inv_grp.Is_Deleted = 0
      WHERE  #tmpKeys.ded_category = 'T'
             AND YEAR(inv_grp.pay_date) = @P_Year
	  Group BY #tmpKeys.ideor_employee,
             #tmpKeys.ded_category,
			 #tmpKeys.ded_class
	  ORDER BY #tmpKeys.ideor_employee,
             #tmpKeys.ded_category

       
      --
      --  pull together for report table
      --


      CREATE TABLE #treport
        (
           xsortby        VARCHAR(250),
           cempno         VARCHAR(20) NULL,
           clname         VARCHAR(50) NULL,
           cfname         VARCHAR(50) NULL,
           employee_name  VARCHAR(100) NULL,
           cdeptno        VARCHAR(50) NULL,
           cssn           VARCHAR(11) NULL,
           cdedcode       VARCHAR(50) NULL,
           cdedtype       VARCHAR(50) NULL,
           lapply         INT NULL,
           ndedamt        DECIMAL(16, 2) NULL,
           nytdmin        DECIMAL(16, 2) NULL,
           nytdmax        DECIMAL(16, 2) NULL,
           ndedlimit      DECIMAL(16, 2) NULL,
           nytdded        DECIMAL(16, 2) NULL,
           cshortdesc     VARCHAR(50) NULL,
           AM_nSortNo     INT,
           AM_cReportUser VARCHAR(50),
           AM_cCompany    VARCHAR(50),
           AM_cTitle      VARCHAR(50),
           paramStr       VARCHAR(512)
        )

      INSERT #treport
             (
			 xsortby,
              cempno,
              clname,
              cfname,
              employee_name,
              cdeptno,
              cssn,
              cdedcode,
              cdedtype,
              lapply,
              ndedamt,
              nytdmin,
              nytdmax,
              ndedlimit,
              nytdded,
              cshortdesc,              
              AM_nSortNo,
              AM_cReportUser,
              AM_cCompany,
              AM_cTitle,
              paramStr)
      SELECT mast.ssn AS employee_number,
             mast.ssn AS employee_number,
             isnull(mast.last_name, '') AS clname,
             isnull(mast.first_name, '') AS cfname,
             concat((isnull(concat(mast.last_name, ', '), '')), isnull(mast.first_name, ''), (isnull(concat(' ', mast.middle_initial), ''))) AS
             employee_name
             ,
             NULL AS cdeptno,
             CASE
               WHEN LEN(isnull(mast.SSN, '')) > 8 THEN
                 STUFF((STUFF(mast.SSN, 4, 0, '-')), 7, 0, '-')
               ELSE
                 mast.SSN
             END AS SSN,
             #tmpKeys.ded_class,
             #tmpKeys.ded_type,
              #tmpKeys.ded_active,
             #tmpKeys.ded_amount,
             #tmpKeys.ded_ytdmin,
             #tmpKeys.ded_ytdmax,
             #tmpKeys.ded_limit,
             #ded.ytd_amount,
             #tmpKeys.ded_description,
             0 AS AM_nSortNo,
             concat(isnull(usr.first_Name, ''), ' ', isnull(usr.last_name, '')) AS AM_cReportUser,
             eor.corp_name AS AM_cCompany,
             'Employee Deductions Listing' AS AM_cTitle,
             CASE
               WHEN @P_PrintParams = 1 THEN
                 @ParamStr
               ELSE
                 ''
             END
      FROM   #tmpKeys
             INNER JOIN CapsPay.Eo_Eor_Employee eor_emp					ON #tmpKeys.ideor_employee = eor_emp.Eor_Employee_Id
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast				ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.Aa_Eor eor								ON eor_emp.Eor_Id = eor.Eor_Id
             LEFT JOIN #ded												ON #tmpKeys.ideor_employee = #ded.ideor_employee
																		AND #tmpKeys.ded_category = #ded.ded_category
																		AND #tmpKeys.ded_class = #ded.ded_class
             LEFT JOIN CapsPay.Sys_Security_User usr					ON usr.Security_User_Id = @P_UserID
      WHERE  @P_Radio_Button = 'No'
              OR (@P_Radio_Button = 'Yes'
                  AND #ded.ytd_amount != 0)

      --
      --  final	summaraized and sorted resultset
      --
      SELECT CASE @P_Aggregate_By
               WHEN 'Employee Number' THEN
                 cempno
               WHEN 'Employee Name' THEN
                 employee_name
               WHEN 'Deduction Code, Employee Nunber' THEN
                 cdedcode
               WHEN 'Deduction Code, Employee Name' THEN
                 cdedcode
               WHEN 'Deduction Code' THEN
                 cdedcode
               ELSE
                 cempno
             END AS xsortby,
             cempno,
             clname,
             cfname,
             employee_name,
             cdeptno,
             cssn,
             cdedcode,
             cdedtype,
             lapply,
             ndedamt,
             nytdmin,
             nytdmax,
             ndedlimit,
             nytdded,
             cshortdesc,
             CASE @P_Aggregate_By
               WHEN 'Employee Number' THEN
                 1
               WHEN 'Employee Name' THEN
                 2
               WHEN 'Deduction Code, Employee Nunber' THEN
                 3
               WHEN 'Deduction Code, Employee Name' THEN
                 4
               WHEN 'Deduction Code' THEN
                 5
               ELSE
                 1
             END AS AM_nSortNo,
             AM_cReportUser,
             AM_cCompany,
             AM_cTitle,
             paramStr
      FROM   #treport
      ORDER  BY
        CASE @P_Aggregate_By
          WHEN 'Employee Number' THEN
            cempno
          WHEN 'Employee Name' THEN
            employee_name
          WHEN 'Deduction Code, Employee Nunber' THEN
            cdedcode
          WHEN 'Deduction Code, Employee Name' THEN
            cdedcode
          WHEN 'Deduction Code' THEN
            cdedcode
          ELSE
            cempno
        END,
        employee_name
  

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpKeys

      IF OBJECT_ID('tempdb..#ded') IS NOT NULL
        DROP TABLE #ded

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
		
	  IF OBJECT_ID('tempdb..#tmp_client_Id') IS NOT NULL
        DROP TABLE #tmp_client_Id

	  IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_Id
  END 


















