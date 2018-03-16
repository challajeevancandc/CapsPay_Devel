CREATE PROCEDURE Capspay.rp_ar_ach_debit (@P_Office_Id             TINYINT,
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
      DECLARE @Entry_Addenda_Count BIGINT;
      DECLARE @Total_Debit DECIMAL(18, 2);
      DECLARE @Total_Credit DECIMAL(18, 2);
      DECLARE @Net_Entry DECIMAL(18, 2);
      DECLARE @Entry_Hash BIGINT;
      DECLARE @Batch_Count BIGINT;
      DECLARE @Block_Count BIGINT;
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
           eor_id           TINYINT,
           client_id        INT,
           client_name      VARCHAR(100),
           am_customer_num  VARCHAR(15),
           project_id       INT,
           proj_name        VARCHAR(45),
           invoice_group_id BIGINT,
           invoice_num      BIGINT,
           client_bank_id   BIGINT,
           invoice_total    DECIMAL(18, 2),
           bank_route       VARCHAR(15),
           bank_acct        VARCHAR(20),
           bank_name        VARCHAR(45),
           acct_type        VARCHAR(10),
           transaction_code VARCHAR(2)
        );

      CREATE TABLE #tmpoutput
        (
           record_order     INT,
           transaction_code CHAR(2),
           bank_route       VARCHAR(9),
           invoice_num      BIGINT,
           invoice_total    DECIMAL(18, 2),
           am_customer_num  VARCHAR(15),
           data             CHAR(94)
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

      INSERT INTO #tmpkeys
                  (eor_id,
                   client_id,
                   client_name,
                   am_customer_num,
                   project_id,
                   proj_name,
                   invoice_group_id,
                   invoice_num)
      SELECT     DISTINCT
                 ig.eor_id,
                 cli.client_id,
                 cli.client_name,
                 cli.am_customer_num,
                 proj.project_id,
                 proj.proj_name,
                 ig.invoice_group_id,
                 inv.invoice_num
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
                       OR (inv.payment_due_on >= @P_Payment_Due_Date_From
                           AND inv.payment_due_on <= @P_Payment_Due_Date_To))
                 AND (isnull(inv.is_payment_on_hold, 0) = 0)
                 AND (@P_Credit_Terms IS NULL
                       OR (inv.credit_terms = @P_Credit_Terms))
                 AND (isnull(ig.[is_ach_debit], 0) = 1)
                 AND (isnull(ig.[is_ach_debit_approved], 0) = 1)

      SELECT #tmpkeys.invoice_group_id,
             #tmpkeys.invoice_num,
             SUM(inv.amount) AS invoice_total
      INTO   #tmpkeys2
      FROM   #tmpkeys
      JOIN   Capspay.Vw_Invoice_Subtotal inv ON inv.invoice_num = #tmpkeys.invoice_num
      GROUP  BY
        #tmpkeys.invoice_group_id,
        #tmpkeys.invoice_num;

      UPDATE #tmpkeys
      SET    #tmpkeys.invoice_total = #tmpkeys2.invoice_total
      FROM   #tmpkeys
             JOIN #tmpkeys2 ON #tmpkeys.invoice_num = #tmpkeys2.invoice_num
                               AND #tmpkeys.invoice_group_id = #tmpkeys2.invoice_group_id

      UPDATE #tmpkeys
      SET    #tmpkeys.client_bank_id = Cl_Client_Bank.client_bank_id,
             #tmpkeys.bank_acct = Cl_Client_Bank.bank_acct,
             #tmpkeys.bank_name = Cl_Client_Bank.bank_name,
             #tmpkeys.bank_route = Cl_Client_Bank.bank_route,
             #tmpkeys.acct_type = CASE
                                    WHEN LEN(RTRIM(isnull(Cl_Client_Bank.acct_type, ''))) = 0 THEN
                                      'C'
                                    ELSE
                                      RTRIM(isnull(Cl_Client_Bank.acct_type, 'C'))
                                  END
      FROM   #tmpkeys
             JOIN [CapsPay].[Cl_Client_Bank] ON #tmpkeys.client_id = Cl_Client_Bank.client_id
                                                AND Cl_Client_Bank.is_deleted = 0;

      UPDATE #tmpkeys
      SET    transaction_code = CASE
                                  WHEN #tmpkeys.invoice_total > 0 THEN
                                    CASE
                                      WHEN #tmpkeys.acct_type = 'C' THEN
                                        '27'
                                      ELSE
                                        '37'
                                    END
                                  ELSE
                                    CASE
                                      WHEN #tmpkeys.acct_type = 'C' THEN
                                        '22'
                                      ELSE
                                        '32'
                                    END
                                END;

      INSERT INTO #tmpoutput
                  (record_order,
                   invoice_num,
                   data)
      SELECT SUBSTRING([ach_file_header_record_type], 1, 1),
             0,
             concat(SUBSTRING(concat(isnull([ach_file_header_record_type], '1'), SPACE(10)), 1, 1), SUBSTRING(concat(isnull([ach_file_header_priority_code], '01'), SPACE(10)), 1, 2),
             SUBSTRING(concat(isnull
                       (
             [ach_file_header_immediate_destination], ''), SPACE(10)), 1, 10), SUBSTRING(concat(isnull([ach_file_header_immediate_origin], ''), SPACE(10)), 1, 10),
             SUBSTRING(format(GETDATE(), 'yyMMdd'), 1, 6),
             SUBSTRING(format(GETDATE(), 'HHmm'), 1, 4), 'A', SUBSTRING(concat(isnull([ach_file_header_record_size], '094'), '000'), 1, 3),
             SUBSTRING(concat(isnull([ach_file_header_block_factor], '10'), '000'), 1, 2), SUBSTRING(concat(isnull([ach_file_header_format_code], '1'), '00'), 1, 1), SUBSTRING(concat(isnull(
             [ach_file_header_immediate_destination_name], ''), SPACE(25)), 1, 23), SUBSTRING(concat(isnull([ach_file_header_immediate_origin_name], ''), SPACE(25)), 1, 23), SUBSTRING(SPACE(10), 1, 8)
             )
      FROM   Capspay.Aa_Bank
      WHERE  bank_no = 'BOFA ACH'
             AND Aa_Bank.eor_id = @P_Eor_Id

      INSERT INTO #tmpoutput
                  (record_order,
                   invoice_num,
                   data)
      SELECT SUBSTRING([ach_batch_header_record_type], 1, 1),
             0,
             concat (SUBSTRING([ach_batch_header_record_type], 1, 1), SUBSTRING([ach_batch_header_service_class_code], 1, 3), SUBSTRING([ach_batch_header_company_name], 1, 16),
             SUBSTRING([ach_batch_header_discretionary_data], 1, 20), SUBSTRING([ach_batch_header_company_id], 1, 10), SUBSTRING([ach_batch_header_standard_entry_class_code], 1, 3),
             SUBSTRING([ach_batch_header_company_entry_description], 1, 10), SUBSTRING(format(DATEADD(Day, 1, GETDATE()), 'yyMMdd'), 1, 6),
             SUBSTRING(format(DATEADD(Day, 1, GETDATE()), 'yyMMdd'), 1, 6),
             SUBSTRING([ach_batch_header_settlement_julian_date], 1, 3), SUBSTRING([ach_batch_header_origin_status_code], 1, 1), SUBSTRING([ach_batch_header_origin_dfi], 1, 8),
             SUBSTRING(format([ach_batch_header_batch_number], '0000001'), 1, 7))
      FROM   Capspay.Aa_Bank
      WHERE  bank_no = 'BOFA ACH'
             AND Aa_Bank.eor_id = @P_Eor_Id

      INSERT INTO #tmpoutput
                  (record_order,
                   transaction_code,
                   bank_route,
                   invoice_num,
                   invoice_total,
                   data)
      SELECT SUBSTRING([ach_entry_detail_record_type], 1, 1),
             #tmpkeys.transaction_code,
             #tmpkeys.bank_route,
             #tmpkeys.invoice_num,
             #tmpkeys.invoice_total,
             concat(SUBSTRING([ach_entry_detail_record_type], 1, 1), SUBSTRING(#tmpkeys.transaction_code, 1, 2), SUBSTRING(concat(isnull(#tmpkeys.bank_route, ''), SPACE(10)), 1, 9),
             SUBSTRING(concat(isnull(#tmpkeys.bank_acct, ''), SPACE(20)), 1, 17), RIGHT(concat('0000000000', REPLACE(format(#tmpkeys.invoice_total, '#########0.00'), '.', '')), 10), SUBSTRING(concat(
             CONVERT(
                       VARCHAR(15), #tmpkeys.am_customer_num), SPACE(15)), 1, 15), SUBSTRING(concat(#tmpkeys.client_name, SPACE(22)), 1, 22),
             SUBSTRING(concat([ach_entry_detail_discretionary_data], SPACE(2)), 1, 2),
             SUBSTRING(concat(CONVERT(CHAR(1), 1), SPACE(1)), 1, 1), SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8), RIGHT(format(row_number()
             OVER(
               ORDER BY #tmpkeys.invoice_num), '00000000000'), 7)), 1, 15))
      FROM   Capspay.Aa_Bank,
             #tmpkeys
      WHERE  Aa_Bank.bank_no = 'BOFA ACH'
             AND Aa_Bank.eor_id = @P_Eor_Id
      ORDER  BY
        #tmpkeys.invoice_num;

      INSERT INTO #tmpoutput
                  (record_order,
                   bank_route,
                   invoice_num,
                   invoice_total,
                   data)
      SELECT 7,
             '',
             invoice_num,
             0,
             concat(SUBSTRING('705', 1, 3), SUBSTRING(concat(CONVERT(VARCHAR(15), #tmpoutput.invoice_num), SPACE(15)), 1, 10), SUBSTRING(SPACE(70), 1, 70), SUBSTRING('0001', 1, 4), RIGHT(data, 7))
      FROM   #tmpoutput
      WHERE  record_order = 6;

      SELECT @Total_Debit = isnull(SUM(isnull(invoice_total, 0)), 0)
      FROM   #tmpoutput
      WHERE  record_order IN (6)
             AND transaction_code IN ('27', '37')

      SELECT @Total_Credit = isnull(SUM(isnull(invoice_total, 0)), 0)
      FROM   #tmpoutput
      WHERE  record_order IN (6)
             AND transaction_code IN ('22', '32')

      SELECT @Net_Entry = @Total_Debit - @Total_Credit;

      SELECT @Entry_Addenda_Count = isnull(COUNT(*), 0) + 1
      FROM   #tmpoutput
      WHERE  record_order IN (6);

      INSERT INTO #tmpoutput
                  (record_order,
                   transaction_code,
                   bank_route,
                   invoice_num,
                   invoice_total,
                   data)
      SELECT SUBSTRING([ach_entry_detail_record_type], 1, 1),
             CASE
               WHEN @Net_Entry >= 0
                    AND isnull(acct_type, 'C') = 'C' THEN
                 '22'
               WHEN @Net_Entry >= 0
                    AND LEN(RTRIM(isnull(acct_type, ''))) = 0 THEN
                 '22'
               WHEN @Net_Entry >= 0
                    AND acct_type = 'D' THEN
                 '32'
               WHEN @Net_Entry < 0
                    AND isnull(acct_type, 'C') = 'C' THEN
                 '27'
               WHEN @Net_Entry < 0
                    AND LEN(RTRIM(isnull(acct_type, ''))) = 0 THEN
                 '27'
               WHEN @Net_Entry < 0
                    AND acct_type = 'D' THEN
                 '37'
             END,
             Aa_Bank.bank_route,
             9999999999,
             ABS(@Net_Entry),
             concat(SUBSTRING([ach_entry_detail_record_type], 1, 1), SUBSTRING(CASE
                                                                                 WHEN @Net_Entry >= 0
                                                                                      AND isnull(acct_type, 'C') = 'C' THEN
                                                                                   '22'
                                                                                 WHEN @Net_Entry >= 0
                                                                                      AND LEN(RTRIM(isnull(acct_type, ''))) = 0 THEN
                                                                                   '22'
                                                                                 WHEN @Net_Entry >= 0
                                                                                      AND acct_type = 'D' THEN
                                                                                   '32'
                                                                                 WHEN @Net_Entry < 0
                                                                                      AND isnull(acct_type, 'C') = 'C' THEN
                                                                                   '27'
                                                                                 WHEN @Net_Entry < 0
                                                                                      AND LEN(RTRIM(isnull(acct_type, ''))) = 0 THEN
                                                                                   '27'
                                                                                 WHEN @Net_Entry < 0
                                                                                      AND acct_type = 'D' THEN
                                                                                   '37'
                                                                               END, 1, 2), SUBSTRING(concat(isnull(Aa_Bank.bank_route, ''), SPACE(10)), 1, 9), SUBSTRING(concat(
                                                                                                                                                               isnull(Aa_Bank.bank_account,
                                                                                                                                                               ''),
                                                                                                                                                                         SPACE(20)), 1, 17),
             RIGHT(concat('0000000000', REPLACE(format(ABS(@Net_Entry), '#########0.00'), '.', '')), 10), SUBSTRING(concat(CONVERT(VARCHAR(15), Aa_Bank.[ach_batch_control_origin_dfi]), SPACE(15)), 1,
                                                                                                          15
                                                                                                          ),
             SUBSTRING(concat(Aa_Bank.[ach_file_header_immediate_origin_name], SPACE(22)), 1, 22), SUBSTRING(concat([ach_entry_detail_discretionary_data], SPACE(2)), 1, 2), SUBSTRING(concat(
                                                                                                                                                                             CONVERT(CHAR(1),
                                                                                                                                                                             0),
                                                                                                                                                                                       SPACE(1)), 1, 1),
             SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8), RIGHT(format(@Entry_Addenda_Count, '00000000000'), 7)), 1, 15))
      FROM   Capspay.Aa_Bank
      WHERE  Aa_Bank.bank_no = 'BOFA ACH'
             AND Aa_Bank.eor_id = @P_Eor_Id

      SELECT @Total_Debit = isnull(SUM(isnull(invoice_total, 0)), 0)
      FROM   #tmpoutput
      WHERE  record_order IN (6)
             AND transaction_code IN ('27', '37')

      SELECT @Total_Credit = isnull(SUM(isnull(invoice_total, 0)), 0)
      FROM   #tmpoutput
      WHERE  record_order IN (6)
             AND transaction_code IN ('22', '32')

      SELECT @Net_Entry = @Total_Debit - @Total_Credit;

      SELECT @Entry_Addenda_Count = isnull(COUNT(*), 0)
      FROM   #tmpoutput
      WHERE  record_order IN (6, 7);

      SELECT @Entry_Hash = isnull(SUM(CONVERT(BIGINT, isnull(bank_route, 0))), 0)
      FROM   #tmpoutput
      WHERE  record_order IN (6);

      INSERT INTO #tmpoutput
                  (record_order,
                   invoice_num,
                   data)
      SELECT SUBSTRING([ach_batch_control_record_type], 1, 1),
             999999999999999,
             concat(SUBSTRING(isnull([ach_batch_control_record_type], '8'), 1, 1), SUBSTRING(isnull([ach_batch_control_service_class_code], '200'), 1, 3),
             SUBSTRING(format(@Entry_Addenda_Count, '000000'), 1, 6),
             SUBSTRING(RIGHT(format(@Entry_Hash, '0000000000'), 10), 1, 10), SUBSTRING(RIGHT(REPLACE(format(@Total_Debit, '0000000000.00'), '.', ''), 12), 1, 12), SUBSTRING(RIGHT(
                                                                                                                                                                   REPLACE(format(@Total_Debit
                                                                                                                                                                           ,
                                                                                                                                                                           '0000000000.00'),
                                                                                                                                                                   '.', '')
                                                                                                                                                                             , 12), 1, 12),
             SUBSTRING(concat(isnull(
             [ach_batch_control_company_identification], ''), SPACE(10)), 1, 10), SUBSTRING(concat(isnull([ach_batch_control_message_authenication_code], ''), SPACE(19)), 1, 19),
             SUBSTRING(concat(isnull
                       (
             [ach_batch_control_reserved], ''), SPACE(6)), 1, 6), SUBSTRING(concat(isnull([ach_batch_control_origin_dfi], ''), SPACE(8)), 1, 8), SUBSTRING('0000001', 1, 7))
      FROM   Capspay.Aa_Bank
      WHERE  bank_no = 'BOFA ACH'
             AND eor_id = @P_Eor_Id

      SELECT @Batch_Count = isnull(COUNT(*), 0)
      FROM   #tmpoutput
      WHERE  record_order IN (5);

      SELECT @Block_Count = (isnull(COUNT(*), 0) / 10.0)
      FROM   #tmpoutput;

      INSERT INTO #tmpoutput
                  (record_order,
                   invoice_num,
                   data)
      SELECT SUBSTRING([ach_file_control_record_type], 1, 1),
             999999999999999,
             concat (SUBSTRING(isnull([ach_file_control_record_type], '9'), 1, 1), SUBSTRING(format(@Batch_Count, '000000'), 1, 6), SUBSTRING(format(@Block_Count, '000000'), 1, 6),
             SUBSTRING(format(@Entry_Addenda_Count, '00000000'), 1, 8), SUBSTRING(RIGHT(format(@Entry_Hash, '0000000000'), 10), 1, 10),
             SUBSTRING(RIGHT(REPLACE(format(@Total_Debit, '0000000000.00'), '.', ''), 12), 1, 12), SUBSTRING(RIGHT(REPLACE(format(@Total_Debit, '0000000000.00'), '.', ''), 12), 1, 12),
             SUBSTRING(concat(isnull(
             [ach_file_control_reserved], ''), SPACE(40)), 1, 39))
      FROM   Capspay.Aa_Bank
      WHERE  bank_no = 'BOFA ACH'
             AND eor_id = @P_Eor_Id;

      SELECT data
      FROM   #tmpoutput
      ORDER  BY
        invoice_num,
        record_order;
  END 
