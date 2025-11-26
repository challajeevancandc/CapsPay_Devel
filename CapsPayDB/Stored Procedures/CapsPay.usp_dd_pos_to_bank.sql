SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[usp_dd_pos_to_bank] (@P_Bank_Id      TINYINT,
                                                @P_Payment_Type VARCHAR(1),
                                                @P_Order_By     VARCHAR(100),
                                                @P_Page_Offset  BIGINT,
                                                @P_Page_Limit   INT,
                                                @P_Filter_Param VARCHAR(200),
                                                @P_Eor_Id       TINYINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Total_Rec_Count INT
      DECLARE @V_Sql NVARCHAR(Max)

	  SET @P_Filter_Param=REPLACE(@P_Filter_Param,'ddEffectiveDate','convert(date,ddEffectiveDate)')

	 IF OBJECT_ID('tempdb..#zz_dd_info') IS NOT NULL
        DROP TABLE #zz_dd_info
	 
	 IF OBJECT_ID('tempdb..#tmp_results') IS NOT NULL
        DROP TABLE #tmp_results

      CREATE TABLE #zz_dd_info
	 (
	   Eor_Employee_Id BIGINT,
	   check_number BIGINT,
	   Acct_Type VARCHAR(20)
	 )

	 
	 CREATE TABLE #tmp_results
        (
	       psPaymentId					         BIGINT,
           checknumber                           BIGINT,
           employeename                          VARCHAR(300),
		   empname								 VARCHAR(300),
           ssn                                   VARCHAR(15),
           amcustomernumber                      VARCHAR(20),
           invoicegroupid                        BIGINT,
           invoiceids                            VARCHAR(8000),
           batchids                              VARCHAR(8000),
           checkamount                           DECIMAL(18, 2),
           employeebankroutenumber               VARCHAR(15),
           employeebankaccountnumber             VARCHAR(20),
           employerbankaccountnumber             VARCHAR(20),
           payee                                 VARCHAR(200),
           bankname                              VARCHAR(78),
           eorid                                 TINYINT,
           corpcode                              VARCHAR(8),
           paymenttypeindication                 VARCHAR(1),
           totalcount                            INT,
           checkdate                             DATE,
           achentrydetailrecordtype              VARCHAR(1),
           achfileheaderimmediatedestination     VARCHAR(10),
           achfileheaderimmediateorigin          VARCHAR(10),
           achfileheaderimmediatedestinationname VARCHAR(23),
           achfileheaderimmediateoriginname      VARCHAR(23),
           achbatchheaderrecordtype              VARCHAR(1),
           achbatchheaderserviceclasscode        VARCHAR(3),
           achbatchheadercompanyname             VARCHAR(16),
           achbatchheaderdiscretionarydata       VARCHAR(2),
           achbatchheadercompanyid               VARCHAR(10),
           achbatchheadercompanyentrydescription VARCHAR(10),
           achbatchheaderimmediateorigindfi      VARCHAR(8),
           employeetransactioncode               VARCHAR(2),
           employertransactioncode               VARCHAR(2),
           achbatchheaderstandardentryclasscode  VARCHAR(3),
           achfileheaderrecordtype               VARCHAR(1),
           achfileheaderprioritycode             VARCHAR(2),
           achbatchcontrolrecordtype             VARCHAR(1),
           achbatchcontrolserviceclasscode       VARCHAR(3),
           achfilecontrolrecordtype              VARCHAR(1),
		   ddEffectiveDate                       DATE,
		    unmaskedSSN                    VARCHAR(15)
        )

      IF ( @P_Payment_Type = 'D' )
        BEGIN

		   SET @V_Sql = '
		   INSERT INTO #zz_dd_info
		   SELECT ps.Eor_Employee_Id,
				Pp.check_number,
				COALESCE(pp.Acct_Type, ''C'') AS Acct_Type
		   FROM   Capspay.Pr_Invoice_Group ig
				INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
						 AND ps.is_deleted = 0
				INNER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
						 AND Pp.is_deleted = 0
				INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
						 AND cl.Is_Deleted = 0
				LEFT JOIN CapsPay.Aa_Bank bank ON bank.Bank_Id = ig.bank_id
						AND bank.Is_Deleted = 0
				INNER JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = ig.Eor_Id
						 AND eor.Is_Deleted = 0
				LEFT JOIN Capspay.Aa_Ach_Banking_Type employee_bank_type ON employee_bank_type.bank_account_type = pp.acct_type
						AND employee_bank_type.transaction_type = ''C''
				LEFT JOIN Capspay.Aa_Ach_Banking_Type employer_bank_type ON employer_bank_type.bank_account_type = bank.acct_type
						AND employer_bank_type.transaction_type = ''D''
				LEFT JOIN CapsPay.ps_payment ppv ON ppv.Ps_Payment_Void_From_Id = pp.ps_payment_id
						AND ppv.is_deleted = 0
				LEFT JOIN capspay.ps_pay_sheet psv ON psv.pay_sheet_id = ppv.pay_sheet_id
						AND psv.is_deleted = 0
						AND psv.pay_date = ps.pay_date
				LEFT JOIN capspay.pr_invoice_group igv ON psv.invoice_group_id = igv.invoice_group_id
						AND igv.is_deleted = 0
						AND igv.is_sent_to_accounting = 1
		   WHERE  Ig.is_sent_to_accounting = 1
				AND Ig.is_deleted = 0
				AND igv.Invoice_Group_Id IS NULL
				AND Isnull(pp.amount, 0) != 0				
				AND Pp.is_sent_to_bank = 0
				AND Pp.cleared_datetime IS NULL
				AND pp.check_number IS NOT NULL
				AND pp.Payment_Type = ''D''
				AND ig.eor_id = ' + CONVERT(VARCHAR, @P_Eor_Id) + '
				AND ig.bank_id = ' + CONVERT(VARCHAR, @P_Bank_Id)
						         + ' AND Pp.payment_type = '''
									  + @P_Payment_Type
									  + ''' AND ps.Pay_Date >= '''
									  + CONVERT(VARCHAR(50), CONVERT(DATE, Getdate() - 14))  + ''''
									  -- + '''  ) as a Where 1=1 '
									 + '
		   GROUP  BY ps.Eor_Employee_Id,
				   Pp.check_number,
				   pp.Acct_Type
		   HAVING Sum(pp.Amount) > 0 ;';		

		   EXEC Sp_executesql @V_Sql;

            SET @V_Sql = 'Insert Into #tmp_results SELECT * FROM ('
		  SET @V_Sql = @V_Sql + N'		 
				    SELECT
					   DISTINCT 
					   pm.Ps_Payment_Id AS psPaymentId,
					   t1.check_number                                                  AS checkNumber,
					   Concat(sheet.last_name, '' '', sheet.first_name, '' '', sheet.middle_initial) AS employeeName,
					   Concat(sheet.last_name, '', '', sheet.first_name) AS empName,
					   Concat(''xxx-xx-'',right(sheet.ssn,4)) AS ssn,
					   cl.Am_Customer_Num                                               AS amCustomerNumber,
					   Ig.invoice_group_id                                              AS invoiceGroupId,
					   ''''                                                               AS invoiceIds,
					   ''''                                                               AS batchIds,
					   pm.amount                                                        AS checkAmount,
					   CapsPay.ufn_return_numbers(pm.Bank_Route)                           AS employeeBankRouteNumber,
					   CapsPay.ufn_return_numbers(pm.Bank_Acct)                           AS employeeBankAccountNumber,
					   bank.Bank_Account                                                AS employerBankAccountNumber,
					   sheet.Payee                                                         AS payee,
					   bank.Bank_Name                                                   AS bankName,
					   ig.Eor_Id                                                       AS eorId,
					   eor.Corp_Code                                                    AS corpCode,
					   ''I''                           AS paymentTypeIndication,
					   0                                                                AS totalCount,
					   sheet.Pay_Date                                                      AS checkDate,
					   bank.ach_entry_detail_record_type                                AS achEntryDetailRecordType,
					   bank.ach_file_header_immediate_destination                       AS achFileHeaderImmediateDestination,
					   bank.ach_file_header_immediate_origin                            AS achFileHeaderImmediateOrigin,
					   bank.ach_file_header_immediate_destination_name                  AS achFileHeaderImmediateDestinationName,
					   bank.ach_file_header_immediate_origin_name                       AS achFileHeaderImmediateOriginName,
					   bank.ach_batch_header_record_type                                AS achBatchHeaderRecordType,
					   bank.ach_batch_header_service_class_code                         AS achBatchHeaderServiceClassCode,
					   bank.ach_batch_header_company_name                               AS achBatchHeaderCompanyName,
					   bank.ach_batch_header_discretionary_data                         AS achBatchHeaderDiscretionaryData,
					   bank.ach_batch_header_company_id                                 AS achBatchHeaderCompanyId,
					   bank.ach_batch_header_company_entry_description                  AS achBatchHeaderCompanyEntryDescription,
					   Isnull(bank.ach_batch_header_origin_dfi, '''')                     AS achBatchHeaderImmediateOriginDfi,
					   Isnull(employee_bank_type.transaction_code, 22)                  AS employeetransactionCode,/*if account type is null, by default considering account type as checking*/
					   Isnull(employer_bank_type.transaction_code, 22)                  AS employertransactionCode,/*if account type is null, by default considering account type as checking*/
					   bank.Ach_Batch_Header_Standard_Entry_Class_Code                  AS achBatchHeaderStandardEntryClassCode,
					   bank.Ach_File_Header_Record_Type                                 AS achFileHeaderRecordType,
					   bank.Ach_File_Header_Priority_Code                               AS achFileHeaderPriorityCode,
					   bank.Ach_Batch_Control_Record_Type                               AS achBatchControlRecordType,
					   bank.Ach_Batch_control_Service_Class_Code                        AS achBatchcontrolServiceClassCode,
					   bank.Ach_file_Control_Record_Type                                AS achFileControlRecordType,
					   ig.Dd_Effective_Date                                             AS ddEffectiveDate,
					   sheet.ssn                                                           AS  unmaskedSSN
				    FROM #zz_dd_info t1
				    INNER JOIN CapsPay.Ps_Payment pm ON pm.Check_Number = t1.Check_Number AND COALESCE(pm.Acct_Type, ''C'') = t1.Acct_Type
				    INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON  sheet.Pay_Sheet_Id = pm.Pay_Sheet_Id
				    INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
				    INNER JOIN CapsPay.Aa_Bank bank ON bank.Bank_Id = ig.Bank_Id
				    INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id 
				    INNER JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = ig.Eor_Id 
				    LEFT JOIN Capspay.Aa_Ach_Banking_Type employee_bank_type
							   ON employee_bank_type.bank_account_type = t1.acct_type
								 AND employee_bank_type.transaction_type = ''C''
				    LEFT JOIN Capspay.Aa_Ach_Banking_Type employer_bank_type
						  ON employer_bank_type.bank_account_type = bank.acct_type
							 AND employer_bank_type.transaction_type = ''D''
				    WHERE pm.Is_Deleted = 0 
				    AND sheet.Is_Deleted = 0
				    AND ig.Is_Deleted = 0 
				    AND bank.Is_Deleted = 0 
				    AND cl.Is_Deleted = 0 
				    AND eor.Is_Deleted = 0
					AND pm.Payment_Type = ''D''
				    AND Isnull(pm.payment_status, '''') != ''V'' ) a WHERE 1 = 1 '
				    + Iif((@P_Filter_Param LIKE '%batchIds%' OR @P_Filter_Param LIKE '%invoiceIds%'), '', @P_Filter_Param)
			END
			ELSE IF( @P_Payment_Type = 'C' )
						  BEGIN
							 SET @V_Sql='Insert Into #tmp_results Select *'
							 SET @V_Sql=@V_Sql + N'From (
				    SELECT     DISTINCT 
				    pp.Ps_Payment_Id AS psPaymentId,
				    Pp.check_number AS checkNumber,
					concat(Ps.last_name, '' '', Ps.first_name, '' '', Ps.middle_initial) AS employeeName,
				    concat(Ps.last_name, '', '', Ps.first_name) AS empName,
				    Concat(''xxx-xx-'',right(ps.ssn,4)) AS ssn,
				    cl.Am_Customer_Num AS amCustomerNumber,
				    Ig.invoice_group_id AS invoiceGroupId,
				    '''' AS invoiceIds,
				    '''' AS batchIds,
				    Pp.amount AS checkAmount,
				    CapsPay.ufn_return_numbers(Pp.Bank_Route)                           AS employeeBankRouteNumber,
					CapsPay.ufn_return_numbers(Pp.Bank_Acct)                           AS employeeBankAccountNumber,
				    bank.Bank_Account AS employerBankAccountNumber,
				    ps.Payee AS payee,
				    bank.Bank_Name AS bankName,
				    eor.Eor_Id AS eorId,
				    eor.Corp_Code AS corpCode,
				    IIF(pp.Payment_Status=''V'',''C'',''I'') AS paymentTypeIndication,
				    0 AS totalCount,
				    ps.Pay_Date as checkDate,
				    bank.ach_entry_detail_record_type AS achEntryDetailRecordType,
				    bank.ach_file_header_immediate_destination AS achFileHeaderImmediateDestination,
				    bank.ach_file_header_immediate_origin AS achFileHeaderImmediateOrigin,
				    bank.ach_file_header_immediate_destination_name AS achFileHeaderImmediateDestinationName,
				    bank.ach_file_header_immediate_origin_name AS achFileHeaderImmediateOriginName,
				    bank.ach_batch_header_record_type AS achBatchHeaderRecordType,
				    bank.ach_batch_header_service_class_code AS achBatchHeaderServiceClassCode,
				    bank.ach_batch_header_company_name AS achBatchHeaderCompanyName,
				    bank.ach_batch_header_discretionary_data AS achBatchHeaderDiscretionaryData,
				    bank.ach_batch_header_company_id AS achBatchHeaderCompanyId,
				    bank.ach_batch_header_company_entry_description AS achBatchHeaderCompanyEntryDescription,
				    isnull(bank.ach_batch_header_origin_dfi, '''') AS achBatchHeaderImmediateOriginDfi,
				    isnull(employee_bank_type.transaction_code,22) AS employeetransactionCode,/*if account type is null, by default considering account type as checking*/
				    isnull(employer_bank_type.transaction_code,22) AS employertransactionCode,/*if account type is null, by default considering account type as checking*/
				    bank.Ach_Batch_Header_Standard_Entry_Class_Code as achBatchHeaderStandardEntryClassCode,
				    bank.Ach_File_Header_Record_Type AS achFileHeaderRecordType,
				    bank.Ach_File_Header_Priority_Code AS achFileHeaderPriorityCode,
				    bank.Ach_Batch_Control_Record_Type  as achBatchControlRecordType,
				    bank.Ach_Batch_control_Service_Class_Code as achBatchcontrolServiceClassCode,
				    bank.Ach_file_Control_Record_Type as achFileControlRecordType,
					ig.Dd_Effective_Date as ddEffectiveDate,
					ps.ssn                                                           AS  unmaskedSSN
				    FROM       Capspay.Pr_Invoice_Group ig
				    INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
							 AND ps.is_deleted = 0
				    INNER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
							 AND Pp.is_deleted = 0
				    INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted=0
				    LEFT JOIN CapsPay.Aa_Bank bank ON bank.Bank_Id = ig.bank_id AND bank.Is_Deleted=0
				    INNER JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = ig.Eor_Id AND eor.Is_Deleted=0
				    LEFT JOIN  Capspay.Aa_Ach_Banking_Type employee_bank_type ON employee_bank_type.bank_account_type = pp.acct_type
								    AND employee_bank_type.transaction_type = ''C''
				    LEFT JOIN  Capspay.Aa_Ach_Banking_Type employer_bank_type ON employer_bank_type.bank_account_type = bank.acct_type
								    AND employer_bank_type.transaction_type = ''D''
				    WHERE      Ig.is_sent_to_accounting = 1 AND Ig.is_deleted = 0
				    AND ISNULL(pp.amount,0)!=0
				    AND pp.check_number IS NOT NULL
				    AND ig.eor_id='
									  + CONVERT(VARCHAR, @P_Eor_Id)
									  + '
				    AND Pp.is_sent_to_bank = 0
				    AND Pp.cleared_datetime IS NULL
				    -- AND isnull(Pp.payment_status, '''') = ''''
				    AND ig.bank_id = '
                       + CONVERT(VARCHAR, @P_Bank_Id)
                       + ' AND Pp.payment_type = '''
                       + @P_Payment_Type
                       + ''' AND ps.Pay_Date >= '''
                       + CONVERT(VARCHAR(50), CONVERT(DATE, Getdate() - 90))   --#16852: extend look back period to 90 days
                       + '''  ) as a Where 1=1 '
                       + Iif((@P_Filter_Param LIKE '%batchIds%' OR @P_Filter_Param LIKE '%invoiceIds%'), '', @P_Filter_Param)
        END
	         
      EXEC Sp_executesql
        @V_Sql

      CREATE INDEX Ix_#tmp_results
        ON #tmp_results(checknumber)
        Include(Batchids, Invoiceids)

      SELECT DISTINCT o.checknumber,
                      Stuff((SELECT DISTINCT Concat(',', pb.batch_id)
                             FROM   #tmp_results i
                                    INNER JOIN Capspay.Ps_Pay_Sheet ps
                                            ON i.checknumber = ps.check_number
                                               AND ps.is_deleted = 0
                                    INNER JOIN Capspay.Tc_Timecard_Header tch
                                            ON tch.pay_sheet_id = ps.pay_sheet_id
                                               AND tch.is_deleted = 0
                                    INNER JOIN Capspay.Pa_Batch pb
                                            ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                             WHERE  i.checknumber = o.checknumber
                             FOR Xml Path('')), 1, 1, '') AS batchids,
                      Stuff((SELECT DISTINCT Concat(',', inv.invoice_num)
                             FROM   #tmp_results i
                                    INNER JOIN Capspay.Ps_Pay_Sheet ps
                                            ON i.checknumber = ps.check_number
                                               AND ps.is_deleted = 0
                                    INNER JOIN Capspay.Tc_Timecard_Header tch
                                            ON tch.pay_sheet_id = ps.pay_sheet_id
                                               AND tch.is_deleted = 0
                                    INNER JOIN Capspay.Pa_Batch pb
                                            ON pb.batch_id = tch.batch_id
                                               AND pb.is_deleted = 0
                                    INNER JOIN Capspay.Pr_Invoice inv
                                            ON inv.invoice_id = pb.invoice_id
                                               AND inv.is_deleted = 0
                             WHERE  i.checknumber = o.checknumber
                             FOR Xml Path('')), 1, 1, '') AS invoiceIds
      INTO   #tmp_bank_invoice_num
      FROM   #tmp_results o

      CREATE INDEX Ix_#tmp_bank_invoice_num
        ON #tmp_bank_invoice_num(checknumber)
        Include(Batchids, Invoiceids)

      UPDATE T
      SET    T.batchids = c.batchids,
             T.invoiceids = c.invoiceids
      FROM   #tmp_results t
             INNER JOIN #tmp_bank_invoice_num AS c
                     ON c.checknumber = t.checknumber

      UPDATE #tmp_results
      SET    totalcount = (SELECT Count(*)
                           FROM   #tmp_results)

	
      SET @V_Sql='Select * From #tmp_results Where 1=1 '
                 + @P_Filter_Param
                 + Iif(@P_Order_By IS NOT NULL, 'Order By '+@P_Order_By+' Offset '+CONVERT(VARCHAR, @P_Page_Offset), 'Order By checkNumber Desc Offset '+CONVERT( VARCHAR, @P_Page_Offset))
                 + ' Rows Fetch Next '
                 + CONVERT(VARCHAR, @P_Page_Limit)
                 + ' Rows Only '

      EXEC Sp_executesql
        @V_Sql
  END;
  GO