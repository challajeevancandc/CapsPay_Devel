CREATE PROCEDURE Capspay.usp_ar_ach_debit_create_batch (@P_Invoice_Due_Date DATETIME,
                                                        @P_Eor_Id           INT)
AS
  BEGIN
      DECLARE @Id BIGINT;
      DECLARE
        @Batch_Data VARCHAR(Max),
        @Data       VARCHAR(Max);
      DECLARE @Entry_Addenda_Count BIGINT;
      DECLARE @Total_Debit DECIMAL(18, 2);
      DECLARE @Total_Credit DECIMAL(18, 2);
      DECLARE @Net_Entry DECIMAL(18, 2);
      DECLARE @Entry_Hash BIGINT;
      DECLARE @Batch_Count BIGINT;
      DECLARE @Block_Count BIGINT;
      DECLARE @Bank_Id BIGINT;

      SELECT inv.invoice_id,
             inv.invoice_num,
             pay.invoice_payment_id,
             pay.[individual_id_number],
             pay.[individual_name],
             pay.[amount],
             pay.[bank_name],
             pay.[bank_route],
             pay.[bank_acct],
             pay.[acct_type],
             pay.[addenda_data],
             inv.payment_due_on,
             SPACE(2) AS transaction_code
      INTO   #ach_data
      FROM   [CapsPay].[Pr_Invoice_Group] ig
      JOIN   [CapsPay].[Pr_Invoice] inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND ig.is_deleted = 0
                                           AND inv.is_deleted = 0
      JOIN   [CapsPay].[Pr_Invoice_Payment] pay ON pay.invoice_id = inv.invoice_id
                                                   AND pay.is_deleted = 0
                                                   AND inv.is_deleted = 0
      JOIN   [CapsPay].[Pa_Batch] ba ON ba.invoice_id = inv.invoice_id
                                        AND ba.is_deleted = 0
      JOIN   [CapsPay].[Cl_Project] p ON ba.project_id = p.project_id
                                         AND p.is_deleted = 0
      JOIN   [CapsPay].[Cl_Client] c ON p.client_id = c.client_id
                                        AND c.is_deleted = 0
      WHERE  [invoice_payment_batch_id] IS NULL
             AND inv.is_payment_on_hold = 0
             AND c.[ach_debit_special_requirements] = 0
             AND ig.is_ach_debit = 1
             AND ig.is_ach_debit_approved = 1
             AND inv.payment_due_on <= @P_Invoice_Due_Date

      IF @@ROWCOUNT > 0
        BEGIN
            CREATE TABLE #tmpoutput
              (
                 record_order           INT,
                 transaction_code       CHAR(2),
                 bank_route             VARCHAR(9),
                 invoice_num            BIGINT,
                 invoice_balance        DECIMAL(18, 2),
                 [individual_id_number] VARCHAR(15),
                 [individual_name]      VARCHAR(50),
                 amount                 DECIMAL(18, 2),
                 data                   CHAR(94),
                 sort_order             VARCHAR(200)
              );

            UPDATE #ach_data
            SET    transaction_code = CASE
                                        WHEN #ach_Data.amount > 0 THEN
                                          CASE
                                            WHEN #ach_Data.acct_type = 'C' THEN
                                              '27'
                                            ELSE
                                              '37'
                                          END
                                        ELSE
                                          CASE
                                            WHEN #ach_Data.acct_type = 'C' THEN
                                              '22'
                                            ELSE
                                              '32'
                                          END
                                      END;

            INSERT INTO #tmpoutput
                        (record_order,
                         invoice_num,
                         data,
                         sort_order)
            SELECT SUBSTRING([ach_file_header_record_type], 1, 1),
                   0,
                   concat(SUBSTRING(concat(isnull([ach_file_header_record_type], '1'), SPACE(10)), 1, 1), SUBSTRING(concat(isnull([ach_file_header_priority_code], '01'), SPACE(10)), 1, 2),
                   SUBSTRING(concat(isnull
                             (
                   [ach_file_header_immediate_destination], ''), SPACE(10)), 1, 10), SUBSTRING(concat(isnull([ach_file_header_immediate_origin], ''), SPACE(10)), 1, 10),
                   SUBSTRING(format(GETDATE(), 'yyMMdd'), 1, 6),
                   SUBSTRING(format(GETDATE(), 'HHmm'), 1, 4), 'A', SUBSTRING(concat(isnull([ach_file_header_record_size], '094'), '000'), 1, 3),
                   SUBSTRING(concat(isnull([ach_file_header_block_factor], '10'), '000'), 1, 2), SUBSTRING(concat(isnull([ach_file_header_format_code], '1'), '00'), 1, 1), SUBSTRING(concat(isnull(
                   [ach_file_header_immediate_destination_name], ''), SPACE(25)), 1, 23), SUBSTRING(concat(isnull([ach_file_header_immediate_origin_name], ''), SPACE(25)), 1, 23),
                   SUBSTRING(SPACE(10), 1, 8)
                   ),
                   SUBSTRING([ach_file_header_record_type], 1, 1)
            FROM   Capspay.Aa_Bank
            WHERE  bank_no = 'BOFA ACH'
                   AND Aa_Bank.eor_id = @P_Eor_Id
                   AND is_deleted = 0;

            SELECT @Bank_Id = bank_id
            FROM   Capspay.Aa_Bank
            WHERE  bank_no = 'BOFA ACH'
                   AND Aa_Bank.eor_id = @P_Eor_Id
                   AND is_deleted = 0;

            INSERT INTO #tmpoutput
                        (record_order,
                         invoice_num,
                         data,
                         sort_order)
            SELECT SUBSTRING([ach_batch_header_record_type], 1, 1),
                   0,
                   concat (SUBSTRING([ach_batch_header_record_type], 1, 1), SUBSTRING([ach_batch_header_service_class_code], 1, 3), SUBSTRING([ach_batch_header_company_name], 1, 16),
                   SUBSTRING([ach_batch_header_discretionary_data], 1, 20), SUBSTRING([ach_batch_header_company_id], 1, 10), SUBSTRING([ach_batch_header_standard_entry_class_code], 1, 3),
                   SUBSTRING([ach_batch_header_company_entry_description], 1, 10), SUBSTRING(format(DATEADD(Day, 1, GETDATE()), 'yyMMdd'), 1, 6),
                   SUBSTRING(format(DATEADD(Day, 1, GETDATE()), 'yyMMdd'), 1, 6),
                   SUBSTRING([ach_batch_header_settlement_julian_date], 1, 3), SUBSTRING([ach_batch_header_origin_status_code], 1, 1), SUBSTRING([ach_batch_header_origin_dfi], 1, 8),
                   SUBSTRING(format([ach_batch_header_batch_number], '0000001'), 1, 7)),
                   SUBSTRING([ach_batch_header_record_type], 1, 1)
            FROM   Capspay.Aa_Bank
            WHERE  bank_no = 'BOFA ACH'
                   AND Aa_Bank.eor_id = @P_Eor_Id
                   AND is_deleted = 0;

            INSERT INTO #tmpoutput
                        (record_order,
                         transaction_code,
                         bank_route,
                         invoice_num,
                         amount,
                         individual_name,
                         data,
                         sort_order)
            SELECT SUBSTRING([ach_entry_detail_record_type], 1, 1),
                   #ach_Data.transaction_code,
                   #ach_Data.bank_route,
                   #ach_Data.invoice_num,
                   #ach_Data.amount,
                   #ach_Data.individual_name,
                   concat(SUBSTRING([ach_entry_detail_record_type], 1, 1), SUBSTRING(#ach_Data.transaction_code, 1, 2), SUBSTRING(concat(isnull(#ach_Data.bank_route, ''), SPACE(10)), 1, 9),
                   SUBSTRING(concat(
                   isnull(
                             #ach_Data.bank_acct, ''), SPACE(20)), 1, 17), RIGHT(concat('0000000000', REPLACE(format(#ach_Data.amount, '#########0.00'), '.', '')), 10), SUBSTRING(concat(
                                                                                                                                                                         CONVERT(VARCHAR(15),
                   #ach_Data.[individual_id_number]), SPACE(15)), 1, 15),
                   SUBSTRING(concat(#ach_Data.[individual_name], SPACE(22)), 1, 22), SUBSTRING(concat([ach_entry_detail_discretionary_data], SPACE(2)), 1, 2),
                   SUBSTRING(concat(CONVERT(CHAR(1), 1), SPACE(1)), 1, 1),
                   SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8), RIGHT(format(row_number()
                   OVER(
                   ORDER BY #ach_Data.individual_name, #ach_Data.invoice_num), '00000000000'), 7)), 1, 15)),
                   concat(SUBSTRING([ach_entry_detail_record_type], 1, 1), SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8),
                                                                                     RIGHT(format(row_number()
                                                                                                    OVER(
                                                                                                      ORDER BY #ach_Data.individual_name,
                                                                                                    #ach_Data.invoice_num), '00000000000'), 7)), 1,
                                                                           15))
            FROM   Capspay.Aa_Bank,
                   #ach_data
            WHERE  Aa_Bank.bank_no = 'BOFA ACH'
                   AND Aa_Bank.eor_id = @P_Eor_Id
                   AND Aa_Bank.is_deleted = 0
            ORDER  BY
              #ach_Data.individual_name,
              #ach_Data.invoice_num;

            INSERT INTO #tmpoutput
                        (record_order,
                         bank_route,
                         invoice_num,
                         amount,
                         data,
                         sort_order)
            SELECT 7,
                   '',
                   invoice_num,
                   0,
                   concat(SUBSTRING('705', 1, 3), SUBSTRING(concat(CONVERT(VARCHAR(15), #tmpoutput.invoice_num), SPACE(15)), 1, 10), SUBSTRING(SPACE(70), 1, 70), SUBSTRING('0001', 1, 4),
                   RIGHT(data, 7))
                   ,
                   sort_order
            FROM   #tmpoutput
            WHERE  record_order = 6;

            SELECT @Total_Debit = isnull(SUM(isnull(amount, 0)), 0)
            FROM   #tmpoutput
            WHERE  record_order IN (6)
                   AND transaction_code IN ('27', '37')

            SELECT @Total_Credit = isnull(SUM(isnull(amount, 0)), 0)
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
                         amount,
                         data,
                         sort_order)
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
                   RIGHT(concat('0000000000', REPLACE(format(ABS(@Net_Entry), '#########0.00'), '.', '')), 10),
                   SUBSTRING(concat(CONVERT(VARCHAR(15), Aa_Bank.[ach_batch_control_origin_dfi]), SPACE(15)), 1,
                   15
                   ),
                   SUBSTRING(concat(Aa_Bank.[ach_file_header_immediate_origin_name], SPACE(22)), 1, 22), SUBSTRING(concat([ach_entry_detail_discretionary_data], SPACE(2)), 1, 2),
                   SUBSTRING(concat(
                   CONVERT(CHAR(1),
                   0),
                             SPACE(1)), 1, 1),
                   SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8), RIGHT(format(@Entry_Addenda_Count, '00000000000'), 7)), 1, 15)),
                   concat(SUBSTRING([ach_entry_detail_record_type], 1, 1), SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8),
                                                                                     RIGHT(format(@Entry_Addenda_Count, '00000000000'), 7)),
                                                                           1, 15))
            FROM   Capspay.Aa_Bank
            WHERE  Aa_Bank.bank_no = 'BOFA ACH'
                   AND Aa_Bank.eor_id = @P_Eor_Id
                   AND is_deleted = 0;

            SELECT @Total_Debit = isnull(SUM(isnull(amount, 0)), 0)
            FROM   #tmpoutput
            WHERE  record_order IN (6)
                   AND transaction_code IN ('27', '37')

            SELECT @Total_Credit = isnull(SUM(isnull(amount, 0)), 0)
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
                         data,
                         sort_order)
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
                   [ach_batch_control_reserved], ''), SPACE(6)), 1, 6), SUBSTRING(concat(isnull([ach_batch_control_origin_dfi], ''), SPACE(8)), 1, 8), SUBSTRING('0000001', 1, 7)),
                   SUBSTRING([ach_batch_control_record_type], 1, 1)
            FROM   Capspay.Aa_Bank
            WHERE  bank_no = 'BOFA ACH'
                   AND eor_id = @P_Eor_Id
                   AND is_deleted = 0;

            SELECT @Batch_Count = isnull(COUNT(*), 0)
            FROM   #tmpoutput
            WHERE  record_order IN (5);

            SELECT @Block_Count = (isnull(COUNT(*), 0) / 10.0)
            FROM   #tmpoutput;

            INSERT INTO #tmpoutput
                        (record_order,
                         invoice_num,
                         data,
                         sort_order)
            SELECT SUBSTRING([ach_file_control_record_type], 1, 1),
                   999999999999999,
                   concat (SUBSTRING(isnull([ach_file_control_record_type], '9'), 1, 1), SUBSTRING(format(@Batch_Count, '000000'), 1, 6), SUBSTRING(format(@Block_Count, '000000'), 1, 6),
                   SUBSTRING(format(@Entry_Addenda_Count, '00000000'), 1, 8), SUBSTRING(RIGHT(format(@Entry_Hash, '0000000000'), 10), 1, 10),
                   SUBSTRING(RIGHT(REPLACE(format(@Total_Debit, '0000000000.00'), '.', ''), 12), 1, 12), SUBSTRING(RIGHT(REPLACE(format(@Total_Debit, '0000000000.00'), '.', ''), 12), 1, 12),
                   SUBSTRING(concat(isnull(
                   [ach_file_control_reserved], ''), SPACE(40)), 1, 39)),
                   SUBSTRING([ach_file_control_record_type], 1, 1)
            FROM   Capspay.Aa_Bank
            WHERE  bank_no = 'BOFA ACH'
                   AND eor_id = @P_Eor_Id
                   AND is_deleted = 0;

            SET @Batch_Data = NULL;
            SET @Data = '';

            DECLARE C1 CURSOR FOR
              SELECT data
              FROM   #tmpoutput
              ORDER  BY
                sort_order,
                record_order;

            OPEN C1

            FETCH Next FROM C1 INTO @Data;

            WHILE @@FETCH_STATUS = 0
              BEGIN
                  IF @Batch_Data IS NOT NULL
                    SET @Batch_Data = concat(@Batch_Data, CHAR(13), CHAR(10), @Data);
                  ELSE
                    SET @Batch_Data = @Data;

                  FETCH Next FROM C1 INTO @Data;
              END

            CLOSE C1;

            DEALLOCATE C1;

            SET @Batch_Data = concat(@Batch_Data, CHAR(13), CHAR(10));

            INSERT INTO [CapsPay].[Pr_Invoice_Payment_Batch]
                        (batch_total,
                         total_invoices_paid,
                         batch_file_name,
                         batch_data,
                         bank_id)
            SELECT SUM(amount) AMOUNT,
                   COUNT(*) AS number,
                   concat('ar_ach_CAPS_', format(@P_Invoice_Due_Date, 'yyMMdd'), '_', format(GETDATE(), 'yyMMddHHmm'), '.txt') AS file_name,
                   @Batch_Data,
                   @Bank_Id
            FROM   #ach_data

            SET @Id = SCOPE_IDENTITY();

            UPDATE [Pr_Invoice_Payment]
            SET    [Pr_Invoice_Payment].invoice_payment_batch_id = @Id
            FROM   [CapsPay].[Pr_Invoice_Payment]
                   JOIN #ach_data ON [Pr_Invoice_Payment].invoice_payment_id = #ach_Data.invoice_payment_id
        END
  END 
