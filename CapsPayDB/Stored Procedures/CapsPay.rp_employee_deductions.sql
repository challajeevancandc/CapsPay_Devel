SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_employee_deductions] @pClient_from		   VARCHAR(50),
													@pClient_to         VARCHAR(50),
													@pProject_from	   VARCHAR(50),
													@pProject_to		VARCHAR(50),
													@pJob_from          VARCHAR(50),
													@pJob_to            VARCHAR(50),
													@pSSN_from          VARCHAR(50),
													@pSSN_to            VARCHAR(50),
													@pDeductionCode     VARCHAR(50),
													@pBatch_from        VARCHAR(50),
													@pBatch_to          VARCHAR(50),
													@pInvoice_from      VARCHAR(50),
													@pInvoice_to        VARCHAR(50),
													@pInvoiceGroup_from VARCHAR(50),
													@pInvoiceGroup_to   VARCHAR(50),
													@pInvoiceDate_from  VARCHAR(50),
													@pInvoiceDate_to    VARCHAR(50),
													@pYear              VARCHAR(50),
													@pRadioButton       VARCHAR(50),-- suppress 0 earnings
													@pAggregateBy       VARCHAR(50),
													@pPrintParams       SMALLINT,
													@peor               BIGINT,
													@pUserId            BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
    --Handling empty string and zeoroes
    IF @pClient_from = ''
        SET @pClient_from = NULL;
    IF @pClient_to = ''
        SET @pClient_to = NULL;
    IF @pProject_from = ''
        SET @pProject_from = NULL;
    IF @pProject_to = ''
        SET @pProject_to = NULL;
    IF @pJob_from = ''
        SET @pJob_from = NULL;
    IF @pJob_to = ''
        SET @pJob_to = NULL;
    IF @pSSN_from = ''
        SET @pSSN_from = NULL;
    IF @pSSN_to = ''
        SET @pSSN_to = NULL;
    IF @pDeductionCode = ''
        SET @pDeductionCode = NULL;
    IF @pBatch_from = ''
        SET @pBatch_from = NULL;
    IF @pBatch_to = ''
        SET @pBatch_to = NULL;
    IF @pInvoice_from = ''
        SET @pInvoice_from = NULL;
    IF @pInvoice_to = ''
        SET @pInvoice_to = NULL;
    IF @pInvoiceGroup_from = ''
        SET @pInvoiceGroup_from = NULL;
    IF @pInvoiceGroup_to = ''
        SET @pInvoiceGroup_to = NULL;
    IF @pInvoiceDate_from = ''
        SET @pInvoiceDate_from = NULL;
    IF @pInvoiceDate_to = ''
        SET @pInvoiceDate_to = NULL;
    IF @pYear = ''
        SET @pYear = NULL;
    

      --  ---------------------------				
      --  Development
      --  ---------------------------
      DECLARE @ParamStr VARCHAR(MAX)
	  DECLARE @Sql			 NVARCHAR(MAX)

      IF ISNULL(CONVERT(VARCHAR, @peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @pClient_from = NULL
            SET @pProject_from = NULL
            SET @pJob_from = NULL
            SET @pJob_to = NULL
            SET @pSSN_from = NULL
            SET @pSSN_to = NULL
            SET @pDeductionCode = NULL
            SET @pBatch_from = NULL
            SET @pBatch_to = NULL
            SET @pInvoice_from = NULL
            SET @pInvoice_to = NULL
            SET @pInvoiceDate_from = NULL
            SET @pInvoiceDate_to = NULL
            SET @pYear = NULL
            SET @pRadioButton = NULL
            SET @pAggregateBy = 'Employee Number'
            SET @peor = 1
            SET @pUserId = 8
        END

      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      --  if year is null, set to current year
      IF @pYear IS NULL
        SET @pYear = YEAR(GETDATE())

      --  if suppress 0 earnings is null, set it to 'No'
      IF @pRadioButton IS NULL
        SET @pRadioButton = 'No'

      --  --------------------------
      --  Parameter/criteria string
      --  --------------------------
      SET @ParamStr = ''


      IF @pJob_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Job: ', @pJob_from)

            IF @pJob_to IS NOT NULL
               AND @pJob_to != @pJob_from
              SET @ParamStr = CONCAT(@ParamStr, ' to ', @pJob_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pSSN_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'SSN: ', @pSSN_from)

            IF @pSSN_to IS NOT NULL
               AND @pSSN_to != @pSSN_from
              SET @ParamStr = CONCAT(@ParamStr, ' to ', @pSSN_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pDeductionCode IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr, 'Deduction: ', @pDeductionCode, ';    ')

      IF @pBatch_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Batch: ', @pBatch_from)

            IF @pBatch_to IS NOT NULL
               AND @pBatch_to != @pBatch_from
              SET @ParamStr = CONCAT(@ParamStr, ' to ', @pBatch_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pInvoiceGroup_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Invoice Group: ', @pInvoiceGroup_from)

            IF @pInvoiceGroup_to IS NOT NULL
               AND @pInvoiceGroup_to != @pInvoiceGroup_from
              SET @ParamStr = CONCAT(@ParamStr, ' to ', @pInvoiceGroup_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pInvoice_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Invoice: ', @pInvoice_from)

            IF @pInvoice_to IS NOT NULL
               AND @pInvoice_to != @pInvoice_from
              SET @ParamStr = CONCAT(@ParamStr, ' to ', @pInvoice_to, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Invoice Date: ', FORMAT(CONVERT(DATE, @pInvoiceDate_from), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @ParamStr = CONCAT(@ParamStr, ' to ', FORMAT(CONVERT(DATE, @pInvoiceDate_to),  'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pYear IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr, 'Year: ', @pYear, ';    ')

      IF @pYear IS NULL
        SET @ParamStr = CONCAT(@ParamStr, 'Year: ', CAST(YEAR(GETDATE()) AS CHAR), ';    ')

      IF @pRadioButton IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr, 'Suppress 0 earnings: ', @pRadioButton, ';    ')

      IF @pAggregateBy IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr, 'Aggregate By: ', @pAggregateBy, ';    ')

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

	  IF @pClient_from IS NOT NULL
        BEGIN

	  SET @Sql='INSERT INTO #tmp_client_id Select '
	           + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END
	  CREATE TABLE #tmp_project_id
	    (
	       project_id INT
	    )

	  IF @pProject_from IS NOT NULL
        BEGIN

	  SET @Sql='INSERT INTO #tmp_project_id Select '
	           + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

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
			 emp_ded.is_active AS ded_active,
             MAX(emp_ded.calc_rate) AS ded_amount,
             MAX(emp_ded.net_check_min) AS net_check_min,
			  CASE
               WHEN MAX(dedType.cap_ytd_amt) > 0 THEN 
					MAX(dedType.cap_ytd_amt) 
               ELSE
                    MAX(emp_ded.cap_ytd_amt)
             END  AS cap_ytd_amt,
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
      WHERE  eor_emp.Eor_Id = @peor
             AND dedClass.description = ISNULL(@pDeductionCode, dedClass.description)
             AND YEAR(emp_ded.effective_date) >= ISNULL(@pYear, YEAR(emp_ded.effective_date))
             AND ( @pClient_from IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
			 AND ( @pProject_from IS NULL
                              OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_project_id)) )
             AND proj.job_number >= ISNULL(@pJob_from, proj.job_number)
             AND proj.job_number <= ISNULL(@pJob_to, proj.job_number)
             AND mast.ssn >= ISNULL(@pSSN_from, mast.ssn)
             AND mast.ssn <= ISNULL(@pSSN_to, mast.ssn)
             AND batch.Batch_Id >= ISNULL(@pBatch_from, batch.Batch_Id)
             AND batch.Batch_Id <= ISNULL(@pBatch_to, batch.Batch_Id)
             AND inv.Invoice_Group_Id >= ISNULL(@pInvoiceGroup_from, inv.Invoice_Group_Id)
             AND inv.Invoice_Group_Id <= ISNULL(@pInvoiceGroup_to, inv.Invoice_Group_Id)
             AND inv_grp.pay_date >= ISNULL(@pInvoiceDate_from, inv_grp.pay_date)
             AND inv_grp.pay_date <= ISNULL(@pInvoiceDate_to, inv_grp.pay_date)
             AND inv.invoice_num >= ISNULL(@pInvoice_from, inv.invoice_num)
             AND inv.invoice_num <= ISNULL(@pInvoice_to, inv.invoice_num)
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
             CONCAT(MAX(garnType.garnishment_type), ISNULL(CONCAT(' - ', MAX(empGarn.state)), '')),
             'n/a',
			 empGarn.is_active AS ded_active,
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
      WHERE  eor_emp.Eor_Id = @peor
             AND garnType.garnishment_type = ISNULL(@pDeductionCode, garnType.garnishment_type)
             AND YEAR(empGarn.effective_date) <= ISNULL(@pYear, YEAR(empGarn.effective_date))
             AND ( @pClient_from IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
			 AND ( @pProject_from IS NULL
                              OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_project_id)) )
             AND proj.job_number >= ISNULL(@pJob_from, proj.job_number)
             AND proj.job_number <= ISNULL(@pJob_to, proj.job_number)
             AND mast.ssn >= ISNULL(@pSSN_from, mast.ssn)
             AND mast.ssn <= ISNULL(@pSSN_to, mast.ssn)
             AND batch.Batch_Id >= ISNULL(@pBatch_from, batch.Batch_Id)
             AND batch.Batch_Id <= ISNULL(@pBatch_to, batch.Batch_Id)
             AND inv.Invoice_Group_Id >= ISNULL(@pInvoiceGroup_from, inv.Invoice_Group_Id)
             AND inv.Invoice_Group_Id <= ISNULL(@pInvoiceGroup_to, inv.Invoice_Group_Id)
             AND inv_grp.pay_date >= ISNULL(@pInvoiceDate_from, inv_grp.pay_date)
             AND inv_grp.pay_date <= ISNULL(@pInvoiceDate_to, inv_grp.pay_date)
             AND inv.invoice_num >= ISNULL(@pInvoice_from, inv.invoice_num)
             AND inv.invoice_num <= ISNULL(@pInvoice_to, inv.invoice_num)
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
			  empTrust.is_active AS ded_active,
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
      WHERE  eor_emp.Eor_Id = @peor
             AND (@pDeductionCode = 'Minor Trust'
                   OR @pDeductionCode IS NULL)
             AND YEAR(empTrust.effective_date) <= ISNULL(@pYear, YEAR(empTrust.effective_date))
             AND ( @pClient_from IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
			 AND ( @pProject_from IS NULL
                              OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_project_id)) )
             AND proj.job_number >= ISNULL(@pJob_from, proj.job_number)
             AND proj.job_number <= ISNULL(@pJob_to, proj.job_number)
             AND mast.ssn >= ISNULL(@pSSN_from, mast.ssn)
             AND mast.ssn <= ISNULL(@pSSN_to, mast.ssn)
             AND batch.Batch_Id >= ISNULL(@pBatch_from, batch.Batch_Id)
             AND batch.Batch_Id <= ISNULL(@pBatch_to, batch.Batch_Id)
             AND inv.Invoice_Group_Id >= ISNULL(@pInvoiceGroup_from, inv.Invoice_Group_Id)
             AND inv.Invoice_Group_Id <= ISNULL(@pInvoiceGroup_to, inv.Invoice_Group_Id)
             AND inv_grp.pay_date >= ISNULL(@pInvoiceDate_from, inv_grp.pay_date)
             AND inv_grp.pay_date <= ISNULL(@pInvoiceDate_to, inv_grp.pay_date)
             AND inv.invoice_num >= ISNULL(@pInvoice_from, inv.invoice_num)
             AND inv.invoice_num <= ISNULL(@pInvoice_to, inv.invoice_num)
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
             SUM(ISNULL(ded.amount, 0))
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
             AND YEAR(inv_grp.pay_date) = @pYear
	  GROUP BY #tmpKeys.ideor_employee,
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
             SUM(ISNULL(ded.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Deduction ded					ON #tmpKeys.idDeduction = ded.Eor_Employee_Garnishment_Id
																	AND ded.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet					ON ded.Pay_Sheet_Id = sheet.Pay_Sheet_Id
																	AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp			ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																	AND inv_grp.Is_Deleted = 0
      WHERE  #tmpKeys.ded_category = 'G'
             AND YEAR(inv_grp.pay_date) = @pYear
	  GROUP BY #tmpKeys.ideor_employee,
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
             SUM(ISNULL(ded.amount, 0))
      FROM   #tmpKeys
             INNER JOIN CapsPay.Ps_Deduction ded					ON #tmpKeys.idDeduction = ded.Eor_Employee_Minor_Trust_Fund_Id 
																	AND ded.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet sheet					ON ded.Pay_Sheet_Id = sheet.Pay_Sheet_Id
																	AND sheet.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp			ON sheet.Invoice_Group_Id = inv_grp.Invoice_Group_Id
																	AND inv_grp.Is_Deleted = 0
      WHERE  #tmpKeys.ded_category = 'T'
             AND YEAR(inv_grp.pay_date) = @pYear
	  GROUP BY #tmpKeys.ideor_employee,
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
             ISNULL(mast.last_name, '') AS clname,
             ISNULL(mast.first_name, '') AS cfname,
             CONCAT((ISNULL(CONCAT(mast.last_name, ', '), '')), ISNULL(mast.first_name, ''), (ISNULL(CONCAT(' ', mast.middle_initial), ''))) AS
             employee_name
             ,
             NULL AS cdeptno,
             CASE
               WHEN LEN(ISNULL(mast.SSN, '')) > 8 THEN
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
             CONCAT(ISNULL(usr.first_Name, ''), ' ', ISNULL(usr.last_name, '')) AS AM_cReportUser,
             eor.corp_name AS AM_cCompany,
             'Employee Deductions Listing' AS AM_cTitle,
             CASE
               WHEN @pPrintParams = 1 THEN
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
             LEFT JOIN CapsPay.Sys_Security_User usr					ON usr.Security_User_Id = @pUserId
      WHERE  @pRadioButton = 'No'
              OR (@pRadioButton = 'Yes'
                  AND #ded.ytd_amount != 0)

      --
      --  final	summaraized and sorted resultset
      --
      SELECT CASE @pAggregateBy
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
             CASE @pAggregateBy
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
        CASE @pAggregateBy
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




















