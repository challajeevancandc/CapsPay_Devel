SET Quoted_identifier OFF
Go


SET Ansi_nulls ON
Go

CREATE PROCEDURE [CapsPay].[rp_ar_ach_debit_get_invoice_list] (@P_Client_Id             VARCHAR(Max),
                                                              @P_Project_Id            VARCHAR(Max),
                                                              @P_Invoice_Group_From    BIGINT,
                                                              @P_Invoice_Group_To      BIGINT,
                                                              @P_Invoice_Number_From   BIGINT,
                                                              @P_Invoice_Number_To     BIGINT,
                                                              @P_Invoice_Date_From     DATE,
                                                              @P_Invoice_Date_To       DATE,
                                                              @P_Payment_Due_Date_From DATE,
                                                              @P_Payment_Due_Date_To   DATE,
                                                              @P_Credit_Terms          VARCHAR(10),
                                                              @P_Is_Payment_On_Hold    BIT,
															  @P_ACH_Debit_Special_Requirements BIT,
															  @P_Include_Credit_Invoices BIT,
                                                              @P_Eor_Id                TINYINT,
                                                              @P_User_Id               INT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  /*

DECLARE @RC int
DECLARE @P_Client_Id varchar(max)
DECLARE @P_Project_Id varchar(max)
DECLARE @P_Invoice_Group_From bigint
DECLARE @P_Invoice_Group_To bigint
DECLARE @P_Invoice_Number_From bigint
DECLARE @P_Invoice_Number_To bigint
DECLARE @P_Invoice_Date_From date = '2019-05-24'
DECLARE @P_Invoice_Date_To date = '2019-05-31'
DECLARE @P_Payment_Due_Date_From date= '2019-05-30'
DECLARE @P_Payment_Due_Date_To date= '2019-05-31'
DECLARE @P_Credit_Terms varchar(10)
DECLARE @P_Is_Payment_On_Hold bit = 0
DECLARE @P_ACH_Debit_Special_Requirements BIT = 0
DECLARE @P_Include_Credit_Invoices BIT = 0
DECLARE @P_Eor_Id tinyint = 1
DECLARE @P_User_Id int = 707


EXECUTE @RC = [CapsPay].[rp_ar_ach_debit_get_invoice_list] 
   @P_Client_Id
  ,@P_Project_Id
  ,@P_Invoice_Group_From
  ,@P_Invoice_Group_To
  ,@P_Invoice_Number_From
  ,@P_Invoice_Number_To
  ,@P_Invoice_Date_From
  ,@P_Invoice_Date_To
  ,@P_Payment_Due_Date_From
  ,@P_Payment_Due_Date_To
  ,@P_Credit_Terms
  ,@P_Is_Payment_On_Hold
  ,@P_ACH_Debit_Special_Requirements
  ,@P_Include_Credit_Invoices 
  ,@P_Eor_Id
  ,@P_User_Id
GO


	  */

	  
	  
      DECLARE @Sql NVARCHAR(Max);

      IF OBJECT_ID('tempdb..#default_bank_list') IS NOT NULL
        DROP TABLE #default_bank_list;


      IF OBJECT_ID('tempdb..#tmpKeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      CREATE TABLE #tmpkeys
        (
           invoice_group_id                         BIGINT,
           invoice_id                               BIGINT,
           invoice_num                              BIGINT,
           am_customer_num                          VARCHAR(15),
           client_name                              VARCHAR(100),
           credit_terms                             VARCHAR(10),
           pay_date                                 DATE,
           payment_due_on                           DATE,
           invoice_total                            DECIMAL(18, 2),
           invoice_balance                          DECIMAL(18, 2),
           is_selected                              BIT NOT NULL CONSTRAINT Tmpkeys_is_selected DEFAULT (1),
           proj_name                                VARCHAR(45),
           project_id                               INT,
           eor_id                                   TINYINT,
           client_id                                INT,
           corp_code                                VARCHAR(8),
           is_payment_on_hold                       BIT NOT NULL CONSTRAINT Tmpkeys_is_payment_on_hold DEFAULT (0),
           ACH_Debit_Consolidate_To_One_Transaction BIT NOT NULL CONSTRAINT Tmpkeys_ach_debit_consolidate_to_one_transaction DEFAULT (0),
		   ACH_Debit_Special_Requirements BIT NOT NULL CONSTRAINT Tmpkeys_ach_debit_special_requirements DEFAULT (0),
		   ACH_Debit_Notes							VARCHAR(200),
           bank_route VARCHAR(15) DEFAULT (''),
           bank_acct VARCHAR(20) DEFAULT (''),
           acct_type VARCHAR(10) DEFAULT (''),
           bank_name VARCHAR(45) DEFAULT (''),
           comments NVARCHAR(255) DEFAULT (''),
           sequence INT DEFAULT (1),
           client_bank_id BIGINT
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


	  IF @P_Include_Credit_Invoices IS NULL
		SET @P_Include_Credit_Invoices = 0;

      IF @P_Payment_Due_Date_To IS NULL
        BEGIN
            SET @P_Payment_Due_Date_To = GETDATE();
            SET @P_Payment_Due_Date_From = DATEADD(Year, -1, @P_Payment_Due_Date_To)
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
                   is_payment_on_hold,
                   invoice_id,
                   ach_debit_consolidate_to_one_transaction,
                   credit_terms,
                   pay_date,
                   payment_due_on,
                   corp_code,
				   ACH_Debit_Special_Requirements,
				   ACH_Debit_Notes)
      SELECT
                 ig.eor_id,
                 cli.client_id,
                 REPLACE(REPLACE(cli.client_name, ',', ''), CHAR(9), ''),
                 REPLACE(REPLACE(cli.am_customer_num, ',', ''), CHAR(9), ''),
                 MAX(proj.project_id) AS project_id,
                 MAX(proj.proj_name) AS proj_name,
                 ig.invoice_group_id,
                 inv.invoice_num,
                 inv.invoice_balance,
                 inv.is_payment_on_hold,
                 inv.invoice_id,
                 cli.ach_debit_consolidate_to_one_transaction,
                 inv.credit_terms,
                 ig.pay_date,
                 inv.payment_due_on,
                 eor.corp_code,
				 cli.ACH_Debit_Special_Requirements,
				 cli.ACH_Debit_Notes
      FROM       Capspay.Pr_Invoice_Group ig
      INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                           AND inv.is_deleted = 0
                                           AND (
												(
													ig.[is_ach_debit] IN (1)
                                                 AND ig.[is_sent_to_accounting] IN (0, 1)
                                                 AND inv.credit_terms LIKE '%COD ACH%'
                                                 AND ig.is_deleted = 0
                                                 AND inv.is_deleted = 0
                                                 AND inv.invoice_balance > 0
												 )
                                                 OR 
												 (
												 inv.credit_terms LIKE '%COD ACH%'
                                                     AND inv.invoice_balance < 0
                                                     AND inv.is_deleted = 0
                                                     AND ig.is_deleted = 0
                                                     AND ig.is_sent_to_accounting = 1
												)
                                                 OR 
												 (
													inv.credit_terms LIKE '%ACH%'
                                                     AND inv.credit_terms NOT LIKE '%COD ACH%'
                                                     AND inv.invoice_balance != 0
                                                     AND inv.is_deleted = 0
                                                     AND ig.is_deleted = 0
                                                     AND ig.is_sent_to_accounting = 1
												)
											)
                                           AND ig.is_deleted = 0
                                           AND ig.eor_id = @P_Eor_Id
      INNER JOIN Capspay.Pa_Batch ba ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON ba.project_id = proj.project_id
                                            AND proj.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
                                          AND cli.is_deleted = 0
                                          AND cli.[ach_debit_special_requirements] IN (0, CASE WHEN @P_ACH_Debit_Special_Requirements IS NULL THEN 0 ELSE @P_ACH_Debit_Special_Requirements END)
      INNER JOIN Capspay.Aa_Eor eor ON eor.eor_id = ig.eor_id
                                       AND eor.is_deleted = 0
      WHERE      ig.eor_id = @P_Eor_Id
                 AND (@P_Client_Id IS NULL
                       OR (cli.client_id IN (SELECT *
                                             FROM   #tmp_client_id)))
                 AND (@P_Project_Id IS NULL
                       OR (Proj.project_id IN (SELECT *
                                               FROM   #tmp_project_id)))
                 AND (@P_Invoice_Group_From IS NULL
                       OR (ig.invoice_group_id >= @P_Invoice_Group_From
                           AND ig.invoice_group_id <= @P_Invoice_Group_To))
                 AND (@P_Invoice_Number_From IS NULL
                       OR (inv.invoice_num >= @P_Invoice_Number_From
                           AND inv.invoice_num <= @P_Invoice_Number_To))
                 AND (@P_Invoice_Date_From IS NULL
                       OR (ig.pay_date >= @P_Invoice_Date_From
                           AND ig.pay_date <= @P_Invoice_Date_To))
                 AND (@P_Payment_Due_Date_From IS NULL
                       OR (inv.payment_due_on >= @P_Payment_Due_Date_From
                           AND inv.payment_due_on <= @P_Payment_Due_Date_To))
                 AND (@P_Is_Payment_On_Hold IS NULL
                       OR (inv.is_payment_on_hold = @P_Is_Payment_On_Hold))
                 AND (@P_Credit_Terms IS NULL
                       OR (inv.credit_terms = @P_Credit_Terms))
                 AND inv.invoice_id NOT IN (SELECT invoice_id
                                            FROM   [CapsPay].[Pr_Invoice_Payment]
                                            WHERE  is_deleted = 0)
      GROUP BY ig.eor_id,
                 cli.client_id,
                 cli.client_name,
                 cli.am_customer_num,
                 ig.invoice_group_id,
                 inv.invoice_num,
                 inv.invoice_balance,
                 inv.is_payment_on_hold,
                 inv.invoice_id,
                 cli.ach_debit_consolidate_to_one_transaction,
                 inv.credit_terms,
                 ig.pay_date,
                 inv.payment_due_on,
                 eor.corp_code,
				 cli.ACH_Debit_Special_Requirements,
				 cli.ACH_Debit_Notes

	  DELETE FROM #tmpkeys WHERE @P_Include_Credit_Invoices = 0 AND invoice_balance <= 0


		SELECT
				b.bank_route,
				b.bank_acct,
				b.acct_type,
				b.bank_name,
				b.comments,
				b.sequence, 
				b.client_bank_id, 
				b.client_id,
				b.is_active,
				b.restrict_bank_project_id,
				b.Is_Deleted
		INTO #default_bank_list
		FROM capspay.cl_client_bank b             
		join
		(    
		select t1.Client_Id, min(cb.sequence) sequence
		from #tmpkeys t1
		join capspay.cl_client_bank cb
		on t1.client_id = cb.Client_Id
		and cb.Is_Active = 1
		AND cb.is_deleted = 0
		and isnull(cb.restrict_bank_project_id, 0) = 0
		group by t1.client_id
		) t2
		on b.Client_Id = t2.client_id
		and b.Sequence = t2.sequence
		and b.Is_Active = 1
		and b.is_deleted = 0
		and ISNULL(b.restrict_bank_project_id, 0) = 0



	  UPDATE
      #tmpkeys
	  SET
             #tmpkeys.bank_route = b.bank_route,
             #tmpkeys.bank_acct = b.bank_acct,
             #tmpkeys.acct_type = b.acct_type,
             #tmpkeys.bank_name = b.bank_name,
             #tmpkeys.comments = b.comments,
             #tmpkeys.sequence = b.sequence,
             #tmpkeys.client_bank_id = b.client_bank_id
	  FROM #tmpkeys k
      JOIN   #default_bank_list b ON k.client_id = b.client_id
                                         AND b.is_active = 1
                                         AND b.is_deleted = 0
										 AND (ISNULL(b.restrict_bank_project_id, 0) = 0)

	  UPDATE
      #tmpkeys
	  SET
             #tmpkeys.bank_route = b.bank_route,
             #tmpkeys.bank_acct = b.bank_acct,
             #tmpkeys.acct_type = b.acct_type,
             #tmpkeys.bank_name = b.bank_name,
             #tmpkeys.comments = b.comments,
             #tmpkeys.sequence = b.sequence,
             #tmpkeys.client_bank_id = b.client_bank_id
	  FROM #tmpkeys k
      JOIN   Capspay.Cl_Client_Bank b ON k.client_id = b.client_id
                                         AND b.is_active = 1
                                         AND b.is_deleted = 0
										 AND (k.project_id = b.restrict_bank_project_id)

	  UPDATE #tmpkeys 
	  SET is_selected = 0 
	  WHERE LEN(LTRIM(ISNULL(bank_route, ''))) = 0;

	  UPDATE #tmpkeys 
	  SET is_selected = 0 
	  WHERE ISNULL(ACH_Debit_Special_Requirements, 0) = 1 ;

	  IF ISNULL(@P_ACH_Debit_Special_Requirements, 0) = 1
		DELETE FROM #tmpkeys WHERE ISNULL(ACH_Debit_Special_Requirements, 0) = 0;

	  UPDATE #tmpkeys 
	  SET is_selected = 0 
	  WHERE ISNULL(is_payment_on_hold, 0) = 1;

	  UPDATE #tmpkeys 
	  SET is_selected = 0 
	  WHERE ISNULL(invoice_balance, 0) <= 0;

      SELECT k.corp_code AS corpCode,
             k.invoice_num AS invoiceNumber,
             k.am_customer_num AS amCustomerNumber,
             k.client_name AS clientName,
             k.credit_terms AS creditTerms,
             k.pay_date AS payDate,
             k.payment_due_on AS paymentDueOn,
             k.invoice_total AS invoiceTotal,
             k.invoice_balance AS invoiceBalance,
             k.is_selected AS isSelected,
             k.is_payment_on_hold AS isPaymentOnHold,
             k.ach_debit_consolidate_to_one_transaction AS isACHDebitConsolidateToOneTransaction,
			 k.ACH_Debit_Special_Requirements AS isACHDebitSpecialRequirements,
			 k.ACH_Debit_Notes AS achDebitNotes,
             k.bank_route AS bankRoute,
             k.bank_acct AS bankAccount,
             k.acct_type AS accountType,
             k.bank_name AS bankName,
             k.comments AS Comments,
             k.sequence AS Sequence,
             k.proj_name AS projectName,
             k.invoice_group_id AS invoiceGroupId,
             k.invoice_id AS invoiceId,
             k.project_id AS projectId,
             k.eor_id AS eorId,
             k.client_bank_id AS clientBankingInformationId,
             k.client_id AS clientId
      FROM   #tmpkeys k
	  ORDER BY k.credit_terms, k.client_name, k.payment_due_on, k.invoice_num;


--	  select * from #default_bank_list

      IF OBJECT_ID('tempdb..#default_bank_list') IS NOT NULL
        DROP TABLE #default_bank_list;

      IF OBJECT_ID('tempdb..#tmpkeys') IS NOT NULL
        DROP TABLE #tmpkeys;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

  END 
Go

GRANT EXECUTE ON [capspay].[rp_ar_ach_debit_get_invoice_list] TO [db_executor]

Go