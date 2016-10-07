SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE CapsPay.rp_casting_audit  @pOffice            VARCHAR(50),
                                         @pClient_from       VARCHAR(50),
                                         @pClient_to         VARCHAR(50),
                                         @pProject_from      VARCHAR(50),
                                         @pProject_to        VARCHAR(50),
                                         @pBatch_from        VARCHAR(50),
                                         @pBatch_to          VARCHAR(50),
                                         @pInvoice_from      VARCHAR(50),
                                         @pInvoice_to        VARCHAR(50),
                                         @pInvoiceGroup_from VARCHAR(50),
                                         @pInvoiceGroup_to   VARCHAR(50),
                                         @pInvoiceDate_from  VARCHAR(50),
                                         @pInvoiceDate_to    VARCHAR(50),
                                         @pWorkDate_from     VARCHAR(50),
                                         @pWorkDate_to       VARCHAR(50),
                                         @pPrintParams       SMALLINT,
                                         @peor               BIGINT,
                                         @pUserId            BIGINT
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	  
	--Handling empty string and zeoroes
     IF @pOffice = ''
        SET @pOffice = NULL;	
     IF @pClient_from = ''
        SET @pClient_from = NULL;	
     IF @pClient_to = ''
        SET @pClient_to = NULL;	
     IF @pProject_from = ''
        SET @pProject_from = NULL;	
     IF @pProject_to = ''
        SET @pProject_to = NULL;	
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
     IF @pWorkDate_from = ''
        SET @pWorkDate_from = NULL;	
     IF @pWorkDate_to = ''
        SET @pWorkDate_to = NULL;	

      -- --------------------------------------------------------------------------------
      --  ---------------------------
      --  Development
      --  ---------------------------
      DECLARE @ParamStr VARCHAR(MAX)
      DECLARE @IdOffice VARCHAR(8)
      DECLARE @Username VARCHAR(100)
      DECLARE @EOR VARCHAR(45)
      DECLARE @ReportTitle VARCHAR(30)
      DECLARE @SWGV_idodffice VARCHAR(MAX)
	 DECLARE @Sql NVARCHAR(MAX)

      IF ISNULL(CONVERT(VARCHAR, @peor), '') = '' -- running from CR, not Application
        BEGIN
            SET @pOffice = NULL
            SET @pClient_from = NULL
            SET @pClient_to = NULL
            SET @pProject_from = NULL
            SET @pProject_to = NULL
            SET @pBatch_from = NULL
            SET @pBatch_to = NULL
            SET @pInvoice_from = NULL
            SET @pInvoice_to = NULL
            SET @pInvoiceGroup_from = 383
            SET @pInvoiceGroup_to = 383
            SET @pInvoiceDate_from = NULL
            SET @pInvoiceDate_to = NULL
            SET @pWorkDate_from = NULL
            SET @pWorkDate_to = NULL
            SET @pPrintParams = 1
            SET @peor = '57' -- set to 57 when finished Dev - used for faster 'Database Verify'    
            SET @pUserId = 8
        END

    IF @pBatch_to IS NULL SET @pBatch_to = @pBatch_from
    IF @pInvoice_to IS NULL SET @pInvoice_to = @pInvoice_from
    IF @pInvoiceGroup_to IS NULL SET @pInvoiceGroup_to = @pInvoiceGroup_from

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

      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      --  --------------------------
      --  Parameter/criteria string
      --  --------------------------
      SET @ParamStr = ''

      IF @pOffice IS NOT NULL
        SET @ParamStr = CONCAT(@ParamStr, 'Office: ', @pOffice, ';    ')

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                              CONCAT(';', icl.Am_Customer_Num)
                                                                                       FROM   Capspay.Cl_Client icl
                                                                                       JOIN   #tmp_client_id tc ON tc.client_id = icl.Client_Id
                                                                                       ORDER  BY
                                                                                        CONCAT(';', icl.Am_Customer_Num)
                                                                                       FOR XML PATH ('')), 1, 1, '') AS Am_Customer_Num), ';    ')
        END

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Project: ', (SELECT STUFF((SELECT DISTINCT
                                                                                              CONCAT(';', icl.Proj_Name)
                                                                                       FROM   Capspay.Cl_Project icl
                                                                                       JOIN   #tmp_project_id tc ON tc.project_id = icl.Project_Id
                                                                                       ORDER  BY
                                                                                        CONCAT(';', icl.Proj_Name)
                                                                                       FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @pBatch_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Batch: ', @pBatch_From)

            IF @pBatch_To IS NOT NULL
               AND @pBatch_To != @pBatch_From
              SET @ParamStr = CONCAT(@ParamStr, ' to ', @pBatch_To, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pInvoiceGroup_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Invoice Group: ', @pInvoiceGroup_From)

            IF @pInvoiceGroup_To IS NOT NULL
               AND @pInvoiceGroup_To != @pInvoiceGroup_From
              SET @ParamStr = CONCAT(@ParamStr, ' to ', @pInvoiceGroup_To, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pInvoice_From IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Invoice: ', @pInvoice_From)

            IF @pInvoice_To IS NOT NULL
               AND @pInvoice_To != @pInvoice_From
              SET @ParamStr = CONCAT(@ParamStr, ' to ', @pInvoice_To, ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Invoice Date: ', FORMAT(CONVERT(DATE, @pInvoiceDate_from), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @ParamStr = CONCAT(@ParamStr, ' to ', FORMAT(CONVERT(DATE, @pInvoiceDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      IF @pWorkDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = CONCAT(@ParamStr, 'Work Date: ', FORMAT(CONVERT(DATE, @pWorkDate_from), 'MM/dd/yyyy'))

            IF @pWorkDate_to IS NOT NULL
               AND @pWorkDate_to != @pWorkDate_from
              SET @ParamStr = CONCAT(@ParamStr, ' to ', FORMAT(CONVERT(DATE, @pWorkDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = CONCAT(@ParamStr, ';    ')
        END

      --  --------------------------
      --  Variables, Temp tables 
      --  --------------------------
      SET @IdOffice = (SELECT Office_Id
                            FROM   CapsPay.Ax_Office
                            WHERE  Process_Center_Name = @pOffice
                                   AND Is_Deleted = 0)
      SET @Username = (SELECT CONCAT(ISNULL(usr.first_Name, ''), ' ', ISNULL(usr.last_name, ''))
                            FROM   CapsPay.sys_security_user usr
                            WHERE  usr.Security_User_Id = @pUserId)
      SET @EOR = (SELECT corp_name
                       FROM   CapsPay.Aa_Eor
                       WHERE  Eor_Id = @peor
                              AND Is_Deleted = 0)
      SET @ReportTitle = 'Casting Timecard Audit Listing'
	  

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
	  IF OBJECT_ID('tempdb..#pc_pay_card_gross') IS NOT NULL
        DROP TABLE #pc_pay_card_gross

      CREATE TABLE #treport
        (
           ccompany       VARCHAR(100),
           cjobno         VARCHAR(50),
           cjobname       VARCHAR(50),
           cinvno         VARCHAR(50),
           dinvoice       DATE,
           cinvtrans      VARCHAR(50),
           dweekend       DATE,
           cempname       VARCHAR(50),
           cperfesc       VARCHAR(200),
           cssn           VARCHAR(50),
           cfedid         VARCHAR(50),
           cempyco        VARCHAR(50),
           dworkstart     DATE,
           dworkend       DATE,
           cpaytype       VARCHAR(50),
           nunits         DECIMAL(16, 2),
           cpaydesc       VARCHAR(50),
           cP001lab       VARCHAR(50),
           cP005lab       VARCHAR(50),
           nP001paid      DECIMAL(16, 2),
           nP005paid      DECIMAL(16, 2),
           AM_cReportUser VARCHAR(50),
           AM_cCompany    VARCHAR(100),
           AM_cTitle      VARCHAR(50),
           paramStr       VARCHAR(512)
        )

	CREATE TABLE #pc_pay_card_gross
	(
		Eor_Employee_Id INT
		,Timecard_Header_Id BIGINT
		,Work_Start_Date DATE
		,Work_End_Date DATE
		,pay_units DECIMAL(9,2)
		,pay_amount DECIMAL(20,2)
		,Pay_type VARCHAR(20)
		,Description VARCHAR(40)
		,Occupation VARCHAR(255)
		,is_session BIT
	)



	--
	--Gross Amounts
	--


	INSERT #pc_pay_card_gross
	SELECT
		tched.Eor_Employee_Id
		,tched.Timecard_Header_Id
		,tcgross.Work_Start_Date
		,tcgross.Work_End_Date
		,tcgross.G_Hours AS pay_units
		,tcgross.G_Gross AS pay_amount
		,payType.Pay_type
		,payType.Description
		,hg.Description AS occupation
		,0 AS is_session
	FROM
						CapsPay.Pr_Invoice_Group prgroup
	INNER JOIN			CapsPay.Pr_Invoice inv		ON prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
													AND inv.Is_Deleted = 0
	INNER JOIN			CapsPay.Pa_Batch batch		ON inv.Invoice_Id = batch.Invoice_Id
													AND batch.is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Timecard_Header tched	ON batch.Batch_id = tched.Batch_Id		
															AND tched.Is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Timecard_Gross tcgross	ON tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
															AND tcgross.Is_Deleted = 0
	INNER JOIN			CapsPay.Pr_Pay_Type payType			ON tcgross.Pay_Type_Id = payType.Pay_Type_Id
	INNER JOIN			CapsPay.Ax_Office office			ON prgroup.Office_Id = office.Office_Id
	INNER JOIN			CapsPay.Cl_Project proj				ON prgroup.Project_Id = proj.Project_Id
	INNER JOIN			CapsPay.Cl_Client clc				ON proj.Client_Id = clc.Client_Id
	INNER JOIN			CapsPay.Hg_Schedule_Occupation hg	ON tcGross.Schedule_Occupation_Id = hg.Schedule_Occupation_Id
	WHERE  prgroup.Eor_Id = @peor
				 AND (@pInvoiceGroup_From IS NULL
					   OR (prgroup.Invoice_Group_Id >= @pInvoiceGroup_From
						   AND prgroup.Invoice_Group_Id <= @pInvoiceGroup_To))
				 AND (@pInvoice_From IS NULL
					   OR (inv.invoice_num >= @pInvoice_From
						   AND inv.invoice_num <= @pInvoice_To))
				 AND (@pBatch_From IS NULL
					   OR (batch.Batch_Id >= @pBatch_From
						   AND batch.Batch_Id <= @pBatch_To))
				 AND (@pInvoiceDate_from IS NULL
					   OR (prgroup.pay_date >= @pInvoiceDate_from
						   AND prgroup.pay_date <= @pInvoiceDate_to))
				 AND (@pWorkDate_from IS NULL
					   OR (tcgross.work_start_date >= @pWorkDate_from
						   AND tcgross.work_start_date <= @pWorkDate_to))
				 AND (@pOffice IS NULL
					   OR (prgroup.Office_Id = @SWGV_idodffice))
				 AND (@pClient_from IS NULL
					   OR (clc.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)))
				 AND (@pProject_from IS NULL
					   OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_project_id)))
				 --    AND (pCPJob_from IS NULL OR (cliProd.prod_job_num >= pCPJob_from AND cliProd.prod_job_num <= pCPJob_to))
				 AND (prgroup.is_sent_to_accounting = 1
					   OR ((@pInvoiceGroup_From IS NOT NULL
							AND @pInvoiceGroup_From = @pInvoiceGroup_To)
							OR (@pInvoice_From IS NOT NULL
								AND @pInvoice_From = @pInvoice_To)
							OR (@pBatch_From IS NOT NULL
								AND @pBatch_From = @pBatch_To)))
				 AND prgroup.Is_Deleted = 0
	INSERT #pc_pay_card_gross
	SELECT
		tched.Eor_Employee_Id
		,tched.Timecard_Header_Id
		,expense.Expense_Date AS Work_Start_Date
		,expense.Expense_Date AS Work_End_Date
		,1 AS pay_units
		,expense.Expense_Amount AS pay_amount
		,payType.Pay_type
		,payType.Description
		,'' AS occupation
		,1 AS is_session
	FROM
						CapsPay.Pr_Invoice_Group prgroup
	INNER JOIN			CapsPay.Pr_Invoice inv		ON prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
													AND inv.Is_Deleted = 0
	INNER JOIN			CapsPay.Pa_Batch batch		ON inv.Invoice_Id = batch.Invoice_Id
													AND batch.is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Timecard_Header tched	ON batch.Batch_id = tched.Batch_Id		
															AND tched.Is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Expense expense	ON tched.Timecard_Header_Id = expense.Timecard_Header_Id
															AND expense.Is_Deleted = 0
	INNER JOIN			CapsPay.Pr_Pay_Type payType			ON expense.Pay_Type_Id = payType.Pay_Type_Id
	INNER JOIN			CapsPay.Ax_Office office			ON prgroup.Office_Id = office.Office_Id
	INNER JOIN			CapsPay.Cl_Project proj				ON prgroup.Project_Id = proj.Project_Id
	INNER JOIN			CapsPay.Cl_Client clc				ON proj.Client_Id = clc.Client_Id
	WHERE  prgroup.Eor_Id = @peor
				 AND (@pInvoiceGroup_From IS NULL
					   OR (prgroup.Invoice_Group_Id >= @pInvoiceGroup_From
						   AND prgroup.Invoice_Group_Id <= @pInvoiceGroup_To))
				 AND (@pInvoice_From IS NULL
					   OR (inv.invoice_num >= @pInvoice_From
						   AND inv.invoice_num <= @pInvoice_To))
				 AND (@pBatch_From IS NULL
					   OR (batch.Batch_Id >= @pBatch_From
						   AND batch.Batch_Id <= @pBatch_To))
				 AND (@pInvoiceDate_from IS NULL
					   OR (prgroup.pay_date >= @pInvoiceDate_from
						   AND prgroup.pay_date <= @pInvoiceDate_to))
				 AND (@pWorkDate_from IS NULL
					   OR (Expense.expense_date >= @pWorkDate_from
						   AND Expense.expense_date <= @pWorkDate_to))
				 AND (@pOffice IS NULL
					   OR (prgroup.Office_Id = @SWGV_idodffice))
				 AND (@pClient_from IS NULL
					   OR (clc.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)))
				 AND (@pProject_from IS NULL
					   OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_project_id)))
				 --    AND (pCPJob_from IS NULL OR (cliProd.prod_job_num >= pCPJob_from AND cliProd.prod_job_num <= pCPJob_to))
				 AND (prgroup.is_sent_to_accounting = 1
					   OR ((@pInvoiceGroup_From IS NOT NULL
							AND @pInvoiceGroup_From = @pInvoiceGroup_To)
							OR (@pInvoice_From IS NOT NULL
								AND @pInvoice_From = @pInvoice_To)
							OR (@pBatch_From IS NOT NULL
								AND @pBatch_From = @pBatch_To)))
				 AND prgroup.Is_Deleted = 0
	INSERT #pc_pay_card_gross
	SELECT
		tched.Eor_Employee_Id
		,tched.Timecard_Header_Id
		,other.Other_Pay_Date AS Work_Start_Date
		,other.Other_Pay_Date AS Work_End_Date
		,1 AS pay_units
		,other.Other_Pay_Total_Gross AS pay_amount
		,payType.Pay_type
		,payType.Description
		,'' AS occupation
		,1 AS is_session
	FROM
						CapsPay.Pr_Invoice_Group prgroup
	INNER JOIN			CapsPay.Pr_Invoice inv		ON prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
													AND inv.Is_Deleted = 0
	INNER JOIN			CapsPay.Pa_Batch batch		ON inv.Invoice_Id = batch.Invoice_Id
													AND batch.is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Timecard_Header tched	ON batch.Batch_id = tched.Batch_Id		
															AND tched.Is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Other_Pay other	ON tched.Timecard_Header_Id = other.Timecard_Header_Id
															AND other.Is_Deleted = 0
	INNER JOIN			CapsPay.Pr_Pay_Type payType			ON other.Pay_Type_Id = payType.Pay_Type_Id
	INNER JOIN			CapsPay.Ax_Office office			ON prgroup.Office_Id = office.Office_Id
	INNER JOIN			CapsPay.Cl_Project proj				ON prgroup.Project_Id = proj.Project_Id
	INNER JOIN			CapsPay.Cl_Client clc				ON proj.Client_Id = clc.Client_Id
	WHERE  prgroup.Eor_Id = @peor
				 AND (@pInvoiceGroup_From IS NULL
					   OR (prgroup.Invoice_Group_Id >= @pInvoiceGroup_From
						   AND prgroup.Invoice_Group_Id <= @pInvoiceGroup_To))
				 AND (@pInvoice_From IS NULL
					   OR (inv.invoice_num >= @pInvoice_From
						   AND inv.invoice_num <= @pInvoice_To))
				 AND (@pBatch_From IS NULL
					   OR (batch.Batch_Id >= @pBatch_From
						   AND batch.Batch_Id <= @pBatch_To))
				 AND (@pInvoiceDate_from IS NULL
					   OR (prgroup.pay_date >= @pInvoiceDate_from
						   AND prgroup.pay_date <= @pInvoiceDate_to))
				 AND (@pWorkDate_from IS NULL
					   OR (other.Other_Pay_Date >= @pWorkDate_from
						   AND other.Other_Pay_Date <= @pWorkDate_to))
				 AND (@pOffice IS NULL
					   OR (prgroup.Office_Id = @SWGV_idodffice))
				 AND (@pClient_from IS NULL
					   OR (clc.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)))
				 AND (@pProject_from IS NULL
					   OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_project_id)))
				 --    AND (pCPJob_from IS NULL OR (cliProd.prod_job_num >= pCPJob_from AND cliProd.prod_job_num <= pCPJob_to))
				 AND (prgroup.is_sent_to_accounting = 1
					   OR ((@pInvoiceGroup_From IS NOT NULL
							AND @pInvoiceGroup_From = @pInvoiceGroup_To)
							OR (@pInvoice_From IS NOT NULL
								AND @pInvoice_From = @pInvoice_To)
							OR (@pBatch_From IS NOT NULL
								AND @pBatch_From = @pBatch_To)))
				 AND prgroup.Is_Deleted = 0


 --  ---------------------------
      --  Main query
      --  ---------------------------
      INSERT #treport
             (ccompany,
              cjobno,
              cjobname,
              cinvno,
              dinvoice,
              cinvtrans,
              dweekend,
              cempname,
              cperfesc,
              cssn,
              cfedid,
              cempyco,
              dworkstart,
              dworkend,
              cpaytype,
              nunits,
              cpaydesc,
              cP001lab,
              cP005lab,
              nP001paid,
              nP005paid,
              AM_cReportUser,
              AM_cCompany,
              AM_cTitle,
              paramStr)
      SELECT clc.client_name AS client_name,
             ISNULL(proj.job_number, '') AS job_number,
             proj.proj_name AS proj_name,
             inv.invoice_num AS invoice_num,
             prgroup.pay_date AS pay_date,
             STUFF((SELECT DISTINCT
                           CONCAT(',', MAX(Batch_Id))
                    FROM   CapsPay.Pa_Batch pb1
                    WHERE  MAX(inv.Invoice_Id) = pb1.Invoice_Id
                           AND pb1.Is_Deleted = 0
                    FOR XML PATH ('')), 1, 1, '') AS batch,
             MIN(pcGross.work_end_date) AS week_ending,
             CONCAT((ISNULL(CONCAT(eomast.last_name, ', '), '')), ISNULL(eomast.first_name, ''), (ISNULL(CONCAT(' ', eomast.middle_initial), ''))) AS employee_name,
             MAX(pcGross.occupation) AS occ_description,
             CONCAT('xxx-xx-', SUBSTRING(eomast.SSN, 6, 4)) AS SSN_masked,
             loan.fed_id AS fed_id,
             loan.corp_name AS corp_name,
             pcGross.work_start_date AS work_start_date,
             pcGross.work_end_date AS work_end_date,
             pcGross.pay_type AS pay_type,
             SUM(ISNULL(pcGross.pay_units, 0)) AS pay_units,
             ISNULL(pcGross.description, '(missing description)') AS pay_description,
             'Base' AS pay_label,
             'Reimb Allow' AS exp_label,
             SUM(CASE
                   WHEN ISNULL(pcGross.is_session, 0) = 0 THEN
                     ISNULL(pcGross.pay_amount, 0)
                   ELSE
                     0
                 END) AS pay_base,
             SUM(CASE
                   WHEN ISNULL(pcGross.is_session, 0) = 1 THEN
                     ISNULL(pcGross.pay_amount, 0)
                   ELSE
                     0
                 END) AS pay_expense,
             @Username AS AM_cReportUser,
             @EOR AS AM_cCompany,
             @ReportTitle AS AM_cTitle,
             CASE
               WHEN @pPrintParams = 1 THEN
                 @ParamStr
               ELSE
                 ''
             END
      FROM  #pc_pay_card_gross pcGross
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed		ON pcGross.Timecard_Header_Id = tcHed.Timecard_Header_Id
														AND tcHed.Is_Deleted = 0
	  INNER JOIN CapsPay.Pa_Batch batch					ON tcHed.Batch_Id = batch.Batch_Id
														AND batch.Is_Deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice inv					ON batch.Invoice_Id = inv.Invoice_Id
														AND inv.Is_Deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice_Group prgroup		ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
														AND prgroup.Is_Deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet paysht			ON tcHed.Pay_Sheet_Id = paysht.Pay_Sheet_Id				
														AND paysht.Is_Deleted = 0
	  INNER JOIN CapsPay.Cl_Project proj				ON prgroup.Project_Id = proj.Project_Id
	  INNER JOIN CapsPay.Cl_Client clc					ON proj.Client_Id = clc.Client_Id	
	  INNER JOIN CapsPay.Eo_Eor_Employee eor			ON tcHed.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	ON eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan		ON eor.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
														AND loan.Is_Deleted = 0
GROUP BY
			clc.client_name,
             ISNULL(proj.job_number, ''),
             proj.proj_name,
             inv.invoice_num,
             prgroup.pay_date,
             CONCAT((ISNULL(CONCAT(eomast.last_name, ', '), '')), ISNULL(eomast.first_name, ''), (ISNULL(CONCAT(' ', eomast.middle_initial), ''))),
             CONCAT('xxx-xx-', SUBSTRING(eomast.SSN, 6, 4)),
             loan.fed_id,
             loan.corp_name,
             pcGross.work_start_date,
             pcGross.work_end_date,
             pcGross.pay_type,
             ISNULL(pcGross.description, '(missing description)')


--
      --  final	summaraized and sorted resultset
      --
      SELECT ccompany,
             cjobno,
             cjobname,
             cinvno,
             FORMAT(dinvoice, 'M/d/yy') AS dinvoice,
             cinvtrans,
             FORMAT(dweekend,'M/d/yy') AS dweekend,
             cempname,
             cperfesc,
             cssn,
             cfedid,
             cempyco,
             FORMAT(dworkstart, 'M/d/yy') AS dworkstart,
             FORMAT(dworkend, 'M/d/yy') dworkend,
             cpaytype,
             nunits,
             cpaydesc,
             cP001lab,
             cP005lab,
             nP001paid,
             nP005paid,
             AM_cReportUser,
             AM_cCompany,
             AM_cTitle,
             paramStr
      FROM   #treport
      ORDER  BY
        ccompany,
        cjobno,
        cjobname,
        cinvno,
        cempname,
        cssn,
        #treport.dworkstart,
        #treport.dworkend,
        cpaytype

      IF OBJECT_ID('tempdb..#treport') IS NOT NULL
        DROP TABLE #treport
	  IF OBJECT_ID('tempdb..#pc_pay_card_gross') IS NOT NULL
        DROP TABLE #pc_pay_card_gross
	    IF OBJECT_ID('tempdb..#tmp_client_Id') IS NOT NULL
        DROP TABLE #tmp_client_Id
	  IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_Id
END
GO
