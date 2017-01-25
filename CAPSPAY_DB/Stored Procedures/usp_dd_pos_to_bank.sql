CREATE PROCEDURE Capspay.usp_dd_pos_to_bank (@P_Bank_Id      TINYINT,
                                            @P_Payment_Type VARCHAR(1),
                                            @P_Order_By     VARCHAR(100),
                                            @P_Page_Offset  BIGINT,
								    @P_Page_Limit	INT,
                                            @P_Filter_Param VARCHAR(200),
                                            @P_Eor_Id       TINYINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Total_Rec_Count INT
      DECLARE @V_Sql NVARCHAR(4000)

      CREATE TABLE #tmp_results
        (
           checknumber                           BIGINT,
           employeename                          VARCHAR(300),
           ssn                                   VARCHAR(15),
           amcustomernumber                      VARCHAR(20),
           invoicegroupid                        BIGINT,
           invoiceid                             BIGINT,
           batchid                               BIGINT,
           checkamount                           DECIMAL(18, 2),
           employeebankroutenumber               VARCHAR(15),
           employeebankaccountnumber             VARCHAR(20),
           payee                                 VARCHAR(200),
           bankname                              VARCHAR(35),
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
           transactioncode                       VARCHAR(2),
           achbatchheaderstandardentryclasscode  VARCHAR(3),
           achfileheaderrecordtype               VARCHAR(1),
           achfileheaderprioritycode             VARCHAR(2),
           achbatchcontrolrecordtype             VARCHAR(1),
           achbatchcontrolserviceclasscode       VARCHAR(3),
           achfilecontrolrecordtype              VARCHAR(1)
        )

      SET @V_Sql='Insert Into #tmp_results Select *
	 From (
	 SELECT     Pp.check_number AS checkNumber,
                 concat(Ps.first_name, '' '', Ps.middle_initial, '' '', Ps.last_name) AS employeeName,
                 Ps.ssn AS ssn,
                 cl.Am_Customer_Num AS amCustomerNumber,
                 Ig.invoice_group_id AS invoiceGroupId,
                 Inv.invoice_num AS invoiceId,
                 Pb.batch_id AS batchId,
                 Pp.amount AS checkAmount,
			  pp.Bank_Route AS employeeBankRouteNumber,
			  pp.Bank_Acct AS employeeBankAccountNumber,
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
			  isnull(bank_type.transaction_code,22) AS transactionCode,/*if account type is null, by default considering account type as checking*/
			  bank.Ach_Batch_Header_Standard_Entry_Class_Code as achBatchHeaderStandardEntryClassCode,
			  bank.Ach_File_Header_Record_Type AS achFileHeaderRecordType,
			  bank.Ach_File_Header_Priority_Code AS achFileHeaderPriorityCode,
			  bank.Ach_Batch_Control_Record_Type  as achBatchControlRecordType,
			  bank.Ach_Batch_control_Service_Class_Code as achBatchcontrolServiceClassCode,
			  bank.Ach_file_Control_Record_Type as achFileControlRecordType
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Ps_Pay_Sheet ps ON Ig.invoice_group_id = Ps.invoice_group_id
                                            AND Ig.is_deleted = 0
      INNER JOIN Capspay.Ps_Payment pp ON Pp.pay_sheet_id = Ps.pay_sheet_id
                                          AND Pp.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice inv ON Inv.invoice_group_id = Ig.invoice_group_id
	 AND Inv.is_deleted = 0
	 INNER JOIN Capspay.Pa_Batch pb ON Pb.invoice_id = Inv.invoice_id
	 AND Pb.is_deleted = 0
	 INNER JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id AND cl.Is_Deleted=0
	 LEFT JOIN CapsPay.Aa_Bank bank ON bank.Bank_Id = ig.bank_id AND bank.Is_Deleted=0
	 INNER JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = ig.Eor_Id AND eor.Is_Deleted=0
      LEFT JOIN  Capspay.Aa_Ach_Banking_Type bank_type ON bank_type.bank_account_type = pp.acct_type
                                                    AND bank_type.transaction_type = ''C''
	 WHERE      Ig.is_sent_to_accounting = 1
			  AND ISNULL(pp.amount,0)!=0
			  AND ig.eor_id='
                 + CONVERT(VARCHAR, @P_Eor_Id)
                 + '
                 AND Pp.is_sent_to_bank = 0
                 AND Pp.cleared_datetime IS NULL
                 AND isnull(Pp.payment_status, '''') = ''''
                 AND ig.bank_id = '
                 + CONVERT(VARCHAR, @P_Bank_Id)
                 + ' AND Pp.payment_type = '''
                 + @P_Payment_Type + ''' AND ps.Pay_Date='''
                 + CONVERT(VARCHAR(50), CONVERT(DATE, GETDATE()))
                 + '''  ) as a Where 1=1 ' + @P_Filter_Param

      PRINT @V_Sql

      EXEC sp_executesql
        @V_Sql

      UPDATE #tmp_results
      SET    totalcount = (SELECT COUNT(*)
                           FROM   #tmp_results)

      SET @V_Sql='Select * From #tmp_results '
                 + iif(@P_Order_By IS NOT NULL, 'Order By '+@P_Order_By+' Offset '+CONVERT(VARCHAR, @P_Page_Offset), 'Order By checkNumber Desc Offset '+CONVERT( VARCHAR, @P_Page_Offset))
                 + ' Rows Fetch Next '+CONVERT(VARCHAR,@P_Page_Limit)+' Rows Only '
PRINT @V_Sql
      EXEC sp_executesql
        @V_Sql
  END 
