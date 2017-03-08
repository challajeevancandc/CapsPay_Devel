-- select * from capspay.aa_bank where is_deleted = 0;


ALTER PROCEDURE CapsPay.Rp_AR_ACH_Debit
(
    @P_Office_Id         TINYINT,
    @P_Client_Id         VARCHAR(Max),
    @P_Project_Id        VARCHAR(Max),
    @P_Invoice_Group_From      BIGINT,
    @P_Invoice_Group_To        BIGINT,
    @P_Invoice_Num_From      BIGINT,
    @P_Invoice_Num_To        BIGINT,
    @P_Invoice_Date_From DATE,
    @P_Invoice_Date_To   DATE,
    @P_Payment_Due_Date_From DATE,
    @P_Payment_Due_Date_To DATE,
    @P_Credit_Terms      VARCHAR(10),
	@P_Bank_No			 VARCHAR(10),
	@P_Is_Prenote        TINYINT,
	@P_Is_Create_Batch_Id TINYINT,
	@P_Is_Recreate_Batch  TINYINT,
	@P_Processed_Date	 DATE,
    @P_Eor_Id            TINYINT,
    @P_User_Id           INT
)
AS 
BEGIN

	DECLARE @entry_addenda_count BIGINT;
	DECLARE @total_debit DECIMAL(18, 2);
	DECLARE @entry_hash BIGINT;
	DECLARE @batch_count BIGINT;
	DECLARE @block_count BIGINT;


-- SELECT * FROM capspay.su_lookup;
-- select distinct parent_table from capspay.su_text where is_deleted = 0
-- select * from capspay.su_text where  parent_table = 'PC'
-- select * from capspay.Su_Text where parent_type = 'Credit'
-- SELECT * FROM information_schema.columns where column_name = 'Credit_Terms'
/*

DECLARE @RC int
DECLARE @P_Office_Id tinyint = null
DECLARE @P_Client_Id varchar(max) = null
DECLARE @P_Project_Id varchar(max) = null
DECLARE @P_Invoice_Group_From bigint = null
DECLARE @P_Invoice_Group_To bigint = null
DECLARE @P_Invoice_Num_From bigint = null
DECLARE @P_Invoice_Num_To bigint = null
DECLARE @P_Invoice_Date_From date = '2017-02-01'
DECLARE @P_Invoice_Date_To date = '2017-02-01'
DECLARE @P_Payment_Due_Date_From date = null
DECLARE @P_Payment_Due_Date_To date = null
DECLARE @P_Credit_Terms varchar(10) = null
DECLARE @P_Bank_No varchar(10) = 'BOFA CA'
DECLARE @P_Is_Prenote tinyint = 0
DECLARE @P_Is_Create_Batch_Id tinyint = 0
DECLARE @P_Is_Recreate_Batch tinyint = 0
DECLARE @P_Processed_Date date = null
DECLARE @P_Eor_Id tinyint = 1
DECLARE @P_User_Id int = 707

EXECUTE @RC = [CapsPay].[Rp_AR_ACH_Debit] 
   @P_Office_Id
  ,@P_Client_Id
  ,@P_Project_Id
  ,@P_Invoice_Group_From
  ,@P_Invoice_Group_To
  ,@P_Invoice_Num_From
  ,@P_Invoice_Num_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_Payment_Due_Date_From
  ,@P_Payment_Due_Date_To
  ,@P_Credit_Terms
  ,@P_Bank_No
  ,@P_Is_Prenote
  ,@P_Is_Create_Batch_Id
  ,@P_Is_Recreate_Batch
  ,@P_Processed_Date
  ,@P_Eor_Id
  ,@P_User_Id
GO
*/
	  DECLARE @Sql NVARCHAR(Max);

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      CREATE TABLE #tmpkeys
        (
           Eor_Id          TINYINT,
           Client_Id       INT,
		   Client_Name     VARCHAR(100),
           Project_Id      INT,
		   Proj_Name    VARCHAR(45),
		   Invoice_Group_Id BIGINT,
		   Invoice_Num	   BIGINT,
		   Client_Bank_Id  BIGINT,
		   Invoice_Total   DECIMAL(18, 2),
		   Bank_Route	   VARCHAR(15),
		   Bank_Acct		VARCHAR(20),
		   Bank_Name		VARCHAR(45),
		   Acct_Type	    VARCHAR(10)
        );

	 CREATE TABLE #tmpOutput
	 (
		record_order INT,
		bank_route VARCHAR(9),
		invoice_num BIGINT,
		invoice_total DECIMAL(18, 2),
		data CHAR(94)
     );




      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      CREATE TABLE #tmp_client_id
        (
           Client_Id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      CREATE TABLE #tmp_project_id
        (
           Project_Id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      INSERT INTO #tmpkeys
		(
			Eor_Id,
            Client_Id,
			Client_Name,
            Project_Id,
			Proj_Name,
			Invoice_Group_Id, 
     	    Invoice_Num
		)
      SELECT     DISTINCT
                 ig.eor_id,
                 cli.Client_Id,
				 cli.Client_Name,
                 proj.Project_Id,
				 proj.Proj_Name,
				 ig.invoice_group_id,
				 inv.Invoice_Num
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
      INNER JOIN Capspay.Pa_Batch ba ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
                                        AND ig.is_deleted = 0
                                        AND ig.eor_id = @P_Eor_Id
                                        AND ig.is_sent_to_accounting = 1
                                        AND ig.is_finalized = 1
		INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
											AND proj.is_deleted = 0
		INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
											AND cli.is_deleted = 0
        INNER JOIN Capspay.Ax_Office office ON ba.office_id = office.office_id
                                                AND office.is_deleted = 0

      WHERE      ig.eor_id = @P_Eor_Id
                 AND ig.is_sent_to_accounting = 1
                AND (@P_Client_Id IS NULL
                    OR (cli.client_id IN (SELECT *
                                            FROM   #tmp_client_id)))
                AND (@P_Project_Id IS NULL
                    OR (Proj.project_id IN (SELECT *
                                            FROM   #tmp_project_id)))
                AND (@P_Project_Id IS NULL
                    OR (Proj.project_id IN (SELECT *
                                            FROM   #tmp_project_id)))
                AND (@P_Invoice_Group_From IS NULL
                    OR (ig.invoice_group_id >= @P_Invoice_Group_From
                        AND ig.invoice_group_id <= @P_Invoice_Group_To))
                AND (@P_Invoice_Num_From IS NULL
                    OR (inv.invoice_num >= @P_Invoice_Num_From
                        AND inv.invoice_num <= @P_Invoice_Num_To))
                AND (@P_Office_Id IS NULL
                    OR (office.office_id = @P_Office_Id))
                AND (@P_Invoice_Date_From IS NULL
                    OR (ig.pay_date >= @P_Invoice_Date_From
                        AND ig.pay_date <= @P_Invoice_Date_To))
                AND (@P_Payment_Due_Date_From IS NULL
                    OR (inv.Payment_Due_On >= @P_Payment_Due_Date_From
                        AND inv.Payment_Due_On <= @P_Payment_Due_Date_To))
                AND (ISNULL(inv.Is_Payment_On_Hold, 0) = 0)
				AND (@P_Credit_Terms IS NULL
					OR (inv.Credit_Terms = @P_Credit_Terms))
				AND (ISNULL(ig.[Is_ACH_Debit], 0) = 1)
				AND (ISNULL(ig.[Is_ACH_Debit_Approved], 0) = 1)



				SELECT #tmpKeys.Invoice_Group_Id, #tmpKeys.Invoice_Num, SUM(inv.amount) AS invoice_total
				INTO #tmpKeys2
				FROM #tmpKeys 
				JOIN 
				CapsPay.vw_invoice_subtotal inv 
				ON inv.invoice_num = #tmpKeys.invoice_num
				GROUP BY #tmpKeys.invoice_group_id, #tmpKeys.invoice_num;


				
				
				UPDATE #tmpkeys
				SET #tmpkeys.Invoice_Total = #tmpkeys2.invoice_total
				FROM #tmpKeys 
				JOIN 
				#tmpKeys2
				ON #tmpKeys.invoice_num = #tmpKeys2.invoice_num
				and #tmpkeys.invoice_group_id = #tmpKeys2.invoice_group_id


				UPDATE #tmpkeys
				SET #tmpkeys.Client_Bank_Id = Cl_Client_Bank.Client_Bank_Id,
				   #tmpKeys.Bank_Acct =  Cl_Client_Bank.Bank_Acct,
				   #tmpKeys.Bank_Name = Cl_Client_Bank.Bank_Name,
				   #tmpKeys.Bank_Route = Cl_Client_Bank.Bank_Route,
				   #tmpKeys.Acct_Type = Cl_Client_Bank.Acct_Type
				FROM #tmpKeys 
				JOIN 
				[CapsPay].[Cl_Client_Bank]
				ON #tmpKeys.Client_Id = Cl_Client_Bank.Client_id
				AND Cl_Client_Bank.Is_Deleted = 0;


	INSERT INTO #tmpOutput
	(record_order, invoice_num, data)
	SELECT SUBSTRING([Ach_File_Header_Record_Type], 1, 1),
	0,
	CONCAT(
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Record_Type], '1'), SPACE(10)), 1, 1),
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Priority_Code], '01'), SPACE(10)), 1, 2),
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Immediate_Destination], ''), SPACE(10)), 1, 10),
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Immediate_Origin], ''), SPACE(10)), 1, 10),
	SUBSTRING(FORMAT(GETDATE(), 'yyMMdd'), 1, 6),
	SUBSTRING(FORMAT(GETDATE(), 'HHmm'), 1, 4),
	'A',
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Record_Size], '094'), '000'), 1, 3),
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Block_Factor], '10'), '000'), 1, 2),
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Format_Code], '1'), '00'), 1, 1),
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Immediate_Destination_Name], ''), SPACE(25)), 1, 23),
	SUBSTRING(CONCAT(ISNULL([Ach_File_Header_Immediate_Origin_Name], ''), SPACE(25)), 1, 23),
	SUBSTRING(SPACE(10), 1, 8))
	FROM Capspay.aa_bank WHERE bank_no = 'BOFA ACH' AND aa_bank.eor_id = @P_Eor_Id

	
	INSERT INTO #tmpOutput
	(record_order, invoice_num, data)
	SELECT 
	SUBSTRING([Ach_Batch_Header_Record_Type], 1, 1),
	0,
	CONCAT (
	SUBSTRING([Ach_Batch_Header_Record_Type], 1, 1),
	SUBSTRING([Ach_Batch_Header_Service_Class_Code], 1, 3),
	SUBSTRING([Ach_Batch_Header_Company_Name], 1, 16),
	SUBSTRING([Ach_Batch_Header_Discretionary_Data], 1, 20),
	SUBSTRING([Ach_Batch_Header_Company_Id], 1, 10),
	SUBSTRING([Ach_Batch_Header_Standard_Entry_Class_Code], 1, 3),
	SUBSTRING([Ach_Batch_Header_Company_Entry_Description], 1, 10),
	SUBSTRING(FORMAT(DATEADD(DAY, 1, GETDATE()), 'yyMMdd'), 1, 6),
	SUBSTRING(FORMAT(DATEADD(DAY, 1,  GETDATE()), 'yyMMdd'), 1, 6),
	SUBSTRING([Ach_Batch_Header_Settlement_Julian_Date], 1, 3),
	SUBSTRING([Ach_Batch_Header_Origin_Status_Code], 1, 1),
	SUBSTRING([Ach_Batch_Header_Origin_DFI], 1, 8),
	SUBSTRING(FORMAT([Ach_Batch_Header_Batch_Number], '0000001'), 1, 7)
	)
	FROM Capspay.aa_bank WHERE bank_no = 'BOFA ACH' AND aa_bank.eor_id = @P_Eor_Id
	-- SELECT FORMAT(12345.67, '00000000000.00')

	
	INSERT INTO #tmpOutput
	(record_order, bank_route, invoice_num, invoice_total, data)
	SELECT 
	SUBSTRING([Ach_Entry_Detail_Record_Type], 1, 1),
	#tmpKeys.bank_route,
	#tmpKeys.invoice_num,
	#tmpKeys.invoice_total,
	CONCAT(
	SUBSTRING([Ach_Entry_Detail_Record_Type], 1, 1),
	SUBSTRING(CONCAT([Ach_Entry_Detail_Transaction_Code], SPACE(2)), 1, 2),
	SUBSTRING(CONCAT(ISNULL(#tmpkeys.Bank_Route, ''), SPACE(10)), 1, 9),
	-- SUBSTRING(CONCAT(ISNULL([Ach_Entry_Detail_Check_Digit], SPACE(2)), 1, 1),
	SUBSTRING(CONCAT(ISNULL(#tmpkeys.Bank_Acct, ''), SPACE(20)), 1, 17),
	RIGHT(CONCAT('0000000000', REPLACE(FORMAT(#tmpKeys.Invoice_Total, '#########0.00'), '.', '')), 10),
	SUBSTRING(CONCAT(CONVERT(VARCHAR(15), #tmpKeys.Invoice_Num), SPACE(15)), 1, 15),
	SUBSTRING(CONCAT(#tmpKeys.Client_Name, SPACE(22)), 1, 22),
	SUBSTRING(CONCAT([Ach_Entry_Detail_Discretionary_Data], SPACE(2)), 1, 2),
	SUBSTRING(CONCAT(CONVERT(CHAR(1), [Ach_Entry_Detail_Addenda_Record_Indicator]), SPACE(1)), 1, 1),
	SUBSTRING(CONCAT(SUBSTRING(RTRIM(LTRIM([Ach_Entry_Detail_Trace_Number])), 1, 8), RIGHT(FORMAT(ROW_NUMBER() OVER(ORDER BY #tmpKeys.invoice_num), '00000000000'), 7)), 1, 15)
	)
	FROM Capspay.aa_bank, #tmpKeys 
	WHERE aa_bank.bank_no = 'BOFA ACH' AND aa_bank.eor_id = @P_Eor_Id
	ORDER BY #tmpKeys.Invoice_Num;

	
	INSERT INTO #tmpOutput
	(record_order, bank_route, invoice_num, invoice_total, data)
	SELECT 7, '', invoice_num, 0, 
	CONCAT(
	SUBSTRING('705', 1, 3),
	SUBSTRING(CONCAT(CONVERT(VARCHAR(15), #tmpOutput.Invoice_Num), SPACE(15)), 1, 10),
	SUBSTRING(SPACE(70), 1, 70),
	SUBSTRING('0001', 1, 4),
	RIGHT(data, 7)
	)
	FROM #tmpOutput WHERE record_order = 6;


	SELECT @entry_addenda_count = ISNULL(COUNT(*), 0) FROM #tmpOutput WHERE record_order in (6, 7);
	SELECT @total_debit = ISNULL(SUM(ISNULL(invoice_total, 0)), 0) FROM #tmpOutput WHERE record_order in (6);
	SELECT @entry_hash = ISNULL(SUM(CONVERT(BIGINT, ISNULL(bank_route, 0))), 0) FROM #tmpOutput WHERE record_order in (6);


	INSERT INTO #tmpOutput
	(record_order, invoice_num, data)
	SELECT
	SUBSTRING([Ach_Batch_Control_Record_Type], 1, 1),
	999999999999999,
	CONCAT(
	SUBSTRING(ISNULL([Ach_Batch_Control_Record_Type], '8'), 1, 1),
	SUBSTRING(ISNULL([Ach_Batch_Control_Service_Class_Code], '200'), 1, 3),
	SUBSTRING(FORMAT(@entry_addenda_count, '000000'), 1, 6),
	SUBSTRING(RIGHT(FORMAT(@entry_hash, '0000000000'), 10), 1, 10),
	SUBSTRING(RIGHT(REPLACE(FORMAT(@total_debit, '0000000000.00'), '.', ''), 12), 1, 12),
	SUBSTRING(RIGHT(REPLACE(FORMAT(@total_debit, '0000000000.00'), '.', ''), 12), 1, 12),
	SUBSTRING(CONCAT(ISNULL([Ach_Batch_Control_Company_Identification], ''), SPACE(10)), 1, 10),
	SUBSTRING(CONCAT(ISNULL([Ach_Batch_Control_Message_Authenication_Code], ''), SPACE(19)), 1, 19),
	SUBSTRING(CONCAT(ISNULL([Ach_Batch_Control_Reserved], ''), SPACE(6)), 1, 6),
	SUBSTRING(CONCAT(ISNULL([Ach_Batch_Control_Origin_DFI], ''), SPACE(8)), 1, 8),
	SUBSTRING('0000001', 1, 7)
	)
	FROM Capspay.aa_bank WHERE bank_no = 'BOFA ACH' AND eor_id = @P_Eor_Id


	SELECT @batch_count = ISNULL(COUNT(*), 0) FROM #tmpOutput WHERE record_order in (5);
	SELECT @block_count = (ISNULL(COUNT(*), 0) / 10.0) FROM #tmpOutput;


	INSERT INTO #tmpOutput
	(record_order, invoice_num, data)
	SELECT
	SUBSTRING([Ach_File_Control_Record_Type], 1, 1),
	999999999999999,
	CONCAT (
	SUBSTRING(ISNULL([Ach_File_Control_Record_Type], '9'), 1, 1),
	SUBSTRING(FORMAT(@batch_count, '000000'), 1, 6),
	SUBSTRING(FORMAT(@block_count, '000000'), 1, 6),
	SUBSTRING(FORMAT(@entry_addenda_count, '00000000'), 1, 8),
	SUBSTRING(RIGHT(FORMAT(@entry_hash, '0000000000'), 10), 1, 10),
	SUBSTRING(RIGHT(REPLACE(FORMAT(@total_debit, '0000000000.00'), '.', ''), 12), 1, 12),
	SUBSTRING(RIGHT(REPLACE(FORMAT(@total_debit, '0000000000.00'), '.', ''), 12), 1, 12),
	SUBSTRING(CONCAT(ISNULL([Ach_File_Control_Reserved], ''), SPACE(40)), 1, 39)
	)
	FROM Capspay.aa_bank WHERE bank_no = 'BOFA ACH' AND eor_id = @P_Eor_Id;

	/*

	*/
	SELECT * FROM #tmpOutput order by invoice_num, record_order;

END
