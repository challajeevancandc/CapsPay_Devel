SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[Usp_ar_ach_debit_create_payment] (@P_Office_Id             TINYINT,
                                          @P_Client_Id             VARCHAR(Max),
                                          @P_Project_Id            VARCHAR(Max),
                                          @P_Invoice_Group_From    BIGINT,
                                          @P_Invoice_Group_To      BIGINT,
                                          @P_Invoice_Num_From      BIGINT,
                                          @P_Invoice_Num_To        BIGINT,
                                          @P_Invoice_Date_From     DATE,
                                          @P_Invoice_Date_To       DATE,
                                          @P_Payment_Due_Date_From DATE,
                                          @P_Payment_Due_Date_To   DATE,
                                          @P_Credit_Terms          VARCHAR(10),
                                          @P_Bank_No               VARCHAR(10),
                                          @P_Is_Prenote            TINYINT,
                                          @P_Is_Create_Batch_Id    TINYINT,
                                          @P_Is_Recreate_Batch     TINYINT,
                                          @P_Processed_Date        DATE,
                                          @P_Eor_Id                TINYINT,
                                          @P_User_Id               INT)
AS
  BEGIN
      DECLARE @Sql NVARCHAR(Max);

      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      CREATE TABLE #tmpkeys
        (
           eor_id           TINYINT,
           client_id        INT,
           client_name      VARCHAR(100),
           am_customer_num  VARCHAR(15),
           project_id       INT,
           proj_name        VARCHAR(45),
           invoice_group_id BIGINT,
           invoice_num      BIGINT,
		   invoice_id       BIGINT,
           client_bank_id   BIGINT,
           invoice_balance    DECIMAL(18, 2),
           bank_route       VARCHAR(15),
           bank_acct        VARCHAR(20),
           bank_name        VARCHAR(45),
           acct_type        VARCHAR(10),
           transaction_code VARCHAR(2),
		   ACH_Debit_Consolidate_To_One_Transaction BIT
        );

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id Select '
               + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id Select '
               + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql



	  IF @P_Payment_Due_Date_To IS NULL
	  BEGIN
		SET @P_Payment_Due_Date_To = GETDATE();
		SET @P_Payment_Due_Date_From = DATEADD(year, -100, @P_Payment_Due_Date_To)
	  END


      INSERT INTO #tmpkeys
                  (eor_id,
                   client_id,
                   client_name,
                   am_customer_num,
                   project_id,
                   proj_name,
                   invoice_group_id,
                   invoice_num,
				   invoice_balance,
				   invoice_id,
				   ACH_Debit_Consolidate_To_One_Transaction)
      SELECT     DISTINCT
                 ig.eor_id,
                 cli.client_id,
                 REPLACE(REPLACE(cli.client_name, ',', ''), CHAR(9), ''),
                 REPLACE(REPLACE(cli.am_customer_num, ',', ''), CHAR(9), ''),
                 proj.project_id,
                 proj.proj_name,
                 ig.invoice_group_id,
                 inv.invoice_num,
				 inv.invoice_balance,
				 inv.invoice_id,
				 cli.ACH_Debit_Consolidate_To_One_Transaction
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
										   AND inv.Is_Payment_On_Hold = 0
                                           AND inv.is_deleted = 0
										   AND ig.[Is_ACH_Debit] = 1
										   AND ig.[Is_ACH_Debit_Approved]= 1
                                           AND ig.is_deleted = 0
                                           AND ig.eor_id = @P_Eor_Id
                                           AND ig.is_sent_to_accounting = 1
                                           AND ig.is_finalized = 1
      INNER JOIN Capspay.Pa_Batch ba ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                          AND cli.is_deleted = 0
										  AND cli.[ACH_Debit_Special_Requirements] = 0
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
                       OR (inv.payment_due_on >= @P_Payment_Due_Date_From
                           AND inv.payment_due_on <= @P_Payment_Due_Date_To))
                 AND (isnull(inv.is_payment_on_hold, 0) = 0)
                 AND (@P_Credit_Terms IS NULL
                       OR (inv.credit_terms = @P_Credit_Terms))
                 AND (isnull(ig.[is_ach_debit], 0) = 1)
                 AND (isnull(ig.[is_ach_debit_approved], 0) = 1)

		UPDATE #tmpkeys 
		SET #tmpkeys.client_bank_id  = b.Client_Bank_Id,
			#tmpkeys.bank_route = REPLACE(REPLACE(REPLACE(REPLACE(b.bank_route, '-', ''), '.', ''), ',', ''), '#', ''),
			#tmpKeys.bank_acct = REPLACE(REPLACE(REPLACE(REPLACE(b.bank_acct, '-', ''), '.', ''), ',', ''), '#', ''),
			#tmpKeys.bank_name = REPLACE(REPLACE(REPLACE(REPLACE(b.bank_name, '-', ''), '.', ''), ',', ''), '#', ''),
			#tmpKeys.acct_type = CASE WHEN LEN(RTRIM(LTRIM(ISNULL(b.acct_type, '')))) = 0 THEN 'C' ELSE b.acct_type END
		FROM #tmpKeys k
		JOIN CapsPay.cl_client_bank b
			on k.client_id = b.client_id

	    UPDATE #tmpKeys
		SET transaction_code = CASE 
			WHEN invoice_balance < 0 AND acct_type =  'C' THEN '22'
			WHEN invoice_balance > 0 AND acct_type =  'C' THEN '27'
			WHEN invoice_balance < 0 AND acct_type =  'S' THEN '32'
			WHEN invoice_balance > 0 AND acct_type =  'S' THEN '37'
			ELSE ''
			END

INSERT INTO [CapsPay].[Pr_Invoice_Payment]
           ([Invoice_Id]            ,[Individual_Id_Number]            ,[Individual_Name]
           ,[Payment_Processed_On]            ,[Amount]            ,[Invoice_Payment_Batch_Id]
           ,[Is_Sent_To_Bank]            ,[Is_EMail_Sent_To_Client]            ,[Payment_Type]
           ,[Payment_Status]            ,[Payment_Number]            ,[Bank_Name]
           ,[Bank_Route]            ,[Bank_Acct]            ,[Acct_Type]
			,[ACH_Debit_Consolidate_To_One_Transaction] 		   ,[Addenda_Data]            ,[Is_Deleted]
           ,[Update_Count]            ,[Created_On]            ,[Cleared_Datetime], [Transaction_Code]
           ,[Updated_On]            ,[Updated_By])
		   SELECT invoice_id, left(am_customer_num, 15), left(client_name, 50), 
			null, invoice_balance, null, 
			0, 0, CASE WHEN invoice_balance < 0 THEN 'C' ELSE 'D' END, 
			'', 0, LEFT(bank_name, 45), 
			LEFT(bank_route, 15), LEFT(bank_acct, 20), LEFT(acct_type, 10), 
			ACH_Debit_Consolidate_To_One_Transaction, LEFT(invoice_num, 80), 0, 
			1, GETDATE(), null, [Transaction_code],
			GETDATE(), 707
		    FROM #tmpkeys;
  END 
GO
