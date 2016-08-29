SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_aegempdedlim]		@P_Client_Id		VARCHAR(MAX),           -- Customer or Client Number
													@P_Invoice_From		VARCHAR(50),        -- Invoice number
													@P_Invoice_To		VARCHAR(50),          -- Invoice number
													@P_Project_Id		VARCHAR(MAX),            -- Job number
													@P_Batch_From		VARCHAR(50),            -- Transaction or Batch number
													@P_Batch_To			VARCHAR(50),              -- Transaction or Batch number
													@P_SSN_From			VARCHAR(50),              -- Employee number
													@P_SSN_To			VARCHAR(50),                -- Employee number
													@P_Invoice_Date_From  VARCHAR(50),    -- invoice date
													@P_Invoice_Date_To	VARCHAR(50),      -- invoice date
											-- Regular parameters
													@P_Sort_By			VARCHAR(50),                -- Sort by
													@P_Eor				BIGINT,                 -- peor
													@P_User_Id			BIGINT,                 -- User running report
													@P_Print_Params		SMALLINT                -- Report parameters
 
AS
BEGIN
 SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

 /*  exec rp_aegempdedlim 
   NULL,           -- Customer or Client Number
   NULL,           -- Customer or Client Number
   '1000499214',           -- Invoice number
   '1000499214',           -- Invoice number
   NULL,  -- Job number
   NULL,  -- Job number
   NULL,  -- Transaction or Batch number
   NULL,  -- Transaction or Batch number
   NULL,  -- Employee number
   NULL,  -- Employee number
   NULL,   -- invoice date
   NULL,   -- invoice date
   NULL,  -- Sort by
   1,		-- peor
   6737,  -- User running report
   1		-- PARAMS 1/0
   */
--
-- History:     06/07/2012 - Elian Hasrouni
--              Created SP
--
--              07/05/2012 - Elian Hasrouni
--              Change SSN to SSN_last_4
--
--              07/25/2012 - Elian Hasrouni
--              Add column prod_job_num for cpono
--
-- --------------------------------------------------------------------------------
-- Drop temp tables
   IF object_id('tempdb..#tAmountsEmp') IS NOT NULL
      DROP TABLE   #tAmountsEmp
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
   IF object_id('tempdb..#tFinal') IS NOT NULL
      DROP TABLE   #tFinal
   IF object_id('tempdb..#tmp_client_id') IS NOT NULL
	  DROP TABLE   #tmp_client_id
   IF object_id('tempdb..#tmp_project_id') IS NOT NULL
	  DROP TABLE   #tmp_project_id
   IF object_id('tempdb..#tmpKeys') IS NOT NULL
	  DROP TABLE   #tmpKeys
--  -----------------------------------
--  Parameter/criteria string
--  -----------------------------------
		  DECLARE @ParamStr VARCHAR(MAX)
	      DECLARE @Sql NVARCHAR(Max);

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


   SET @ParamStr = '' 
   IF @P_Eor IS NOT NULL 
      SET @ParamStr = CONCAT(@ParamStr, 'Corp: ',(SELECT  corp_name  FROM  CapsPay.Aa_Eor  WHERE  Eor_Id  =  @P_Eor), ';    ')   
   IF @P_Invoice_From IS NOT NULL 
   BEGIN
      SET @ParamStr = CONCAT(@ParamStr, 'Invoice #: ',@P_Invoice_From ) 
      IF @P_Invoice_To IS NOT NULL AND @P_Invoice_To != @P_Invoice_From 
         SET @ParamStr = CONCAT(@ParamStr, ' to ',@P_Invoice_To, ';    ' ) 
   ELSE 
      SET @ParamStr = CONCAT(@ParamStr, ';    ')  
   END 
   IF @P_Batch_From IS NOT NULL 
   BEGIN
      SET @ParamStr = CONCAT(@ParamStr, 'Batch #: ',@P_Batch_From ) 
      IF @P_Project_Id IS NOT NULL AND @P_Batch_To != @P_Batch_From 
         SET @ParamStr = CONCAT(@ParamStr, ' to ',@P_Batch_To, ';    ' ) 
   ELSE 
      SET @ParamStr = CONCAT(@ParamStr, ';    ' ) 
   END 
   IF @P_SSN_From IS NOT NULL 
   BEGIN
      SET @ParamStr = CONCAT(@ParamStr, 'Employee #: ',@P_SSN_From ) 
      IF @P_SSN_To IS NOT NULL AND @P_SSN_To != @P_SSN_From 
         SET @ParamStr = CONCAT(@ParamStr, ' to ',@P_SSN_To, ';    ' ) 
   ELSE 
      SET @ParamStr = CONCAT(@ParamStr, ';    '  )
   END 
   IF @P_Invoice_Date_From IS NOT NULL 
   BEGIN
      SET @ParamStr = CONCAT(@ParamStr, 'Invoice Date: ',@P_Invoice_Date_From) --CONVERT(VARCHAR, CONVERT(DATETIME,@P_Invoice_Date_From),100) ) 
      IF @P_Invoice_Date_To IS NOT NULL AND @P_Invoice_Date_To != @P_Invoice_Date_From 
         SET @ParamStr = CONCAT(@ParamStr, ' to ',@P_Invoice_Date_To) --CONVERT(VARCHAR, CONVERT(DATETIME,@P_Invoice_Date_To),100), ';    ')  
   ELSE 
      SET @ParamStr = CONCAT(@ParamStr, ';    ' ) 
   END 
   IF @P_Sort_By IS NOT NULL 
      SET @ParamStr = CONCAT(@ParamStr, 'Sort By: ',@P_Sort_By)   
ELSE 
   SET @ParamStr = CONCAT(@ParamStr, ';    ')  



--Keys
	CREATE TABLE #tmpKeys
		(	
		idpay_sheet		BIGINT,
		ideor_employee	INT,
		idclient		INT,
		idproject		INT
		)

-- amounts per employee or YTD amounts.
   CREATE TABLE #tAmountsEmp
   (
      idPay_sheet  BIGINT,
      idEor_employee  BIGINT,
      deduction_type  VARCHAR(50),
      description  VARCHAR(50),
      nytdded  DECIMAL(16,2),
      ndedlimit  DECIMAL(16,2),
      period  VARCHAR(10)
   )


--Find Keys
	INSERT INTO #tmpKeys(
		idpay_sheet,
		ideor_employee,
		idclient,
		idproject)
		SELECT		tcHed.Pay_Sheet_Id		AS idpay_sheet,
					tcHed.Eor_Employee_Id	as ideor_employee,
					inv_grp.Client_Id		AS idclient,
					inv_grp.Project_Id		AS idproject
		FROM		CapsPay.Pa_Batch batch 
		INNER JOIN	CapsPay.Pr_Invoice inv		on batch.Invoice_Id = inv.Invoice_Id		
												and inv.Is_Deleted = 0
		INNER JOIN	CapsPay.Pr_Invoice_Group inv_grp		ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
															and inv_grp.Is_Deleted = 0
		INNER JOIN  CapsPay.Tc_Timecard_Header tcHed		on batch.Batch_Id = tcHed.Batch_id	
															and tcHed.Is_Deleted = 0
		INNER JOIN	CapsPay.Eo_Eor_Employee eor				on tcHed.Eor_Employee_Id = eor.Eor_Employee_Id
		INNER JOIN	CapsPay.Eo_Eor_Employee_Master mast		on eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
		INNER JOIN	CapsPay.Cl_Client clc					on inv_grp.Client_Id = clc.Client_Id
		INNER JOIN  CapsPay.Cl_Project clp					on inv_grp.Project_Id = clp.Project_Id
		WHERE inv_grp.Eor_Id = @P_Eor
			AND mast.SSN BETWEEN ISNULL(@P_SSN_From,mast.SSN) AND ISNULL(@P_SSN_To,mast.SSN)
			AND (@P_Client_Id IS NULL
                                   OR (clc.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                             AND (@P_Project_Id IS NULL
                                  OR (clp.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
			AND inv.invoice_num BETWEEN ISNULL(@P_Invoice_From,inv.invoice_num) AND ISNULL(@P_Invoice_To,inv.invoice_num)
			AND batch.Batch_Id BETWEEN ISNULL(@P_Batch_From,batch.Batch_Id) AND ISNULL(@P_Batch_To,batch.Batch_Id)
			AND inv_grp.pay_date BETWEEN ISNULL(@P_Invoice_Date_From,inv_grp.pay_date) AND ISNULL(@P_Invoice_Date_To,inv_grp.pay_date)																	
		
   INSERT INTO #tAmountsEmp(idPay_sheet,
    idEor_employee,
    deduction_type,
    description,
    nytdded,
    ndedlimit,
    period) 
-- YTD amounts together
-- YTD amounts deductions, limits and period
   SELECT		ded.idpay_sheet, 
				ded.ideor_employee, 
				ded.deduction_type, 
				ded.description, 
				ded.nytdded, 
				ISNULL(lim.ndedlimit,0) AS ndedlimit, 
				ISNULL(lim.period,'A') AS period
   FROM		
   (SELECT		pps.Pay_Sheet_Id			AS idpay_sheet,
				eorem.Eor_Employee_Id		AS ideor_employee,
				MAX(pdt.Deduction_Type_Id)	AS idDeduction_type,
				pdt.deduction_type,
				MAX(pdt.description) AS description,
				SUM(ISNULL(amount,0)) AS nytdded
      FROM				CapsPay.Tc_Timecard_Deduction ttd
      INNER JOIN		CapsPay.Pr_Deduction_Type pdt	ON ttd.Deduction_Type_Id = pdt.Deduction_Type_Id
														AND ttd.Is_Deleted = 0
														AND ttd.is_not_taken = 0
														AND pdt.Is_Deleted = 0
      INNER JOIN		Capspay.Tc_Timecard_Header tth	ON ttd.Timecard_Header_Id = tth.Timecard_Header_Id
														AND tth.Is_Deleted = 0
      INNER JOIN		CapsPay.Ps_Pay_Sheet pps		ON tth.Pay_Sheet_Id = pps.Pay_Sheet_Id
														AND pps.Is_Deleted = 0
      INNER JOIN		CapsPay.Eo_Eor_Employee eorem	ON pps.Eor_Employee_Id = eorem.Eor_Employee_Id
														AND eorem.Is_Deleted = 0
      WHERE				pps.pay_year = ISNULL(YEAR(GETDATE()),pps.pay_year)
      GROUP BY  
				pps.Pay_Sheet_Id,
				eorem.Eor_Employee_Id,
				pdt.deduction_type
	  )  ded
   LEFT JOIN(    
    -- Deductions limit and period
		SELECT DISTINCT			ed.Eor_Employee_Id		AS ideor_employee,
								ed.Deduction_Type_Id	AS idDeduction_type,
								pdt.deduction_type,
								pdt.description,
								CASE 
									ed.cap_ytd_amt 
								WHEN 
									0 
								THEN 
									ed.cap_lifetime_amt 
								ELSE 
									ed.cap_ytd_amt 
								END						AS ndedlimit,
								CASE 
									ed.cap_ytd_amt 
								WHEN 
									0 
								THEN 
									'Y' 
								ELSE 
									'A' 
														END AS period
									FROM						CapsPay.Eo_Eor_Employee_Deduction ed
									INNER JOIN					CapsPay.Pr_Deduction_Type pdt	      ON ed.Deduction_Type_Id = pdt.Deduction_Type_Id
	WHERE pdt.Is_Deleted = 0) lim		ON ded.ideor_employee = lim.ideor_employee
									AND ded.idDeduction_type = lim.idDeduction_type
   UNION ALL
-- YTD amounts garnishments
   SELECT		psd.Pay_Sheet_Id			AS idpay_sheet,
				eg.Eor_Employee_Id			AS ideor_employee,
				garnType.garnishment_type	AS deduction_type,
				MAX(eg.identifier)			AS description,
				SUM(ISNULL(amount,0))		AS nytdded,
				ISNULL(SUM(eg.amt_due),0)	AS ndedlimit,
				ISNULL(MAX(eg.pay_cycle),'A') AS period
   FROM				CapsPay.Ps_Deduction psd
   INNER JOIN		CapsPay.Eo_Eor_Employee_Garnishment eg			ON psd.Eor_Employee_Garnishment_Id = eg.Eor_Employee_Garnishment_Id
																	AND eg.Is_Deleted = 0
																	AND psd.Is_Deleted = 0
   INNER JOIN		CapsPay.Pr_Garnishment_Type garnType			on eg.Garnishment_Type_Id = garnType.Garnishment_Type_Id
   INNER JOIN		CapsPay.Eo_Eor_Employee eorem					ON eg.Eor_Employee_Id = eorem.Eor_Employee_Id
																	AND eorem.Is_Deleted = 0
   GROUP BY		psd.Pay_Sheet_Id,
				eg.Eor_Employee_Id,
				garnType.garnishment_type
   
   UNION ALL   
-- YTD amounts minor trust fund
   SELECT		MAX(psd.Pay_Sheet_Id)		AS idpay_sheet,
				emtf.Eor_Employee_Id		AS ideor_employee,
				'MINOR TRUST'				AS deduction_type,
				'MINOR TRUST'				AS description,
				SUM(ISNULL(amount,0))		AS nytdded,
				0.00						AS ndedlimit,
				'N/A'						AS period
   FROM					CapsPay.Ps_Deduction psd
   INNER JOIN			CapsPay.Eo_Eor_Employee_Minor_Trust_Fund emtf		ON psd.Eor_Employee_Minor_Trust_Fund_Id = emtf.Eor_Employee_Minor_Trust_Fund_Id
																			AND emtf.Is_Deleted = 0
																			AND psd.Is_Deleted = 0
   INNER JOIN			CapsPay.Ps_Pay_Sheet pps							ON psd.Pay_Sheet_Id = pps.Pay_Sheet_Id
																			AND pps.Is_Deleted = 0
   INNER JOIN			CapsPay.Eo_Eor_Employee eorem						ON emtf.Eor_Employee_Id = eorem.Eor_Employee_Id
																			AND eorem.Is_Deleted = 0
   GROUP BY  emtf.Eor_Employee_Id
			 
   

-- Create table tWorking
   CREATE TABLE #tWorking
   (
      cjobno  VARCHAR(50),
      ccompany  VARCHAR(100),
      cjobname  VARCHAR(50),
      cjobprod  VARCHAR(50),
      cempname  VARCHAR(50),
      cssn  VARCHAR(15),
      cpono  VARCHAR(50),
      cstatus  VARCHAR(10),
      cfedid  VARCHAR(20),
      cempno  VARCHAR(20),
      cempyco  VARCHAR(50),
      idpay_sheet  BIGINT,
      idEor_employee  BIGINT,
      ideor  BIGINT,
      idProject  BIGINT,
      idClient  BIGINT,
      idBatch  BIGINT,
      invoice_date  DATE,
      invoice_num  VARCHAR(15),    
    
-- additional columns for AM variables    
      AM_cReportUser  VARCHAR(50),
      AM_cCompany  VARCHAR(100),
      AM_cTitle  VARCHAR(50),
      paramStr  VARCHAR(255)
   ) 
-- Create working table
   INSERT INTO #tWorking
		(cjobno,
		ccompany,
		cjobname,
		cjobprod,
		cempname,
		cssn,
		cpono,
		cstatus,
		cfedid,
		cempno,
		cempyco,
		idpay_sheet,
		idEor_employee,
		ideor,
		idProject,
		idClient,
		idBatch,
		invoice_date,
		invoice_num,   
		-- additional columns for AM variables
		AM_cReportUser,
		AM_cCompany,
		AM_cTitle,
		paramStr)
	SELECT DISTINCT		clp.job_number				AS cjobno,
						clc.client_name				AS company,
						clp.proj_name				AS cjobname,
						contType.contract_type		AS cjobprod,
						CONCAT(mast.last_name, ', ',mast.first_name, ', ',mast.middle_initial) AS cempname,
						CONCAT('xxx','-','xx','-',ISNULL(right(mast.ssn,4),'xxxx')) AS cssn,
						clcpjn.prod_job_num			AS cpono,
						eorem.status				AS cstatus,
						NULL						AS cfedid,
						NULL						AS cempno,
						NULL						AS cempyco,
						pps.Pay_Sheet_Id			AS idpay_sheet,
						eorem.Eor_Employee_Id		AS ideor_employee,
						prig.Eor_Id					AS ideor,
						clp.Project_Id				AS idProject,
						clc.Client_Id				AS idClient,
						pab.Batch_Id				AS idBatch,
						prig.pay_date				AS invoice_date,
						pri.invoice_num,
						CONCAT(ISNULL(ss_user.first_Name, ''),' ',ISNULL(ss_user.last_name, '')) AS AM_cReportUser,
						eor.corp_name AS AM_cCompany,
						'Employee Deduction Limit (AEG)' AS AM_cTitle,
						CASE 
							WHEN 
								@P_Print_Params = 1 
							THEN 
								@ParamStr 
							ELSE 
								'' 
						END AS paramStr
   FROM					CapsPay.Pr_Invoice_Group prig
   INNER JOIN			CapsPay.Pr_Invoice pri			ON prig.Invoice_Group_Id = pri.Invoice_Group_Id
														AND pri.Is_Deleted = 0
														AND prig.Is_Deleted = 0
   INNER JOIN			CapsPay.Pa_Batch pab			ON pri.Invoice_Id = pab.Invoice_Id
														AND pab.Is_Deleted = 0
   INNER JOIN			CapsPay.Cl_Client clc		    ON prig.Client_Id = clc.Client_Id
   INNER JOIN			CapsPay.Cl_Project clp			ON prig.Project_Id = clp.Project_Id
   LEFT JOIN			CapsPay.Cl_Client_Prod_Job_Num clcpjn	ON clp.Client_Prod_Job_Num_Id = clcpjn.Client_Prod_Job_Num_Id
   INNER JOIN			CapsPay.Hg_Contract_Type contType		on clp.Contract_Type_Id = contType.Contract_Type_Id																
   INNER JOIN			CapsPay.Ps_Pay_Sheet pps		ON prig.Invoice_Group_Id = pps.Invoice_Group_Id
														AND pps.Is_Deleted = 0
   INNER JOIN			CapsPay.Em_Project_Employee proj_emp	ON pps.Project_Employee_Id = proj_emp.Project_Employee_Id
																AND proj_emp.Is_Deleted = 0
   INNER JOIN			CapsPay.Em_Employee em			ON proj_emp.Employee_Id = em.Employee_Id
														AND em.Is_Deleted = 0
   INNER JOIN			CapsPay.Eo_Eor_Employee eorem	ON pps.Eor_Employee_Id = eorem.Eor_Employee_Id
														AND eorem.Is_Deleted = 0
   INNER JOIN			CapsPay.Eo_Eor_Employee_Master mast		on eorem.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
   INNER JOIN			CapsPay.Aa_Employee_Type emp_type		ON eorem.Employee_Type_Id = emp_type.Employee_Type_Id
																AND emp_type.Is_Deleted = 0
   LEFT OUTER JOIN		CapsPay.Eo_Eor_Loan_Out_Corp eorloc		ON eorem.Eor_Loan_Out_Corp_Id = eorloc.Eor_Loan_Out_Corp_Id
																AND eorloc.Is_Deleted = 0
   LEFT JOIN			CapsPay.Aa_Eor eor				ON prig.Eor_Id = eor.Eor_Id
														AND eor.Is_Deleted = 0
   LEFT JOIN			CapsPay.Ax_Office axo			ON pab.Office_Id = axo.Office_Id
														AND axo.Is_Deleted = 0
   LEFT JOIN			CapsPay.Sys_Security_User ss_user		ON ss_user.Security_User_Id = @P_User_Id
																AND ss_user.Is_Deleted = 0
   WHERE	prig.Eor_Id = @P_Eor
			AND mast.SSN BETWEEN ISNULL(@P_SSN_From,mast.SSN) AND ISNULL(@P_SSN_To,mast.SSN)
			AND (@P_Client_Id IS NULL
                                   OR (clc.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                             AND (@P_Project_Id IS NULL
                                  OR (clp.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
			AND pri.invoice_num BETWEEN ISNULL(@P_Invoice_From,pri.invoice_num) AND ISNULL(@P_Invoice_To,pri.invoice_num)
			AND pab.Batch_Id BETWEEN ISNULL(@P_Batch_From,pab.Batch_Id) AND ISNULL(@P_Batch_To,pab.Batch_Id)
			AND prig.pay_date BETWEEN ISNULL(@P_Invoice_Date_From,prig.pay_date) AND ISNULL(@P_Invoice_Date_To,prig.pay_date)

-- Create final report table
   CREATE TABLE #tFinal
		(
			caggregate		VARCHAR(50),      -- This is invoice --
			cjobno			VARCHAR(50),
			cinvtrans		VARCHAR(50),       -- This is probably batch number -- use pa_batch_am_trans
			dinvoice		DATE,               -- 
			dinvworkstart	DATE,          --
			dinvworkend		DATE,            --
			ccompany		VARCHAR(100),
			cjobname		VARCHAR(50),
			cpono			VARCHAR(50),          -- Unknown value in new system, set to null, reported in spreadsheet AEG-Missing-Columns.xsl
			cjobprod		VARCHAR(50),         -- Job type
			PayGroup		VARCHAR(50),         -- Probably from invoice pay group    
			cstatus			VARCHAR(25),          -- Employee Status
			cempno			VARCHAR(20),           -- Null, not used in original rpt
			cempname		VARCHAR(50),
			SSN				VARCHAR(15),
			cdedcode		VARCHAR(25),
			cshortdesc		VARCHAR(50),
			lapply			VARCHAR(25),            -- Null, not used in original rpt.
			nytdmax			DECIMAL(16,10),        -- Null, not used in original rpt    
			ndedlimit		DECIMAL(16,2),
			cdedtype		VARCHAR(25),          -- Deduction Rate, Null, not used in original rpt    
			ndedamt			DECIMAL(16,2),         -- Deduction Amount, Null, not used in original rpt    
			period			VARCHAR(10),
			nytdded			DECIMAL(16,2),        
			AM_cReportUser  VARCHAR(50),
			AM_cCompany		VARCHAR(100),
			AM_cTitle		VARCHAR(50),
			paramStr		VARCHAR(255)
		)
   INSERT INTO #tFinal
			(caggregate,      -- This is invoice --
			cjobno,
			cinvtrans,       -- This is probably batch number -- use pa_batch_am_trans
			dinvoice,         --
			dinvworkstart,    --
			dinvworkend,      --        
			ccompany,
			cjobname,
			cpono,            -- Unknown value in new system, set to null, reported in spreadsheet AEG-Missing-Columns.xsl
			cjobprod,         -- Job type
			PayGroup,         -- Probably from invoice pay group    
			cstatus,          -- Employee Status
			cempno,           -- Null, not used in original rpt
			cempname,
			SSN,
			cdedcode,
			cshortdesc,
			lapply,             -- Null, not used in original rpt.
			nytdmax,            -- Null, not used in original rpt    
			ndedlimit,
			cdedtype,           -- Deduction Rate, Null, not used in original rpt    
			ndedamt,            -- Deduction Amount, Null, not used in original rpt		    
			period,
			nytdded,
			AM_cReportUser,
			AM_cCompany,
			AM_cTitle,
			paramStr) 
	SELECT  tw.invoice_num,
			tw.cjobno,
			tw.idBatch AS cinvtrans,
			tw.invoice_date AS dinvoice,
			tMaxWork.work_start_date,
			tMaxWork.work_end_date,
			tw.ccompany,
			tw.cjobname,
			tw.cpono,               -- Added 7/25/2012
			tw.cjobprod,             -- Job type from tWorking
			'2' AS PayGroup,         -- Probably from invoice pay group    
			tw.cstatus,             -- Employee Status
			tw.cempno,
			tw.cempname,
			tw.cssn,
			ta.deduction_type AS cdedcode,
			ta.description AS cshortdesc,
			NULL AS lapply,
			NULL AS nytdmax,
			ISNULL(ta.ndedlimit,0),
			NULL AS cdedtype,
			NULL AS ndedamt,
			ISNULL(ta.period,'A'),
			ta.nytdded,
			tw.AM_cReportUser,
			tw.AM_cCompany,
			tw.AM_cTitle,
			tw.paramStr
   FROM				#tWorking tw
   INNER JOIN		#tAmountsEmp ta				ON tw.idEor_employee = ta.idEor_employee
   INNER JOIN(
	  SELECT		ideor_employee,
					idclient,
					idproject,
					idpay_sheet,
					MIN(work_start_date)			AS work_start_date,
					MAX(work_end_date)				AS work_end_date
	  FROM 
	  (
	  select		#tmpKeys.ideor_employee,
					#tmpKeys.idclient,
					#tmpKeys.idproject,
					#tmpKeys.idPay_sheet,
					MIN(gross.work_start_date)		AS work_start_date,
					MAX(gross.work_end_date)		AS work_end_date
	  FROM				#tmpKeys
	  INNER JOIN		CapsPay.Tc_Timecard_Header tched		on #tmpKeys.idpay_sheet = tcHed.Pay_Sheet_Id
																and tcHed.Is_Deleted = 0
	  INNER JOIN		CapsPay.Tc_Timecard_Gross gross			on tched.Timecard_Header_Id = gross.Timecard_Header_Id
																and gross.Is_Deleted = 0
	  GROUP BY		#tmpKeys.ideor_employee,
					#tmpKeys.idclient,
					#tmpKeys.idproject,
					#tmpKeys.idPay_sheet
	  UNION ALL
	  select		#tmpKeys.ideor_employee,
					#tmpKeys.idclient,
					#tmpKeys.idproject,
					#tmpKeys.idPay_sheet,
					MIN(expense.Expense_date)		AS work_start_date,
					MIN(expense.Expense_date)		AS work_end_date
	  FROM				#tmpKeys
	  INNER JOIN		CapsPay.Tc_Timecard_Header tched		on #tmpKeys.idpay_sheet = tcHed.Pay_Sheet_Id
																and tcHed.Is_Deleted = 0
	  INNER JOIN		CapsPay.Tc_Expense expense			on tched.Timecard_Header_Id = expense.Timecard_Header_Id
																and expense.Is_Deleted = 0
	  GROUP BY		#tmpKeys.ideor_employee,
					#tmpKeys.idclient,
					#tmpKeys.idproject,
					#tmpKeys.idPay_sheet
	  UNION ALL
	  select		#tmpKeys.ideor_employee,
					#tmpKeys.idclient,
					#tmpKeys.idproject,
					#tmpKeys.idPay_sheet,
					MIN(other.Other_Pay_Date)		AS work_start_date,
					MIN(other.Other_Pay_Date)		AS work_end_date
	  FROM				#tmpKeys
	  INNER JOIN		CapsPay.Tc_Timecard_Header tched		on #tmpKeys.idpay_sheet = tcHed.Pay_Sheet_Id
																and tcHed.Is_Deleted = 0
	  INNER JOIN		CapsPay.Tc_Other_Pay other			on tched.Timecard_Header_Id = other.Timecard_Header_Id
																and other.Is_Deleted = 0
	  GROUP BY		#tmpKeys.ideor_employee,
					#tmpKeys.idclient,
					#tmpKeys.idproject,
					#tmpKeys.idPay_sheet
	  )zz
	  GROUP BY		ideor_employee,
					idclient,
					idproject,
					idpay_sheet
	  ) tMaxWork
   ON tw.idEor_employee = tMaxWork.ideor_employee
   AND tw.idpay_sheet = tMaxWork.idPay_sheet

   SELECT 
    caggregate,     
	cjobno,
	cinvtrans,      
	FORMAT(dinvoice,'M/d/yy') AS dinvoice,              
	FORMAT(dinvworkstart,'M/d/yy') AS dinvworkstart,       
	FORMAT(dinvworkend,'M/d/yy') AS dinvworkend,       
	ccompany,
	cjobname,
	cpono  ,        
	cjobprod,       
	PayGroup,       
	cstatus,        
	cempno,         
	cempname,
	SSN,
	cdedcode,
	cshortdesc,
	lapply,         
	nytdmax,     
	ndedlimit,
	cdedtype,       
	ndedamt,      
	period,
	nytdded,
	AM_cReportUser,
	AM_cCompany,
	AM_cTitle,
	paramStr
 FROM #tFinal
   ORDER BY cstatus,cdedcode,cempname,caggregate

-- Drop temp tables
   IF object_id('tempdb..#tAmountsEmp') IS NOT NULL
      DROP TABLE   #tAmountsEmp
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
   IF object_id('tempdb..#tFinal') IS NOT NULL
      DROP TABLE   #tFinal
   IF object_id('tempdb..#tmp_client_id') IS NOT NULL
	  DROP TABLE   #tmp_client_id
   IF object_id('tempdb..#tmp_project_id') IS NOT NULL
	  DROP TABLE   #tmp_project_id
   IF object_id('tempdb..#tmpKeys') IS NOT NULL
	  DROP TABLE   #tmpKeys
END














