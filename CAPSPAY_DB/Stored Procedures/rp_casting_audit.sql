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
	  
      
      -- --------------------------------------------------------------------------------
      -- Target DB:   CAPS_PAY_PAYROLL
      --
      -- Description: Returns Casting Audit data
      --
      -- Params:      see above
      --
      -- Test:       
  /* 
  
  EXEC rp_casting_audit 
  NULL, -- pOffice VARCHAR(50),
  NULL, -- pClient_from VARCHAR(50),
  NULL, -- pClient_to VARCHAR(50),
  NULL, -- pProject_from VARCHAR(50),
  NULL, -- pProject_to VARCHAR(50),
  NULL, -- pBatch_from VARCHAR(50),
  NULL, -- pBatch_to VARCHAR(50),
  NULL, -- pInvoice_from VARCHAR(50),
  NULL, -- pInvoice_to VARCHAR(50),
  NULL, -- pInvoiceGroup_from VARCHAR(50),
  NULL, -- pInvoiceGroup_to VARCHAR(50),
  '2014-01-01', -- pInvoiceDate_from VARCHAR(50),
  '2014-01-05', -- pInvoiceDate_to VARCHAR(50),
  NULL, -- pWorkDate_from VARCHAR(50),
  NULL, -- pWorkDate_to VARCHAR(50),
  1, -- pPrintParams SMALLINT,
  1, -- peor BIGINT,
  6737 -- pUserId BIGINT 
  */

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

      IF isnull(CONVERT(VARCHAR, @peor), '') = '' -- running from CR, not Application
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


      --  -----------------------------------
      --  check for valid parameters
      --  -----------------------------------
      --  --------------------------
      --  Parameter/criteria string
      --  --------------------------
      SET @ParamStr = ''

      IF @pOffice IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Office: ', @pOffice, ';    ')

      IF @pClient_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Client: ', @pClient_from)

            IF @pClient_to IS NOT NULL
               AND @pClient_to != @pClient_from
              SET @ParamStr = concat(@ParamStr, @pClient_to, ';   ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pProject_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Project: ', @pProject_from)

            IF @pProject_to IS NOT NULL
               AND @pProject_to != @pProject_from
              SET @ParamStr = concat(@ParamStr, @pProject_to, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pBatch_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Batch: ', @pBatch_From)

            IF @pBatch_To IS NOT NULL
               AND @pBatch_To != @pBatch_From
              SET @ParamStr = concat(@ParamStr, ' to ', @pBatch_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pInvoiceGroup_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Group: ', @pInvoiceGroup_From)

            IF @pInvoiceGroup_To IS NOT NULL
               AND @pInvoiceGroup_To != @pInvoiceGroup_From
              SET @ParamStr = concat(@ParamStr, ' to ', @pInvoiceGroup_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pInvoice_From IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice: ', @pInvoice_From)

            IF @pInvoice_To IS NOT NULL
               AND @pInvoice_To != @pInvoice_From
              SET @ParamStr = concat(@ParamStr, ' to ', @pInvoice_To, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pInvoiceDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice Date: ', format(CONVERT(DATE, @pInvoiceDate_from), 'MM/dd/yyyy'))

            IF @pInvoiceDate_to IS NOT NULL
               AND @pInvoiceDate_to != @pInvoiceDate_from
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @pInvoiceDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pWorkDate_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Work Date: ', format(CONVERT(DATE, @pWorkDate_from), 'MM/dd/yyyy'))

            IF @pWorkDate_to IS NOT NULL
               AND @pWorkDate_to != @pWorkDate_from
              SET @ParamStr = concat(@ParamStr, ' to ', format(CONVERT(DATE, @pWorkDate_to), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      --  --------------------------
      --  Variables, Temp tables 
      --  --------------------------
      SET @IdOffice = (SELECT Office_Id
                            FROM   CapsPay.Ax_Office
                            WHERE  Process_Center_Name = @pOffice
                                   AND Is_Deleted = 0)
      SET @Username = (SELECT concat(isnull(usr.first_Name, ''), ' ', isnull(usr.last_name, ''))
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
		Eor_Employee_Id int
		,Timecard_Header_Id BIGINT
		,Work_Start_Date DATE
		,Work_End_Date DATE
		,pay_units Decimal(9,2)
		,pay_amount Decimal(20,2)
		,Pay_type VARCHAR(20)
		,Description VARCHAR(40)
		,Occupation VARCHAR(255)
		,is_session bit
	)



	--
	--Gross Amounts
	--


	INSERT #pc_pay_card_gross
	select
		tched.Eor_Employee_Id
		,tched.Timecard_Header_Id
		,tcgross.Work_Start_Date
		,tcgross.Work_End_Date
		,tcgross.G_Hours as pay_units
		,tcgross.G_Gross as pay_amount
		,payType.Pay_type
		,payType.Description
		,hg.Description as occupation
		,0 as is_session
	from
						CapsPay.Pr_Invoice_Group prgroup
	INNER JOIN			CapsPay.Pr_Invoice inv		on prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
													and inv.Is_Deleted = 0
	INNER JOIN			CapsPay.Pa_Batch batch		on inv.Invoice_Id = batch.Invoice_Id
													and batch.is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Timecard_Header tched	on batch.Batch_id = tched.Batch_Id		
															and tched.Is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Timecard_Gross tcgross	on tched.Timecard_Header_Id = tcgross.Timecard_Header_Id
															and tcgross.Is_Deleted = 0
	INNER JOIN			CapsPay.Pr_Pay_Type payType			on tcgross.Pay_Type_Id = payType.Pay_Type_Id
	INNER JOIN			CapsPay.Ax_Office office			on prgroup.Office_Id = office.Office_Id
	INNER JOIN			CapsPay.Cl_Project proj				on prgroup.Project_Id = proj.Project_Id
	INNER JOIN			CapsPay.Cl_Client clc				on proj.Client_Id = clc.Client_Id
	INNER JOIN			CapsPay.Hg_Schedule_Occupation hg	on tcGross.Schedule_Occupation_Id = hg.Schedule_Occupation_Id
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
					   OR (clc.am_customer_num >= @pClient_from
						   AND clc.am_customer_num <= @pClient_to))
				 AND (@pProject_from IS NULL
					   OR (proj.proj_name >= @pProject_from
						   AND proj.proj_name <= @pProject_to))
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
	select
		tched.Eor_Employee_Id
		,tched.Timecard_Header_Id
		,expense.Expense_Date as Work_Start_Date
		,expense.Expense_Date as Work_End_Date
		,1 as pay_units
		,expense.Expense_Amount as pay_amount
		,payType.Pay_type
		,payType.Description
		,'' as occupation
		,1 as is_session
	from
						CapsPay.Pr_Invoice_Group prgroup
	INNER JOIN			CapsPay.Pr_Invoice inv		on prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
													and inv.Is_Deleted = 0
	INNER JOIN			CapsPay.Pa_Batch batch		on inv.Invoice_Id = batch.Invoice_Id
													and batch.is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Timecard_Header tched	on batch.Batch_id = tched.Batch_Id		
															and tched.Is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Expense expense	on tched.Timecard_Header_Id = expense.Timecard_Header_Id
															and expense.Is_Deleted = 0
	INNER JOIN			CapsPay.Pr_Pay_Type payType			on expense.Pay_Type_Id = payType.Pay_Type_Id
	INNER JOIN			CapsPay.Ax_Office office			on prgroup.Office_Id = office.Office_Id
	INNER JOIN			CapsPay.Cl_Project proj				on prgroup.Project_Id = proj.Project_Id
	INNER JOIN			CapsPay.Cl_Client clc				on proj.Client_Id = clc.Client_Id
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
					   OR (clc.am_customer_num >= @pClient_from
						   AND clc.am_customer_num <= @pClient_to))
				 AND (@pProject_from IS NULL
					   OR (proj.proj_name >= @pProject_from
						   AND proj.proj_name <= @pProject_to))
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
	select
		tched.Eor_Employee_Id
		,tched.Timecard_Header_Id
		,other.Other_Pay_Date as Work_Start_Date
		,other.Other_Pay_Date as Work_End_Date
		,1 as pay_units
		,other.Other_Pay_Total_Gross as pay_amount
		,payType.Pay_type
		,payType.Description
		,'' as occupation
		,1 as is_session
	from
						CapsPay.Pr_Invoice_Group prgroup
	INNER JOIN			CapsPay.Pr_Invoice inv		on prgroup.Invoice_Group_Id = inv.Invoice_Group_Id
													and inv.Is_Deleted = 0
	INNER JOIN			CapsPay.Pa_Batch batch		on inv.Invoice_Id = batch.Invoice_Id
													and batch.is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Timecard_Header tched	on batch.Batch_id = tched.Batch_Id		
															and tched.Is_Deleted = 0
	INNER JOIN			CapsPay.Tc_Other_Pay other	on tched.Timecard_Header_Id = other.Timecard_Header_Id
															and other.Is_Deleted = 0
	INNER JOIN			CapsPay.Pr_Pay_Type payType			on other.Pay_Type_Id = payType.Pay_Type_Id
	INNER JOIN			CapsPay.Ax_Office office			on prgroup.Office_Id = office.Office_Id
	INNER JOIN			CapsPay.Cl_Project proj				on prgroup.Project_Id = proj.Project_Id
	INNER JOIN			CapsPay.Cl_Client clc				on proj.Client_Id = clc.Client_Id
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
					   OR (clc.am_customer_num >= @pClient_from
						   AND clc.am_customer_num <= @pClient_to))
				 AND (@pProject_from IS NULL
					   OR (proj.proj_name >= @pProject_from
						   AND proj.proj_name <= @pProject_to))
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
             isnull(proj.job_number, '') AS job_number,
             proj.proj_name AS proj_name,
             inv.invoice_num AS invoice_num,
             prgroup.pay_date AS pay_date,
             STUFF((SELECT DISTINCT
                           concat(',', MAX(Batch_Id))
                    FROM   CapsPay.Pa_Batch pb1
                    WHERE  MAX(inv.Invoice_Id) = pb1.Invoice_Id
                           AND pb1.Is_Deleted = 0
                    FOR XML PATH ('')), 1, 1, '') AS batch,
             MIN(pcGross.work_end_date) AS week_ending,
             concat((isnull(concat(eomast.last_name, ', '), '')), isnull(eomast.first_name, ''), (isnull(concat(' ', eomast.middle_initial), ''))) AS employee_name,
             max(pcGross.occupation) AS occ_description,
             concat('xxx-xx-', SUBSTRING(eomast.SSN, 6, 4)) AS SSN_masked,
             loan.fed_id AS fed_id,
             loan.corp_name AS corp_name,
             pcGross.work_start_date AS work_start_date,
             pcGross.work_end_date AS work_end_date,
             pcGross.pay_type AS pay_type,
             SUM(isnull(pcGross.pay_units, 0)) AS pay_units,
             isnull(pcGross.description, '(missing description)') AS pay_description,
             'Base' AS pay_label,
             'Reimb Allow' AS exp_label,
             SUM(CASE
                   WHEN isnull(pcGross.is_session, 0) = 0 THEN
                     isnull(pcGross.pay_amount, 0)
                   ELSE
                     0
                 END) AS pay_base,
             SUM(CASE
                   WHEN isnull(pcGross.is_session, 0) = 1 THEN
                     isnull(pcGross.pay_amount, 0)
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
	  INNER JOIN CapsPay.Tc_Timecard_Header tcHed		on pcGross.Timecard_Header_Id = tcHed.Timecard_Header_Id
														and tcHed.Is_Deleted = 0
	  INNER JOIN CapsPay.Pa_Batch batch					on tcHed.Batch_Id = batch.Batch_Id
														and batch.Is_Deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice inv					on batch.Invoice_Id = inv.Invoice_Id
														and inv.Is_Deleted = 0
	  INNER JOIN CapsPay.Pr_Invoice_Group prgroup		on inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
														and prgroup.Is_Deleted = 0
	  INNER JOIN CapsPay.Ps_Pay_Sheet paysht			on tcHed.Pay_Sheet_Id = paysht.Pay_Sheet_Id				
														and paysht.Is_Deleted = 0
	  INNER JOIN CapsPay.Cl_Project proj				on prgroup.Project_Id = proj.Project_Id
	  INNER JOIN CapsPay.Cl_Client clc					on proj.Client_Id = clc.Client_Id	
	  INNER JOIN CapsPay.Eo_Eor_Employee eor			on tcHed.Eor_Employee_Id = eor.Eor_Employee_Id
	  INNER JOIN CapsPay.Eo_Eor_Employee_Master eomast	on eor.Eor_Employee_Master_Id = eomast.Eor_Employee_Master_Id
      LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan		on eor.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
														and loan.Is_Deleted = 0
GROUP BY
			clc.client_name,
             isnull(proj.job_number, ''),
             proj.proj_name,
             inv.invoice_num,
             prgroup.pay_date,
             concat((isnull(concat(eomast.last_name, ', '), '')), isnull(eomast.first_name, ''), (isnull(concat(' ', eomast.middle_initial), ''))),
             concat('xxx-xx-', SUBSTRING(eomast.SSN, 6, 4)),
             loan.fed_id,
             loan.corp_name,
             pcGross.work_start_date,
             pcGross.work_end_date,
             pcGross.pay_type,
             isnull(pcGross.description, '(missing description)')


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
END
GO
