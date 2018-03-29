/*
	Capspay New: Ticket #4273
	Update ACH Debit File Format for SFTP Upload
	new bank insert script
*/

IF NOT EXISTS(SELECT 1
              FROM   Capspay.Aa_Bank
              WHERE  is_deleted = 0
                     AND bank_no = 'BOFA ACH')
  BEGIN
      PRINT 'Add new AR ACH bank failed...unable to find existing bank_no=''BOFA ACH''.'
  END
ELSE IF EXISTS(SELECT 1
          FROM   Capspay.Aa_Bank
          WHERE  is_deleted = 0
                 AND bank_no = 'BOFA ARACH')
  BEGIN
      PRINT 'Not adding new AR ACH bank...bank_no = ''BOFA ARACH'' already exists.'
  END
ELSE
  BEGIN
      BEGIN TRANSACTION

      BEGIN Try
          IF OBJECT_ID('tempdb..#new_bank_info') IS NOT NULL
            DROP TABLE #new_bank_info

          SELECT *
          INTO   #new_bank_info
          FROM   Capspay.Aa_Bank
          WHERE  bank_no = 'BOFA ACH'
                 AND is_deleted = 0

          UPDATE #new_bank_info
          SET    bank_no = 'BOFA ARACH',
                 ach_file_header_immediate_destination_name = 'Bank of America DAL',
                 ach_file_header_immediate_origin_name = '6952985403',
                 ach_file_header_immediate_destination = '111000025',
                 ach_batch_header_origin_dfi = '11100002',
                 is_ach_zero_debit = 0,
                 ach_batch_control_origin_dfi = '11100002',
                 ach_entry_detail_trace_number = '11100002',
                 created_on = GETDATE(),
                 updated_on = GETDATE(),
                 updated_by = 707;

          UPDATE #new_bank_info
          SET    ach_batch_control_company_identification = '1274216271'
          WHERE  eor_id = 1

          UPDATE #new_bank_info
          SET    ach_batch_control_company_identification = '2274216271'
          WHERE  eor_id = 3

          INSERT INTO [CapsPay].[Aa_Bank]
                      ([eor_id],
                       [bank_no],
                       [disbursement_type],
                       [bank_name],
                       [bank_account],
                       [description],
                       [bank_route],
                       [gl_acct],
                       [acct_type],
                       [curr_code],
                       [stmt_begin],
                       [next_comp],
                       [next_hand],
                       [next_trs_no],
                       [next_dep_no],
                       [is_auto_dep_no],
                       [is_share],
                       [is_use_ap],
                       [is_use_pr],
                       [is_use_ar_so],
                       [max_comp],
                       [max_hand],
                       [branch_no],
                       [city],
                       [state],
                       [zip],
                       [country],
                       [trace_no],
                       [chk_format],
                       [signature],
                       [file_name],
                       [pos_pay],
                       [next_batch],
                       [export_dir_ap],
                       [export_dir_pr],
                       [ach_dir],
                       [is_ach_offset],
                       [ach_route],
                       [is_ach_zero_debit],
                       [is_deleted],
                       [update_count],
                       [created_on],
                       [updated_on],
                       [updated_by],
                       [ach_prefix],
                       [ach_next_batch_id],
                       [ach_description],
                       [ach_file_header_record_type],
                       [ach_file_header_priority_code],
                       [ach_file_header_immediate_origin],
                       [ach_file_header_immediate_origin_name],
                       [ach_file_header_immediate_destination],
                       [ach_file_header_immediate_destination_name],
                       [ach_file_header_create_date],
                       [ach_file_header_create_time],
                       [ach_file_header_file_id_modifier],
                       [ach_file_header_record_size],
                       [ach_file_header_block_factor],
                       [ach_file_header_format_code],
                       [ach_file_header_reference_code],
                       [ach_batch_header_record_type],
                       [ach_batch_header_service_class_code],
                       [ach_batch_header_company_name],
                       [ach_batch_header_discretionary_data],
                       [ach_batch_header_company_id],
                       [ach_batch_header_standard_entry_class_code],
                       [ach_batch_header_company_entry_description],
                       [ach_batch_header_descriptive_date],
                       [ach_batch_header_effective_entry_date],
                       [ach_batch_header_settlement_julian_date],
                       [ach_batch_header_origin_status_code],
                       [ach_batch_header_origin_dfi],
                       [ach_batch_header_batch_number],
                       [ach_entry_detail_record_type],
                       [ach_entry_detail_transaction_code],
                       [ach_entry_detail_receiving_dfi],
                       [ach_entry_detail_check_digit],
                       [ach_entry_detail_dfi_account_number],
                       [ach_entry_detail_discretionary_data],
                       [ach_entry_detail_addenda_record_indicator],
                       [ach_entry_detail_individual_id_source],
                       [ach_entry_detail_trace_number],
                       [ach_batch_control_record_type],
                       [ach_batch_control_service_class_code],
                       [ach_batch_control_entry_addenda_count],
                       [ach_batch_control_entry_hash],
                       [ach_batch_control_total_debit_entry_dollar_amount],
                       [ach_batch_control_total_credit_entry_dollar_amount],
                       [ach_batch_control_company_identification],
                       [ach_batch_control_message_authenication_code],
                       [ach_batch_control_reserved],
                       [ach_batch_control_origin_dfi],
                       [ach_batch_control_batch_number],
                       [ach_file_control_record_type],
                       [ach_file_control_batch_count],
                       [ach_file_control_block_count],
                       [ach_file_control_entry_addenda_count],
                       [ach_file_control_entry_hash],
                       [ach_file_control_total_debit_entry_dollar_amount_in_file],
                       [ach_file_control_total_credit_entry_dollar_amount_in_file],
                       [ach_file_control_reserved],
                       [ach_include_debit_entry_record],
                       [ach_include_blocking_factor_record],
                       [dd_batch_num])
          SELECT [eor_id],
                 [bank_no],
                 [disbursement_type],
                 [bank_name],
                 [bank_account],
                 [description],
                 [bank_route],
                 [gl_acct],
                 [acct_type],
                 [curr_code],
                 [stmt_begin],
                 [next_comp],
                 [next_hand],
                 [next_trs_no],
                 [next_dep_no],
                 [is_auto_dep_no],
                 [is_share],
                 [is_use_ap],
                 [is_use_pr],
                 [is_use_ar_so],
                 [max_comp],
                 [max_hand],
                 [branch_no],
                 [city],
                 [state],
                 [zip],
                 [country],
                 [trace_no],
                 [chk_format],
                 [signature],
                 [file_name],
                 [pos_pay],
                 [next_batch],
                 [export_dir_ap],
                 [export_dir_pr],
                 [ach_dir],
                 [is_ach_offset],
                 [ach_route],
                 [is_ach_zero_debit],
                 [is_deleted],
                 [update_count],
                 [created_on],
                 [updated_on],
                 [updated_by],
                 [ach_prefix],
                 [ach_next_batch_id],
                 [ach_description],
                 [ach_file_header_record_type],
                 [ach_file_header_priority_code],
                 [ach_file_header_immediate_origin],
                 [ach_file_header_immediate_origin_name],
                 [ach_file_header_immediate_destination],
                 [ach_file_header_immediate_destination_name],
                 [ach_file_header_create_date],
                 [ach_file_header_create_time],
                 [ach_file_header_file_id_modifier],
                 [ach_file_header_record_size],
                 [ach_file_header_block_factor],
                 [ach_file_header_format_code],
                 [ach_file_header_reference_code],
                 [ach_batch_header_record_type],
                 [ach_batch_header_service_class_code],
                 [ach_batch_header_company_name],
                 [ach_batch_header_discretionary_data],
                 [ach_batch_header_company_id],
                 [ach_batch_header_standard_entry_class_code],
                 [ach_batch_header_company_entry_description],
                 [ach_batch_header_descriptive_date],
                 [ach_batch_header_effective_entry_date],
                 [ach_batch_header_settlement_julian_date],
                 [ach_batch_header_origin_status_code],
                 [ach_batch_header_origin_dfi],
                 [ach_batch_header_batch_number],
                 [ach_entry_detail_record_type],
                 [ach_entry_detail_transaction_code],
                 [ach_entry_detail_receiving_dfi],
                 [ach_entry_detail_check_digit],
                 [ach_entry_detail_dfi_account_number],
                 [ach_entry_detail_discretionary_data],
                 [ach_entry_detail_addenda_record_indicator],
                 [ach_entry_detail_individual_id_source],
                 [ach_entry_detail_trace_number],
                 [ach_batch_control_record_type],
                 [ach_batch_control_service_class_code],
                 [ach_batch_control_entry_addenda_count],
                 [ach_batch_control_entry_hash],
                 [ach_batch_control_total_debit_entry_dollar_amount],
                 [ach_batch_control_total_credit_entry_dollar_amount],
                 [ach_batch_control_company_identification],
                 [ach_batch_control_message_authenication_code],
                 [ach_batch_control_reserved],
                 [ach_batch_control_origin_dfi],
                 [ach_batch_control_batch_number],
                 [ach_file_control_record_type],
                 [ach_file_control_batch_count],
                 [ach_file_control_block_count],
                 [ach_file_control_entry_addenda_count],
                 [ach_file_control_entry_hash],
                 [ach_file_control_total_debit_entry_dollar_amount_in_file],
                 [ach_file_control_total_credit_entry_dollar_amount_in_file],
                 [ach_file_control_reserved],
                 [ach_include_debit_entry_record],
                 [ach_include_blocking_factor_record],
                 [dd_batch_num]
          FROM   #new_bank_info

          IF OBJECT_ID('tempdb..#new_bank_info') IS NOT NULL
            DROP TABLE #new_bank_info

          PRINT 'Create new AR ACH banks was successful...committing changes'

          COMMIT
      END Try

      BEGIN Catch
          PRINT 'Create new AR ACH banks failed...rolling back changes';

          ROLLBACK
      END Catch
  END 
