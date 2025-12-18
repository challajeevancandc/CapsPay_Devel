SET ANSI_NULLS ON;

GO

SET QUOTED_IDENTIFIER ON;

GO

CREATE PROCEDURE [CapsPay].[usp_employee_check_inquiry] @P_Eor_Employee_Id   INT,
                                                        @P_Check_Num         INT,
                                                        @P_Show_All_Ck_Dates INT,
                                                        @P_Ck_Date_From      VARCHAR(12),
                                                        @P_Ck_Date_To        VARCHAR(12),
                                                        @P_Tax_Year          INT,
                                                        @P_Quarter           INT,
                                                        @P_Check_Status      VARCHAR(5),
                                                        @P_Order_By          VARCHAR(100),
                                                        @P_Pageoffset        SMALLINT,
                                                        @P_Pagelimit         SMALLINT
AS
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

  BEGIN
       
	   DROP TABLE IF EXISTS #tmp_pay_sheets;

      
        DROP TABLE IF EXISTS #tmp_pay_sheets2;

      
        DROP TABLE IF EXISTS #tmp_results;

      
        DROP TABLE IF EXISTS #tmp_pre_result;

      BEGIN TRY

        DECLARE @Sql NVARCHAR(4000);
        DECLARE @V_Pay_Period_Q INT;

		CREATE TABLE #tmp_pre_result
		(
		checkNumber        INT,
		bankNumber         VARCHAR(50),
		checkDate          DATE,
		startdate          DATE,
		enddate            DATE,
		checkAmount        DECIMAL(38,2),
		eftAmount          DECIMAL(38,2),
		paid               DECIMAL(38,2),
		paidDate           DATE,
		voided             DECIMAL(38,2),
		voidDate           DATE,
		stopDate           DATETIME,
		taxState           VARCHAR(50),
		taxAmount          DECIMAL(38,2),
		nontaxAmount       DECIMAL(38,2),
		checkType          VARCHAR(50),
		paymentType        VARCHAR(10),
		postDate           VARCHAR(20),
		batchId            NVARCHAR(MAX),
		projectId          BIGINT,
		clientId           BIGINT,
		clientName         VARCHAR(200),
		amCustomerNum      VARCHAR(50),
		invoiceNumber      BIGINT,
		payeeSSN           VARCHAR(20),
		payeeName          VARCHAR(200),
		payeeCorp          VARCHAR(200),
		eorEmployeeId      BIGINT,
		offsetRecordsCount INT,
		detail_type        VARCHAR(20),
		stopPaymentStatus  VARCHAR(50),
		checkStatus        VARCHAR(50),
		fileRefId          VARCHAR(200)
		);
			   
		CREATE TABLE #tmp_results
		(
		id				   INT IDENTITY,
		checkNumber        INT,
		bankNumber         VARCHAR(50),
		checkDate          DATE,
		startdate          DATE,
		enddate            DATE,
		checkAmount        DECIMAL(38,2),
		eftAmount          DECIMAL(38,2),
		paid               DECIMAL(38,2),
		paidDate           DATE,
		voided             DECIMAL(38,2),
		voidDate           DATE,
		stopDate           DATETIME,
		taxState           VARCHAR(50),
		taxAmount          DECIMAL(38,2),
		nontaxAmount       DECIMAL(38,2),
		checkType          VARCHAR(50),
		paymentType        VARCHAR(10),
		postDate           VARCHAR(20),
		batchId            NVARCHAR(MAX),
		projectId          BIGINT,
		clientId           BIGINT,
		clientName         VARCHAR(200),
		amCustomerNum      VARCHAR(50),
		invoiceNumber      BIGINT,
		payeeSSN           VARCHAR(20),
		payeeName          VARCHAR(200),
		payeeCorp          VARCHAR(200),
		eorEmployeeId      BIGINT,
		offsetRecordsCount INT,
		detail_type        VARCHAR(20),
		stopPaymentStatus  VARCHAR(50),
		checkStatus        VARCHAR(50),
		fileRefId          VARCHAR(200)
		);

        SET @V_Pay_Period_Q = concat(@P_Tax_Year, format(@P_Quarter, '00'));

		DROP TABLE IF EXISTS #FilteredPaySheets
		CREATE TABLE #FilteredPaySheets
		(
		Pay_Sheet_Id BIGINT,
		Check_Number INT
		)

		INSERT INTO #FilteredPaySheets (Pay_Sheet_Id,Check_Number)
		SELECT DISTINCT
           ps.Pay_Sheet_Id,
           pp.Check_Number
		FROM CapsPay.Ps_Pay_Sheet ps
        INNER JOIN CapsPay.Ps_Payment pp
            ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
               AND pp.Is_Deleted = 0
               AND
               (
                   ps.Eor_Employee_Id = @P_Eor_Employee_Id
                   OR @P_Eor_Employee_Id IS NULL
               )
               AND
               (
                   ps.Check_Number = @P_Check_Num
                   OR @P_Check_Num IS NULL
               )
		WHERE ps.Is_Deleted = 0
          AND
          (
              @P_Show_All_Ck_Dates = 1
              OR
              (
                  @P_Ck_Date_From IS NOT NULL
                  AND ps.Pay_Date
          BETWEEN @P_Ck_Date_From AND @P_Ck_Date_To
              )
          )
          AND
          (
              @P_Tax_Year IS NULL
              OR ps.Pay_Year = @P_Tax_Year
          )
          AND
          (
              @P_Quarter = 5
              OR ps.Pay_Period_Q = @V_Pay_Period_Q
          )
          AND
          (
              @P_Check_Status = 'A'
              OR
              (
                  @P_Check_Status = 'C'
                  AND
                  (
                      @P_Check_Status = pp.Payment_Status
                      OR pp.Payment_Status = ''
                  )
                  AND pp.Cleared_Datetime IS NULL
              )
              OR
              (
                  @P_Check_Status = 'V'
                  AND @P_Check_Status = pp.Payment_Status
              )
          )

		CREATE INDEX Ix_#FilteredPaySheets
        ON #FilteredPaySheets (pay_sheet_id) INCLUDE (Check_Number)

		CREATE TABLE #tmp_pay_sheets
		(
		Pay_Sheet_Id BIGINT,
		Check_Number INT,
		Batch_Type VARCHAR(25),
		Batch_Id BIGINT,
		invoice_id BIGINT
		)

		INSERT INTO #tmp_pay_sheets 
		(
		 Pay_Sheet_Id,
		 Check_Number,
		 Batch_Type,
		 Batch_Id,
		 invoice_id
		)
		SELECT DISTINCT
        cte.Pay_Sheet_Id,
	    cte.Check_Number,
		pb.Batch_Type,
        pb.Batch_Id,
	    inv.invoice_num AS invoice_id
		FROM #FilteredPaySheets cte
		INNER JOIN CapsPay.Tc_Timecard_Header tch
            ON tch.Pay_Sheet_Id = cte.Pay_Sheet_Id
               AND tch.Is_Deleted = 0
			     INNER JOIN CapsPay.Pa_Batch pb
            ON pb.Batch_Id = tch.Batch_Id
               AND pb.Is_Deleted = 0
	    LEFT JOIN CapsPay.Pr_Invoice inv
	        ON inv.Invoice_Id = pb.Invoice_Id
	           AND inv.Is_Deleted = 0;

        CREATE INDEX Ix_#tmp_pay_sheets_pay_sheet_id
        ON #tmp_pay_sheets (pay_sheet_id);
		
		CREATE TABLE #tmp_pay_sheets2
		(
		pay_sheet_id BIGINT,
		check_number INT,
		Batch_type NVARCHAR(max),
		Batch_id NVARCHAR(max),
		Invoice_id NVARCHAR(max)
		)

		INSERT INTO #tmp_pay_sheets2
		(
		pay_sheet_id ,
		check_number ,
		Batch_type ,
		Batch_id ,
		Invoice_id 
		)
        SELECT DISTINCT
                 pay_sheet_id,
                 check_number,
                 STUFF((SELECT DISTINCT
                               concat(',', batch_type)
                        FROM   #tmp_pay_sheets i
                        WHERE  O.pay_sheet_id = i.pay_sheet_id
                        FOR XML PATH('')), 1, 1, '') AS Batch_type,
                 STUFF((SELECT DISTINCT
                               concat(',', batch_id)
                        FROM   #tmp_pay_sheets i
                        WHERE  O.pay_sheet_id = i.pay_sheet_id
                        FOR XML PATH('')), 1, 1, '') AS Batch_id,
                 STUFF((SELECT DISTINCT
                               concat(',', invoice_id)
                        FROM   #tmp_pay_sheets i
                        WHERE  O.pay_sheet_id = i.pay_sheet_id
                        FOR XML PATH('')), 1, 1, '') AS Invoice_id
        FROM   #tmp_pay_sheets o;

        CREATE INDEX Ix_#tmp_pay_sheets2_pay_sheet_id
        ON #tmp_pay_sheets2 (pay_sheet_id);


		DROP TABLE IF EXISTS #temp_ps_payment 
		CREATE TABLE #temp_ps_payment
		(
		 pay_sheet_id BIGINT
		)

		INSERT INTO #temp_ps_payment
		(
		    pay_sheet_id
		)
		SELECT     DISTINCT
                   pp.pay_sheet_id
        FROM      #tmp_pay_sheets zz 
        INNER JOIN CapsPay.Ps_Payment pp ON zz.pay_sheet_id = pp.pay_sheet_id
        WHERE      pp.is_deleted = 0

		CREATE INDEX Ix_#temp_ps_payment
        ON #temp_ps_payment (pay_sheet_id);

		DROP TABLE IF EXISTS #Pay_sheet_gross_tax_non_tax
        CREATE TABLE #Pay_sheet_gross_tax_non_tax 
		(
		 pay_sheet_id BIGINT, 
		 check_number INT, 
		 taxamount DECIMAL(38,6), 
		 nontaxamount DECIMAL(38,6), 
		 startdate DATE, 
		 enddate DATE
		)
              
		INSERT INTO #Pay_sheet_gross_tax_non_tax
		(
		    pay_sheet_id,
		    check_number,
		    taxamount,
		    nontaxamount,
		    startdate,
		    enddate
		)
		SELECT          ps.pay_sheet_id,
									ps.check_number,
									SUM(iif(tcg.is_taxable = 1, isnull(tcg.g_gross, 0), 0)) AS taxAmount,
									SUM(iif(tcg.is_taxable = 0, isnull(tcg.g_gross, 0), 0)) AS nontaxAmount,
									MIN(tcg.work_start_date) AS startDate,
									MAX(tcg.work_end_date) AS endDate
		FROM #temp_ps_payment pp
		JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = pp.pay_sheet_id
									 AND ps.Is_Deleted = 0
		JOIN CapsPay.Tc_Timecard_Header tch	ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
											AND tch.Is_Deleted = 0
											AND
											(
												@P_Check_Num IS NULL
												OR ps.Check_Number = @P_Check_Num
											)
		INNER JOIN CapsPay.vw_Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
					--AND tcg.timecard_day_id = tcd.timecard_day_id
													AND tcg.Is_Deleted = 0
		INNER JOIN CapsPay.Pr_Invoice_Group ig  ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
													AND ig.Is_Deleted = 0
													AND ig.Is_Checks_Printed = 1
		WHERE tch.Is_Deleted = 0
				AND
				(
					@P_Eor_Employee_Id IS NULL
					OR ps.Eor_Employee_Id = @P_Eor_Employee_Id
				)
				AND
				(
					@P_Check_Num IS NULL
					OR pp.pay_sheet_id IS NOT NULL
				)
		GROUP BY ps.Pay_Sheet_Id,
					ps.Check_Number;

		CREATE INDEX Ix_#Pay_sheet_gross_tax_non_tax
        ON #Pay_sheet_gross_tax_non_tax (pay_sheet_id,check_number)

		DROP TABLE IF EXISTS #Pay_sheet_expense_tax_non_tax
        CREATE TABLE #Pay_sheet_expense_tax_non_tax 
		( 
	     pay_sheet_id BIGINT, 
		 check_number INT, 
		 expense_taxamount DECIMAL(38,4), 
		 expense_nontaxamount DECIMAL(38,4) 
		)

		INSERT INTO #Pay_sheet_expense_tax_non_tax
		(
		    pay_sheet_id,
		    check_number,
		    expense_taxamount,
		    expense_nontaxamount
		)
		SELECT          Ps.pay_sheet_id,
                                   Ps.check_number,
                                   SUM(iif(Exp_def.is_taxable = 1, isnull(Tce.expense_amount, 0), 0)) AS Expense_taxamount,
                                   SUM(iif(Exp_def.is_taxable = 0, isnull(Tce.expense_amount, 0), 0)) AS Expense_nontaxamount
        FROM #temp_ps_payment pp
		JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = pp.pay_sheet_id
									 AND ps.Is_Deleted = 0
		JOIN CapsPay.Tc_Timecard_Header tch	ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
											AND tch.Is_Deleted = 0
											AND
											(
												@P_Check_Num IS NULL
												OR ps.Check_Number = @P_Check_Num
											)   
		INNER JOIN      CapsPay.vw_tc_expense Tce ON Tce.timecard_header_id = Tch.timecard_header_id
                                                  AND Tce.is_deleted = 0
        INNER JOIN      CapsPay.As_Expense_Definition Exp_def ON Exp_def.expense_definition_id = Tce.expense_definition_id
                                                              AND Exp_def.is_deleted = 0	
		INNER JOIN      CapsPay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                    AND Ig.is_deleted = 0
                                                    AND Ig.is_checks_printed = 1  
        WHERE           tch.is_deleted = 0 
				        AND 
						(@P_Eor_Employee_Id IS NULL
                            OR Ps.eor_employee_id = @P_Eor_Employee_Id)
                        AND (@P_Check_Num IS NULL
                                OR pp.pay_sheet_id IS NOT NULL)
        GROUP           BY
        Ps.pay_sheet_id,
        Ps.check_number


		CREATE INDEX Ix_#Pay_sheet_expense_tax_non_tax
        ON #Pay_sheet_expense_tax_non_tax (pay_sheet_id,check_number)

		DROP TABLE IF EXISTS #Pay_sheet_other_pay_tax_non_tax
        CREATE TABLE #Pay_sheet_other_pay_tax_non_tax 
		( 
		 pay_sheet_id BIGINT, 
		 check_number INT, 
		 other_pay_taxable_amount DECIMAL(38,2) 
		)
          
		INSERT INTO #Pay_sheet_other_pay_tax_non_tax
		(
		    pay_sheet_id,
		    check_number,
		    other_pay_taxable_amount
		)
		SELECT          Ps.pay_sheet_id,
                                   Ps.check_number,
                                   SUM(isnull(Tco.other_pay_total_gross, 0)) AS Other_pay_taxable_amount
        FROM #temp_ps_payment pp
		JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = pp.pay_sheet_id
									 AND ps.Is_Deleted = 0
		JOIN CapsPay.Tc_Timecard_Header tch	ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
											AND tch.Is_Deleted = 0
											AND
											(
												@P_Check_Num IS NULL
												OR ps.Check_Number = @P_Check_Num
											)           
		INNER JOIN      CapsPay.vw_Tc_Other_Pay Tco ON Tco.timecard_header_id = Tch.timecard_header_id
                                                     AND Tco.is_deleted = 0
        INNER JOIN      CapsPay.Pr_Invoice_Group Ig ON Ig.invoice_group_id = Ps.invoice_group_id
                                                      AND Ig.is_deleted = 0
                                                      AND Ig.is_checks_printed = 1
        WHERE        tch.is_deleted = 0 
				        AND
				        (@P_Eor_Employee_Id IS NULL
                            OR Ps.eor_employee_id = @P_Eor_Employee_Id)
                        AND (@P_Check_Num IS NULL
                                OR pp.pay_sheet_id IS NOT NULL)
        GROUP           BY
        Ps.pay_sheet_id,
        Ps.check_number


		CREATE INDEX Ix_#Pay_sheet_other_pay_tax_non_tax
        ON #Pay_sheet_other_pay_tax_non_tax (pay_sheet_id,check_number)

	   	DROP TABLE IF EXISTS #Pay_sheet_deductions
        CREATE TABLE #Pay_sheet_deductions 
		(
		 pay_sheet_id BIGINT, 
		 check_number INT, 
		 pd_amount DECIMAL(38,2)
		)
        
		INSERT INTO #Pay_sheet_deductions
		(
		    pay_sheet_id,
		    check_number,
		    pd_amount
		)
		SELECT     tch.pay_sheet_id,
                              zz.check_number,
                              SUM(tc_ded.amount) AS pd_amount
                   FROM       #tmp_pay_sheets zz
                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = zz.pay_sheet_id
                                                                AND tch.is_deleted = 0
                   INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                      AND tc_ded.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                                    AND ded_type.is_deleted = 0
                                                                    AND ded_type.deduction_type = 'OSET'
                   GROUP      BY
                    tch.pay_sheet_id,
                    zz.check_number

		CREATE INDEX Ix_#Pay_sheet_deductions
        ON #Pay_sheet_deductions (pay_sheet_id,check_number)

		DROP TABLE IF EXISTS #Pay_sheet_pay_status
        CREATE TABLE #Pay_sheet_pay_status 
		(
		 pay_sheet_id BIGINT, 
		 check_number INT, 
		 payment_status VARCHAR(10), 
		 pay_date DATE
		)

		INSERT INTO #Pay_sheet_pay_status
		(
		    pay_sheet_id,
		    check_number,
		    payment_status,
		    pay_date
		)
		SELECT     DISTINCT
                              zz.pay_sheet_id,
                              zz.check_number,
                              ppv.payment_status,
                              psv.pay_date
                   FROM       #tmp_pay_sheets zz
                   INNER JOIN CapsPay.Ps_Payment pt ON pt.pay_sheet_id = zz.pay_sheet_id
                                                       AND pt.is_deleted = 0
                                                       AND pt.check_number = zz.check_number
                   INNER JOIN CapsPay.Ps_Payment ppv ON ppv.ps_payment_void_from_id = pt.ps_payment_id
                                                        AND ppv.is_deleted = 0
                   INNER JOIN CapsPay.Ps_Pay_Sheet psv ON ppv.pay_sheet_id = psv.pay_sheet_id
                                                          AND psv.is_deleted = 0
                   INNER JOIN CapsPay.Pr_Invoice_Group igv ON igv.invoice_group_id = psv.invoice_group_id
                                                              AND igv.is_deleted = 0

		CREATE INDEX Ix_#Pay_sheet_pay_status
        ON #Pay_sheet_pay_status (pay_sheet_id,check_number)

		DROP TABLE IF EXISTS #Pay_sheet_min_max_payment_type
        CREATE TABLE #Pay_sheet_min_max_payment_type 
		(
		pay_sheet_id BIGINT, 
		check_number INT, 
		max_payment_type VARCHAR(10), 
		min_payment_type VARCHAR(10) 
	    )

		INSERT INTO #Pay_sheet_min_max_payment_type
		(
		    pay_sheet_id,
		    check_number,
		    max_payment_type,
		    min_payment_type
		)
		SELECT pp.pay_sheet_id,
                          tps.check_number,
                          MAX(pp.payment_type) AS max_payment_type,
                          MIN(pp.payment_type) AS min_payment_type
                   FROM   CapsPay.Ps_Payment pp
                   JOIN   #tmp_pay_sheets tps ON tps.pay_sheet_id = pp.pay_sheet_id
				   WHERE pp.is_deleted=0
                   GROUP  BY
                    pp.pay_sheet_id,
                    tps.check_number

		CREATE INDEX Ix_#Pay_sheet_min_max_payment_type
        ON #Pay_sheet_min_max_payment_type (pay_sheet_id)

		DROP TABLE IF EXISTS #Pay_sheet_check_amount_eft_amount
        CREATE TABLE #Pay_sheet_check_amount_eft_amount 
		( 
		 pay_sheet_id BIGINT, 
		 checknumber INT, 
		 payment_type VARCHAR(10), 
		 checkamount DECIMAL(38,2), 
		 eftamount DECIMAL(38,2), 
		 ps_amount DECIMAL(38,2) 
	    )

		INSERT INTO #Pay_sheet_check_amount_eft_amount
		(
		    pay_sheet_id,
		    checknumber,
		    payment_type,
		    checkamount,
		    eftamount,
		    ps_amount
		)
		SELECT     pp.pay_sheet_id,
                              pp.check_number AS checkNumber,
                              pp.payment_type,
                              SUM(iif(pp.payment_type = 'C', pp.amount, 0)) AS checkAmount,
                              SUM(iif(pp.payment_type = 'D', pp.amount, 0)) AS eftAmount,
                              SUM(pp.amount) AS ps_Amount
                   FROM       CapsPay.Ps_Pay_Sheet ps
                   INNER JOIN #tmp_pay_sheets2 zz ON ps.pay_sheet_id = zz.pay_sheet_id
                   INNER JOIN CapsPay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                       AND pp.is_deleted = 0
                                                       AND pp.check_number = zz.check_number
                  WHERE ps.is_deleted=0
                   GROUP      BY
                    pp.pay_sheet_id,
                    pp.payment_type,
                    pp.check_number

		CREATE INDEX Ix_#Pay_sheet_check_amount_eft_amount
        ON #Pay_sheet_check_amount_eft_amount (pay_sheet_id,checknumber,payment_type)

		DROP TABLE IF EXISTS #Pay_sheet_void_check_amount
        CREATE TABLE #Pay_sheet_void_check_amount 
		( 
		 pay_sheet_id BIGINT, 
		 checknumber INT, 
		 voidamount DECIMAL(38,2), 
		 voiddate DATE
		)

		INSERT INTO #Pay_sheet_void_check_amount
		(
		    pay_sheet_id,
		    checknumber,
		    voidamount,
		    voiddate
		)
		SELECT     pp.pay_sheet_id,
                              ppv.check_number,
                              SUM(iif(ppv.payment_status = 'V', pp.amount, NULL)) AS voided,
                              iif(ppv.payment_status = 'V', ppv.pay_date, NULL) AS voidDate
                   FROM       #Pay_sheet_pay_status ppv
                   INNER JOIN CapsPay.Ps_Payment pp ON ppv.pay_sheet_id = pp.pay_sheet_id
                                                       AND ppv.check_number = pp.check_number
                WHERE  pp.is_deleted=0
                   GROUP      BY
                    pp.pay_sheet_id,
                    ppv.check_number,
                    iif(ppv.payment_status = 'V', ppv.pay_date, NULL)

		CREATE INDEX Ix_#Pay_sheet_void_check_amount
        ON #Pay_sheet_void_check_amount (pay_sheet_id,checknumber)


		DROP TABLE IF EXISTS #Stop_Payment
        CREATE TABLE #Stop_Payment
		(
		 check_number INT,
		 stop_Date DATETIME
		)

		INSERT INTO #Stop_Payment
		(
		    check_number,
		    stop_Date
		)
		SELECT    psa.check_number,
                             psa.request_date AS stop_Date
                   FROM      CapsPay.Ps_Stop_Payment_Detail psa
                   WHERE     psa.stop_payment_action_type = 'A' AND psa.is_deleted=0

		CREATE INDEX Ix_#Stop_Payment
        ON #Stop_Payment (check_number)
		
		INSERT INTO #tmp_pre_result 
			(
			checkNumber, bankNumber, checkDate, startdate, enddate,
			checkAmount, eftAmount, paid, paidDate, voided,
			voidDate, stopDate, taxState, taxAmount, nontaxAmount,
			checkType, paymentType, postDate, batchId, projectId,
			clientId, clientName, amCustomerNum, invoiceNumber,
			payeeSSN, payeeName, payeeCorp, eorEmployeeId,
			offsetRecordsCount, detail_type, stopPaymentStatus,
			checkStatus, fileRefId
			)		  
          SELECT          DISTINCT --pp.ps_payment_id,
                          pp.check_number AS checkNumber,
                          bank.bank_no AS bankNumber,
                          ps.pay_date AS checkDate,
                          pcx.startdate,
                          pcx.enddate,
                          ps_ca_efa.checkamount,
                          ps_ca_efa.eftamount,
                          iif(ig.is_checks_printed = 1, isnull(ps_ca_efa.ps_amount, 0)
                                                        + isnull(pd.pd_amount, 0), 0) AS paid,
                          iif(ig.is_checks_printed = 1, ig.pay_date, NULL) AS paidDate,
                          ps_void.voidamount AS voided,
                          ps_void.voiddate AS voidDate,
                          sp.stop_date AS stopDate,
                          '' AS taxState,
                          iif(zz.batch_type != 'Reissue-Checks', isnull(pcx.taxamount, 0)
                                                                 + isnull(pc_expense.expense_taxamount, 0)
                                                                 + isnull(pc_other_pay.other_pay_taxable_amount, 0), 0) AS taxAmount,
                          iif(zz.batch_type != 'Reissue-Checks', isnull(pcx.nontaxamount, 0)
                                                                 + isnull(pc_expense.expense_nontaxamount, 0), 0) AS nontaxAmount,
                          iif(pp.payment_type = 'C'
                              AND zz.batch_type = 'Reissue-Checks', 'Reissue', iif(ps_mpt.max_payment_type != ps_mpt.min_payment_type, 'Check/DD', iif(pp.payment_type = 'D', 'Deposit', iif(
                                                                                                                                                   pp.payment_type != 'D', 'Check', ''))
                                                                               )) AS checkType,
                          pp.Payment_Type AS paymentType,
                          format(isnull(pp.cleared_datetime, iif(pp.payment_type = 'D', ps.pay_date, pp.cleared_datetime)), 'yyyy-MM-dd') AS postDate,
                          zz.batch_id AS batchId,
                          ig.project_id AS projectId,
                          ig.client_id AS clientId,
                          cl.client_name AS clientName,
                          cl.am_customer_num AS amCustomerNum,
                          zz.invoice_id AS invoiceNumber,
                          COALESCE(ps.ssn, '') AS payeeSSN,
                          COALESCE(ps.last_name, '') + ', '
                          + COALESCE(ps.first_name, '') AS payeeName,
                          iif(COALESCE(ps.eor_loan_out_corp_id, 0) > 0, ps.payee, NULL) AS payeeCorp,
                          ps.eor_employee_id AS eorEmployeeId,
                          NULL AS offsetRecordsCount,
                          '01-details' AS detail_type,
						  psps.Short_Description AS stopPaymentStatus,
						  pps.Short_Description AS checkStatus,
						  ps.File_Reference_Id AS fileRefId
		  FROM            #tmp_pay_sheets2 zz 
          INNER JOIN      CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = zz.pay_sheet_id
          INNER JOIN      CapsPay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                   AND pp.is_deleted = 0
                                                   AND pp.check_number = zz.check_number
          INNER JOIN      CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                         AND ig.is_deleted = 0
                                                         AND ig.is_checks_printed = 1
          INNER JOIN      CapsPay.Aa_Bank bank ON bank.bank_id = COALESCE(ig.bank_id, pp.bank_id)
          -- AND bank.is_deleted = 0
          INNER JOIN      #Pay_sheet_min_max_payment_type ps_mpt ON ps_mpt.pay_sheet_id = pp.pay_sheet_id
          LEFT OUTER JOIN CapsPay.Ps_Payment ppr ON pp.ps_payment_reissue_from_id = ppr.ps_payment_id
                                                    AND ppr.is_deleted = 0
          LEFT OUTER JOIN #Pay_sheet_gross_tax_non_tax pcx ON pcx.pay_sheet_id = COALESCE(ppr.pay_sheet_id, ps.pay_sheet_id)
                                                             AND pcx.check_number = pp.check_number
          LEFT OUTER JOIN #Pay_sheet_expense_tax_non_tax pc_expense ON pc_expense.pay_sheet_id = COALESCE(ppr.pay_sheet_id, ps.pay_sheet_id)
                                                                      AND pc_expense.check_number = pp.check_number
          LEFT OUTER JOIN #Pay_sheet_other_pay_tax_non_tax pc_other_pay ON pc_other_pay.pay_sheet_id = COALESCE(ppr.pay_sheet_id, ps.pay_sheet_id)
                                                                          AND pc_other_pay.check_number = pp.check_number
          LEFT OUTER JOIN #Pay_sheet_pay_status ppv ON ppv.pay_sheet_id = ps.pay_sheet_id
                                                      AND ppv.check_number = pp.check_number
          LEFT OUTER JOIN #Pay_sheet_deductions pd ON pd.pay_sheet_id = ps.pay_sheet_id
                                                     AND pd.check_number = pp.check_number
          LEFT OUTER JOIN CapsPay.Cl_Client cl ON cl.client_id = ig.client_id AND cl.is_deleted=0
          LEFT OUTER JOIN #Pay_sheet_check_amount_eft_amount ps_ca_efa ON ps_ca_efa.pay_sheet_id = ps.pay_sheet_id
                                                                         AND ps_ca_efa.checknumber = zz.check_number
                                                                         AND ISNULL(ps_ca_efa.payment_type, '') = ISNULL(pp.payment_type, '')
          LEFT OUTER JOIN #Pay_sheet_void_check_amount ps_void ON ps_void.pay_sheet_id = ps.pay_sheet_id
                                                                 AND ps_void.checknumber = zz.check_number
          LEFT OUTER JOIN #Stop_Payment sp ON sp.Check_Number = pp.Check_Number 
											 AND pp.Payment_Type='C'
          LEFT OUTER JOIN CapsPay.Ps_Stop_Payment_Status psps ON psps.Stop_Payment_Status_Id = pp.Stop_Payment_Status_Id AND psps.Is_Deleted=0
		  LEFT OUTER JOIN CapsPay.Ps_Payment_Status pps ON pps.Payment_Status_Id = pp.Payment_Status_Id
														   AND pps.Is_Deleted = 0
		  WHERE           ps.is_deleted = 0
          ORDER           BY
            pp.check_number,
            ps.pay_date;


          SET @P_Order_By = isnull(@P_Order_By, 'checkDate');
          SET @Sql = 'Insert Into #tmp_results Select * From #tmp_pre_result ORDER BY '
                     + @P_Order_By + ' OFFSET '
                     + CONVERT(VARCHAR, @P_Pageoffset)
                     + ' ROWS FETCH NEXT '
                     + CONVERT(VARCHAR, @P_Pagelimit)
                     + ' ROWS ONLY';

          EXEC sp_executesql
            @Sql;

          INSERT INTO #tmp_results
          SELECT --0 AS Ps_Payment_Id,
          0 AS checkNumber,
          '' AS bankNumber,
          GETDATE() AS checkDate,
          NULL AS startdate,
          NULL AS enddate,
          NULL AS checkAmount,
          NULL AS eftAmount,
          SUM(paid) AS paid,
          NULL AS paidDate,
          NULL AS voided,
          NULL AS voidDate,
          NULL AS stopDate,
          '' AS taxState,
          NULL AS taxAmount,
          NULL AS nontaxAmount,
          '' AS checkType,
          ' ' AS paymentType,
          NULL AS postDate,
          '' AS batchId,
          0 AS projectId,
          0 AS clientId,
          '' AS clientName,
          '' AS amCustomerNum,
          0 AS invoiceNumber,
          NULL AS payeeSSN,
          NULL AS payeeName,
          NULL AS payeeCorp,
          0 AS eorEmployeeId,
          COUNT(*) AS offsetRecordsCount,
          '02-Totals' AS detail_type,
		  '' AS Stop_Status,
		  '' AS checkStatus,
		  '' AS fileRefId
          FROM   #tmp_pre_result;

          SELECT *
          FROM   #tmp_results
          ORDER  BY
            id;
      END TRY

      BEGIN CATCH
          THROW;
      END CATCH;

	  
    DROP TABLE IF EXISTS #tmp_results;
	DROP TABLE IF EXISTS #FilteredPaySheets
	DROP TABLE IF EXISTS  #tmp_pay_sheets

  END;
GO 