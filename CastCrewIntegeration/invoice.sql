IF Object_id('tempdb..#tmp_inv') IS NOT NULL
  DROP TABLE #tmp_inv;

SELECT invoice_num                                AS INVOICE_NUMBER,
       cc.CC_ProdCo                               AS I_PROJ_PJ_PRDCO,
       cp.CC_Project                              AS I_PROJ_PJ_NUM,
       CASE
         WHEN pb.batch_type = 'Adjustment' THEN 'A'
         ELSE 'N'
       END                                        AS INVOICE_TYPE,
       NULL                                       AS SYSTEM_LOCATION,
       'STD'                                      AS INV_FORM_CODE,
       'PAI'/*eor.Corp_Code*/                     AS PAYROLL_COMPANY,
       null                    AS PROFIT_CENTER,
       NULL                                       AS WORK_COUNTRY,
       NULL                                       AS WORK_STATE,
       NULL                                       AS WORK_COUNTY,
       NULL                                       AS WORK_CITY,
       'S'                                        AS ON_LOCATION,/*Required column - caps pay has four distinct values for work zone unlike c&c, mapped for distant and studio. Remaining loading as null.
                                                                                                                                                                                                                                                                    																	temporarily Hard coded, for music tours*/
       Upper(Format(invg.pay_date, 'dd-MMM-yy'))  AS PAY_DATE,
       Year(invg.Pay_Date)                        AS PAY_YEAR,
       Datepart(WEEK, invg.Pay_Date)              AS PAY_WEEK,
       Month(invg.Pay_Date)                       AS PAY_MONTH,
       NULL                                       AS IS_FINAL_PR_4_YR,/*no clue what this field is. I see all nulls in c&c invoice table, leaving it as null.*/
       NULL                                       AS EYU_SUBMISSION,/*no clue what this field is. I see all nulls in c&c invoice table, leaving it as null.*/
       ''                                         AS WEEK_ENDING_DATE,/*Required column - not specified and no clue, please provide info*/
       Upper(Format(invg.pay_date, 'dd-MMM-yy'))  AS INVOICE_DATE,
       0                                          AS INVOICE_TOTAL,/*Required column - need to be discussed, we don't have physical column, do we have to calculate and load it?*/
       'PAI'                                      AS BANK_CODE,/*Required column Hard coded tempororily - not specified and no clue, please provide info, for now leaving it as null*/
       NULL                                       AS CHARGE_DESCRIPT,/*default values not given and found no clue, please provide info*/
       NULL                                       AS DATE_POSTED,/*default values not given and found no clue, please provide info*/
       NULL                                       AS TIME_POSTED,/*default values not given and found no clue, please provide info*/
       NULL                                       AS APPROVED,/*No clear information, need to discuss. C&C table has 'H, A,C, N, E' AS distinct values for approved column*/
       NULL                                       AS PRINT_PRIORITY,/*No clear information, need to discuss. */
       'N'                                        AS COMBINE_CHECKS,/*Required column - Combine checks with checks from other invoices (Y,N,etc)? --SAMPLE DATA*/ -- VARCHAR2(1)  			
       NULL                                       AS REIMBURSE_ONLY,/*C&C invoice table has 'N'/ NULL as values for this column, should i load 'N' for all ?*/
       ''                                         AS REMARKS,
       'N'                                        AS HANDLING_TYPE,/*Required column - default values not given, for now leaving it as null*/
       NULL                                       AS INTERFACE_STATUS,/*Required column - Interface Status (Y=Send, N=Don't send, Sent, X=Can't send) - needs clarity on it*/
       NULL                                       AS POSTED_TO_AR,/*default values not given and found no clue, please provide info*/
       NULL                                       AS EXPORTED_TO_AR,/*default values not given and found no clue, please provide info*/
       NULL                                       AS REFERENCE_INV,/*default values not given and found no clue, please provide info*/
       NULL                                       AS SEPARATE_CHECKS,/*default values not given and found no clue, please provide info*/
       NULL                                       AS SESSION_DATE,/*default values not given and found no clue, please provide info*/
       NULL                                       AS INVOICE_MEMO,/*default values not given and found no clue, please provide info*/
       NULL                                       AS APPROVED_BY,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS DATE_APPROVED,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS TAX_SCHEDULE,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS PEN_SCHEDULE,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS WCI_SCHEDULE,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS WKD_SCHEDULE,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS GRN_SCHEDULE,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS FWC_SCHEDULE,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS EMPR_OF_RECORD,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS DONT_COMP_DEDS,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS CHECK_DESC,/*default values not given,no relevant column in capspay, please provide info*/
       NULL                                       AS MARKET_TYPE,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS RUN_NUMBER,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS PRODUCT_MASTER,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS PRODUCT_ID,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS POSTED_TO_AP,/*default values not given,no relevant column in capspay, please provide info- date column*/
       NULL                                       AS EXPORTED_TO_AP,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS I_CMU_CMU_CMV_CMV_CMR,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS I_CMU_CMU_CMV_CMV_NUM,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS I_CMU_CMU_CYCL,/*default values not given,no relevant column in capspay, C&C column has all NULL values, leaving it as null for now.*/
       NULL                                       AS PO_NUMBER,/*I see only one value 2000466941 for distinct records, I did not find any data in Capspay relevant to this. Will this be hard coded for all?*/
       NULL                                       AS UNION_ID,/*I see C&C union_id column has all NULL values, if i map, it is going to have duplicate lines as it is 1-to-many. Please suggest. */
       NULL                                       AS PR_COST_PERCENT,/*Found all null values in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS PEN_COST_PERCENT,/*Found all null values in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS HANDLING_PERCENT,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS HANDLING_FLAT,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS HOLD_CYCLE_NUM,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS FAX_RTN_RECEIPT,/*CLOB type data, did not find data for this column in C&C table*/
       NULL                                       AS MASTER_INVOICE,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       Upper(Format(pb.due_date, 'dd-MMM-yy'))    AS INVOICE_DUE_DATE,
       Upper(Format(pb.due_date, 'dd-MMM-yy'))    AS CHECKS_DUE_DATE,
       NULL                                       AS USE_WEEKS_NUM,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS OLD_ESTIMATE_NUM,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS CLIENT_JOB_NUM,/*Found all null values for distinct records in C&C table, relevant column found in Capspay is - Client_Prod_Job_Num_Id of pa_batch*/
       NULL                                       AS DATE_OF_PRINTING,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS CLIENT_PRINT_DT,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS I_CMU2_CMU_CMV_CMV_CMR,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS I_CMU2_CMU_CMV_CMV_NUM,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS I_CMU2_CMU_CYCL,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS DIVISION_CODE,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS SHOW_NUMBER,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS SHOW_NAME,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS SHOW_DATE,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS SHOW_TIMES,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS UNION_OFFICE_CTY,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS UNION_OFFICE_ST,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS ESTIMATE_NUMBER,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS USE_WEEKS_NUM2,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS SHOW_NUMBER2,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS SEASON_CODE,/*No relevant column found in Capspay. No default Value provided.*/
       NULL                                       AS ALT_CLNT_NAME,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS PROCESS_OFFICE,/*Office_Abrev(Length - varchar(10)) or Addr_State(Length - varchar(15))*/
       NULL                                       AS ON_SITE_CHECKS,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS WRK_SUB_DIV_TYPE,/*Found 'PSD' and null as values for distinct records in C&C table, no relevant column found in Capspay. Should it be hard coded for all records.? Please confirm. */
       NULL                                       AS WRK_SUB_DIV_CODE,/*Found '700102', '510101' and null as values for distinct records in C&C table, no relevant column found in Capspay. On what basis we need to update this column data ? Please confirm.*/
       NULL                                       AS RELATED_INVOICE,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS OFF_CYCLE_ACH,/*Found all null values for distinct records in C&C table, no relevant column found in Capspay.*/
       NULL                                       AS SPECIAL_OPTIONS,/*No relevant column found in Capspay. No default Value provided. Please provide info.*/
       'caps'                                     AS ENTERED_BY_USER,
       Upper(Format(inv.updated_on, 'dd-MMM-yy')) AS DATE_ENTERED,
       Upper(Format(inv.updated_on, 'hh:mm'))     AS TIME_ENTERED,
       0                                          AS IN_USE,
       invg.Invoice_Group_Id                      AS Invoice_Group_Id
INTO   #tmp_inv
FROM   CapsPay.Pr_Invoice inv
       JOIN CapsPay.Pr_Invoice_Group invg ON invg.invoice_group_id = inv.invoice_group_id
                                             AND invg.is_deleted = 0
       INNER JOIN CapsPay.Cl_Client cc ON cc.Client_Id = invg.Client_Id
                                          AND cc.Is_Deleted = 0
       INNER JOIN CapsPay.Cl_Project cp ON cp.Project_Id = invg.Project_Id
                                           AND cp.Is_Deleted = 0
       --INNER JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = invg.Eor_Id AND eor.Is_Deleted = 0
       INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                         AND pb.is_deleted = 0
       INNER JOIN CapsPay.Ax_Office ofc ON ofc.office_id = invg.office_id
                                           AND ofc.is_deleted = 0
WHERE  cc.Eor_Id = 3
       AND Year(invg.Pay_Date) = 2017
       AND invg.Is_Sent_To_Accounting = 1;

--UPDATE #tmp_inv
--SET    combine_checks = (SELECT iif(COUNT(inv.invoice_num) > 1, 'Y', 'N') AS isCombined
--                         FROM   #tmp_inv tmp
--                         JOIN   CapsPay.Pr_Invoice inv ON inv.invoice_group_id = tmp.invoice_group_id
--                                                          AND inv.is_deleted = 0); 
-- WEEK_ENDING_DATE
UPDATE #tmp_inv
SET    week_ending_date = a.week_ending_date
FROM   #tmp_inv t_inv
       JOIN (SELECT     CASE
                          WHEN (SELECT     MAX(tcg.work_start_date) AS work_start_date
                                FROM       CapsPay.Pr_Invoice inv
                                INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                                                  AND pb.is_deleted = 0
                                INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                                             AND tch.is_deleted = 0
                                INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                                            AND tcg.is_deleted = 0
                                WHERE      inv.is_deleted = 0
                                           AND DATENAME(dw, (tcg.work_start_date)) = 'Saturday'
                                GROUP      BY
                                 inv.invoice_group_id) IS NULL THEN
                            (CASE
                               WHEN DATENAME(dw, MAX(tcg.work_start_date)) = 'Saturday' THEN
                                 MAX(tcg.work_start_date)
                               WHEN DATENAME(dw, MAX(tcg.work_start_date)) = 'Friday' THEN
                                 DATEADD(dd, 1, MAX(tcg.work_start_date))
                               WHEN DATENAME(dw, MAX(tcg.work_start_date)) = 'Thursday' THEN
                                 DATEADD(dd, 2, MAX(tcg.work_start_date))
                               WHEN DATENAME(dw, MAX(tcg.work_start_date)) = 'Wednesday' THEN
                                 DATEADD(dd, 3, MAX(tcg.work_start_date))
                               WHEN DATENAME(dw, MAX(tcg.work_start_date)) = 'Tuesday' THEN
                                 DATEADD(dd, 4, MAX(tcg.work_start_date))
                               WHEN DATENAME(dw, MAX(tcg.work_start_date)) = 'Monday' THEN
                                 DATEADD(dd, 5, MAX(tcg.work_start_date))
                               WHEN DATENAME(dw, MAX(tcg.work_start_date)) = 'Sunday' THEN
                                 DATEADD(dd, 6, MAX(tcg.work_start_date))
                             END)
                          ELSE
                            MAX(tcg.work_start_date)
                        END AS week_ending_date,
                        inv.invoice_group_id
             FROM       CapsPay.Pr_Invoice inv
             INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                               AND pb.is_deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.batch_id = pb.batch_id
                                                          AND tch.is_deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             WHERE      inv.is_deleted = 0
             GROUP      BY
               inv.invoice_group_id 
             ) a ON a.invoice_group_id = t_inv.invoice_group_id

DELETE FROM dbo.Invoice;
 

INSERT INTO dbo.Invoice
            (invoice_number,
             i_proj_pj_prdco,
             i_proj_pj_num,
             invoice_type,
             system_location,
             inv_form_code,
             payroll_company,
             profit_center,
             work_country,
             work_state,
             work_county,
             work_city,
             on_location,
             pay_date,
             pay_year,
             pay_week,
             pay_month,
             is_final_pr_4_yr,
             eyu_submission,
             week_ending_date,
             invoice_date,
             invoice_total,
             bank_code,
             charge_descript,
             date_posted,
             time_posted,
             approved,
             print_priority,
             combine_checks,
             reimburse_only,
             remarks,
             handling_type,
             interface_status,
             posted_to_ar,
             exported_to_ar,
             reference_inv,
             separate_checks,
             session_date,
             invoice_memo,
             approved_by,
             date_approved,
             tax_schedule,
             pen_schedule,
             wci_schedule,
             wkd_schedule,
             grn_schedule,
             fwc_schedule,
             empr_of_record,
             dont_comp_deds,
             check_desc,
             market_type,
             run_number,
             product_master,
             product_id,
             posted_to_ap,
             exported_to_ap,
             i_cmu_cmu_cmv_cmv_cmr,
             i_cmu_cmu_cmv_cmv_num,
             i_cmu_cmu_cycl,
             po_number,
             union_id,
             pr_cost_percent,
             pen_cost_percent,
             handling_percent,
             handling_flat,
             hold_cycle_num,
             fax_rtn_receipt,
             master_invoice,
             invoice_due_date,
             checks_due_date,
             use_weeks_num,
             old_estimate_num,
             client_job_num,
             date_of_printing,
             client_print_dt,
             i_cmu2_cmu_cmv_cmv_cmr,
             i_cmu2_cmu_cmv_cmv_num,
             i_cmu2_cmu_cycl,
             division_code,
             show_number,
             show_name,
             show_date,
             show_times,
             union_office_cty,
             union_office_st,
             estimate_number,
             use_weeks_num2,
             show_number2,
             season_code,
             alt_clnt_name,
             process_office,
             on_site_checks,
             wrk_sub_div_type,
             wrk_sub_div_code,
             related_invoice,
             off_cycle_ach,
             special_options,
             entered_by_user,
             date_entered,
             time_entered,
             in_use)
SELECT CONCAT('9', RIGHT(invoice_number, 7)) AS invoice_number,
       i_proj_pj_prdco,
       i_proj_pj_num,
       invoice_type,
       system_location,
       inv_form_code,
       payroll_company,
       profit_center,
       work_country,
       work_state,
       work_county,
       work_city,
       on_location,
       pay_date,
       pay_year,
       pay_week,
       pay_month,
       is_final_pr_4_yr,
       eyu_submission,
       week_ending_date,
       invoice_date,
       invoice_total,
       bank_code,
       charge_descript,
       date_posted,
       time_posted,
       approved,
       print_priority,
       combine_checks,
       reimburse_only,
       remarks,
       handling_type,
       interface_status,
       posted_to_ar,
       exported_to_ar,
       reference_inv,
       separate_checks,
       session_date,
       invoice_memo,
       approved_by,
       date_approved,
       tax_schedule,
       pen_schedule,
       wci_schedule,
       wkd_schedule,
       grn_schedule,
       fwc_schedule,
       empr_of_record,
       dont_comp_deds,
       check_desc,
       market_type,
       run_number,
       product_master,
       product_id,
       posted_to_ap,
       exported_to_ap,
       i_cmu_cmu_cmv_cmv_cmr,
       i_cmu_cmu_cmv_cmv_num,
       i_cmu_cmu_cycl,
       po_number,
       union_id,
       pr_cost_percent,
       pen_cost_percent,
       handling_percent,
       handling_flat,
       hold_cycle_num,
       fax_rtn_receipt,
       master_invoice,
       invoice_due_date,
       checks_due_date,
       use_weeks_num,
       old_estimate_num,
       client_job_num,
       date_of_printing,
       client_print_dt,
       i_cmu2_cmu_cmv_cmv_cmr,
       i_cmu2_cmu_cmv_cmv_num,
       i_cmu2_cmu_cycl,
       division_code,
       show_number,
       show_name,
       show_date,
       show_times,
       union_office_cty,
       union_office_st,
       estimate_number,
       use_weeks_num2,
       show_number2,
       season_code,
       alt_clnt_name,
       process_office,
       on_site_checks,
       wrk_sub_div_type,
       wrk_sub_div_code,
       related_invoice,
       off_cycle_ach,
       special_options,
       entered_by_user,
       date_entered,
       time_entered,
       in_use
FROM   #tmp_inv; 
