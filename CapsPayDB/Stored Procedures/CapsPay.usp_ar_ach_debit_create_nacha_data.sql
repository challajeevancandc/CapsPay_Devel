SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[usp_ar_ach_debit_create_nacha_data] (@P_Invoice_Payment_Batch_Id BIGINT, @P_Eor_Id TINYINT)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Id BIGINT;
      DECLARE @Batch_Data VARCHAR(Max), @Data       VARCHAR(Max);
      DECLARE @Entry_Addenda_Count BIGINT;
      DECLARE @Total_Debit DECIMAL(18, 2);
      DECLARE @Total_Credit DECIMAL(18, 2);
      DECLARE @Net_Entry DECIMAL(18, 2);
      DECLARE @Entry_Hash BIGINT;
      DECLARE @Batch_Count BIGINT;
      DECLARE @Block_Count BIGINT;
      DECLARE @Bank_Id BIGINT;
	  DECLARE @ach_batch_header_company_id CHAR(10);
      IF OBJECT_ID('tempdb..#ach_data') IS NOT NULL
        DROP TABLE #ach_data;

      IF OBJECT_ID('tempdb..#tmpoutput') IS NOT NULL
        DROP TABLE #tmpoutput;

      IF OBJECT_ID('tempdb..#ACH_effective') IS NOT NULL
        DROP TABLE #ACH_effective;

      IF OBJECT_ID('tempdb..#batch_debits') IS NOT NULL
        DROP TABLE #batch_debits;

      IF OBJECT_ID('tempdb..#batch_credits') IS NOT NULL
        DROP TABLE #batch_credits;

      IF OBJECT_ID('tempdb..#batch_amount') IS NOT NULL
        DROP TABLE #batch_amount;

      IF OBJECT_ID('tempdb..#addenda_counts') IS NOT NULL
        DROP TABLE #addenda_counts;

      IF OBJECT_ID('tempdb..#entry_hash') IS NOT NULL
        DROP TABLE #entry_hash;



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
--             inv.payment_due_on,
             pay.transaction_code,
--			 pb.Batch_Processed_On,
			 convert(datetime, format(pay.payment_processed_on, 'yyyy-MM-dd')) AS payment_effective,
			 pay.ACH_Debit_Consolidate_To_One_Transaction
      INTO   #ach_data
      FROM   [CapsPay].[Pr_Invoice_Group] ig
      JOIN   [CapsPay].[Pr_Invoice] inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND ig.is_deleted = 0
                                           AND inv.is_deleted = 0
      JOIN   [CapsPay].[Pr_Invoice_Payment] pay ON pay.invoice_id = inv.invoice_id
                                                   AND pay.is_deleted = 0
                                                   AND inv.is_deleted = 0
	  JOIN   [CapsPay].[Pr_Invoice_Payment_Batch] pb
			ON pay.Invoice_Payment_Batch_Id = pb.Invoice_Payment_Batch_Id
      WHERE  pb.[invoice_payment_batch_id] = @P_Invoice_Payment_Batch_Id
		AND ISNULL(pay.ACH_Debit_Consolidate_to_One_Transaction, 0) = 0
	  UNION
      SELECT MAX(inv.invoice_id) invoice_id,
             MAX(inv.invoice_num) invoice_num,
             MAX(pay.invoice_payment_id) invoice_payment_id,
             pay.[individual_id_number],
             pay.[individual_name],
             SUM(pay.[amount]) amount,
             pay.[bank_name],
             pay.[bank_route],
             pay.[bank_acct],
             pay.[acct_type],
             MAX(pay.[addenda_data]) addenda_data,
--             inv.payment_due_on,
             pay.transaction_code,
			 convert(datetime, format(pay.payment_processed_on, 'yyyy-MM-dd')) AS payment_effective,
			 pay.ACH_Debit_Consolidate_To_One_Transaction
--      INTO   #ach_data
      FROM   [CapsPay].[Pr_Invoice_Group] ig
      JOIN   [CapsPay].[Pr_Invoice] inv ON ig.invoice_group_id = inv.invoice_group_id
                                           AND ig.is_deleted = 0
                                           AND inv.is_deleted = 0
      JOIN   [CapsPay].[Pr_Invoice_Payment] pay ON pay.invoice_id = inv.invoice_id
                                                   AND pay.is_deleted = 0
                                                   AND inv.is_deleted = 0
	  JOIN   [CapsPay].[Pr_Invoice_Payment_Batch] pb
			ON pay.Invoice_Payment_Batch_Id = pb.Invoice_Payment_Batch_Id
      WHERE  pb.[invoice_payment_batch_id] = @P_Invoice_Payment_Batch_Id
		AND ISNULL(pay.ACH_Debit_Consolidate_to_One_Transaction, 0) = 1
	  GROUP BY 
             pay.[individual_id_number],
             pay.[individual_name],
             pay.[bank_name],
             pay.[bank_route],
             pay.[bank_acct],
             pay.[acct_type],
             pay.transaction_code,
			 pay.payment_processed_on,
			 pay.ACH_Debit_Consolidate_To_One_Transaction

	  SELECT CONVERT(DATETIME, FORMAT(payment_effective, 'yyyy-MM-dd')) AS payment_effective, 
		FORMAT(payment_effective, 'dd') AS record_id, 
		COUNT(*) AS addenda_count,
		CONVERT(DECIMAL(18, 2), SUM(amount)) AS net_entry
	  INTO #ACH_effective
	  FROM #ach_data
	  GROUP BY FORMAT(payment_effective, 'yyyy-MM-dd'), FORMAT(payment_effective, 'dd')
	  
	  -- SELECT * FROM #ACH_effective;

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
                 sort_order             VARCHAR(200),
				 payment_effective	    DATETIME,
				 addenda_count		    BIGINT,
				 total_debit		    DECIMAL(18, 2),
				 total_credit          DECIMAL(18, 2)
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
                                      END
			WHERE LEN(RTRIM(ISNULL(transaction_code, ''))) = 0
            INSERT INTO #tmpoutput
                        (record_order,
                         invoice_num,
                         data,
                         sort_order,
						 payment_effective)
            SELECT SUBSTRING([ach_file_header_record_type], 1, 1),
                   0,
                   concat(SUBSTRING(concat(isnull([ach_file_header_record_type], '1'), SPACE(10)), 1, 1), SUBSTRING(concat(isnull([ach_file_header_priority_code], '01'), SPACE(10)), 1, 2),
				   SPACE(1),
                   SUBSTRING(concat(isnull
                             (
                   [ach_file_header_immediate_destination], ''), SPACE(9)), 1, 9), SUBSTRING(concat(isnull([ach_batch_header_company_id], ''), SPACE(10)), 1, 10),
                   SUBSTRING(format(GETDATE(), 'yyMMdd'), 1, 6),
                   SUBSTRING(format(GETDATE(), 'HHmm'), 1, 4), 'A', 
				   SUBSTRING(concat(isnull([ach_file_header_record_size], '094'), '000'), 1, 3),
                   SUBSTRING(concat(isnull([ach_file_header_block_factor], '10'), '000'), 1, 2), 
				   SUBSTRING(concat(isnull([ach_file_header_format_code], '1'), '00'), 1, 1), 
				   SUBSTRING(concat(isnull(
                   UPPER([ach_file_header_immediate_destination_name]), ''), SPACE(25)), 1, 23), SUBSTRING(concat(isnull(UPPER([ach_batch_header_company_name]), ''), SPACE(25)), 1, 23),
                   SUBSTRING(SPACE(10), 1, 8)
                   ),
                   CONCAT('0000-00-00', '0', SUBSTRING([ach_file_header_record_type], 1, 1), '0'),
				   CONVERT(DATETIME, '1799-12-31')
            FROM   Capspay.Aa_Bank
            WHERE  bank_no = 'BOFA ACH'
                   AND Aa_Bank.eor_id = @P_Eor_Id
                   AND is_deleted = 0;
            SELECT @Bank_Id = bank_id,
				   @ach_batch_header_company_id = [ach_batch_header_company_id]
            FROM   Capspay.Aa_Bank
            WHERE  bank_no = 'BOFA ACH'
                   AND Aa_Bank.eor_id = @P_Eor_Id
                   AND is_deleted = 0;

            INSERT INTO #tmpoutput
                        (record_order,
                         invoice_num,
                         data,
                         sort_order,
						 payment_effective)
            SELECT SUBSTRING([ach_batch_header_record_type], 1, 1),
                   0,
                   concat (SUBSTRING([ach_batch_header_record_type], 1, 1), SUBSTRING([ach_batch_header_service_class_code], 1, 3), SUBSTRING([ach_batch_header_company_name], 1, 16),
                   SUBSTRING([ach_batch_header_discretionary_data], 1, 20), SUBSTRING([ach_batch_header_company_id], 1, 10), SUBSTRING([ach_batch_header_standard_entry_class_code], 1, 3),
                   SUBSTRING([ach_batch_header_company_entry_description], 1, 10), SUBSTRING(format(GETDATE(), 'yyMMdd'), 1, 6),
                   SUBSTRING(format(#ACH_effective.payment_effective, 'yyMMdd'), 1, 6),
                   SUBSTRING([ach_batch_header_settlement_julian_date], 1, 3), SUBSTRING([ach_batch_header_origin_status_code], 1, 1), SUBSTRING([ach_batch_header_origin_dfi], 1, 8),
				   SUBSTRING(#ACH_effective.record_id, 1, 2),
                   SUBSTRING(format([ach_batch_header_batch_number], '00001'), 1, 5)),
                   CONCAT(FORMAT(#ACH_Effective.payment_effective, 'yyyy-MM-dd'), '0', SUBSTRING([ach_batch_header_record_type], 1, 1), '0') ,
				   #ACH_effective.payment_effective
            FROM   Capspay.Aa_Bank, #ACH_effective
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
                         sort_order,
						 payment_effective)
            SELECT SUBSTRING([ach_entry_detail_record_type], 1, 1),
                   #ach_Data.transaction_code,
                   #ach_Data.bank_route,
                   #ach_Data.invoice_num,
                   #ach_Data.amount,
                   #ach_Data.individual_name,
                   concat(SUBSTRING([ach_entry_detail_record_type], 1, 1), SUBSTRING(#ach_Data.transaction_code, 1, 2), SUBSTRING(concat(isnull(#ach_Data.bank_route, ''), SPACE(10)), 1, 9),
                   SUBSTRING(concat(
                   isnull(
                             #ach_Data.bank_acct, ''), SPACE(20)), 1, 17), RIGHT(concat('0000000000', REPLACE(REPLACE(format(#ach_Data.amount, '#########0.00'), '.', ''), '-', '')), 10), SUBSTRING(concat(
                                                                                                                                                                         CONVERT(VARCHAR(15),
                   #ach_Data.[individual_id_number]), SPACE(15)), 1, 15),
                   SUBSTRING(concat(#ach_Data.[individual_name], SPACE(22)), 1, 22), SUBSTRING(concat([ach_entry_detail_discretionary_data], SPACE(2)), 1, 2),
                   SUBSTRING(concat(CONVERT(CHAR(1), 1), SPACE(1)), 1, 1),
                   SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8), RIGHT(format(row_number()
                   OVER(
                   ORDER BY #ach_Data.individual_name, #ach_Data.invoice_num), '00000000000'), 7)), 1, 15)),
                   concat(FORMAT(#ach_data.payment_effective, 'yyyy-MM-dd'), '0', SUBSTRING([ach_entry_detail_record_type], 1, 1), '0', SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8),
                                                                                     RIGHT(format(row_number()
                                                                                                    OVER(
                                                                                                      ORDER BY #ach_Data.individual_name,
                                                                                                    #ach_Data.invoice_num), '00000000000'), 7)), 1,
                                                                           15)), 
					#ach_data.payment_effective
            FROM   Capspay.Aa_Bank,
                   #ach_data
            WHERE  Aa_Bank.bank_no = 'BOFA ACH'
                   AND Aa_Bank.eor_id = @P_Eor_Id
                   AND Aa_Bank.is_deleted = 0
            ORDER  BY
			  #ach_Data.payment_effective,
              #ach_Data.individual_name,
              #ach_Data.invoice_num;
            INSERT INTO #tmpoutput
                        (record_order,
                         bank_route,
                         invoice_num,
                         amount,
                         data,
                         sort_order,
						 payment_effective)
            SELECT 7,
                   '',
                   invoice_num,
                   0,
                   concat(SUBSTRING('705', 1, 3), SUBSTRING(concat(CONVERT(VARCHAR(15), #tmpoutput.invoice_num), SPACE(15)), 1, 10), SUBSTRING(SPACE(70), 1, 70), SUBSTRING('0001', 1, 4),
                   RIGHT(data, 7))
                   ,
                   CONCAT(sort_order, '5'),
				   payment_effective
            FROM   #tmpoutput
            WHERE  record_order = 6;

			UPDATE #tmpoutput SET sort_order = CONCAT(sort_order, '0') WHERE record_order = 6;


            INSERT INTO #tmpoutput
                        (record_order,
                         transaction_code,
                         bank_route,
                         invoice_num,
                         amount,
                         data,
                         sort_order,
						 payment_effective)
            SELECT SUBSTRING([ach_entry_detail_record_type], 1, 1),
                   CASE
                     WHEN #ACH_effective.Net_Entry >= 0
                          AND isnull(acct_type, 'C') = 'C' THEN
                       '22'
                     WHEN #ACH_effective.Net_Entry >= 0
                          AND LEN(RTRIM(isnull(acct_type, ''))) = 0 THEN
                       '22'
                     WHEN #ACH_effective.Net_Entry >= 0
                          AND acct_type = 'D' THEN
                       '32'
                     WHEN #ACH_effective.Net_Entry < 0
                          AND isnull(acct_type, 'C') = 'C' THEN
                       '27'
                     WHEN #ACH_effective.Net_Entry < 0
                          AND LEN(RTRIM(isnull(acct_type, ''))) = 0 THEN
                       '27'
                     WHEN #ACH_effective.Net_Entry < 0
                          AND acct_type = 'D' THEN
                       '37'
                   END,
                   Aa_Bank.bank_route,
                   9999999999,
                   ABS(#ACH_effective.Net_Entry),
                   concat(SUBSTRING([ach_entry_detail_record_type], 1, 1), SUBSTRING(CASE
                                                                                       WHEN #ACH_effective.Net_Entry >= 0
                                                                                            AND isnull(acct_type, 'C') = 'C' THEN
                                                                                         '22'
                                                                                       WHEN #ACH_effective.Net_Entry >= 0
                                                                                            AND LEN(RTRIM(isnull(acct_type, ''))) = 0 THEN
                                                                                         '22'
                                                                                       WHEN #ACH_effective.Net_Entry >= 0
                                                                                            AND acct_type = 'D' THEN
                                                                                         '32'
                                                                                       WHEN #ACH_effective.Net_Entry < 0
                                                                                            AND isnull(acct_type, 'C') = 'C' THEN
                                                                                         '27'
                                                                                       WHEN #ACH_effective.Net_Entry < 0
                                                                                            AND LEN(RTRIM(isnull(acct_type, ''))) = 0 THEN
                                                                                         '27'
                                                                                       WHEN #ACH_effective.Net_Entry < 0
                                                                                            AND acct_type = 'D' THEN
                                                                                         '37'
                                                                                     END, 1, 2), SUBSTRING(concat(isnull(Aa_Bank.bank_route, ''), SPACE(10)), 1, 9), SUBSTRING(concat(
                                                                                                                                                                     isnull(Aa_Bank.bank_account,
                                                                                                                                                                     ''),
                                                                                                                                                                               SPACE(20)), 1, 17),
                   RIGHT(concat('0000000000', REPLACE(format(ABS(#ACH_effective.Net_Entry), '#########0.00'), '.', '')), 10),
                   SUBSTRING(concat(CONVERT(VARCHAR(15), Aa_Bank.[Ach_Batch_Header_Company_Id]), SPACE(15)), 1,
                   15
                   ),
                   SUBSTRING(concat(REPLACE(Aa_Bank.[ach_batch_header_company_name], 'NEW CAPS LLC', 'CAPS LLC'), SPACE(22)), 1, 22), SUBSTRING(concat([ach_entry_detail_discretionary_data], SPACE(2)), 1, 2),
                   SUBSTRING(concat(
                   CONVERT(CHAR(1),
                   0),
                             SPACE(1)), 1, 1),
                   SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8), RIGHT(format(ISNULL(#ACH_effective.addenda_count, 0) + 1, '00000000000'), 7)), 1, 15)),
                   concat(FORMAT(#ACH_effective.payment_effective, 'yyyy-MM-dd'), '0', SUBSTRING([ach_entry_detail_record_type], 1, 1), '9', SUBSTRING(concat(SUBSTRING(RTRIM(LTRIM([ach_entry_detail_trace_number])), 1, 8),
																					 RIGHT(format(ISNULL(#ACH_effective.addenda_count, 0) + 1, '00000000000'), 7)),
                                                                           1, 15)),									  
				   #ACH_effective.payment_effective
            FROM   Capspay.Aa_Bank, #ACH_effective
			-- LEFT JOIN #batch_credits bc ON #ACH_effective.payment_effective = bc.payment_effective
			-- LEFT JOIN #batch_debits bd ON #ACH_effective.payment_effective = bd.payment_effective
--			LEFT JOIN #addenda_counts ac ON #ACH_effective.payment_effective = ac.payment_effective
--			LEFT JOIN #batch_amount ON #batch_amount.payment_effective = #ACH_effective.payment_effective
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





            SELECT @Net_Entry = @Total_Debit + @Total_Credit;


			PRINT CONCAT('@Total_Debit: ', CONVERT(VARCHAR(MAX), @Total_Debit));
			PRINT CONCAT('@Total_Credit: ', CONVERT(VARCHAR(MAX), @Total_Credit));
			PRINT CONCAT('@Net_Entry: ', CONVERT(VARCHAR(MAX), @Net_Entry));

            SELECT @Entry_Addenda_Count = isnull(COUNT(*), 0) + 1
            FROM   #tmpoutput
            WHERE  record_order IN (6);




            SELECT payment_effective, isnull(SUM(isnull(amount, 0)), 0) AS total_debit
			INTO #batch_debits
            FROM   #tmpoutput
            WHERE  record_order IN (6)
                   AND transaction_code IN ('27', '37')
			GROUP BY payment_effective

            SELECT payment_effective, isnull(SUM(isnull(amount, 0)), 0) as total_credit
			INTO #batch_credits
            FROM   #tmpoutput
            WHERE  record_order IN (6)
                   AND transaction_code IN ('22', '32')
			GROUP BY payment_effective;

            SELECT payment_effective, 
				SUM(ISNULL(CASE WHEN transaction_code in ('22', '32') THEN isnull(amount, 0) ELSE 0 END, 0)) as total_credit,
				SUM(ISNULL(CASE WHEN transaction_code in ('27', '37') THEN isnull(amount, 0) ELSE 0 END, 0)) as total_debit,
				CONVERT(DECIMAL(18, 2), '0.00') AS net_entry
			INTO #batch_amount
            FROM   #tmpoutput
            WHERE  record_order IN (6)
                   AND transaction_code IN ('22', '32', '27', '37')
			GROUP BY payment_effective;

			UPDATE #batch_amount SET net_entry = ISNULL(total_debit, 0) - ISNULL(total_credit, 0)

			-- SELECT * FROM #batch_amount;

            SELECT payment_effective, isnull(COUNT(*), 0)  as addenda_count
			INTO #addenda_counts
            FROM   #tmpoutput
            WHERE  record_order IN (7)
			GROUP BY payment_effective

			UPDATE #ACH_effective SET #ACH_effective.addenda_count=#addenda_counts.addenda_count  FROM #ACH_effective JOIN #addenda_counts on #ACH_effective.payment_effective = #addenda_counts.payment_effective
			UPDATE #ACH_effective SET #ACH_effective.net_entry = #batch_amount.net_entry FROM #ACH_effective JOIN #batch_amount on #ACH_effective.payment_effective = #batch_amount.payment_effective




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


            SELECT @Entry_Hash = isnull(SUM(CONVERT(BIGINT, SUBSTRING(isnull(bank_route, '0000000000'), 1, 8))), 0)
            FROM   #tmpoutput
            WHERE  record_order IN (6);

            SELECT payment_effective, isnull(SUM(CONVERT(BIGINT, SUBSTRING(isnull(bank_route, '0000000000'), 1, 8))), 0)
			as entry_hash
			INTO #entry_hash
            FROM   #tmpoutput
            WHERE  record_order IN (6)
			GROUP BY payment_effective





            INSERT INTO #tmpoutput
                        (record_order,
                         invoice_num,
                         data,
                         sort_order, 
						 payment_effective)
            SELECT SUBSTRING([ach_batch_control_record_type], 1, 1),
                   999999999999999,
                   concat(SUBSTRING(isnull([ach_batch_control_record_type], '8'), 1, 1), SUBSTRING(isnull([ach_batch_control_service_class_code], '200'), 1, 3),
                   SUBSTRING(format(ac.addenda_count, '000000'), 1, 6),
                   SUBSTRING(RIGHT(format(@Entry_Hash, '0000000000'), 10), 1, 10), 
				   SUBSTRING(RIGHT(REPLACE(format(ISNULL(bd.total_debit, 0.00), '0000000000.00'), '.', ''), 12), 1, 12), 
				   SUBSTRING(RIGHT(REPLACE(format(ISNULL(bc.total_credit, 0.00),'0000000000.00'),'.', ''), 12), 1, 12),
                   SUBSTRING(concat(isnull(
                   [ach_batch_control_company_identification], ''), SPACE(10)), 1, 10), SUBSTRING(concat(isnull([ach_batch_control_message_authenication_code], ''), SPACE(19)), 1, 19),
                   SUBSTRING(concat(isnull
                             (
                   [ach_batch_control_reserved], ''), SPACE(6)), 1, 6), SUBSTRING(concat(isnull([ach_batch_control_origin_dfi], ''), SPACE(8)), 1, 8), SUBSTRING(#ACH_effective.record_id, 1, 2), SUBSTRING('00001', 1, 5)),
                   CONCAT(FORMAT(#ACH_Effective.payment_effective, 'yyyy-MM-dd'), '0', SUBSTRING([ach_batch_control_record_type], 1, 1), '0'), 
				   #ACH_effective.payment_effective
            FROM   Capspay.Aa_Bank, #ACH_effective
			LEFT JOIN #batch_credits bc on #ACH_effective.payment_effective = bc.payment_effective
			LEFT JOIN #batch_debits bd on #ACH_effective.payment_effective = bd.payment_effective
			LEFT JOIN #addenda_counts ac on #ACH_effective.payment_effective = ac.payment_effective
            WHERE  bank_no = 'BOFA ACH'
                   AND eor_id = @P_Eor_Id
                   AND is_deleted = 0;


			UPDATE #tmpoutput SET total_credit = #batch_credits.total_credit FROM #tmpoutput JOIN #batch_credits ON #tmpoutput.payment_effective = #batch_credits.payment_effective AND record_order = 8;
			UPDATE #tmpoutput SET total_debit = #batch_debits.total_debit FROM #tmpoutput JOIN #batch_debits ON #tmpoutput.payment_effective = #batch_debits.payment_effective AND record_order = 8;
			UPDATE #tmpoutput SET addenda_count = #addenda_counts.addenda_count FROM #tmpoutput JOIN #addenda_counts ON #tmpoutput.payment_effective = #addenda_counts.payment_effective AND record_order = 8;


            SELECT @Batch_Count = isnull(COUNT(*), 0)
            FROM   #tmpoutput
            WHERE  record_order IN (5);

            SELECT @Block_Count = (isnull(COUNT(*), 0) / 10.0)
            FROM   #tmpoutput;
            INSERT INTO #tmpoutput
                        (record_order,
                         invoice_num,
                         data,
                         sort_order,
						 payment_effective)
            SELECT SUBSTRING([ach_file_control_record_type], 1, 1),
                   999999999999999,
                   concat (SUBSTRING(isnull([ach_file_control_record_type], '9'), 1, 1), SUBSTRING(format(@Batch_Count, '000000'), 1, 6), SUBSTRING(format(@Block_Count, '000000'), 1, 6),
                   SUBSTRING(format(@Entry_Addenda_Count, '00000000'), 1, 8), SUBSTRING(RIGHT(format(@Entry_Hash, '0000000000'), 10), 1, 10),
                   SUBSTRING(RIGHT(REPLACE(format(@Total_Debit, '0000000000.00'), '.', ''), 12), 1, 12), SUBSTRING(RIGHT(REPLACE(format(@Total_Debit, '0000000000.00'), '.', ''), 12), 1, 12),
                   SUBSTRING(concat(isnull(
                   [ach_file_control_reserved], ''), SPACE(40)), 1, 39)),
                   CONCAT('9999-99-99', '0', SUBSTRING([ach_file_control_record_type], 1, 1), '0'),
				   CONVERT(DATETIME, FORMAT(GETDATE(), 'yyyy-MM-dd'))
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

		    UPDATE [CapsPay].[Pr_Invoice_Payment_Batch] SET batch_data = @Batch_Data WHERE Invoice_Payment_Batch_Id =  @P_Invoice_Payment_Batch_Id AND Is_Deleted = 0



--			SELECT * FROM #tmpoutput order by sort_order;
--			SELECT * FROM #ach_data;
			PRINT @Batch_Data;
--			SELECT Batch_File_Name, Batch_Data from [CapsPay].[Pr_Invoice_Payment_Batch] where Invoice_Payment_Batch_Id =  @P_Invoice_Payment_Batch_Id AND Is_Deleted = 0
			  IF OBJECT_ID('tempdb..#ach_data') IS NOT NULL
				DROP TABLE #ach_data;

			  IF OBJECT_ID('tempdb..#tmpoutput') IS NOT NULL
				DROP TABLE #tmpoutput;

			  IF OBJECT_ID('tempdb..#ACH_effective') IS NOT NULL
				DROP TABLE #ACH_effective;

			  IF OBJECT_ID('tempdb..#batch_debits') IS NOT NULL
				DROP TABLE #batch_debits;

			  IF OBJECT_ID('tempdb..#batch_credits') IS NOT NULL
				DROP TABLE #batch_credits;

			  IF OBJECT_ID('tempdb..#batch_amount') IS NOT NULL
				DROP TABLE #batch_amount;

			  IF OBJECT_ID('tempdb..#addenda_counts') IS NOT NULL
				DROP TABLE #addenda_counts;

			  IF OBJECT_ID('tempdb..#entry_hash') IS NOT NULL
				DROP TABLE #entry_hash;

  END 
GO
