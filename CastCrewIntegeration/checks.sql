IF Object_id('tempdb..#tmp_checks') IS NOT NULL
  DROP TABLE #tmp_checks;

SELECT Concat(LEFT(sheet.check_number, 1), RIGHT(sheet.check_number, 7))                                                                                                                                                                       AS CHECK_SEQUENCE,
             NULL                                                                                                                                                                                                                                    AS CL_EMPLOYER_ID,/*no relevant column found in Capspay, No clue what this field is ?*/
             'PAI'                                                                                                                                                                                                                                   AS PAYROLL_COMPANY,
             'PAI'                                                                                                                                                                                                                                   AS BANK_CODE,
             ps.check_number                                                                                                                                                                                                                         AS CHECK_NUMBER,
             ps.ssn                                                                                                                                                                                                                                  AS SSN,
             loc.fed_id                                                                                                                                                                                                                              AS TAX_ID_NUMBER,/*Need to UnderStand - how to retrieve this*/
             ps.payee                                                                                                                                                                                                                                AS NAME,
             NULL                                                                                                                                                                                                                                    AS GROSS,
             ps.net_amount                                                                                                                                                                                                                           AS NET,
             invg.pay_date                                                                                                                                                                                                                           AS CHECK_DATE,
             Upper(Format(ps.pay_date, 'dd-MMM-yy'))                                                                                                                                                                                                 AS DATE_OF_PRINTING,
             Upper(Format(invg.pay_date, 'dd-MMM-yy'))                                                                                                                                                                                               AS PROCESSING_DATE,
             Upper(Format(invg.pay_date, 'dd-MMM-yy'))                                                                                                                                                                                               AS PAY_DATE,
             Upper(Format(invg.pay_date, 'dd-MMM-yy'))                                                                                                                                                                                               AS EFFECTIVE_DATE,
             Year(invg.pay_date)                                                                                                                                                                                                                     AS PAY_YEAR,
             Datepart(Wk, invg.pay_date)                                                                                                                                                                                                             AS PAY_WEEK,
             Month(invg.pay_date)                                                                                                                                                                                                                    AS PAY_MONTH,
             Iif(pp.payment_type = 'D'
                 AND pp.payment_status = 'V', 'DC', Iif(pp.payment_type = 'C'
                                                        AND pp.payment_status = 'V', 'PC', Iif(pp.payment_type = 'D'
                                                                                               AND Isnull(pp.payment_status, ' ') = ' ', 'PD', Iif(pp.payment_type = 'C'
                                                                                                                                                   AND Isnull(pp.payment_status, ' ') = ' '
                                                                                                                                                   AND Isnull(pp.bank_acct, ' ') = ' ', 'U', Iif(pp.payment_type = 'C'
                                                                                                                                                                                                 AND Isnull(pp.payment_status, ' ') = ' '
                                                                                                                                                                                                 AND Isnull(pp.bank_acct, ' ') = ' ', 'P', 'NA'))))) AS CHECK_STATUS,/*Required Column- There is no column relevant to this in Capspay. Need information. No default value provided*/
             NULL                                                                                                                                                                                                                                    AS STATUS_DATE,/*Need to UnderStand - What Column is this*/
             'Y'                                                                                                                                                                                                                                     AS VALID,/*Need to UnderStand - What Column is this*/
             NULL                                                                                                                                                                                                                                    AS P45_SEQUENCE,/*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL                                                                                                                                                                                                                                    AS PAYROLL_ID,/*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL                                                                                                                                                                                                                                    AS UK_TAX_CODE,/*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL                                                                                                                                                                                                                                    AS WEEK_1_MONTH_1,/*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL                                                                                                                                                                                                                                    AS UK_PAY_FREQUENCY,/*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL                                                                                                                                                                                                                                    AS NI_LETTER,/*Found All NULL values in C&C table, leaving as NULL for now*/
             NULL                                                                                                                                                                                                                                    AS LATE_REASON,/*Found All NULL values in C&C table, leaving as NULL for now*/
             Iif(w4fed.filing_status = 1, 'S', Iif(w4fed.filing_status = 2, 'M', NULL))                                                                                                                                                              AS MARITAL_STATUS,/*currently mapped only two status, for remaining raised question in the ticket*/
             NULL                                                                                                                                                                                                                                    AS EXEMPTIONS,/**/
             'Y'                                                                                                                                                                                                                                     AS COMBINE_ON_CHECK,/*Required Column- There is no column relevant to this in Capspay. Need information. No default value provided*/
             NULL                                                                                                                                                                                                                                    AS REVERSES_SEQ,/**/
             NULL                                                                                                                                                                                                                                    AS REVERSED_BY_SEQ,/**/
             Upper(Format(pp.cleared_datetime, 'dd-MMM-yy'))                                                                                                                                                                                         AS CLEAR_DATE,/**/
             'C'                                                                                                               AS CLEAR_STATUS,
             NULL                                                                                                                                                                                                                                    AS LAST_YEARS_CHECK,/**/
             NULL                                                                                                                                                                                                                                    AS CHECK_RUN,/**/
             NULL                                                                                                                                                                                                                                    AS EMPR_OF_RECORD,/**/
             NULL                                                                                                                                                                                                                                    AS CASHABLE,/**/
             NULL                                                                                                                                                                                                                                    AS AP_CHECK_NUM,/**/
             NULL                                                                                                                                                                                                                                    AS RETURNED,/**/
             NULL                                                                                                                                                                                                                                    AS PRINTED_ADDRESS,/**/
             NULL                                                                                                                                                                                                                                    AS REMARKS,/**/
             NULL                                                                                                                                                                                                                                    AS PRINT_TIME,/*Caps Pay doesn't capture timestamp when check printed*/
             NULL                                                                                                                                                                                                                                    AS NUM_CONT_FORMS,/**/
             Iif(pp.payment_type = 'D', 'Y', 'N')                                                                                                                                                                                                    AS DIRECT_DEPOSIT,/**/
             'N'                                                                                                                                                                                                                                     AS BLANK_CHECK,
             NULL                                                                                                                                                                                                                                    AS ON_SITE_CHECK,
             NULL                                                                                                                                                                                                                                    AS ORIG_CK_STATUS,
             NULL                                                                                                                                                                                                                                    AS DIRECT_DEP_TYPE,
             NULL                                                                                                                                                                                                                                    AS TAX_COUNTY,
             NULL                                                                                                                                                                                                                                    AS WORK_COUNTRY,
             NULL                                                                                                                                                                                                                                    AS WORK_STATE,
             NULL                                                                                                                                                                                                                                    AS WORK_COUNTY,
             NULL                                                                                                                                                                                                                                    AS WORK_CITY,
             emp_res_addr.country                                                                                                                                                                                                                    AS RESIDENT_COUNTRY,/**/
             emp_res_addr.state                                                                                                                                                                                                                      AS RESIDENT_STATE,/**/
             NULL                                                                                                                                                                                                                                    AS RESIDENT_COUNTY,/**/
             a.abbreviation                                                                                                                                                                                                                          AS RESIDENT_CITY,/**/
             emp_res_addr.addr_line_1                                                                                                                                                                                                                AS RESIDENT_ADDR_1,/**/
             emp_res_addr.addr_line_2                                                                                                                                                                                                                AS RESIDENT_ADDR_2,/**/
             NULL                                                                                                                                                                                                                                    AS RESIDENT_ADDR_3,/**/
             NULL                                                                                                                                                                                                                                    AS RESIDENT_ADDR_4,/**/
             emp_res_addr.city                                                                                                                                                                                                                       AS RESIDENT_CITY_NM,/**/
             emp_res_addr.zip                                                                                                                                                                                                                        AS RESIDENT_ZIP,/**/
             Iif(pp.payment_type = 'D', Upper(Format(pp.cleared_datetime, 'dd-MMM-yy')), NULL)                                                                                                                                                       AS DD_TRANSMIT_DATE,/**/
             NULL                                                                                                                                                                                                                                    AS STATE_EXEMPTS,/**/
             NULL                                                                                                                                                                                                                                    AS STATE_MAR_STATUS,/**/
             NULL                                                                                                                                                                                                                                    AS WAIVER_EXEMPTS,/**/
             NULL                                                                                                                                                                                                                                    AS WAIVR_MAR_STATUS,/**/
             NULL                                                                                                                                                                                                                                    AS CT_WITHHOLD_CODE,/**/
             NULL                                                                                                                                                                                                                                    AS SPECIAL_OPTIONS,
             'caps'                                                                                                                                                                                                                                  AS ENTRY_LOGIN_NAME,
             Upper(Format(pp.created_on, 'dd-MMM-yy'))                                                                                                                                                                                               AS DATE_ENTERED,
             Upper(Format(pp.created_on, 'hh:mm'))                                                                                                                                                                                                   AS TIME_ENTERED,
             NULL                                                                                                                                                                                                                                    AS IN_USE
INTO   #tmp_checks
FROM   Capspay.Ps_Pay_Sheet ps 
       JOIN Capspay.Pr_Invoice_Group invg ON invg.invoice_group_id = ps.invoice_group_id
                                             AND invg.is_deleted = 0 AND ps.Is_Deleted = 0
       JOIN Capspay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
                                           AND emp.is_deleted = 0
       LEFT JOIN Capspay.Eo_Eor_Loan_Out_Corp loc ON loc.eor_loan_out_corp_id = ps.eor_loan_out_corp_id
                                                     AND loc.is_deleted = 0
       LEFT JOIN Capspay.Eo_Eor_Employee_Address emp_res_addr ON emp_res_addr.eor_employee_address_id = ps.eor_employee_address_res_id
                                                                 AND emp_res_addr.is_deleted = 0
       LEFT JOIN Capspay.Eo_Eor_Employee_Master empm ON empm.eor_employee_master_id = emp.eor_employee_master_id
                                                        AND empm.is_deleted = 0
       LEFT JOIN Capspay.Eo_Eor_Employee_W4_Fed w4fed ON w4fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
                                                         AND w4fed.is_deleted = 0
       LEFT JOIN CapsPay.Ps_Payment ppvr ON ppvr.Ps_Payment_Id = pp.Ps_Payment_Reissue_From_Id
                                            AND ppvr.Payment_Status = 'V'
                                            AND ppvr.Is_Deleted = 0
       LEFT JOIN (SELECT DISTINCT addr.city,
                                  c.abbreviation
                  FROM   Capspay.Eo_Eor_Employee_Address addr
                         LEFT JOIN Capspay.Su_Location loc ON loc.city = addr.city
                                                              AND loc.is_deleted = 0
                         LEFT JOIN Cities c ON addr.city = c.NAME
                  WHERE  c.abbreviation IS NOT NULL
                         AND Isnull(addr.city, '') != ' '
                  UNION ALL
                  SELECT DISTINCT addr.city,
                                  LEFT(loc.loc_code, 2)
                  FROM   Capspay.Eo_Eor_Employee_Address addr
                         LEFT JOIN Capspay.Su_Location loc ON loc.city = addr.city
                                                              AND loc.is_deleted = 0
                         LEFT JOIN Cities c ON addr.city = c.NAME
                  WHERE  c.abbreviation IS NULL
                         AND loc.loc_code IS NOT NULL
                         AND Isnull(addr.city, '') != ' ') AS a ON a.city = emp_res_addr.city


UPDATE #tmp_checks
SET    gross = a.gross
FROM   #tmp_checks tmp
       JOIN (SELECT Sum(tch.total_gross)
                    + Sum(tch.Total_Expenses)
                    + Sum(tch.Total_Otherpay) AS gross,
                    ps.check_number
             FROM   Capspay.Tc_Timecard_Header tch
                    JOIN Capspay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                                    AND ps.is_deleted = 0
             WHERE  tch.is_deleted = 0
             GROUP  BY ps.check_number) a ON tmp.check_number = a.check_number

INSERT INTO dbo.checks
            (check_sequence,
             cl_employer_id,
             payroll_company,
             bank_code,
             check_number,
             ssn,
             tax_id_number,
             NAME,
             gross,
             net,
             check_date,
             date_of_printing,
             processing_date,
             pay_date,
             effective_date,
             pay_year,
             pay_week,
             pay_month,
             check_status,
             status_date,
             valid,
             p45_sequence,
             payroll_id,
             uk_tax_code,
             week_1_month_1,
             uk_pay_frequency,
             ni_letter,
             late_reason,
             marital_status,
             exemptions,
             combine_on_check,
             reverses_seq,
             reversed_by_seq,
             clear_date,
             clear_status,
             last_years_check,
             check_run,
             empr_of_record,
             cashable,
             ap_check_num,
             returned,
             printed_address,
             remarks,
             print_time,
             num_cont_forms,
             direct_deposit,
             blank_check,
             on_site_check,
             orig_ck_status,
             direct_dep_type,
             tax_county,
             work_country,
             work_state,
             work_county,
             work_city,
             resident_country,
             resident_state,
             resident_county,
             resident_city,
             resident_addr_1,
             resident_addr_2,
             resident_addr_3,
             resident_addr_4,
             resident_city_nm,
             resident_zip,
             dd_transmit_date,
             state_exempts,
             state_mar_status,
             waiver_exempts,
             waivr_mar_status,
             ct_withhold_code,
             special_options,
             entry_login_name,
             date_entered,
             time_entered,
             in_use)
SELECT check_sequence,
       cl_employer_id,
       payroll_company,
       bank_code,
       check_number,
       ssn,
       tax_id_number,
       NAME,
       gross,
       net,
       check_date,
       date_of_printing,
       processing_date,
       pay_date,
       effective_date,
       pay_year,
       pay_week,
       pay_month,
       check_status,
       status_date,
       valid,
       p45_sequence,
       payroll_id,
       uk_tax_code,
       week_1_month_1,
       uk_pay_frequency,
       ni_letter,
       late_reason,
       marital_status,
       exemptions,
       combine_on_check,
       reverses_seq,
       reversed_by_seq,
       clear_date,
       clear_status,
       last_years_check,
       check_run,
       empr_of_record,
       cashable,
       ap_check_num,
       returned,
       printed_address,
       remarks,
       print_time,
       num_cont_forms,
       direct_deposit,
       blank_check,
       on_site_check,
       orig_ck_status,
       direct_dep_type,
       tax_county,
       work_country,
       work_state,
       work_county,
       work_city,
       resident_country,
       resident_state,
       resident_county,
       resident_city,
       resident_addr_1,
       resident_addr_2,
       resident_addr_3,
       resident_addr_4,
       resident_city_nm,
       resident_zip,
       dd_transmit_date,
       state_exempts,
       state_mar_status,
       waiver_exempts,
       waivr_mar_status,
       ct_withhold_code,
       special_options,
       entry_login_name,
       date_entered,
       time_entered,
       in_use
FROM   #tmp_checks 
