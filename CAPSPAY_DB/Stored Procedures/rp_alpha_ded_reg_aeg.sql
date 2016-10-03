SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_alpha_ded_reg_aeg]	@pInvoiceGroup_from VARCHAR(50),
													@pInvoiceGroup_to   VARCHAR(50),
													@pClient_from       VARCHAR(50),-- Customer or Client Number
													@pClient_to         VARCHAR(50),-- Customer or Client Number
													@pInvoice_from      VARCHAR(50),-- Invoice number
													@pInvoice_to        VARCHAR(50),-- Invoice number
													@pJob_from          VARCHAR(50),-- Job number
													@pJob_to            VARCHAR(50),-- Job number
													@pBatch_from        VARCHAR(50),-- Transaction or Batch number
													@pBatch_to          VARCHAR(50),-- Transaction or Batch number
													@pInvoiceDate_from  VARCHAR(50),-- invoice date
													@pInvoiceDate_to    VARCHAR(50),-- invoice date
													@pSSN_from          VARCHAR(50),-- Employee Number from
													@pSSN_to            VARCHAR(50),-- Employee Number to    
													@pAggregateBy       VARCHAR(25),-- Group by options, only used to display the header b in this report
													@pSortBy            VARCHAR(50),-- Sort by
													@peor               BIGINT,-- peor
													@pUserId            BIGINT,-- User running report
													@pPrintParams       SMALLINT -- Report parameters
AS
    SPROC:

    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN

     IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tFinal

      IF OBJECT_ID('tempdb..#tDeductions') IS NOT NULL
        DROP TABLE #tDeductions

      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings

      IF OBJECT_ID('tempdb..#tEarnings1') IS NOT NULL
        DROP TABLE #tEarnings1

      IF OBJECT_ID('tempdb..#tEarnings2') IS NOT NULL
        DROP TABLE #tEarnings2

      IF OBJECT_ID('tempdb..#tFilterPaysheet') IS NOT NULL
        DROP TABLE #tFilterPaysheet

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

	  IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id

	  IF @pInvoiceGroup_to IS NULL SET @pInvoiceGroup_to = @pInvoiceGroup_from
	  IF @pInvoice_to IS NULL SET @pInvoice_to = @pInvoice_from
	  IF @pBatch_to IS NULL SET @pBatch_to = @pBatch_from
	  IF @pSSN_to IS NULL SET @pSSN_to = @pSSN_from
	  --------------------------------------------------
	  --Temp Tables
	  --------------------------------------------------
	 DECLARE @Sql NVARCHAR(MAX)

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

	  CREATE TABLE #tmp_job_id
	    (
	       project_id INT
	    )
	  IF @pJob_from IS NOT NULL
      
	  BEGIN

	  SET @Sql='INSERT INTO #tmp_job_id Select '
	           + REPLACE(@pJob_from, ',', ' UNION ALL Select ')

	  EXEC sp_executesql
	    @Sql
		END
      --  -----------------------------------
      --  Parameter/criteria string
      --  -----------------------------------

      
      DECLARE @ParamStr VARCHAR(8000) --VARBINARY(8000)

      SET @ParamStr = ''

      IF @peor IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Corp: ', (SELECT corp_name
                                                               FROM   CapsPay.Aa_Eor
                                                               WHERE  Eor_Id = @peor), ';    ')

	  IF @pClient_from IS NOT NULL
		SET @ParamStr = concat(@ParamStr, 'Client #: ', (SELECT     CONVERT(VARCHAR(Max), clc.am_customer_num) + ', '
                                     FROM      CapsPay.cl_client clc
									 INNER JOIN #tmp_Client_id	on clc.Client_Id = #tmp_Client_id.Client_Id
                                     FOR Xml Path('')))

      IF @pInvoice_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Invoice #: ', @pInvoice_from)

            IF @pInvoice_to IS NOT NULL
               AND @pInvoice_to != @pInvoice_from
              SET @ParamStr = concat(@ParamStr, ' to ', @pInvoice_to, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pJob_from IS NOT NULL
        
            SET @ParamStr = concat(@ParamStr, 'Job #: ', (select (SELECT     CONVERT(VARCHAR(Max), clp.Job_Number) + ', '
                                     FROM      CapsPay.cl_Project clp
									 INNER JOIN #tmp_job_id	on clp.Project_Id = #tmp_job_id.project_id
                                     FOR Xml Path('')) as job_name))
        
      IF @pBatch_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'Batch #: ', @pBatch_from)

            IF @pBatch_to IS NOT NULL
               AND @pBatch_to != @pBatch_from
              SET @ParamStr = concat(@ParamStr, ' to ', @pBatch_to, ';    ')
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

      IF @pSSN_from IS NOT NULL
        BEGIN
            SET @ParamStr = concat(@ParamStr, 'SSN #: ', @pSSN_from)

            IF @pSSN_to IS NOT NULL
               AND @pSSN_to != @pSSN_from
              SET @ParamStr = concat(@ParamStr, ' to ', @pSSN_to, ';    ')
            ELSE
              SET @ParamStr = concat(@ParamStr, ';    ')
        END

      IF @pAggregateBy IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Aggregate By: ', @pAggregateBy)
      ELSE
        SET @ParamStr = concat(@ParamStr, ';    ')

      IF @pSortBy IS NOT NULL
        SET @ParamStr = concat(@ParamStr, 'Sort By: ', @pSortBy)
      ELSE
        SET @ParamStr =concat(@ParamStr, ';    ')



      -- Final report
      CREATE TABLE #tFinal
        (
           caggregate     VARCHAR(25),
           cjobno         VARCHAR(8000),
           cinvtrans      VARCHAR(8000),
           dinvoice       DATE,
           dinvworkstart  DATE,
           dinvworkend    DATE,
           ccustno        VARCHAR(25),
           company        VARCHAR(100),
           cjobname       VARCHAR(50),
           cpono          VARCHAR(50),
           cjobprod       VARCHAR(50),
           ccustprodno    VARCHAR(50),
           cprddesc       VARCHAR(100),
           crectype       VARCHAR(50),
           cdeddesc       VARCHAR(100),
           cempno         VARCHAR(25),-- Unused in original report
           cempname       VARCHAR(50),
           cssn           VARCHAR(25),
           ndedamt        DECIMAL(16, 2),
           nytdpaid       DECIMAL(16, 2),
           cAggregateBy   VARCHAR(25),-- Used only to display the header in this report
           -- additional columns for AM variables    
           AM_cReportUser VARCHAR(100),
           AM_cCompany    VARCHAR(100),
           AM_cTitle      VARCHAR(100),
           paramStr       VARCHAR(255)
        )

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @peor IS NULL
        BEGIN
            SELECT *
            FROM   #tFinal

            RETURN
        END

      CREATE TABLE #tFilterPaysheet
        (
           idpay_sheet BIGINT,
           PRIMARY KEY(idpay_sheet)
        )

      INSERT INTO #tFilterPaysheet
                  (idpay_sheet)
      SELECT DISTINCT paysht.Pay_Sheet_Id AS idpay_sheet
      FROM   CapsPay.Ps_Pay_Sheet paysht
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON paysht.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                        AND inv_grp.Is_Deleted = 0
                        AND paysht.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice inv
                     ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
                        AND inv.Is_Deleted = 0
             INNER JOIN CapsPay.Pa_Batch batch
                     ON batch.Invoice_Id = inv.Invoice_Id
                        AND batch.Is_Deleted = 0
             INNER JOIN CapsPay.Eo_Eor_Employee eor
                     ON eor.Eor_Employee_Id = paysht.Eor_Employee_Id	
			 INNER JOIN	CapsPay.Eo_Eor_Employee_Master mast 
					on eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id                        
             LEFT JOIN CapsPay.Cl_Client cli
                    ON inv_grp.Client_Id = cli.Client_Id
             LEFT JOIN CapsPay.Cl_Project proj
                    ON inv_grp.Project_Id = proj.Project_Id
      WHERE  ( isnull(CONVERT(VARCHAR, @peor), '') = ''
                OR @peor = inv_grp.Eor_Id )
             AND ( isnull(@pInvoiceGroup_from, '') = ''
                    OR @pInvoiceGroup_from <= inv_grp.Invoice_Group_Id )
             AND ( isnull(@pInvoiceGroup_to, '') = ''
                    OR @pInvoiceGroup_to >= inv_grp.Invoice_Group_Id )
             AND ( @pClient_from IS NULL
                              OR (cli.Client_Id IN (SELECT *
                                                       FROM   #tmp_client_id)) )
             AND ( isnull(@pInvoice_from, '') = ''
                    OR @pInvoice_from <= inv.invoice_num )
             AND ( isnull(@pInvoice_to, '') = ''
                    OR @pInvoice_to >= inv.invoice_num )
             AND ( isnull(@pBatch_from, '') = ''
                    OR @pBatch_from <= batch.Batch_Id )
             AND ( isnull(@pBatch_to, '') = ''
                    OR @pBatch_to >= batch.Batch_Id )
             AND ( isnull(@pInvoiceDate_from, '') = ''
                    OR @pInvoiceDate_from <= inv_grp.pay_date )
             AND ( isnull(@pInvoiceDate_to, '') = ''
                    OR @pInvoiceDate_to >= inv_grp.pay_date )
             AND ( @pJob_from IS NULL
                              OR (proj.Project_Id IN (SELECT *
                                                       FROM   #tmp_job_id)) )
             AND ( isnull(@pSSN_from, '') = ''
                    OR @pSSN_from <= mast.SSN )
             AND ( isnull(@pSSN_to, '') = ''
                    OR @pSSN_to >= mast.SSN )

      CREATE TABLE #tDeductions
        (
           ideor                           BIGINT,
           idpay_sheet                     BIGINT,
           ideor_employee                  BIGINT,
           idinvoice_group                 BIGINT,
           finalized_date                  DATE,
           iddeduction_type                BIGINT,
           ideor_employee_garnishment      BIGINT,
           ideor_employee_minor_trust_fund BIGINT,
           deduction_description           VARCHAR(100),
           amount                          DECIMAL(18, 2),
           ytd_amount                      DECIMAL(18, 2)
        )

      CREATE TABLE #tEarnings
        (
           ideor           BIGINT,
           idpay_sheet     BIGINT,
           idinvoice_group BIGINT,
           ideor_employee  BIGINT,
           invoice_number  VARCHAR(255),
           idbatch         VARCHAR(255),
           work_start_date DATE,
           work_end_date   DATE
        )

      INSERT INTO #tDeductions
                  (ideor,
                   idpay_sheet,
                   ideor_employee,
                   idinvoice_group,
                   finalized_date,
                   iddeduction_type,
                   ideor_employee_garnishment,
                   ideor_employee_minor_trust_fund,
                   deduction_description,
                   amount,
                   ytd_amount)
      SELECT inv_grp.Eor_Id,
             paysht.Pay_Sheet_Id,
             paysht.Eor_Employee_Id,
             paysht.Invoice_Group_Id,
             isnull(inv_grp.Finalized_Date, GETDATE())			AS finalized_date,
             ded.Deduction_Type_Id,
             NULL                                               AS ideor_employee_garnishment,
             NULL                                               AS ideor_employee_minor_trust_fund,
             concat(isnull(MAX(dedType.deduction_type), ''), ' - ', isnull(MAX(dedType.description), '')),
             SUM(ded.amount)									AS amount,
             0                                                  AS ytd_amount
      FROM   CapsPay.Tc_Timecard_Deduction ded
             INNER JOIN CapsPay.Tc_Timecard_Header tcHed
                     ON ded.Timecard_Header_Id = tcHed.Timecard_Header_Id
                        AND tcHed.Is_Deleted = 0
                        AND ded.Is_Deleted = 0
             INNER JOIN CapsPay.Ps_Pay_Sheet paysht
                     ON paysht.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
                        AND paysht.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON inv_grp.Invoice_Group_Id = paysht.Invoice_Group_Id
                        AND inv_grp.Is_Deleted = 0
             INNER JOIN #tFilterPaysheet
                     ON #tFilterPaysheet.idpay_sheet = paysht.Pay_Sheet_Id
             INNER JOIN CapsPay.Pr_Deduction_Type dedType
                     ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
      WHERE  ded.Is_Not_Taken = 0
      GROUP  BY		inv_grp.Eor_Id,
				paysht.Pay_Sheet_Id,
				paysht.Eor_Employee_Id,
				paysht.Invoice_Group_Id,
                inv_grp.finalized_date,
                ded.Deduction_Type_Id

      INSERT INTO #tDeductions
                  (ideor,
                   idpay_sheet,
                   ideor_employee,
                   idinvoice_group,
                   finalized_date,
                   iddeduction_type,
                   ideor_employee_garnishment,
                   ideor_employee_minor_trust_fund,
                   deduction_description,
                   amount,
                   ytd_amount)
      SELECT inv_grp.Eor_Id										AS ideor,
             paysht.Pay_Sheet_Id,
             paysht.Eor_Employee_Id,
             paysht.Invoice_Group_Id,
             isnull(inv_grp.finalized_date, GETDATE())			AS finalized_date,
             NULL                                               AS iddeduction_type,
             psDed.Eor_Employee_Garnishment_Id,
             psDed.Eor_Employee_Minor_Trust_Fund_Id,
             ( CASE
                 WHEN psDed.Eor_Employee_Minor_Trust_Fund_Id IS NOT NULL THEN concat('MINOR TRUST', ' - ', 'MINOR TRUST')
                 WHEN psDed.Eor_Employee_Garnishment_Id IS NOT NULL THEN concat(isnull(MAX(garnType.garnishment_type), ''), ' - ', isnull(MAX(garn.identifier), ''))
                 ELSE ''
               END )                                            AS cdeddesc,
             SUM(psDed.Amount)									AS amount,
             0                                                  AS ytd_amount
      FROM   CapsPay.Ps_Deduction psDed
             INNER JOIN CapsPay.Ps_Pay_Sheet paysht
                     ON paysht.Pay_Sheet_Id = psDed.Pay_Sheet_Id
                        AND paysht.Is_Deleted = 0
                        AND psDed.Is_Deleted = 0
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON inv_grp.Invoice_Group_Id = paysht.Invoice_Group_Id
                        AND inv_grp.Is_Deleted = 0
             INNER JOIN #tFilterPaysheet
                     ON #tFilterPaysheet.idpay_sheet = paysht.Pay_Sheet_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Garnishment garn
                    ON garn.Eor_Employee_Garnishment_Id = psDed.Eor_Employee_Garnishment_Id
             LEFT JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund minor
                    ON minor.Eor_Employee_Minor_Trust_Fund_Id = psDed.Eor_Employee_Minor_Trust_Fund_Id   
			 LEFT JOIN CapsPay.Pr_Garnishment_Type garnType
					on garn.Garnishment_Type_Id = garnType.Garnishment_Type_Id					                    
      GROUP  BY		inv_grp.Eor_Id,
				paysht.Pay_Sheet_Id,
				paysht.Eor_Employee_Id,
				paysht.Invoice_Group_Id,
                inv_grp.finalized_date,
                psDed.Eor_Employee_Garnishment_Id,
                psDed.Eor_Employee_Minor_Trust_Fund_Id

      UPDATE #tDeductions
      SET    ytd_amount = #tDeductions.ytd_amount + isnull((SELECT SUM(ded.amount) 
	  FROM	CapsPay.Tc_Timecard_Deduction ded 
			INNER JOIN CapsPay.Tc_Timecard_Header tcHed 
				ON ded.Timecard_Header_Id = tcHed.Timecard_Header_Id 
					AND tcHed.Is_Deleted = 0 
					AND ded.Is_Deleted = 0 
			INNER JOIN CapsPay.Ps_Pay_Sheet paysht 
				ON paysht.Pay_Sheet_Id = tcHed.Pay_Sheet_Id 
					AND paysht.Is_Deleted = 0 
			INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
				ON inv_grp.Invoice_Group_Id = paysht.Invoice_Group_Id 
					AND inv_grp.Is_Deleted = 0 
	  WHERE inv_grp.Eor_Id = #tDeductions.ideor 
		AND paysht.Eor_Employee_Id = #tDeductions.ideor_employee 
		AND ded.Deduction_Type_Id = #tDeductions.iddeduction_type 
		AND	(CASE 
				WHEN 
					paysht.Pay_Sheet_Id = #tDeductions.idpay_sheet 
				THEN 
					1 
				WHEN 
					YEAR(inv_grp.finalized_date) = YEAR(#tDeductions.finalized_date) 
						AND inv_grp.finalized_date <= #tDeductions.finalized_date 
				THEN 
					1 
				ELSE 
					0 
			END) = 1), 0)

      UPDATE #tDeductions
      SET    ytd_amount = #tDeductions.ytd_amount + isnull((SELECT SUM(psDed.amount) 
		FROM CapsPay.Ps_Deduction psDed 
			INNER JOIN CapsPay.Ps_Pay_Sheet paysht
				ON paysht.Pay_Sheet_Id = psDed.Pay_Sheet_Id 
					AND paysht.Is_Deleted = 0 
					AND psDed.Is_Deleted = 0 
			INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
				ON inv_grp.Invoice_Group_Id = paysht.Invoice_Group_Id 
					AND inv_grp.Is_Deleted = 0 
		WHERE inv_grp.Eor_Id = #tDeductions.ideor 
			AND paysht.Eor_Employee_Id = #tDeductions.ideor_employee 
			AND psDed.Eor_Employee_Garnishment_Id = #tDeductions.ideor_employee_garnishment 
			AND(CASE 
					WHEN 
						paysht.Pay_Sheet_Id = #tDeductions.idpay_sheet 
					THEN 
						1 
					WHEN 
						YEAR(inv_grp.finalized_date) = YEAR(#tDeductions.finalized_date) 
							AND inv_grp.finalized_date <= #tDeductions.finalized_date 
					THEN 
						1 
					ELSE 
						0 
				END) = 1), 0)

      UPDATE #tDeductions
      SET    ytd_amount = #tDeductions.ytd_amount + isnull((SELECT SUM(psDed.amount) 
		FROM CapsPay.Ps_Deduction psDed 
			INNER JOIN CapsPay.Ps_Pay_Sheet paysht 
				ON paysht.Pay_Sheet_Id = psDed.Pay_Sheet_Id 
					AND paysht.Is_Deleted = 0 
					AND psDed.Is_Deleted = 0 
			INNER JOIN CapsPay.Pr_Invoice_Group inv_grp 
				ON inv_grp.Invoice_Group_Id = paysht.Invoice_Group_Id 
					AND inv_grp.Is_Deleted = 0 
		WHERE inv_grp.Eor_Id = #tDeductions.ideor 
			AND paysht.Eor_Employee_Id = #tDeductions.ideor_employee 
			AND psDed.Eor_Employee_Minor_Trust_Fund_Id = #tDeductions.ideor_employee_minor_trust_fund 
			AND(CASE 
					WHEN 
						paysht.Pay_Sheet_Id = #tDeductions.idpay_sheet 
					THEN	
						1 
					WHEN 
						YEAR(inv_grp.finalized_date) = YEAR(#tDeductions.finalized_date) 
						AND inv_grp.finalized_date <= #tDeductions.finalized_date 
					THEN 
						1 
					ELSE 
						0
				END) = 1), 0)

      SELECT ideor,
             idPay_sheet,
             idInvoice_group,
             ideor_employee,
             invoice_num,
             idbatch,
             MIN(work_start_date) AS work_start_date,
             MAX(work_end_date)   AS work_end_date
      INTO   #tEarnings1
	  FROM
	  (
      SELECT inv_grp.Eor_Id							AS ideor,
			 tcHed.Pay_Sheet_Id						AS idPay_Sheet,	
			 inv_grp.Invoice_Group_Id				AS idInvoice_Group,
			 tcHed.Eor_Employee_Id					AS ideor_employee,
			 inv.invoice_num						AS invoice_num,
			 batch.Batch_Id							AS idbatch,
			 MIN(tcGross.work_start_date)			AS work_start_date,
			 MAX(tcGross.work_end_date)			AS work_end_date			
	  FROM	 CapsPay.Tc_Timecard_Header tcHed
				INNER JOIN CapsPay.Tc_Timecard_Gross tcGross
					ON tcHed.Timecard_Header_Id = tcGross.Timecard_Header_Id
						AND tcGross.Is_Deleted = 0
						AND tcHed.Is_Deleted = 0
				INNER JOIN CapsPay.Pa_Batch batch
					ON batch.Batch_Id = tcHed.Batch_Id
						AND batch.Is_Deleted = 0
				INNER JOIN CapsPay.Pr_Invoice inv	
					ON batch.Invoice_Id = inv.Invoice_Id
						AND inv.Is_Deleted = 0
				INNER JOIN	CapsPay.Pr_Invoice_Group inv_grp
					ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
						and inv_grp.Is_Deleted = 0
				INNER JOIN #tFilterPaysheet
					ON #tFilterPaysheet.idpay_sheet = tcHed.Pay_Sheet_Id
      GROUP  BY inv_grp.Eor_Id,
				tcHed.Pay_Sheet_Id,	
				inv_grp.Invoice_Group_Id,
				tcHed.Eor_Employee_Id,
				inv.invoice_num,
				batch.Batch_Id
	  UNION ALL
	  SELECT inv_grp.Eor_Id							AS ideor,
			 tcHed.Pay_Sheet_Id						AS idPay_Sheet,	
			 inv_grp.Invoice_Group_Id				AS idInvoice_Group,
			 tcHed.Eor_Employee_Id					AS ideor_employee,
			 inv.invoice_num						AS invoice_num,
			 batch.Batch_Id							AS idbatch,
			 MIN(expense.Expense_Date)				AS work_start_date,
			 MAX(expense.Expense_Date)				AS work_end_date			
	  FROM	 CapsPay.Tc_Timecard_Header tcHed
				INNER JOIN CapsPay.Tc_Expense expense
					ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
						AND expense.Is_Deleted = 0
						AND tcHed.Is_Deleted = 0
				INNER JOIN CapsPay.Pa_Batch batch
					ON batch.Batch_Id = tcHed.Batch_Id
						AND batch.Is_Deleted = 0
				INNER JOIN CapsPay.Pr_Invoice inv	
					ON batch.Invoice_Id = inv.Invoice_Id
						AND inv.Is_Deleted = 0
				INNER JOIN	CapsPay.Pr_Invoice_Group inv_grp
					ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
						and inv_grp.Is_Deleted = 0
				INNER JOIN #tFilterPaysheet
					ON #tFilterPaysheet.idpay_sheet = tcHed.Pay_Sheet_Id
      GROUP  BY inv_grp.Eor_Id,
				tcHed.Pay_Sheet_Id,	
				inv_grp.Invoice_Group_Id,
				tcHed.Eor_Employee_Id,
				inv.invoice_num,
				batch.Batch_Id
	  UNION ALL
	  SELECT inv_grp.Eor_Id							AS ideor,
			 tcHed.Pay_Sheet_Id						AS idPay_Sheet,	
			 inv_grp.Invoice_Group_Id				AS idInvoice_Group,
			 tcHed.Eor_Employee_Id					AS ideor_employee,
			 inv.invoice_num						AS invoice_num,
			 batch.Batch_Id							AS idbatch,
			 MIN(other.Other_Pay_Date)				AS work_start_date,
			 MAX(other.Other_Pay_Date)				AS work_end_date			
	  FROM	 CapsPay.Tc_Timecard_Header tcHed
				INNER JOIN CapsPay.Tc_Other_Pay other
					ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
						AND other.Is_Deleted = 0
						AND tcHed.Is_Deleted = 0
				INNER JOIN CapsPay.Pa_Batch batch
					ON batch.Batch_Id = tcHed.Batch_Id
						AND batch.Is_Deleted = 0
				INNER JOIN CapsPay.Pr_Invoice inv	
					ON batch.Invoice_Id = inv.Invoice_Id
						AND inv.Is_Deleted = 0
				INNER JOIN	CapsPay.Pr_Invoice_Group inv_grp
					ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
						and inv_grp.Is_Deleted = 0
				INNER JOIN #tFilterPaysheet
					ON #tFilterPaysheet.idpay_sheet = tcHed.Pay_Sheet_Id
      GROUP  BY inv_grp.Eor_Id,
				tcHed.Pay_Sheet_Id,	
				inv_grp.Invoice_Group_Id,
				tcHed.Eor_Employee_Id,
				inv.invoice_num,
				batch.Batch_Id)zz
	  GROUP BY	ideor,
				idPay_sheet,
				idInvoice_group,
				ideor_employee,
				invoice_num,
				idbatch

      SELECT ideor,
             idpay_sheet,
             idinvoice_group,
             ideor_employee,
             STUFF((SELECT DISTINCT concat(',', i.invoice_num)
                    FROM   #tEarnings1 i
                    WHERE  i.idpay_Sheet = o.idpay_Sheet
                           AND i.idinvoice_group = o.idinvoice_group
                           AND i.ideor_employee = o.ideor_employee
                    FOR XML PATH('')), 1, 1, '') AS invoice_number,
             STUFF((SELECT DISTINCT concat(',', i.idbatch)
                    FROM   #tEarnings1 i
                    WHERE  i.idpay_Sheet = o.idpay_Sheet
                           AND i.idinvoice_group = o.idinvoice_group
                           AND i.ideor_employee = o.ideor_employee
                    FOR XML PATH('')), 1, 1, '') AS idbatch,
             work_start_date,
             work_end_date
      INTO   #tEarnings2
      FROM   #tEarnings1 o

      INSERT INTO #tEarnings
                  (ideor,
                   idpay_sheet,
                   idinvoice_group,
                   ideor_employee,
                   invoice_number,
                   idbatch,
                   work_start_date,
                   work_end_date)
      SELECT ideor,
             idpay_sheet,
             idinvoice_group,
             ideor_employee,
             invoice_number,
             idbatch,
             MIN(work_start_date) AS work_start_date,
             MAX(work_end_date)   AS work_end_date
      FROM   #tEarnings2
      GROUP  BY ideor,
                idpay_sheet,
                idinvoice_group,
                ideor_employee,
                invoice_number,
                idbatch

      -- pr_invoice_group.ideor
      INSERT INTO #tFinal
                  (caggregate,
                   cjobno,
                   cinvtrans,
                   dinvoice,
                   dinvworkstart,
                   dinvworkend,
                   ccustno,
                   company,
                   cjobname,
                   cpono,
                   cjobprod,
                   ccustprodno,
                   cprddesc,
                   crectype,
                   cdeddesc,
                   cempno,
                   cempname,
                   cssn,
                   ndedamt,
                   nytdpaid,
                   cAggregateBy,
                   AM_cReportUser,
                   AM_cCompany,
                   AM_cTitle,
                   paramStr)
      SELECT CONVERT(VARCHAR(25), #tEarnings.invoice_number)                                                          AS caggregate,
             proj.job_number																						  AS cjobno,
             #tEarnings.idbatch                                                                                       AS cjobtrans,
             inv_grp.pay_date																						  AS dinvoice,
             #tEarnings.work_start_date                                                                               AS dinvworkstart,
             #tEarnings.work_end_date                                                                                 AS dinvworkend,
             cli.am_customer_num																					  AS ccustno,
             cli.client_name																						  AS company,
             proj.proj_name																							  AS cjobname,
             cliProd.prod_job_num																					  AS cpono,
             hType.contract_type																					  AS cjobprod,
             isnull(cliProd.prod_job_num, '')																		  AS ccustprodno,
             isnull(cliProd.description, '')																		  AS cprddesc,
             'DEDUCTION-TOT'                                                                                          AS crectype,
             #tDeductions.deduction_description                                                                       AS cdeddesc,
             #tDeductions.ideor_employee                                                                              AS cempno,
             concat(mast.last_name, ', ', mast.first_name, ' ', mast.middle_initial) AS cempname,
             --    eo_eor_employee.SSN,
             ( CASE
                 WHEN LEN(mast.SSN) = 9 THEN concat('xxx-xx-', RIGHT(mast.ssn, 4))
                 ELSE mast.SSN
               END )                                                                                                  AS cssn,
             #tDeductions.amount                                                                                      AS ndedamt,
             #tDeductions.ytd_amount                                                                                  AS nytdded,
             ( CASE RTRIM(LTRIM(@pAggregateBy))
                 WHEN 'Invoice' THEN 'Invoice'
                 ELSE NULL
               END )                                                                                                  AS cAggregateBy,
             concat(isnull(ss_user.first_Name, ''), ' ', isnull(ss_user.last_name, ''))                               AS AM_cReportUser,
             aeor.corp_name																							  AS AM_cCompany,
             'Alpha Deduction Register Report'                                                                        AS AM_cTitle,
             CASE
               WHEN @pPrintParams = 1 THEN @ParamStr
               ELSE ''
             END                                                                                                      AS paramStr
      FROM   #tDeductions
             INNER JOIN #tEarnings
                     ON #tEarnings.ideor = #tDeductions.ideor
                        AND #tEarnings.idpay_sheet = #tDeductions.idpay_sheet
                        AND #tEarnings.ideor_employee = #tDeductions.ideor_employee
             INNER JOIN CapsPay.Eo_Eor_Employee eor
                     ON eor.Eor_Employee_Id = #tDeductions.ideor_employee
			 INNER JOIN CapsPay.Eo_Eor_Employee_Master mast
					ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
             INNER JOIN CapsPay.Pr_Invoice_Group inv_grp
                     ON inv_grp.Invoice_Group_Id = #tDeductions.idinvoice_group
                        AND inv_grp.Is_Deleted = 0
             LEFT JOIN CapsPay.Aa_Eor aeor
                    ON aeor.Eor_Id = #tDeductions.ideor                       
             LEFT JOIN CapsPay.Sys_Security_User ss_user
                    ON ss_user.Security_User_Id = @pUserId
                       AND ss_user.Is_Deleted = 0
             LEFT JOIN CapsPay.Cl_Project proj
                    ON proj.Project_Id = inv_grp.Project_Id
             LEFT JOIN CapsPay.Cl_Client_Prod_Job_Num cliProd
                    ON cliProd.Client_Prod_Job_Num_Id = proj.Client_Prod_Job_Num_Id
             LEFT JOIN CapsPay.Cl_Client cli
                    ON cli.Client_Id = inv_grp.Client_Id
             INNER JOIN CapsPay.Hg_Contract_Type hType
					ON proj.Contract_Type_Id = hType.Contract_Type_Id

      SELECT caggregate,
             ISNULL(cjobno, '') AS cjobno,
             cinvtrans,
             format(dinvoice, 'M/d/yy')      AS dinvoice,
             format(dinvworkstart, 'M/d/yy') AS dinvworkstart,
             format(dinvworkend, 'M/d/yy')   AS dinvworkend,
             ccustno,
             company,
             cjobname,
             cpono,
             cjobprod,
             ccustprodno,
             cprddesc,
             crectype,
             cdeddesc,
             cempno,
             cempname,
             cssn,
             ndedamt,
             nytdpaid,
             cAggregateBy,
             AM_cReportUser,
             AM_cCompany,
             AM_cTitle,
             paramStr
      FROM   #tFinal
      ORDER  BY caggregate,
                ccustprodno,
                crectype,
                cdeddesc,
                cempname

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tFinal

      IF OBJECT_ID('tempdb..#tDeductions') IS NOT NULL
        DROP TABLE #tDeductions

      IF OBJECT_ID('tempdb..#tEarnings') IS NOT NULL
        DROP TABLE #tEarnings

      IF OBJECT_ID('tempdb..#tEarnings1') IS NOT NULL
        DROP TABLE #tEarnings1

      IF OBJECT_ID('tempdb..#tEarnings2') IS NOT NULL
        DROP TABLE #tEarnings2

      IF OBJECT_ID('tempdb..#tFilterPaysheet') IS NOT NULL
        DROP TABLE #tFilterPaysheet

	  IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id

	  IF OBJECT_ID('tempdb..#tmp_job_id') IS NOT NULL
        DROP TABLE #tmp_job_id
  END



