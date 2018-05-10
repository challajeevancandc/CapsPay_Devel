SET QUOTED_IDENTIFIER ON;

GO

SET ANSI_NULLS ON;

GO

CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_test]
    @P_Eor_Id TINYINT ,
    @P_User_Id INT ,
    @P_Client_Id VARCHAR(MAX) ,
    @P_Invoice_Group_Id_From BIGINT ,
    @P_Invoice_Group_Id_To BIGINT ,
    @P_Batch_Id_From BIGINT ,
    @P_Batch_Id_To BIGINT ,
    @P_Ssn_From VARCHAR(10) ,
    @P_Ssn_To VARCHAR(10) ,
    @P_Check_Number_From INT ,
    @P_Check_Number_To INT ,
    @P_Check_Date_From DATE ,
    @P_Check_Date_To DATE ,
    @P_Print_Check BIT = 1 ,
    @P_Display_Deductions BIT = 1 , -- Used for pDeductionsDisplay parameter in subreport stored procedure
    @P_Is_Sent_To_Gl_Only VARCHAR(5) ,
    @P_Order_By VARCHAR(50) ,
    @P_Show_Dd_Details BIT ,
    @P_Is_Check_Stub BIT = 0 ,
    @P_Is_Features_Checks SMALLINT = 0 ,
    @P_Is_Bmp BIT = 0
AS
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
        DECLARE @V_Is_Prod INT = 1;
        DECLARE @V_Earnings_Rows_Per_Page INT = 15;
        DECLARE @V_Deduction_Rows_Per_Page INT = 20;
        DECLARE @V_Contribution_Rows_Per_Page INT = 5;
        DECLARE @V_Max_Counter INT;
        DECLARE @V_Counter INT;
        DECLARE @V_Host_Name VARCHAR(50);
        DECLARE @V_Is_Pay_Sheet_Reprint_Id INT = 1;
        DECLARE @Sql NVARCHAR(MAX);

        SELECT @V_Host_Name = DB_NAME();

        IF @P_Order_By IS NULL
            SET @P_Order_By = 'Check';

        --IF @V_Host_Name != 'Caps_Pay_Payroll_PROD'
        --  SET @P_Print_Check = 0
        --SET @V_Is_Prod = iif(@V_Host_Name = 'Caps_Pay_Payroll_PROD', 1, 0)
        ----------------------------------------------------------------------------------------------------
        -- Temp tables
        IF OBJECT_ID('tempdb..#tmp_filter_pr_invoice_group') IS NOT NULL
            DROP TABLE #tmp_filter_pr_invoice_group;

        IF OBJECT_ID('tempdb..#tmpagecheck1') IS NOT NULL
            DROP TABLE #tmpagecheck1;

        IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
            DROP TABLE #tworking;

        IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
            DROP TABLE #tworkingclone;

        IF OBJECT_ID('tempdb..#tWorkingClone2') IS NOT NULL
            DROP TABLE #tworkingclone2;

        IF OBJECT_ID('tempdb..#tWorkingClone4') IS NOT NULL
            DROP TABLE #tworkingclone4;

        IF OBJECT_ID('tempdb..#tmp_deduction_working') IS NOT NULL
            DROP TABLE #tmp_deduction_working;

        IF OBJECT_ID('tempdb..#tmp_earnings_working') IS NOT NULL
            DROP TABLE #tmp_earnings_working;

        IF OBJECT_ID('tempdb..#tmp_fringe_working') IS NOT NULL
            DROP TABLE #tmp_fringe_working;

        IF OBJECT_ID('tempdb..#tmp_filter_ps_pay_sheet_master') IS NOT NULL
            DROP TABLE #tmp_filter_ps_pay_sheet_master;

        IF OBJECT_ID('tempdb..#temp_filter_eor_employee') IS NOT NULL
            DROP TABLE #temp_filter_eor_employee;

        IF OBJECT_ID('tempdb..#tmp_separate_exp_chk_flag') IS NOT NULL
            DROP TABLE #tmp_separate_exp_chk_flag;

        IF OBJECT_ID('tempdb..#tmp_cur_fed_taxable') IS NOT NULL
            DROP TABLE #tmp_cur_fed_taxable;

        IF OBJECT_ID('tempdb..#min_batch') IS NOT NULL
            DROP TABLE #min_batch;

        IF OBJECT_ID('tempdb..#cur_grs') IS NOT NULL
            DROP TABLE #cur_grs;

        IF OBJECT_ID('tempdb..#cur_grs_exp_ck') IS NOT NULL
            DROP TABLE #cur_grs_exp_ck;

        IF OBJECT_ID('tempdb..#cur_grs_not_exp_ck') IS NOT NULL
            DROP TABLE #cur_grs_not_exp_ck;

        IF OBJECT_ID('tempdb..#cur_tax') IS NOT NULL
            DROP TABLE #cur_tax;

        IF OBJECT_ID('tempdb..#cur_ded') IS NOT NULL
            DROP TABLE #cur_ded;

        IF OBJECT_ID('tempdb..#cur_garn') IS NOT NULL
            DROP TABLE #cur_garn;

        IF OBJECT_ID('tempdb..#ytd_grs') IS NOT NULL
            DROP TABLE #ytd_grs;

        IF OBJECT_ID('tempdb..#ytd_tax') IS NOT NULL
            DROP TABLE #ytd_tax;

        IF OBJECT_ID('tempdb..#ytd_ded') IS NOT NULL
            DROP TABLE #ytd_ded;

        IF OBJECT_ID('tempdb..#ytd_garn') IS NOT NULL
            DROP TABLE #ytd_garn;

        IF OBJECT_ID('tempdb..#zz_ig_employee_states') IS NOT NULL
            DROP TABLE #zz_ig_employee_states;

        IF OBJECT_ID('tempdb..#zz_ig_employee_state_w4') IS NOT NULL
            DROP TABLE #zz_ig_employee_state_w4;

        IF OBJECT_ID('tempdb..#tmp_working_pay_sheets') IS NOT NULL
            DROP TABLE #tmp_working_pay_sheets;

        IF OBJECT_ID('tempdb..#tmp_working_pay_sheets_tc') IS NOT NULL
            DROP TABLE #tmp_working_pay_sheets_tc;

        IF OBJECT_ID('tempdb..#ytd2_tax') IS NOT NULL
            DROP TABLE #ytd2_tax;

        IF OBJECT_ID('tempdb..#ytd2_ded') IS NOT NULL
            DROP TABLE #ytd2_ded;

        IF OBJECT_ID('tempdb..#ytd2_garn') IS NOT NULL
            DROP TABLE #ytd2_garn;

        IF OBJECT_ID('tempdb..#ytd2_mtf') IS NOT NULL
            DROP TABLE #ytd2_mtf;

        IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
            DROP TABLE #tmp_client_id;

        IF OBJECT_ID('tempdb..#tmp_gross_ytd_lines_ps') IS NOT NULL
            DROP TABLE #tmp_gross_ytd_lines_ps;

        IF OBJECT_ID('tempdb..#tmpagecheck') IS NOT NULL
            DROP TABLE #tmpagecheck;

        ----------------------------------------------------------------------------------------------------
        CREATE TABLE #tworking
            (
                idtable INT IDENTITY ,
                idclient BIGINT ,
                invoice_group_id BIGINT ,
                finalized_date DATETIME ,
                pay_sheet_id BIGINT ,
                ps_payment_id BIGINT ,
                pay_sheet_reprint_id BIGINT NULL ,
                payment_number SMALLINT ,
                void_status INT ,
                separate_expense_check_flag INT ,
                employer_name VARCHAR(50) ,
                employer_fed_id VARCHAR(10) ,
                employer_address1 VARCHAR(45) ,
                employer_address2 VARCHAR(45) ,
                employer_city VARCHAR(45) ,
                employer_state VARCHAR(15) ,
                employer_zip VARCHAR(10) ,
                office_phone VARCHAR(20) ,
                department VARCHAR(50) ,
                is_pay_to_agent SMALLINT ,
                idagent BIGINT ,
                agent_name VARCHAR(40) ,
                agent_address1 VARCHAR(40) ,
                agent_address2 VARCHAR(40) ,
                agent_city VARCHAR(20) ,
                agent_state VARCHAR(15) ,
                agent_zip VARCHAR(10) ,
                eor_employee_id BIGINT ,
                employee_number VARCHAR(50) ,
                employee_last_name VARCHAR(45) ,
                employee_first_name VARCHAR(45) ,
                employee_middle_initial VARCHAR(2) ,
                employee_name VARCHAR(500) ,
                employee_address1 VARCHAR(50) ,
                employee_address2 VARCHAR(50) ,
                employee_city VARCHAR(50) ,
                employee_state VARCHAR(10) ,
                employee_zip VARCHAR(50) ,
                social_security VARCHAR(50) ,
                employee_type VARCHAR(5) ,
                employee_fed_id VARCHAR(11) ,
                employee_corp_name VARCHAR(45) ,
                employee_corp_address1 VARCHAR(45) ,
                employee_corp_address2 VARCHAR(45) ,
                employee_corp_city VARCHAR(45) ,
                employee_corp_state VARCHAR(15) ,
                employee_corp_zip VARCHAR(10) ,
                home_division VARCHAR(10) ,
                home_department VARCHAR(10) ,
                pay_period_start DATE ,
                pay_period_end DATE ,
                check_pay_period_override VARCHAR(25) ,
                bank_id BIGINT ,
                bank_name VARCHAR(35) ,
                bank_city VARCHAR(20) ,
                bank_state VARCHAR(15) ,
                bank_route VARCHAR(9) ,
                bank_fraction VARCHAR(50) ,
                bank_account VARCHAR(20) ,
                payment_type VARCHAR(1) ,
                check_date DATE ,
                check_number VARCHAR(50) ,
                check_amount DECIMAL(18, 2) ,
                check_amount_words VARCHAR(1000) ,
                dd_bank_name VARCHAR(45) ,
                direct_deposit_amount DECIMAL(18, 2) ,
                check_stub_notes VARCHAR(1000) ,
                print_check_date VARCHAR(50) ,
                print_check_amount VARCHAR(100) ,
                current_federal_taxable_wages DECIMAL(18, 2) ,
                current_taxable DECIMAL(18, 2) ,
                current_nontaxable DECIMAL(18, 2) ,
                current_earnings DECIMAL(18, 2) ,
                current_deductions DECIMAL(18, 2) ,
                net_pay DECIMAL(18, 2) ,
                ytd_taxable DECIMAL(18, 2) ,
                ytd_nontaxable DECIMAL(18, 2) ,
                ytd_earnings DECIMAL(18, 2) ,
                ytd_deductions DECIMAL(18, 2) ,
                ytd_net_pay DECIMAL(18, 2) ,
                customer_name VARCHAR(100) ,
                job_number VARCHAR(50) ,
                batch_number BIGINT ,
                job_type VARCHAR(50) ,
                job_name VARCHAR(50) ,
                job_client VARCHAR(150) ,
                client_job_number VARCHAR(50) ,
                marital_status_fed VARCHAR(50) ,
                marital_status_state VARCHAR(50) ,
                rec_studio VARCHAR(50) ,
                work_state VARCHAR(500) ,
                residence_state VARCHAR(50) ,
                fed_allowance VARCHAR(20) ,
                fed_additional_wh DECIMAL(9, 2) ,
                state_allowance VARCHAR(20) ,
                state_additional_wh DECIMAL(9, 2) ,
                pay_frequency VARCHAR(50) ,
                recording_city VARCHAR(50) ,
                payment_memo_line VARCHAR(255) ,
                office_memo_line VARCHAR(255) ,
                production_company_memo VARCHAR(255) ,
                div_dept_memo VARCHAR(50) ,
                void_watermark_text VARCHAR(100) ,
                earnings_total_units DECIMAL(18, 2) ,
                earnings_total_pen_units DECIMAL(18, 2) ,
                earnings_total_amount DECIMAL(18, 2) ,
                deduction_rows SMALLINT ,
                earnings_rows SMALLINT ,
                contributions_rows SMALLINT ,
                check_pages_total SMALLINT ,
                check_page SMALLINT ,
                split_payments_flag SMALLINT ,
                direct_deposit_memo_amount DECIMAL(18, 2) ,
                direct_deposit_split VARCHAR(225) ,
                note_vacation_paid VARCHAR(10)
                    DEFAULT 'None' ,
                note_holiday_paid VARCHAR(10)
                    DEFAULT 'None' ,
                micr_line VARCHAR(255) ,
                dont_print SMALLINT ,
                is_features SMALLINT ,
                is_corp SMALLINT ,
                employee_mail_address1 VARCHAR(45) ,
                employee_mail_address2 VARCHAR(45) ,
                employee_mail_city VARCHAR(45) ,
                employee_mail_state VARCHAR(15) ,
                employee_mail_zip VARCHAR(10) ,
                is_paperless SMALLINT ,
                billing_client_name VARCHAR(100) ,
                work_site_employer_address VARCHAR(255) ,
                productioncompany VARCHAR(150) ,
                controlling_employer_address VARCHAR(255) ,
                is_lastpage BIT
            );

        CREATE INDEX Idx_tworking_pay_sheet_id
            ON #tworking ( pay_sheet_id );

        CREATE INDEX Idx_tworking_ps_payment_id
            ON #tworking ( ps_payment_id );

        CREATE TABLE #tmp_client_id
            (
                client_id INT
            );

        SET @Sql = 'INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

        EXEC sp_executesql @Sql;

        /*We need this here because when running report, crystal does a database verify
with all NULL parameters and it takes a long time if this code isn't here*/
        IF @P_Eor_Id IS NULL
            BEGIN
                SELECT invoice_group_id ,
                       finalized_date ,
                       pay_sheet_id ,
                       ps_payment_id ,
                       void_status ,
                       separate_expense_check_flag ,
                       employer_name ,
                       employer_fed_id ,
                       employer_address1 ,
                       employer_address2 ,
                       employer_city ,
                       employer_state ,
                       employer_zip ,
                       office_phone ,
                       department ,
                       is_pay_to_agent ,
                       idagent ,
                       agent_name ,
                       agent_address1 ,
                       agent_address2 ,
                       agent_city ,
                       agent_state ,
                       agent_zip ,
                       eor_employee_id ,
                       employee_number ,
                       employee_name ,
                       employee_address1 ,
                       employee_address2 ,
                       employee_city ,
                       employee_state ,
                       employee_zip ,
                       social_security ,
                       employee_type ,
                       employee_fed_id ,
                       employee_corp_name ,
                       employee_corp_address1 ,
                       employee_corp_address2 ,
                       employee_corp_city ,
                       employee_corp_state ,
                       employee_corp_zip ,
                       home_division ,
                       home_department ,
                       pay_period_start ,
                       pay_period_end ,
                       check_pay_period_override ,
                       bank_id ,
                       bank_name ,
                       bank_city ,
                       bank_state ,
                       bank_route ,
                       bank_fraction ,
                       bank_account ,
                       payment_type ,
                       check_date ,
                       check_number ,
                       check_amount ,
                       check_amount_words ,
                       direct_deposit_amount ,
                       check_stub_notes ,
                       print_check_date ,
                       print_check_amount ,
                       current_federal_taxable_wages ,
                       current_taxable ,
                       current_nontaxable ,
                       current_earnings ,
                       current_deductions ,
                       net_pay ,
                       ytd_taxable ,
                       ytd_nontaxable ,
                       ytd_earnings ,
                       ytd_deductions ,
                       ytd_net_pay ,
                       customer_name ,
                       job_number ,
                       batch_number ,
                       job_type ,
                       job_name ,
                       job_client ,
                       client_job_number ,
                       marital_status_fed ,
                       marital_status_state ,
                       rec_studio ,
                       work_state ,
                       residence_state ,
                       fed_allowance ,
                       fed_additional_wh ,
                       state_allowance ,
                       state_additional_wh ,
                       pay_frequency ,
                       recording_city ,
                       payment_memo_line ,
                       office_memo_line ,
                       production_company_memo ,
                       div_dept_memo ,
                       void_watermark_text ,
                       earnings_total_units ,
                       earnings_total_pen_units ,
                       earnings_total_amount ,
                       deduction_rows ,
                       earnings_rows ,
                       check_pages_total ,
                       check_page ,
                       split_payments_flag ,
                       direct_deposit_memo_amount ,
                       note_vacation_paid ,
                       note_holiday_paid ,
                       micr_line ,
                       is_features ,
                       is_corp ,
                       employee_mail_address1 ,
                       employee_mail_address2 ,
                       employee_mail_city ,
                       employee_mail_state ,
                       employee_mail_zip ,
                       billing_client_name ,
                       work_site_employer_address ,
                       productioncompany
                FROM   #tworking;

                RETURN;
            END;

        CREATE TABLE #tmp_deduction_working
            (
                pay_sheet_id BIGINT ,
                ps_payment_id BIGINT ,
                deduction_description VARCHAR(100) ,
                current_deduction_amount DECIMAL(18, 2) ,
                ytd_deduction_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#tmp_deduction_working_pay_sheet_id
            ON #tmp_deduction_working ( pay_sheet_id );

        CREATE INDEX Ix_#tmp_deduction_working_ps_payment_id
            ON #tmp_deduction_working ( ps_payment_id );

        CREATE TABLE #tmp_earnings_working
            (
                pay_sheet_id BIGINT ,
                ps_payment_id BIGINT ,
                void_status VARCHAR(1) ,
                work_start_date DATE ,
                work_end_date DATE ,
                union_number VARCHAR(50) ,
                work_state VARCHAR(20) ,
                earnings_description VARCHAR(100) ,
                units DECIMAL(18, 2) ,
                pen_units DECIMAL(18, 2) ,
                rate DECIMAL(18, 2) ,
                earnings_amount DECIMAL(18, 2) ,
                is_vacation SMALLINT ,
                is_holiday SMALLINT ,
                is_features SMALLINT
            );

        CREATE INDEX Ix_#tmp_earnings_working_pay_sheet_id
            ON #tmp_earnings_working ( pay_sheet_id );

        CREATE INDEX Ix_#tmp_earnings_working_ps_payment_id
            ON #tmp_earnings_working ( ps_payment_id );

        CREATE TABLE #tmp_fringe_working
            (
                tc_fringe_id BIGINT ,
                pay_sheet_id BIGINT ,
                ps_payment_id BIGINT ,
                void_status VARCHAR(1) ,
                is_holiday SMALLINT ,
                holiday_accrual_amount DECIMAL(18, 2) ,
                fringe_Sub_Type VARCHAR(100) ,
                is_Bill_To_Client BIT ,
                is_display_employer_contributions BIT
            );

        CREATE INDEX Ix_#tmp_fringe_working_pay_sheet_id
            ON #tmp_fringe_working ( pay_sheet_id );

        CREATE INDEX Ix_#tmp_fringe_working_ps_payment_id
            ON #tmp_fringe_working ( ps_payment_id );

        CREATE TABLE #tmp_filter_pr_invoice_group
            (
                invoice_group_id BIGINT
            );

        CREATE INDEX Ix_#tmp_filter_pr_invoice_group_invoice_group_id
            ON #tmp_filter_pr_invoice_group ( invoice_group_id );

        CREATE TABLE #tmp_separate_exp_chk_flag
            (
                pay_sheet_id BIGINT ,
                ps_payment_id BIGINT ,
                separate_expense_check_flag INT
            );

        CREATE INDEX Ix_#tmp_separate_exp_chk_flag_pay_sheet_id
            ON #tmp_separate_exp_chk_flag ( pay_sheet_id );

        CREATE INDEX Ix_#tmp_separate_exp_chk_flag_ps_payment_id
            ON #tmp_separate_exp_chk_flag ( ps_payment_id );

        CREATE TABLE #tmp_cur_fed_taxable
            (
                pay_sheet_id BIGINT ,
                is_void_check SMALLINT ,
                current_federal_taxable_wages DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#tmp_cur_fed_taxable_pay_sheet_id
            ON #tmp_cur_fed_taxable ( pay_sheet_id );

        CREATE TABLE #temp_filter_eor_employee
            (
                eor_employee_id BIGINT
            );

        CREATE INDEX Ix_#temp_filter_eor_employee_eor_employee_id
            ON #temp_filter_eor_employee ( eor_employee_id );

        IF @P_Is_Check_Stub = 1
            BEGIN
                INSERT INTO #tmp_filter_pr_invoice_group ( invoice_group_id )
                            SELECT DISTINCT ps.Invoice_Group_Id
                            FROM   CapsPay.Ps_Payment pp
                                   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id
                                                                         AND ps.Is_Deleted = 0
                            WHERE  @P_Check_Number_To = pp.Check_Number
                                   AND pp.Is_Deleted = 0;
            END;
        ELSE
            BEGIN
                INSERT INTO #tmp_filter_pr_invoice_group ( invoice_group_id )
                            SELECT DISTINCT ig.Invoice_Group_Id
                            FROM   CapsPay.Pr_Invoice_Group ig
                                   INNER JOIN CapsPay.Cl_Client cl ON ig.Client_Id = cl.Client_Id
                                   INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id
                                                                        AND inv.Is_Deleted = 0
                                                                        AND ig.Is_Deleted = 0
                                   INNER JOIN CapsPay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id
                                                                     AND pb.Is_Deleted = 0
                                   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON inv.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                         AND ps.Is_Deleted = 0
                                   INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps.Eor_Employee_Id
                                   INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                                                      AND emp_m.Is_Deleted = 0
                                   INNER JOIN CapsPay.Ps_Payment pp ON pp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                       AND pp.Is_Deleted = 0
                            WHERE  (   ISNULL(@P_Eor_Id, '') = ''
                                       OR @P_Eor_Id = ig.Eor_Id
                                   )
                                   AND (   @P_Client_Id IS NULL
                                           OR ( cl.Client_Id IN (   SELECT *
                                                                    FROM   #tmp_client_id
                                                                )
                                              )
                                       )
                                   AND (   @P_Invoice_Group_Id_From IS NULL
                                           OR ig.Invoice_Group_Id
                                   BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To
                                       )
                                   AND (   ISNULL(@P_Batch_Id_From, '') = ''
                                           OR @P_Batch_Id_From <= pb.Batch_Id
                                       )
                                   AND (   ISNULL(@P_Batch_Id_To, '') = ''
                                           OR @P_Batch_Id_To >= pb.Batch_Id
                                       )
                                   AND (   ISNULL(@P_Ssn_From, '') = ''
                                           OR @P_Ssn_From <= emp_m.SSN
                                       )
                                   AND (   ISNULL(@P_Ssn_To, '') = ''
                                           OR @P_Ssn_To >= emp_m.SSN
                                       )
                                   AND (   ISNULL(@P_Check_Number_From, '') = ''
                                           OR @P_Check_Number_From <= pp.Check_Number
                                       )
                                   AND (   ISNULL(@P_Check_Number_To, '') = ''
                                           OR @P_Check_Number_To >= pp.Check_Number
                                       )
                                   AND (   ISNULL(@P_Check_Date_From, '') = ''
                                           OR @P_Check_Date_From <= ps.Pay_Date
                                       )
                                   AND (   ISNULL(@P_Check_Date_To, '') = ''
                                           OR @P_Check_Date_To >= ps.Pay_Date
                                       )
                                   AND (   ISNULL(@P_Is_Sent_To_Gl_Only, '') != 'true'
                                           OR ig.Is_Sent_To_Accounting = 1
                                       );
            END;

        CREATE TABLE #tmp_filter_ps_pay_sheet_master
            (
                pay_sheet_id BIGINT
            );

        CREATE INDEX Ix_#tmp_filter_ps_pay_sheet_master_pay_sheet_id
            ON #tmp_filter_ps_pay_sheet_master ( pay_sheet_id );

        INSERT #tmp_filter_ps_pay_sheet_master
               SELECT Pay_Sheet_Id
               FROM   CapsPay.Ps_Pay_Sheet ps
                      INNER JOIN #tmp_filter_pr_invoice_group filt ON ps.Invoice_Group_Id = filt.invoice_group_id
                                                                      AND ps.Is_Deleted = 0;

        -- We need to add Pay_Sheet_Reprint_Id fields to the pay_sheet_id filter
        WHILE ( @V_Is_Pay_Sheet_Reprint_Id > 0 )
            BEGIN
                SET NOCOUNT OFF;

                INSERT INTO #tmp_filter_ps_pay_sheet_master
                            SELECT ps.Pay_Sheet_Reprint_Id
                            FROM   CapsPay.Ps_Pay_Sheet ps
                                   INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = ps.Pay_Sheet_Id
                                                                                         AND ps.Is_Deleted = 0
                                   LEFT OUTER JOIN #tmp_filter_ps_pay_sheet_master filt_ps_reprint ON filt_ps_reprint.pay_sheet_id = ps.Pay_Sheet_Reprint_Id
                            WHERE  ps.Pay_Sheet_Reprint_Id IS NOT NULL
                                   AND filt_ps_reprint.pay_sheet_id IS NULL;

                SET @V_Is_Pay_Sheet_Reprint_Id = @@ROWCOUNT;
            END;

        SET NOCOUNT ON;

        INSERT #temp_filter_eor_employee
               SELECT   DISTINCT ps.Eor_Employee_Id
               FROM     CapsPay.Ps_Pay_Sheet ps
                        INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON ps.Pay_Sheet_Id = filt_ps.pay_sheet_id
               ORDER BY ps.Eor_Employee_Id;

        INSERT INTO #tmp_separate_exp_chk_flag (   pay_sheet_id ,
                                                   ps_payment_id ,
                                                   separate_expense_check_flag
                                               )
                    SELECT ps.Pay_Sheet_Id ,
                           pp.Ps_Payment_Id ,
                           ( CASE WHEN EXISTS (   SELECT 1
                                                  FROM   CapsPay.Ps_Payment ipp
                                                  WHERE  ipp.Is_Deleted = 0
                                                         AND ipp.Is_Sep_Expense = 1
                                                         AND ipp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                         AND ipp.Ps_Payment_Id = pp.Ps_Payment_Id
                                              ) THEN 1
                                  WHEN EXISTS (   SELECT 1
                                                  FROM   CapsPay.Ps_Payment ipp
                                                  WHERE  ipp.Is_Deleted = 0
                                                         AND ipp.Is_Sep_Expense = 1
                                                         AND ipp.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                         AND ipp.Ps_Payment_Id <> pp.Ps_Payment_Id
                                              ) THEN 0
                                  ELSE NULL
                             END
                           ) AS separate_expense_check_flag
                    FROM   #tmp_filter_pr_invoice_group filt_ig
                           INNER JOIN CapsPay.Ps_Pay_Sheet ps ON filt_ig.invoice_group_id = ps.Invoice_Group_Id
                                                                 AND ps.Is_Deleted = 0
                           INNER JOIN CapsPay.Ps_Payment pp ON ps.Pay_Sheet_Id = pp.Pay_Sheet_Id
                                                               AND pp.Is_Deleted = 0;

        INSERT INTO #tmp_cur_fed_taxable (   pay_sheet_id ,
                                             is_void_check ,
                                             current_federal_taxable_wages
                                         )
                    SELECT   tch.Pay_Sheet_Id ,
                             ISNULL(tcha.Is_Void_Check, 0) AS is_void_check ,
                             SUM(tax.Taxable_Amount) AS taxable
                    FROM     #tmp_filter_ps_pay_sheet_master filt_ps
                             INNER JOIN CapsPay.Tc_Timecard_Header tch ON filt_ps.pay_sheet_id = tch.Pay_Sheet_Id
                                                                          AND tch.Is_Deleted = 0
                             LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                           AND tcha.Is_Deleted = 0
                             INNER JOIN CapsPay.Ps_Eor_Tax tax ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                                                  AND tax.Is_Deleted = 0
                             INNER JOIN CapsPay.Pr_Tax_Type tax_type ON tax_type.Tax_Type_Id = tax.Tax_Type_Id
                                                                        AND tax_type.Is_Deleted = 0
                                                                        AND tax.Is_Deleted = 0
                                                                        AND tax_type.Tax_Type = '00-000-0000-FIT-000'
                    GROUP BY tch.Pay_Sheet_Id ,
                             ISNULL(tcha.Is_Void_Check, 0);

        --	current transactions
        CREATE TABLE #min_batch
            (
                pay_sheet_id BIGINT ,
                batch_id BIGINT ,
                proj_name VARCHAR(50) ,
                overide_job_name VARCHAR(150) ,
                is_features SMALLINT
            );

        CREATE INDEX Ix_#min_batch_batch_id
            ON #min_batch ( batch_id );

        CREATE INDEX Ix_#min_batch_pay_sheet_id
            ON #min_batch ( pay_sheet_id );

        CREATE TABLE #cur_grs
            (
                pay_sheet_id BIGINT ,
                is_void_check SMALLINT ,
                min_work_start_date DATE ,
                max_work_end_date DATE ,
                work_states VARCHAR(2000) ,
                gross_amount DECIMAL(18, 2) ,
                taxable_gross_amount DECIMAL(18, 2) ,
                nontaxable_gross_amount DECIMAL(18, 2)
            );

        CREATE INDEX Idx_cur_grs_pay_sheet_id
            ON #cur_grs ( pay_sheet_id );

        CREATE TABLE #cur_grs_exp_ck
            (
                pay_sheet_id BIGINT ,
                is_void_check SMALLINT ,
                min_work_start_date DATE ,
                max_work_end_date DATE ,
                work_states VARCHAR(2000) ,
                gross_amount DECIMAL(18, 2) ,
                taxable_gross_amount DECIMAL(18, 2) ,
                nontaxable_gross_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#cur_grs_exp_ck_pay_sheet_id
            ON #cur_grs_exp_ck ( pay_sheet_id );

        CREATE TABLE #cur_grs_not_exp_ck
            (
                pay_sheet_id BIGINT ,
                is_void_check SMALLINT ,
                min_work_start_date DATE ,
                max_work_end_date DATE ,
                work_states VARCHAR(2000) ,
                gross_amount DECIMAL(18, 2) ,
                taxable_gross_amount DECIMAL(18, 2) ,
                nontaxable_gross_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#cur_grs_not_exp_ck_pay_sheet_id
            ON #cur_grs_not_exp_ck ( pay_sheet_id );

        CREATE TABLE #cur_tax
            (
                pay_sheet_id BIGINT ,
                is_void_check SMALLINT ,
                tax_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#cur_tax_pay_sheet_id
            ON #cur_tax ( pay_sheet_id );

        CREATE TABLE #cur_ded
            (
                pay_sheet_id BIGINT ,
                is_void_check SMALLINT ,
                deduction_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#cur_ded_pay_sheet_id
            ON #cur_ded ( pay_sheet_id );

        CREATE TABLE #cur_garn
            (
                pay_sheet_id BIGINT ,
                is_void_check SMALLINT ,
                garnishment_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#cur_garn_pay_sheet_id
            ON #cur_garn ( pay_sheet_id );

        --	if multiple batches/projects, pick one
        INSERT #min_batch
               SELECT Pay_Sheet_Id ,
                      COALESCE(batch_id, batch_id_min) AS batch_id ,
                      COALESCE(Proj_Name, Proj_Name_min) AS Proj_Name ,
                      --	job move?
                      CASE WHEN COALESCE(Proj_Name, Proj_Name_min) != Proj_Name_orig THEN
                               CONCAT(
                                         '** Job move from ' ,
                                         Proj_Name_orig ,
                                         ' batch (' ,
                                         batch_id_orig ,
                                         ') to ' ,
                                         Proj_Name
                                     )
                           ELSE NULL
                      END AS overide_job_name ,
                      is_features
               FROM   (   SELECT   tch.Pay_Sheet_Id ,
                                   MIN(proj.Proj_Name) AS Proj_Name_min ,
                                   MIN(   CASE WHEN ISNULL(
                                                              tcha.Is_Negative_Adjustment ,
                                                              0
                                                          ) = 0 THEN
                                                   proj.Proj_Name
                                               ELSE NULL
                                          END
                                      ) AS Proj_Name ,
                                   MAX(proj_orig.Proj_Name) AS Proj_Name_orig ,
                                   MIN(pb.Batch_Id) AS batch_id_min ,
                                   MIN(   CASE WHEN ISNULL(
                                                              tcha.Is_Negative_Adjustment ,
                                                              0
                                                          ) = 0 THEN pb.Batch_Id
                                               ELSE NULL
                                          END
                                      ) AS batch_id ,
                                   MIN(batch_orig.Batch_Id) AS batch_id_orig ,
                                   CASE WHEN UPPER(RTRIM(LTRIM(MAX(cl.Check_Stub_Detail)))) = 'FEATURE' THEN
                                            1
                                        ELSE 0
                                   END AS is_features
                          FROM     #tmp_filter_ps_pay_sheet_master filt_ps
                                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = filt_ps.pay_sheet_id
                                   LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                                 AND tcha.Is_Deleted = 0
                                   INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
                                                                     AND pb.Is_Deleted = 0
                                   INNER JOIN CapsPay.Cl_Project proj ON pb.Project_Id = proj.Project_Id
                                                                         AND proj.Is_Deleted = 0
                                   INNER JOIN CapsPay.Cl_Client cl ON proj.Client_Id = cl.Client_Id
                                                                      AND cl.Is_Deleted = 0
                                   LEFT JOIN CapsPay.Su_Tracking_Key_Set tk_set ON cl.Tracking_Key_Set_Id = tk_set.Tracking_Key_Set_Id
                                                                                   AND tk_set.Is_Deleted = 0
                                   LEFT OUTER JOIN CapsPay.Tc_Timecard_Header tch_orig ON tch_orig.Timecard_Header_Id = tch.Timecard_Header_Adjusted_From_Id
                                                                                          AND tch_orig.Is_Deleted = 0
                                   LEFT JOIN CapsPay.Pa_Batch batch_orig ON tch_orig.Batch_Id = batch_orig.Batch_Id
                                                                            AND batch_orig.Is_Deleted = 0
                                   LEFT JOIN CapsPay.Cl_Project proj_orig ON batch_orig.Project_Id = proj_orig.Project_Id
                                                                             AND proj_orig.Is_Deleted = 0
                          GROUP BY tch.Pay_Sheet_Id
                      ) adj_proj;

        IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
            DROP TABLE #tmp_gross_lines;

        SELECT gl.*
        INTO   #tmp_gross_lines
        FROM   (
                   --Gross
                   SELECT tch.Timecard_Header_Id ,
                          tch.Pay_Sheet_Id ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          COALESCE(tcg.Pay_Rate, tcd.Pay_Rate, tch.Pay_Rate) AS pay_rate ,
                          ISNULL(tcg.Work_Start_Date, tcd.G_Date) AS Work_Start_Date ,
                          ISNULL(tcg.Work_End_Date, tcd.G_Date) AS Work_End_Date ,
                          tcg.Work_State ,
                          tcg.G_Hours AS pay_units ,
                          tcg.G_Gross AS pay_amount ,
                          tcg.G_Pension_Hours AS pension_hours ,
                          tcg.Pay_Type_Id ,
                          tcg.Is_Expense ,
                          tcg.Is_Taxable
                   FROM   #tmp_filter_ps_pay_sheet_master filt_ps
                          INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = filt_ps.pay_sheet_id
                                                                AND ps.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                       AND tch.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                    AND tcd.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Day_Id = tcd.Timecard_Day_Id
                                                                      AND tcg.Is_Deleted = 0
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = ISNULL(
                                                                                                                              tcg.Schedule_Occupation_Id ,
                                                                                                                              tcd.Schedule_Occupation_Id
                                                                                                                          )
                                                                                 AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = COALESCE(tcg.Project_Location_Id, tcd.Project_Location_Id)
                          INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = COALESCE(proj_loc.Location_Id, tcd.Location_Id)
                                                                AND loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ON un.Union_Local_Id = ISNULL(
                                                                                                tcg.Union_Local_Id ,
                                                                                                tch.Union_Local_Id
                                                                                            )
                                                                  AND un.Is_Deleted = 0
                   --Hour card expenses with timecard day is null
                   UNION ALL
                   SELECT tch.Timecard_Header_Id ,
                          tch.Pay_Sheet_Id ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          COALESCE(tcg.Pay_Rate, tch.Pay_Rate) AS pay_rate ,
                          tcg.Work_Start_Date AS Work_Start_Date ,
                          tcg.Work_End_Date AS Work_End_Date ,
                          tcg.Work_State ,
                          tcg.G_Hours AS pay_units ,
                          tcg.G_Gross AS pay_amount ,
                          tcg.G_Pension_Hours AS pension_hours ,
                          tcg.Pay_Type_Id ,
                          tcg.Is_Expense ,
                          tcg.Is_Taxable
                   FROM   #tmp_filter_ps_pay_sheet_master filt_ps
                          INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = filt_ps.pay_sheet_id
                                                                AND ps.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                       AND tch.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                      AND tcg.Is_Deleted = 0
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = tcg.Schedule_Occupation_Id
                                                                                 AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tcg.Project_Location_Id
                          INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = proj_loc.Location_Id
                                                                AND loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ON un.Union_Local_Id = ISNULL(
                                                                                                tcg.Union_Local_Id ,
                                                                                                tch.Union_Local_Id
                                                                                            )
                                                                  AND un.Is_Deleted = 0
                   WHERE  tcg.Timecard_Day_Id IS NULL
                   --Expenses
                   UNION ALL
                   SELECT tch.Timecard_Header_Id ,
                          tch.Pay_Sheet_Id ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          tce.Expense_Rate AS pay_rate ,
                          tce.Expense_Date AS Work_Start_Date ,
                          tce.Expense_Date AS Work_End_Date ,
                          loc.Loc_State AS work_state ,
                          tce.Expense_Quantity AS pay_units ,
                          tce.Expense_Amount AS pay_amount ,
                          IIF(tce.Is_Fringeable = 1 ,
                              IIF(tce.Expense_Quantity = 0 ,
                                  1.0 ,
                                  tce.Expense_Quantity),
                              0) AS pension_hours ,
                          tce.Pay_Type_Id ,
                          tce.Is_Expense AS is_expense ,
                          tce.Is_Taxable
                   FROM   #tmp_filter_ps_pay_sheet_master filt_ps
                          INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = filt_ps.pay_sheet_id
                                                                AND ps.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                       AND tch.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Expense tce ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                                               AND tce.Is_Deleted = 0
                          INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                 AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = ISNULL(
                                                                                                                      tce.Project_Location_Id ,
                                                                                                                      tch.Project_Location_Id
                                                                                                                  )
                          INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = COALESCE(tce.Location_Id, proj_loc.Location_Id, tch.Location_Id)
                                                                AND loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ON un.Union_Local_Id = tch.Union_Local_Id
                                                                  AND un.Is_Deleted = 0
                   WHERE  tch.Is_Deleted = 0
                          AND ISNULL(tch.Timecard_Type_Id, 0) != 5
                   --Other Pay
                   UNION ALL
                   SELECT tch.Timecard_Header_Id ,
                          tch.Pay_Sheet_Id ,
                          un.Union_Id ,
                          sched_occ.[Description] AS occ_desc ,
                          tco.Other_Pay_Rate AS pay_rate ,
                          tco.Other_Pay_Date AS Work_Start_Date ,
                          tco.Other_Pay_Date AS Work_End_Date ,
                          loc.Loc_State AS work_state ,
                          tco.Other_Pay_Quantity AS pay_units ,
                          tco.Other_Pay_Total_Gross AS pay_amount ,
                          IIF(tco.Is_Fringeable = 1 ,
                              IIF(tco.Other_Pay_Quantity = 0 ,
                                  1.0 ,
                                  tco.Other_Pay_Quantity),
                              0) AS pension_hours ,
                          tco.Pay_Type_Id ,
                          Is_Expense AS is_expense ,
                          Is_Taxable AS is_taxable
                   FROM   #tmp_filter_pr_invoice_group filt_ig
                          INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = filt_ig.invoice_group_id
                                                                AND ps.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                       AND tch.Is_Deleted = 0
                          INNER JOIN CapsPay.Tc_Other_Pay tco ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                 AND tco.Is_Deleted = 0
                          INNER JOIN CapsPay.Em_Occupation occ ON occ.Occupation_Id = tch.Occupation_Id
                          INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id
                                                                                 AND sched_occ.Is_Deleted = 0
                          INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.Project_Location_Id = tch.Project_Location_Id
                          INNER JOIN CapsPay.Su_Location loc ON loc.Location_Id = proj_loc.Location_Id
                                                                AND loc.Is_Deleted = 0
                          INNER JOIN CapsPay.Ax_Union_Local un ON un.Union_Local_Id = tch.Union_Local_Id
                                                                  AND un.Is_Deleted = 0
                   WHERE  tch.Is_Deleted = 0
                          AND ISNULL(tch.Timecard_Type_Id, 0) != 5
               ) AS gl;

        CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
            ON #tmp_gross_lines ( Pay_Sheet_Id );

        IF OBJECT_ID('tempdb..#pay_sheet_work_states') IS NOT NULL
            DROP TABLE #pay_sheet_work_states;

        SELECT DISTINCT tcg.Pay_Sheet_Id ,
               STUFF((   SELECT   DISTINCT CONCAT(',', itcg.Work_State)
                         FROM     #tmp_gross_lines itcg
                         WHERE    itcg.Pay_Sheet_Id = tcg.Pay_Sheet_Id
                         ORDER BY CONCAT(',', itcg.Work_State)
                         FOR XML PATH('')
                     ) ,
                     1 ,
                     1 ,
                     ''
                    ) AS work_states
        INTO   #pay_sheet_work_states
        FROM   #tmp_gross_lines tcg;

        CREATE INDEX Ix_pay_sheet_work_states
            ON #pay_sheet_work_states ( Pay_Sheet_Id );

        --	gross
        INSERT #cur_grs
               SELECT   tcg.Pay_Sheet_Id ,
                        ISNULL(tcha.Is_Void_Check, 0) AS is_void_check ,
                        MIN(tcg.Work_Start_Date) AS min_work_start_date ,
                        MAX(tcg.Work_End_Date) AS max_work_end_date ,
                        ps_work_st.work_states ,
                        SUM(tcg.pay_amount) AS gross_amount ,
                        SUM(   CASE WHEN pt.Is_Taxable = 1 THEN tcg.pay_amount
                                    ELSE 0
                               END
                           ) AS taxable_gross_amount ,
                        SUM(   CASE WHEN pt.Is_Taxable = 0 THEN tcg.pay_amount
                                    ELSE 0
                               END
                           ) AS nontaxable_gross_amount
               FROM     #tmp_gross_lines tcg
                        INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = tcg.Pay_Sheet_Id
                        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcg.Timecard_Header_Id
                        INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                             AND pt.Is_Deleted = 0
                        LEFT OUTER JOIN #pay_sheet_work_states ps_work_st ON ps_work_st.Pay_Sheet_Id = filt_ps.pay_sheet_id
               GROUP BY tcg.Pay_Sheet_Id ,
                        ISNULL(tcha.Is_Void_Check, 0) ,
                        ps_work_st.work_states;

        --	gross exp chk
        INSERT #cur_grs_exp_ck
               SELECT   tcg.Pay_Sheet_Id ,
                        ISNULL(tcha.Is_Void_Check, 0) AS is_void_check ,
                        MIN(tcg.Work_Start_Date) AS min_work_start_date ,
                        MAX(tcg.Work_End_Date) AS max_work_end_date ,
                        ps_work_st.work_states ,
                        SUM(tcg.pay_amount) AS gross_amount ,
                        SUM(   CASE WHEN pt.Is_Taxable = 1 THEN tcg.pay_amount
                                    ELSE 0
                               END
                           ) AS taxable_gross_amount ,
                        SUM(   CASE WHEN pt.Is_Taxable = 0 THEN tcg.pay_amount
                                    ELSE 0
                               END
                           ) AS nontaxable_gross_amount
               FROM     #tmp_gross_lines tcg
                        INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = tcg.Pay_Sheet_Id
                        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tcg.Timecard_Header_Id
                        INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                             AND pt.Is_Deleted = 0
                        LEFT OUTER JOIN #pay_sheet_work_states ps_work_st ON ps_work_st.Pay_Sheet_Id = filt_ps.pay_sheet_id
               WHERE    tcg.Is_Expense = 1
                        AND tcg.Is_Taxable = 0
               GROUP BY tcg.Pay_Sheet_Id ,
                        ISNULL(tcha.Is_Void_Check, 0) ,
                        ps_work_st.work_states;

        --	gross not exp chk
        INSERT #cur_grs_not_exp_ck
               SELECT   tcg.Pay_Sheet_Id ,
                        ISNULL(tcha.Is_Void_Check, 0) AS is_void_check ,
                        MIN(tcg.Work_Start_Date) AS min_work_start_date ,
                        MAX(tcg.Work_End_Date) AS max_work_end_date ,
                        ps_work_st.work_states AS work_states ,
                        SUM(tcg.pay_amount) AS gross_amount ,
                        SUM(   CASE WHEN pt.Is_Taxable = 1 THEN tcg.pay_amount
                                    ELSE 0
                               END
                           ) AS taxable_gross_amount ,
                        SUM(   CASE WHEN pt.Is_Taxable = 0 THEN tcg.pay_amount
                                    ELSE 0
                               END
                           ) AS nontaxable_gross_amount
               FROM     #tmp_gross_lines tcg
                        INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = tcg.Pay_Sheet_Id
                        INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                     AND tch.Is_Deleted = 0
                        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                      AND tcha.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                                                             AND pt.Is_Deleted = 0
                        LEFT OUTER JOIN #pay_sheet_work_states ps_work_st ON ps_work_st.Pay_Sheet_Id = filt_ps.pay_sheet_id
               WHERE    NOT (   tcg.Is_Expense = 1
                                AND tcg.Is_Taxable = 0
                            )
               GROUP BY tcg.Pay_Sheet_Id ,
                        ISNULL(tcha.Is_Void_Check, 0) ,
                        ps_work_st.work_states;

        --	tax
        INSERT #cur_tax
               SELECT   filt_ps.pay_sheet_id ,
                        ISNULL(tcha.Is_Void_Check, 0) AS is_void_check ,
                        SUM(tax.Amount) AS tax_amount
               FROM     #tmp_filter_ps_pay_sheet_master filt_ps
                        INNER JOIN CapsPay.Tc_Timecard_Header tch ON filt_ps.pay_sheet_id = tch.Pay_Sheet_Id
                                                                     AND tch.Is_Deleted = 0
                        INNER JOIN CapsPay.Ps_Eor_Tax tax ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                                             AND tax.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Tax_Type pt ON tax.Tax_Type_Id = pt.Tax_Type_Id
                                                             AND tax.Is_Employee_Tax = 1
                                                             AND pt.Is_Deleted = 0
                        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tax.Timecard_Header_Id
                                                                                      AND tcha.Is_Deleted = 0
               GROUP BY filt_ps.pay_sheet_id ,
                        ISNULL(tcha.Is_Void_Check, 0);

        --	ded
        INSERT #cur_ded
               SELECT   tch.Pay_Sheet_Id ,
                        ISNULL(tcha.Is_Void_Check, 0) AS is_void_check ,
                        SUM(tc_ded.Amount) AS deduction_amount
               FROM     CapsPay.Ps_Pay_Sheet ps
                        INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = ps.Pay_Sheet_Id
                        INNER JOIN CapsPay.Tc_Timecard_Header tch ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                     AND tch.Is_Deleted = 0
                        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                      AND tcha.Is_Deleted = 0
                        INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
                                                                           AND tc_ded.Is_Deleted = 0
                                                                           AND tc_ded.Is_Not_Taken = 0
                        INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON ded_type.Deduction_Type_Id = tc_ded.Deduction_Type_Id
                                                                         AND ded_type.Is_Deleted = 0
               GROUP BY tch.Pay_Sheet_Id ,
                        ISNULL(tcha.Is_Void_Check, 0);

        --	garn/mtf
        INSERT #cur_garn
               SELECT   ded.Pay_Sheet_Id ,
                        IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL ,
                            1 ,
                            0) AS is_void_check ,
                        SUM(ded.Amount) AS garnishment_amount
               FROM     CapsPay.Ps_Deduction ded
                        INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = ded.Pay_Sheet_Id
               WHERE    ded.Is_Deleted = 0
               GROUP BY ded.Pay_Sheet_Id ,
                        IIF(ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL ,
                            1 ,
                            0); --	YTD tables
        CREATE TABLE #ytd_grs
            (
                pay_sheet_id BIGINT ,
                finalized_date DATETIME ,
                gross_amount DECIMAL(18, 2) ,
                taxable_gross_amount DECIMAL(18, 2) ,
                nontaxable_gross_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#ytd_grs_pay_sheet_id
            ON #ytd_grs ( pay_sheet_id );

        CREATE TABLE #ytd_tax
            (
                pay_sheet_id BIGINT ,
                finalized_date DATETIME ,
                tax_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#ytd_tax_pay_sheet_id
            ON #ytd_tax ( pay_sheet_id );

        CREATE TABLE #ytd_ded
            (
                pay_sheet_id BIGINT ,
                finalized_date DATETIME ,
                deduction_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#ytd_ded_pay_sheet_id
            ON #ytd_ded ( pay_sheet_id );

        CREATE TABLE #ytd_garn
            (
                pay_sheet_id BIGINT ,
                finalized_date DATETIME ,
                garnishment_amount DECIMAL(18, 2)
            );

        CREATE INDEX Ix_#ytd_garn_pay_sheet_id
            ON #ytd_garn ( pay_sheet_id );

        --	gross
        IF OBJECT_ID('tempdb..#tmp_emp_paysheet_gross') IS NOT NULL
            DROP TABLE #tmp_emp_paysheet_gross;

        SELECT ps.Pay_Sheet_Id ,
               ps.Eor_Employee_Id ,
               ps.Pay_Date ,
               ps.Pay_Year ,
               ps.Pay_Period_D ,
               ps.Invoice_Group_Id ,
               ig.Finalized_Date ,
               YEAR(ig.Finalized_Date) AS finalized_year
        INTO   #tmp_emp_paysheet_gross
        FROM   #tmp_filter_ps_pay_sheet_master filt_ps
               INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = filt_ps.pay_sheet_id
               INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        WHERE  ig.Is_Deleted = 0
               AND ps.Is_Deleted = 0;

        CREATE INDEX Ix_pay_sheet_id_tmp_emp_paysheet_gross
            ON #tmp_emp_paysheet_gross ( Pay_Sheet_Id );

        CREATE INDEX Ix_eor_employee_id_tmp_emp_paysheet_gross
            ON #tmp_emp_paysheet_gross ( Eor_Employee_Id );

        CREATE INDEX Ix_invoice_group_id_tmp_emp_paysheet_gross
            ON #tmp_emp_paysheet_gross ( Invoice_Group_Id );

        CREATE INDEX Ix_finalized_year_tmp_emp_paysheet_gross
            ON #tmp_emp_paysheet_gross ( finalized_year );

        --All ytd pay sheets of the current pay sheet employees
        SELECT   Pay_Sheet_Id ,
                 SUM(gross_amount) AS gross_amount ,
                 SUM(taxable_gross_amount) AS taxable_gross_amount ,
                 SUM(nontaxable_gross_amount) AS nontaxable_gross_amount ,
                 ISNULL(is_void_check, 0) AS is_void_check
        INTO     #tmp_gross_ytd_lines_ps
        FROM     (   SELECT tch.Pay_Sheet_Id ,
                            tcg.G_Gross AS gross_amount ,
                            CASE WHEN pt.Is_Taxable = 1 THEN tcg.G_Gross
                                 ELSE 0
                            END AS taxable_gross_amount ,
                            CASE WHEN pt.Is_Taxable = 0 THEN tcg.G_Gross
                                 ELSE 0
                            END AS nontaxable_gross_amount ,
                            tcha.Is_Void_Check AS is_void_check
                     FROM   (   SELECT DISTINCT ps.Pay_Sheet_Id
                                FROM   CapsPay.Ps_Pay_Sheet ps
                                       INNER JOIN #tmp_emp_paysheet_gross emp_ps ON emp_ps.Eor_Employee_Id = ps.Eor_Employee_Id
                                WHERE  ps.Is_Deleted = 0
                            ) ps
                            INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                         AND tch.Is_Deleted = 0
                            INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                        AND tcg.Is_Deleted = 0
                            INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tcg.Pay_Type_Id
                            LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                          AND tcha.Is_Deleted = 0
                     UNION ALL
                     SELECT tch.Pay_Sheet_Id ,
                            tce.Expense_Amount AS gross_amount ,
                            CASE WHEN pt.Is_Taxable = 1 THEN tce.Expense_Amount
                                 ELSE 0
                            END AS taxable_gross_amount ,
                            CASE WHEN pt.Is_Taxable = 0 THEN tce.Expense_Amount
                                 ELSE 0
                            END AS nontaxable_gross_amount ,
                            tcha.Is_Void_Check AS is_void_check
                     FROM   (   SELECT DISTINCT ps.Pay_Sheet_Id
                                FROM   CapsPay.Ps_Pay_Sheet ps
                                       INNER JOIN #tmp_emp_paysheet_gross emp_ps ON emp_ps.Eor_Employee_Id = ps.Eor_Employee_Id
                                WHERE  ps.Is_Deleted = 0
                            ) ps
                            INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                         AND tch.Is_Deleted = 0
                            INNER JOIN CapsPay.Tc_Expense tce ON tce.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                 AND tce.Is_Deleted = 0
                            INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tce.Pay_Type_Id
                            LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                          AND tcha.Is_Deleted = 0
                     UNION ALL
                     SELECT tch.Pay_Sheet_Id ,
                            tco.Other_Pay_Total_Gross AS gross_amount ,
                            CASE WHEN pt.Is_Taxable = 1 THEN
                                     tco.Other_Pay_Total_Gross
                                 ELSE 0
                            END AS taxable_gross_amount ,
                            CASE WHEN pt.Is_Taxable = 0 THEN
                                     tco.Other_Pay_Total_Gross
                                 ELSE 0
                            END AS nontaxable_gross_amount ,
                            tcha.Is_Void_Check AS is_void_check
                     FROM   (   SELECT DISTINCT ps.Pay_Sheet_Id
                                FROM   CapsPay.Ps_Pay_Sheet ps
                                       INNER JOIN #tmp_emp_paysheet_gross emp_ps ON emp_ps.Eor_Employee_Id = ps.Eor_Employee_Id
                                WHERE  ps.Is_Deleted = 0
                            ) ps
                            INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                         AND tch.Is_Deleted = 0
                            INNER JOIN CapsPay.Tc_Other_Pay tco ON tco.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                   AND tco.Is_Deleted = 0
                            INNER JOIN CapsPay.Pr_Pay_Type pt ON pt.Pay_Type_Id = tco.Pay_Type_Id
                            LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                          AND tcha.Is_Deleted = 0
                 ) AS a
        GROUP BY Pay_Sheet_Id ,
                 is_void_check;

        CREATE INDEX Ix_#tmp_gross_ytd_lines_ps_pay_sheet_id
            ON #tmp_gross_ytd_lines_ps ( Pay_Sheet_Id );

        INSERT #ytd_grs
               SELECT   emp_ps.Pay_Sheet_Id ,
                        emp_ps.Finalized_Date ,
                        SUM(tcg.gross_amount) AS gross_amount ,
                        SUM(tcg.taxable_gross_amount) AS taxable_gross_amount ,
                        SUM(tcg.nontaxable_gross_amount) AS nontaxable_gross_amount
               FROM     #tmp_gross_ytd_lines_ps tcg
                        INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tcg.Pay_Sheet_Id
                                                              AND ps.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                  AND ig.Is_Deleted = 0
                                                                  AND ig.Is_Finalized = 1
                                                                  AND ig.Is_Checks_Printed = 1
                        INNER JOIN #tmp_emp_paysheet_gross emp_ps ON emp_ps.Eor_Employee_Id = ps.Eor_Employee_Id
                                                                     AND emp_ps.Pay_Date >= ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                                     AND emp_ps.Finalized_Date >= ig.Finalized_Date
                                                                     AND emp_ps.finalized_year = YEAR(ig.Finalized_Date)
               WHERE    emp_ps.Pay_Sheet_Id <> ps.Pay_Sheet_Id
                        OR (   emp_ps.Pay_Sheet_Id = ps.Pay_Sheet_Id
                               AND tcg.is_void_check = 1
                           ) -- to pick up negative amounts resulting from adjustment transactions that will effect YTD amounts. 
               GROUP BY emp_ps.Pay_Sheet_Id ,
                        emp_ps.Finalized_Date;

        --	taxes
        IF OBJECT_ID('tempdb..#tmp_emp_paysheet_tax') IS NOT NULL
            DROP TABLE #tmp_emp_paysheet_tax;

        SELECT ps.Pay_Sheet_Id ,
               ps.Eor_Employee_Id ,
               ps.Pay_Date ,
               ps.Pay_Year ,
               ps.Pay_Period_D ,
               ps.Invoice_Group_Id ,
               ig.Finalized_Date ,
               YEAR(ig.Finalized_Date) AS finalized_year
        INTO   #tmp_emp_paysheet_tax
        FROM   #tmp_filter_ps_pay_sheet_master filt_ps
               INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = filt_ps.pay_sheet_id
               INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        WHERE  ig.Is_Deleted = 0
               AND ps.Is_Deleted = 0;

        CREATE INDEX Ix_pay_sheet_id_tmp_emp_paysheet_tax
            ON #tmp_emp_paysheet_gross ( Pay_Sheet_Id );

        CREATE INDEX Ix_eor_employee_id_tmp_emp_paysheet_tax
            ON #tmp_emp_paysheet_gross ( Eor_Employee_Id );

        CREATE INDEX Ix_invoice_group_id_tmp_emp_paysheet_tax
            ON #tmp_emp_paysheet_gross ( Invoice_Group_Id );

        CREATE INDEX Ix_finalized_year_tmp_emp_paysheet_tax
            ON #tmp_emp_paysheet_gross ( finalized_year );

        INSERT #ytd_tax
               SELECT   ps.Pay_Sheet_Id ,
                        ps.Finalized_Date ,
                        SUM(tax.Amount) AS tax_amount
               FROM     CapsPay.Ps_Eor_Tax tax
                        INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                                                     AND tch.Is_Deleted = 0
                        INNER JOIN CapsPay.Ps_Pay_Sheet tax_ps ON tax_ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                  AND tax_ps.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = tax_ps.Invoice_Group_Id
                                                                  AND ig.Is_Deleted = 0
                                                                  AND ig.Is_Finalized = 1
                                                                  AND ig.Is_Checks_Printed = 1
                        INNER JOIN #tmp_emp_paysheet_tax ps ON ps.Eor_Employee_Id = tax_ps.Eor_Employee_Id
                                                               AND ps.Pay_Date >= tax_ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                               AND ps.Finalized_Date >= ig.Finalized_Date
                                                               AND ps.finalized_year = YEAR(ig.Finalized_Date)
                        --		Add Comment below to fix issue on ticket -- 2007
                        INNER JOIN CapsPay.Pr_Tax_Type tax_type ON tax_type.Tax_Type_Id = tax.Tax_Type_Id
                                                                   AND tax.Is_Employee_Tax = 1
                                                                   AND tax_type.Is_Deleted = 0
                                                                   AND tax.Is_Deleted = 0
                        LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                      AND tcha.Is_Deleted = 0
               WHERE    ps.Pay_Sheet_Id <> tax_ps.Pay_Sheet_Id
                        OR (   ps.Pay_Sheet_Id = tax_ps.Pay_Sheet_Id
                               AND tcha.Is_Void_Check = 1
                           )
                           AND tax.Is_Deleted = 0
               -- AND tax.idPay_Card_Void IS NOT NULL)		-- to pick up negative amounts resulting from adjustment transactions that will effect YTD amounts
               GROUP BY ps.Pay_Sheet_Id ,
                        ps.Finalized_Date;

        --	deductions
        IF OBJECT_ID('tempdb..#tmp_emp_paysheet_ded') IS NOT NULL
            DROP TABLE #tmp_emp_paysheet_ded;

        SELECT ps.Pay_Sheet_Id ,
               ps.Eor_Employee_Id ,
               ps.Pay_Date ,
               ps.Pay_Year ,
               ps.Pay_Period_D ,
               ps.Invoice_Group_Id ,
               ig.Finalized_Date ,
               YEAR(ig.Finalized_Date) AS finalized_year
        INTO   #tmp_emp_paysheet_ded
        FROM   #tmp_filter_ps_pay_sheet_master filt_ps
               INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = filt_ps.pay_sheet_id
               INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
        WHERE  ig.Is_Deleted = 0
               AND ps.Is_Deleted = 0;

        INSERT #ytd_ded
               SELECT   Pay_Sheet_Id ,
                        Finalized_Date ,
                        SUM(deduction_amount) AS deduction_amount
               FROM     (   SELECT ps.Pay_Sheet_Id ,
                                   ps.Finalized_Date ,
                                   tc_ded.Amount AS deduction_amount
                            FROM   CapsPay.Ps_Pay_Sheet tc_ded_ps
                                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tc_ded_ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                                AND tch.Is_Deleted = 0
                                                                                AND tc_ded_ps.Is_Deleted = 0
                                   LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tch.Timecard_Header_Id = tcha.Timecard_Header_Id
                                                                                           AND tcha.Is_Deleted = 0
                                   INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
                                                                                      AND tc_ded.Is_Deleted = 0
                                                                                      AND tc_ded.Is_Not_Taken = 0
                                   INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = tc_ded_ps.Invoice_Group_Id
                                                                             AND ig.Is_Deleted = 0
                                                                             AND ig.Is_Finalized = 1
                                                                             AND ig.Is_Checks_Printed = 1
                                   INNER JOIN #tmp_emp_paysheet_ded ps ON ps.Eor_Employee_Id = tc_ded_ps.Eor_Employee_Id
                                                                          AND ps.Pay_Date >= tc_ded_ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                                          AND ps.Finalized_Date >= ig.Finalized_Date
                                                                          AND ps.finalized_year = YEAR(ig.Finalized_Date)
                                   INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON ded_type.Deduction_Type_Id = tc_ded.Deduction_Type_Id
                                                                                    AND ded_type.Is_Deleted = 0
                            WHERE  ps.Pay_Sheet_Id <> tc_ded_ps.Pay_Sheet_Id
                                   OR (   ps.Pay_Sheet_Id = tc_ded_ps.Pay_Sheet_Id
                                          AND tcha.Is_Void_Check = 1
                                      ) -- to pick up negative amounts resulting from adjustment transactions that will effect YTD amounts
                            UNION ALL
                            SELECT DISTINCT tchadjusted.Pay_Sheet_Id ,
                                   ig.Finalized_Date ,
                                   ps.Net_Amount
                            FROM   CapsPay.Ps_Pay_Sheet ps
                                   INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                                                                AND tch.Is_Deleted = 0
                                   INNER JOIN CapsPay.Tc_Timecard_Header tchadjusted ON tchadjusted.Timecard_Header_Adjusted_From_Id = tch.Timecard_Header_Id
                                                                                        AND tchadjusted.Is_Deleted = 0
                                   JOIN #cur_ded ON #cur_ded.pay_sheet_id = tchadjusted.Pay_Sheet_Id
                                   JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tchadjusted.Timecard_Header_Id
                                                                                      AND tcha.Is_Deleted = 0
                                                                                      AND tcha.Is_Negative_Adjustment = 1
                                   JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON tc_ded.Timecard_Header_Id = tchadjusted.Timecard_Header_Id
                                                                                AND tc_ded.Is_Deleted = 0
                                   JOIN CapsPay.Pr_Deduction_Type ded_type ON ded_type.Deduction_Type_Id = tc_ded.Deduction_Type_Id
                                                                              AND ded_type.Is_Deleted = 0
                                   JOIN CapsPay.Ps_Pay_Sheet psadjusted ON psadjusted.Pay_Sheet_Id = tchadjusted.Pay_Sheet_Id
                                                                           AND psadjusted.Is_Deleted = 0
                                   JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = psadjusted.Invoice_Group_Id
                                                                       AND ig.Is_Deleted = 0
                            WHERE  tc_ded.Is_One_Time_Deduction = 1
                                   AND ded_type.Deduction_Type = 'OSET'
                        ) AS a
               GROUP BY a.Pay_Sheet_Id ,
                        a.Finalized_Date;

        --	garn/mtf
        INSERT #ytd_garn
               SELECT   ps.Pay_Sheet_Id ,
                        ps.Finalized_Date ,
                        SUM(ded.Amount) AS garnishment_amount
               FROM     CapsPay.Ps_Deduction ded
                        INNER JOIN CapsPay.Ps_Pay_Sheet ded_ps ON ded_ps.Pay_Sheet_Id = ded.Pay_Sheet_Id
                                                                  AND ded_ps.Is_Deleted = 0
                                                                  AND ded.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ded_ps.Invoice_Group_Id
                                                                  AND ig.Is_Deleted = 0
                                                                  AND ig.Is_Finalized = 1
                                                                  AND ig.Is_Checks_Printed = 1
                        INNER JOIN #tmp_emp_paysheet_tax ps ON ps.Eor_Employee_Id = ded_ps.Eor_Employee_Id
                                                               AND ps.Pay_Date >= ded_ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                               AND ps.Finalized_Date >= ig.Finalized_Date
                                                               AND ps.finalized_year = YEAR(ig.Finalized_Date)
               WHERE    ps.Pay_Sheet_Id <> ded_ps.Pay_Sheet_Id
                        OR (   ps.Pay_Sheet_Id = ded_ps.Pay_Sheet_Id
                               AND IIF(
                                       ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL ,
                                       1 ,
                                       0) = 1
                           )
               -- AND ded.idPay_Card_Void IS NOT NULL)		-- to pick up negative amounts resulting from adjustment transactions that will effect YTD amounts
               GROUP BY ps.Pay_Sheet_Id ,
                        ps.Finalized_Date;

        -- 	Main PAYCHECK information
        INSERT INTO #tworking (   idclient ,
                                  invoice_group_id ,
                                  finalized_date ,
                                  pay_sheet_id ,
                                  pay_sheet_reprint_id ,
                                  ps_payment_id ,
                                  payment_number ,
                                  void_status ,
                                  separate_expense_check_flag ,
                                  employer_name ,
                                  employer_fed_id ,
                                  employer_address1 ,
                                  employer_address2 ,
                                  employer_city ,
                                  employer_state ,
                                  employer_zip ,
                                  office_phone ,
                                  department ,
                                  is_pay_to_agent ,
                                  idagent ,
                                  agent_name ,
                                  agent_address1 ,
                                  agent_address2 ,
                                  agent_city ,
                                  agent_state ,
                                  agent_zip ,
                                  eor_employee_id ,
                                  employee_number ,
                                  employee_last_name ,
                                  employee_first_name ,
                                  employee_middle_initial ,
                                  employee_name ,
                                  employee_address1 ,
                                  employee_address2 ,
                                  employee_city ,
                                  employee_state ,
                                  employee_zip ,
                                  social_security ,
                                  employee_type ,
                                  employee_fed_id ,
                                  employee_corp_name ,
                                  employee_corp_address1 ,
                                  employee_corp_address2 ,
                                  employee_corp_city ,
                                  employee_corp_state ,
                                  employee_corp_zip ,
                                  home_division ,
                                  home_department ,
                                  pay_period_start ,
                                  pay_period_end ,
                                  check_pay_period_override ,
                                  bank_id ,
                                  bank_name ,
                                  bank_city ,
                                  bank_state ,
                                  bank_route ,
                                  bank_fraction ,
                                  bank_account ,
                                  payment_type ,
                                  check_date ,
                                  check_number ,
                                  check_amount ,
                                  check_amount_words ,
                                  dd_bank_name ,
                                  direct_deposit_amount ,
                                  check_stub_notes ,
                                  print_check_date ,
                                  print_check_amount ,
                                  current_taxable ,
                                  current_nontaxable ,
                                  current_earnings ,
                                  current_deductions ,
                                  net_pay ,
                                  ytd_taxable ,
                                  ytd_nontaxable ,
                                  ytd_earnings ,
                                  ytd_deductions ,
                                  ytd_net_pay ,
                                  customer_name ,
                                  job_number ,
                                  batch_number ,
                                  job_type ,
                                  job_name ,
                                  job_client ,
                                  client_job_number ,
                                  marital_status_fed ,
                                  marital_status_state ,
                                  rec_studio ,
                                  work_state ,
                                  residence_state ,
                                  fed_allowance ,
                                  fed_additional_wh ,
                                  state_allowance ,
                                  state_additional_wh ,
                                  pay_frequency ,
                                  recording_city ,
                                  payment_memo_line ,
                                  office_memo_line ,
                                  production_company_memo ,
                                  div_dept_memo ,
                                  is_features ,
                                  --  is_hide_rate,
                                  is_corp ,
                                  employee_mail_address1 ,
                                  employee_mail_address2 ,
                                  employee_mail_city ,
                                  employee_mail_state ,
                                  employee_mail_zip ,
                                  billing_client_name ,
                                  work_site_employer_address ,
                                  productioncompany ,
                                  controlling_employer_address
                              )
                    SELECT DISTINCT ig.Client_Id ,
                           ig.Invoice_Group_Id ,
                           ig.Finalized_Date ,
                           ps_reprint.Pay_Sheet_Id ,
                           ps.Pay_Sheet_Id ,
                           pp.Ps_Payment_Id ,
                           pp.Payment_Number ,
                           ( CASE WHEN pp.Payment_Status = 'V' THEN 1
                                  ELSE 0
                             END
                           ) AS void_status , -- Added to accomodate void checks
                           exp_chk_flag.separate_expense_check_flag ,
                           eor.Corp_Name AS employer_name ,
                           eor.Fed_Id AS employer_fed_id ,
                           ax_office_employer.Addr_Line_1 AS employer_address1 ,
                           ax_office_employer.Addr_Line_2 AS employer_address2 ,
                           ax_office_employer.Addr_City AS employer_city ,
                           ax_office_employer.Addr_State AS employer_state ,
                           ax_office_employer.Addr_Zip AS employer_zip ,
                           ofc.Phone AS office_phone ,
                           proj.Wcomp_Type_Code AS department ,
                           ps_reprint.Is_Pay_To_Agent AS is_pay_to_agent ,
                           ps_reprint.Agent_Id AS idagent ,
                           ISNULL(agent.Agent_Name, '') AS agent_name ,
                           ISNULL(agent.Addr_Line_1, '') AS agent_address1 ,
                           ISNULL(agent.Addr_Line_2, '') AS agent_address2 ,
                           ISNULL(agent.City, '') AS agent_city ,
                           ISNULL(agent.State, '') AS agent_state ,
                           ISNULL(agent.Zip, '') AS agent_zip ,
                           emp.Eor_Employee_Id ,
                           ( CASE WHEN LEN(ps_reprint.Ssn) = 9 THEN
                                      CONCAT(
                                                LEFT(ps_reprint.Ssn, 3) ,
                                                '-' ,
                                                SUBSTRING(
                                                             ps_reprint.Ssn ,
                                                             4 ,
                                                             2
                                                         ) ,
                                                '-' ,
                                                RIGHT(ps_reprint.Ssn, 4)
                                            )
                                  ELSE ps_reprint.Ssn
                             END
                           ) AS employee_number ,
                           ISNULL(emp_m.Last_Name, '') AS employee_last_name ,
                           ISNULL(emp_m.First_Name, '') AS employee_first_name ,
                           ISNULL(emp_m.Middle_Initial, '') AS employee_middle_initial ,
                           ( CASE WHEN ISNULL(ps_reprint.Payee, '') <> '' THEN
                                      ps_reprint.Payee
                                  ELSE
                                      CONCAT(
                                                ISNULL(emp_m.First_Name, '') ,
                                                ( CASE WHEN ISNULL(
                                                                      emp_m.Middle_Initial ,
                                                                      ''
                                                                  ) <> '' THEN
                                                           CONCAT(
                                                                     ' ' ,
                                                                     emp_m.Middle_Initial
                                                                 )
                                                       ELSE ''
                                                  END
                                                ) ,
                                                ' ' ,
                                                ISNULL(emp_m.Last_Name, '')
                                            )
                             END
                           ) AS employee_name ,
                           ( CASE WHEN ps_reprint.Is_Pay_To_Agent = 1 THEN
                                      ISNULL(agent.Addr_Line_1, '')
                                  ELSE ISNULL(emp_addr.Addr_Line_1, '')
                             END
                           ) AS employee_address1 ,
                           ( CASE WHEN ps_reprint.Is_Pay_To_Agent = 1 THEN
                                      ISNULL(agent.Addr_Line_2, '')
                                  ELSE ISNULL(emp_addr.Addr_Line_2, '')
                             END
                           ) AS employee_address2 ,
                           ( CASE WHEN ps_reprint.Is_Pay_To_Agent = 1 THEN
                                      ISNULL(agent.City, '')
                                  ELSE ISNULL(emp_addr.City, '')
                             END
                           ) AS employee_city ,
                           ( CASE WHEN ps_reprint.Is_Pay_To_Agent = 1 THEN
                                      ISNULL(agent.State, '')
                                  ELSE ISNULL(emp_addr.State, '')
                             END
                           ) AS employee_state ,
                           ( CASE WHEN ps_reprint.Is_Pay_To_Agent = 1 THEN
                                      ISNULL(agent.Zip, '')
                                  ELSE ISNULL(emp_addr.Zip, '')
                             END
                           ) AS employee_zip ,
                           CONCAT('xxx-xx-', SUBSTRING(emp_m.SSN, 6, 4)) AS social_security ,
                           ISNULL(emp_type.Employee_Type, '') AS employee_type ,
                           ISNULL(loc_corp.Fed_Id, '') AS employee_fed_id ,
                           ISNULL(loc_corp.Corp_Name, '') AS employee_corp_name ,
                           ISNULL(loc_corp.Addr_Line_1, '') AS employee_corp_address1 ,
                           ISNULL(loc_corp.Addr_Line_2, '') AS employee_corp_address2 ,
                           ISNULL(loc_corp.City, '') AS employee_corp_city ,
                           ISNULL(loc_corp.State, '') AS employee_corp_state ,
                           ISNULL(loc_corp.Zip, '') AS employee_corp_zip ,
                           emp_m.Home_Division AS home_division ,
                           emp_m.Home_Department AS home_department ,
                           grs.min_work_start_date AS pay_period_start ,
                           grs.max_work_end_date AS pay_period_end ,
                           pb.Check_Pay_Period_Override ,
                           bank.Bank_Id AS bank_id ,
                           bank.Bank_Name AS bank_name ,
                           bank.City AS bank_city ,
                           bank.State AS bank_state ,
                           bank.Bank_Route ,
                           CONCAT(
                                     bank.Branch_No ,
                                     '-' ,
                                     SUBSTRING(bank.Bank_Route, 5, 4),
                                     '/' ,
                                     CONVERT(
                                                VARCHAR ,
                                                CONVERT(
                                                           INTEGER ,
                                                           SUBSTRING(
                                                                        bank.Bank_Route ,
                                                                        1 ,
                                                                        4
                                                                    )
                                                       )
                                            )
                                 ) AS bank_fraction ,
                           bank.Bank_Account ,
                           pp.Payment_Type ,
                           ps_reprint.Pay_Date AS check_date ,
                           pp.Check_Number ,
                           ( CASE WHEN Payment_Type = 'C' THEN pp.Amount
                                  ELSE NULL
                             END
                           ) AS check_amount ,
                           ( CASE WHEN Payment_Type = 'C' THEN
                                      CONCAT(
                                                'Sum of ' ,
                                                CapsPay.fn_rpt_number_to_word(   CASE WHEN pp.Amount <= 0 THEN
                                                                                          0
                                                                                      ELSE
                                                                                          pp.Amount
                                                                                 END
                                                                             )
                                            )
                                  ELSE ''
                             END
                           ) AS check_amount_words ,
                           pp.Bank_Name AS dd_bank_name ,
                           ( CASE WHEN Payment_Type = 'D' THEN pp.Amount
                                  ELSE NULL
                             END
                           ) AS direct_deposit_amount ,
                           ( CASE WHEN Payment_Type = 'D' THEN
                                      CONCAT(
                                                'Direct Deposit: ' ,
                                                pp.Amount,
                                                ', '
                                            )
                                  ELSE ''
                             END
                           ) AS check_stub_notes ,
                           ( CASE WHEN Payment_Type = 'C' THEN
                                      FORMAT(
                                                ps_reprint.Pay_Date ,
                                                'MM/dd/yyyy'
                                            )
                                  ELSE NULL
                             END
                           ) AS print_check_date ,
                           ( CASE WHEN Payment_Type = 'C' THEN
                                      --CONCAT('$ ', dbo.swf_format(pp.amount, 2))
                                      CONCAT(
                                                '$ ' ,
                                                CONVERT(
                                                           VARCHAR ,
                                                           CONVERT(
                                                                      MONEY ,
                                                                      pp.Amount
                                                                  ) ,
                                                           1
                                                       )
                                            )
                                  ELSE NULL
                             END
                           ) AS print_check_amount ,
                           ( CASE WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                                      ISNULL(
                                                grs_exp_ck.taxable_gross_amount ,
                                                0
                                            )
                                  WHEN exp_chk_flag.separate_expense_check_flag = 0 THEN
                                      ISNULL(
                                                grs_not_exp_ck.taxable_gross_amount ,
                                                0
                                            )
                                  ELSE ISNULL(grs.taxable_gross_amount, 0)
                             END
                           ) AS current_taxable ,
                           ( CASE WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                                      ISNULL(
                                                grs_exp_ck.nontaxable_gross_amount ,
                                                0
                                            )
                                  WHEN exp_chk_flag.separate_expense_check_flag = 0 THEN
                                      ISNULL(
                                                grs_not_exp_ck.nontaxable_gross_amount ,
                                                0
                                            )
                                  ELSE ISNULL(grs.nontaxable_gross_amount, 0)
                             END
                           ) AS current_nontaxable ,
                           ( CASE WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                                      ISNULL(grs_exp_ck.gross_amount, 0)
                                  WHEN exp_chk_flag.separate_expense_check_flag = 0 THEN
                                      ISNULL(grs_not_exp_ck.gross_amount, 0)
                                  ELSE ISNULL(grs.gross_amount, 0)
                             END
                           ) AS current_earnings ,
                           ( CASE WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                                      0
                                  ELSE
                           ( ISNULL(tax.tax_amount, 0)
                             + ISNULL(ded.deduction_amount, 0)
                             + ISNULL(garn.garnishment_amount, 0)
                           )
                             END
                           ) AS current_deductions ,
                           ( CASE WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                                      ISNULL(grs_exp_ck.gross_amount, 0)
                                  WHEN exp_chk_flag.separate_expense_check_flag = 0 THEN
                           ( ISNULL(grs_not_exp_ck.gross_amount, 0)
                             - ISNULL(tax.tax_amount, 0)
                             - ISNULL(ded.deduction_amount, 0)
                             - ISNULL(garn.garnishment_amount, 0)
                           )
                                  ELSE
                           ( ISNULL(grs.gross_amount, 0)
                             - ISNULL(tax.tax_amount, 0)
                             - ISNULL(ded.deduction_amount, 0)
                             - ISNULL(garn.garnishment_amount, 0)
                           )
                             END
                           ) AS net_amount ,
                           ( ISNULL(grs.taxable_gross_amount, 0)
                             + ISNULL(grs_ytd.taxable_gross_amount, 0)
                           ) AS ytd_taxable ,
                           ( ISNULL(grs.nontaxable_gross_amount, 0)
                             + ISNULL(grs_ytd.nontaxable_gross_amount, 0)
                           ) AS ytd_nontaxable ,
                           ( ISNULL(grs.gross_amount, 0)
                             + ISNULL(grs_ytd.gross_amount, 0)
                           ) AS ytd_earnings ,
                           ( ISNULL(tax.tax_amount, 0)
                             + ISNULL(ded.deduction_amount, 0)
                             + ISNULL(garn.garnishment_amount, 0)
                             + ISNULL(tax_ytd.tax_amount, 0)
                             + ISNULL(ded_ytd.deduction_amount, 0)
                             + ISNULL(garn_ytd.garnishment_amount, 0)
                           ) AS ytd_deductions ,
                           ( ISNULL(grs.gross_amount, 0)
                             - ISNULL(tax.tax_amount, 0)
                             - ISNULL(ded.deduction_amount, 0)
                             - ISNULL(garn.garnishment_amount, 0)
                             + ISNULL(grs_ytd.gross_amount, 0)
                             - ISNULL(tax_ytd.tax_amount, 0)
                             - ISNULL(ded_ytd.deduction_amount, 0)
                             - ISNULL(garn_ytd.garnishment_amount, 0)
                           ) AS ytd_net_pay ,
                           ( CASE WHEN ISNULL(
                                                 cl_billing_contact.Production_Company ,
                                                 ''
                                             ) = '' THEN cl.Client_Name
                                  ELSE cl_billing_contact.Production_Company
                             END
                           ) AS customer_name ,
                           ig.Project_Id AS job_number ,
                           #min_batch.batch_id AS batch_number ,
                           cont_type.Contract_Type AS job_type ,
                           proj.Proj_Name AS job_name ,
                           overide_job_name AS job_client ,
                           proj.Job_Number AS client_job_number ,
                           lkp.Description AS marital_status_fed ,
                           COALESCE(su_lookup_filing_status.Description, state_filing_status.stateTaxItem) AS marital_status_state ,
                           NULL AS rec_studio ,
                           grs.work_states AS work_state ,
                           emp_addr_res.State AS residence_state ,
                           IIF(
                               eor_w4_fed.Is_Fwt_Exempt = 1
                               AND eor_w4_fed.Exempt_Expiry >= ps_reprint.Pay_Date ,
                               'Exempt' ,
                               CONVERT(VARCHAR(50), eor_w4_fed.Num_Allowances)) AS fed_allowance ,
                           eor_w4_fed.Additional_Wh AS fed_additional_wh ,
                           state_tax.stateTaxItem AS state_allowance ,
                           state_add_wh.stateTaxItem AS state_additional_wh ,
                           ps_reprint.Pay_Frequency ,
                           NULL AS recording_city ,
                           CONCAT(
                                     ISNULL(ps.Check_Memo, '') ,
                                     CASE WHEN ISNULL(ps.Check_Memo, '') <> ''
                                               AND ISNULL(pp.Memo_Line, '') <> '' THEN
                                              '; '
                                          ELSE ''
                                     END,
                                     ISNULL(pp.Memo_Line, '')
                                 ) AS payment_memo_line ,
                           ofc.Check_Memo AS office_memo_line ,
                           CASE WHEN ISNULL(
                                               cl_billing_contact.Production_Company ,
                                               ''
                                           ) = '' THEN ''
                                ELSE
                                    CONCAT(
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Production_Company ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       cl_billing_contact.Production_Company
                                              END ,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Addr_Line_1 ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ( CASE WHEN ISNULL(
                                                                                       cl_billing_contact.Production_Company ,
                                                                                       ''
                                                                                   ) = '' THEN
                                                                            ''
                                                                        ELSE
                                                                            ', '
                                                                   END
                                                                 ) ,
                                                                 cl_billing_contact.Addr_Line_1
                                                             )
                                              END,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Addr_Line_2 ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ', ' ,
                                                                 cl_billing_contact.Addr_Line_2
                                                             )
                                              END,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.City ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ', ' ,
                                                                 cl_billing_contact.City
                                                             )
                                              END,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.State ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ', ' ,
                                                                 cl_billing_contact.State
                                                             )
                                              END,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Zip ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ' ' ,
                                                                 cl_billing_contact.Zip
                                                             )
                                              END
                                          )
                           END AS production_company_memo ,
                           CONCAT(
                                     'DIV. ' ,
                                     ISNULL(emp_m.Home_Division, ''),
                                     ' - DEPT. ' ,
                                     ISNULL(emp_m.Home_Department, ''),
                                     ' - ' ,
                                     ( CASE WHEN pp.Payment_Type = 'D' THEN
                                                'Direct Deposit'
                                            ELSE ''
                                       END
                                     )
                                 ) AS div_dept_memo ,
                           #min_batch.is_features ,
                           CASE ISNULL(
                                          COALESCE(ps.Eor_Loan_Out_Corp_Id, ps_reprint.Eor_Loan_Out_Corp_Id) ,
                                          0
                                      )
                                WHEN 0 THEN 0
                                ELSE 1
                           END AS is_corp ,
                           COALESCE(emp_addr_mail.Addr_Line_1, loc_corp.Addr_Line_1, emp_addr.Addr_Line_1) AS employee_mail_address1 ,
                           COALESCE(emp_addr_mail.Addr_Line_2, loc_corp.Addr_Line_2, emp_addr.Addr_Line_2) AS employee_mail_address2 ,
                           COALESCE(emp_addr_mail.City, loc_corp.City, emp_addr.City) AS employee_mail_city ,
                           COALESCE(emp_addr_mail.State, loc_corp.State, emp_addr.State) AS employee_mail_state ,
                           COALESCE(emp_addr_mail.Zip, loc_corp.Zip, emp_addr.Zip) AS employee_mail_zip ,
                           cl_billing_contact.Production_Company AS billing_client_name ,
                           CASE WHEN ISNULL(
                                               cl_billing_contact.WORKSITE_EMPLOYER ,
                                               ''
                                           ) = '' THEN ''
                                ELSE
                                    CONCAT(
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.WORKSITE_EMPLOYER ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       cl_billing_contact.WORKSITE_EMPLOYER
                                              END ,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Check_Addr_Line_1 ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ( CASE WHEN ISNULL(
                                                                                       cl_billing_contact.WORKSITE_EMPLOYER ,
                                                                                       ''
                                                                                   ) = '' THEN
                                                                            ''
                                                                        ELSE
                                                                            ', '
                                                                   END
                                                                 ) ,
                                                                 cl_billing_contact.Check_Addr_Line_1
                                                             )
                                              END,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Check_Addr_Line_2 ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ', ' ,
                                                                 cl_billing_contact.Check_Addr_Line_2
                                                             )
                                              END,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Check_City ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ', ' ,
                                                                 cl_billing_contact.Check_City
                                                             )
                                              END,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Check_State ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ', ' ,
                                                                 cl_billing_contact.Check_State
                                                             )
                                              END,
                                              CASE WHEN ISNULL(
                                                                  cl_billing_contact.Check_Zip ,
                                                                  ''
                                                              ) = '' THEN ''
                                                   ELSE
                                                       CONCAT(
                                                                 ' ' ,
                                                                 cl_billing_contact.Check_Zip
                                                             )
                                              END
                                          )
                           END AS work_site_employer_Address ,
                           CASE WHEN ISNULL(
                                               cl_billing_contact.WORKSITE_EMPLOYER ,
                                               ''
                                           ) != '' THEN
                                    cl_billing_contact.WORKSITE_EMPLOYER
                                WHEN ISNULL(
                                               cl_billing_contact.Production_Company ,
                                               ''
                                           ) != '' THEN
                                    cl_billing_contact.Production_Company
                                ELSE NULL
                           END AS productionCompany ,
                           CONCAT(
                                     ISNULL(
                                               cl_billing_contact.Addr_Line_1 ,
                                               ''
                                           ) ,
                                     IIF(
                                         ISNULL(
                                                   cl_billing_contact.Addr_Line_1 ,
                                                   ''
                                               ) != '' ,
                                         ', ' ,
                                         ''),
                                     ISNULL(
                                               cl_billing_contact.Addr_Line_2 ,
                                               ''
                                           ) ,
                                     IIF(
                                         ISNULL(
                                                   cl_billing_contact.Addr_Line_2 ,
                                                   ''
                                               ) != '' ,
                                         ', ' ,
                                         ''),
                                     ISNULL(cl_billing_contact.City, ''),
                                     IIF(
                                         ISNULL(cl_billing_contact.City, '') != '' ,
                                         ', ' ,
                                         ''),
                                     ISNULL(cl_billing_contact.State, ''),
                                     IIF(
                                         ISNULL(cl_billing_contact.State, '') != '' ,
                                         ', ' ,
                                         ''),
                                     ISNULL(cl_billing_contact.Zip, '')
                                 ) AS controlling_employer_Address
                    FROM   CapsPay.Ps_Payment pp
                           LEFT JOIN CapsPay.Ps_Pay_Sheet ps_reprint ON ps_reprint.Pay_Sheet_Id = pp.Pay_Sheet_Id
                                                                        AND ps_reprint.Is_Deleted = 0
                                                                        AND pp.Is_Deleted = 0
                           INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = COALESCE(ps_reprint.Pay_Sheet_Reprint_Id, pp.Pay_Sheet_Id)
                                                                 AND ps.Is_Deleted = 0
                                                                 AND pp.Is_Deleted = 0
                           INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps_reprint.Invoice_Group_Id
                                                                     AND ig.Is_Deleted = 0
                           LEFT JOIN CapsPay.Pr_Invoice_Group ig_reissue ON ig_reissue.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                            AND ig_reissue.Is_Deleted = 0
                           INNER JOIN #tmp_filter_pr_invoice_group filt_ig ON filt_ig.invoice_group_id = ig.Invoice_Group_Id
                           LEFT JOIN #tmp_separate_exp_chk_flag exp_chk_flag ON exp_chk_flag.ps_payment_id = pp.Ps_Payment_Id
                           LEFT JOIN CapsPay.Ax_Office ofc ON ofc.Office_Id = ig.Office_Id
                                                              AND ofc.Is_Deleted = 0
                           LEFT JOIN CapsPay.Ax_Office ax_office_employer -- Ticket -- 2288
                        ON ax_office_employer.Office_Id = COALESCE(ig.Invoice_Office_Id, ig.Office_Id)
                           AND ax_office_employer.Is_Deleted = 0
                           LEFT JOIN CapsPay.Eo_Eor_Employee emp ON emp.Eor_Employee_Id = ps_reprint.Eor_Employee_Id
                           LEFT JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.Eor_Employee_Master_Id = emp.Eor_Employee_Master_Id
                                                                             AND emp_m.Is_Deleted = 0
                           LEFT JOIN CapsPay.Aa_Employee_Type emp_type ON emp_type.Employee_Type_Id = ps_reprint.Employee_Type_Id
                           LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loc_corp ON loc_corp.Eor_Loan_Out_Corp_Id = ps_reprint.Eor_Loan_Out_Corp_Id
                           LEFT JOIN CapsPay.Eo_Eor_Employee_W4_Fed eor_w4_fed ON eor_w4_fed.Eor_Employee_W4_Fed_Id = ps_reprint.Eor_Employee_W4_Fed_Id
                           LEFT JOIN CapsPay.Su_Lookup lkp ON lkp.Lookup_Name = 'FED_FILING_STATUS'
                                                              AND lkp.Value = eor_w4_fed.Filing_Status
                           LEFT JOIN (   SELECT   ps.Pay_Sheet_Id ,
                                                  MAX(w4_state_max.Eor_Employee_Id) AS eor_employee_id ,
                                                  MAX(w4_state_max.Effective_Date) AS max_effective_date
                                         FROM     CapsPay.Ps_Pay_Sheet ps
                                                  INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON ps.Pay_Sheet_Id = filt_ps.pay_sheet_id
                                                  INNER JOIN CapsPay.Pr_Invoice_Group ig ON ps.Invoice_Group_Id = ig.Invoice_Group_Id
                                                                                            AND ig.Is_Deleted = 0
                                                  INNER JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state_max ON ps.Eor_Employee_Id = w4_state_max.Eor_Employee_Id
                                         WHERE    w4_state_max.Is_Deleted = 0
                                                  AND CAST(w4_state_max.Effective_Date AS DATE) <= ps.Pay_Date
                                         GROUP BY ps.Pay_Sheet_Id
                                     ) w4_state_effective ON ps.Pay_Sheet_Id = w4_state_effective.Pay_Sheet_Id
                           LEFT JOIN (   SELECT eor_emp.Eor_Employee_Id ,
                                                w4_state.State ,
                                                w4_state.Effective_Date ,
                                                sym.description ,
                                                ISNULL(w4_state.Value, 0) AS stateTaxItem
                                         FROM   #temp_filter_eor_employee filt
                                                INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.Eor_Employee_Id = filt.eor_employee_id
                                                LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.Eor_Employee_Id = w4_state.Eor_Employee_Id
                                                                                                       AND w4_state.Is_Deleted = 0
                                                                                                       AND eor_emp.Is_Deleted = 0
                                                LEFT JOIN SymmetryTaxes.dbo.state_parms sym ON w4_state.State = sym.stateabbrev
                                                                                               AND w4_state.Internal_Param_Name = sym.internalparmname
                                         WHERE  sym.description = 'Regular allowances'
                                     ) state_tax ON state_tax.Eor_Employee_Id = w4_state_effective.eor_employee_id
                                                    AND state_tax.State = eor_w4_fed.Res_State
                                                    AND state_tax.Effective_Date = w4_state_effective.max_effective_date
                           LEFT JOIN (   SELECT eor_emp.Eor_Employee_Id ,
                                                w4_state.State ,
                                                w4_state.Effective_Date ,
                                                sym.description ,
                                                ISNULL(w4_state.Value, 0) AS stateTaxItem
                                         FROM   #temp_filter_eor_employee filt
                                                INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.Eor_Employee_Id = filt.eor_employee_id
                                                LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.Eor_Employee_Id = w4_state.Eor_Employee_Id
                                                                                                       AND w4_state.Is_Deleted = 0
                                                                                                       AND eor_emp.Is_Deleted = 0
                                                LEFT JOIN SymmetryTaxes.dbo.state_parms sym ON w4_state.State = sym.stateabbrev
                                                                                               AND w4_state.Internal_Param_Name = sym.internalparmname
                                         WHERE  sym.description = 'Filing Status'
                                     ) state_filing_status ON state_filing_status.Eor_Employee_Id = w4_state_effective.eor_employee_id
                                                              AND state_filing_status.State = eor_w4_fed.Res_State
                                                              AND state_filing_status.Effective_Date = w4_state_effective.max_effective_date
                           LEFT JOIN CapsPay.Su_Lookup su_lookup_filing_status ON su_lookup_filing_status.Lookup_Name = 'STATE_FILING_STATUS'
                                                                                  AND su_lookup_filing_status.Value = state_filing_status.stateTaxItem
                           LEFT JOIN (   SELECT eor_emp.Eor_Employee_Id ,
                                                w4_state.State ,
                                                w4_state.Effective_Date ,
                                                sym.description ,
                                                ISNULL(w4_state.Value, 0) AS stateTaxItem
                                         FROM   #temp_filter_eor_employee filt
                                                INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.Eor_Employee_Id = filt.eor_employee_id
                                                LEFT JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.Eor_Employee_Id = w4_state.Eor_Employee_Id
                                                                                                       AND w4_state.Is_Deleted = 0
                                                                                                       AND eor_emp.Is_Deleted = 0
                                                LEFT JOIN SymmetryTaxes.dbo.state_parms sym ON w4_state.State = sym.stateabbrev
                                                                                               AND w4_state.Internal_Param_Name = sym.internalparmname
                                         WHERE  sym.description = 'Additional Allowances'
                                     ) state_add_wh ON state_add_wh.Eor_Employee_Id = w4_state_effective.eor_employee_id
                                                       AND state_add_wh.State = eor_w4_fed.Res_State
                                                       AND state_add_wh.Effective_Date = w4_state_effective.max_effective_date
                           LEFT JOIN CapsPay.Eo_Eor_Employee_Address emp_addr ON emp_addr.Eor_Employee_Address_Id = COALESCE(ps_reprint.Eor_Employee_Address_Mail_Id, ps_reprint.Eor_Employee_Address_Res_Id)
                           LEFT JOIN CapsPay.Eo_Eor_Employee_Address emp_addr_res ON emp_addr_res.Eor_Employee_Address_Id = ps_reprint.Eor_Employee_Address_Res_Id
                           LEFT JOIN CapsPay.Eo_Eor_Employee_Address emp_addr_mail ON emp_addr_mail.Eor_Employee_Address_Id = COALESCE(ps_reprint.Eor_Employee_Address_Mail_Id, ps.Eor_Employee_Address_Mail_Id)
                           LEFT JOIN CapsPay.Ax_Agent agent ON agent.Agent_Id = ps_reprint.Agent_Id
                           LEFT JOIN CapsPay.Aa_Eor eor ON eor.Eor_Id = ig.Eor_Id
                           LEFT JOIN CapsPay.Cl_Client cl ON cl.Client_Id = ig.Client_Id
                           LEFT JOIN CapsPay.Cl_Client_Billing_Contact cl_billing_contact ON cl_billing_contact.Client_Id = cl.Client_Id
                                                                                             AND cl_billing_contact.Addr_Type = 'P'
                                                                                             AND cl_billing_contact.Is_Deleted = 0
                           LEFT JOIN CapsPay.Aa_Bank bank ON bank.Bank_Id = COALESCE(pp.Bank_Id, ig.Bank_Id, ig.Bank_Dd_Id)
                           LEFT JOIN #min_batch ON ps.Pay_Sheet_Id = #min_batch.pay_sheet_id
                           LEFT JOIN CapsPay.Pa_Batch pb ON #min_batch.batch_id = pb.Batch_Id
                                                            AND pb.Is_Deleted = 0
                           LEFT JOIN CapsPay.Cl_Project proj ON proj.Project_Id = COALESCE(pb.Project_Id, ig.Project_Id)
                           LEFT JOIN #cur_grs grs ON grs.pay_sheet_id = ISNULL(
                                                                                  ps.Pay_Sheet_Reprint_Id ,
                                                                                  ps.Pay_Sheet_Id
                                                                              )
                                                     AND ISNULL(
                                                                   grs.is_void_check ,
                                                                   0
                                                               ) = ( CASE WHEN pp.Payment_Status = 'V' THEN
                                                                              1
                                                                          ELSE
                                                                              0
                                                                     END
                                                                   )
                           LEFT JOIN #cur_grs_exp_ck grs_exp_ck ON grs_exp_ck.pay_sheet_id = ISNULL(
                                                                                                       ps.Pay_Sheet_Reprint_Id ,
                                                                                                       ps.Pay_Sheet_Id
                                                                                                   )
                                                                   AND ISNULL(
                                                                                 grs_exp_ck.is_void_check ,
                                                                                 0
                                                                             ) = ( CASE WHEN pp.Payment_Status = 'V' THEN
                                                                                            1
                                                                                        ELSE
                                                                                            0
                                                                                   END
                                                                                 )
                           LEFT JOIN #cur_grs_not_exp_ck grs_not_exp_ck ON grs_not_exp_ck.pay_sheet_id = ps.Pay_Sheet_Id
                                                                           AND ISNULL(
                                                                                         grs_not_exp_ck.is_void_check ,
                                                                                         0
                                                                                     ) = ( CASE WHEN pp.Payment_Status = 'V' THEN
                                                                                                    1
                                                                                                ELSE
                                                                                                    0
                                                                                           END
                                                                                         )
                           LEFT JOIN #cur_tax tax ON tax.pay_sheet_id = ISNULL(
                                                                                  ps.Pay_Sheet_Reprint_Id ,
                                                                                  ps.Pay_Sheet_Id
                                                                              )
                                                     AND ISNULL(
                                                                   tax.is_void_check ,
                                                                   0
                                                               ) = ( CASE WHEN pp.Payment_Status = 'V' THEN
                                                                              1
                                                                          ELSE
                                                                              0
                                                                     END
                                                                   )
                           LEFT JOIN #cur_ded ded ON ded.pay_sheet_id = ISNULL(
                                                                                  ps.Pay_Sheet_Reprint_Id ,
                                                                                  ps.Pay_Sheet_Id
                                                                              )
                                                     AND ISNULL(
                                                                   ded.is_void_check ,
                                                                   0
                                                               ) = ( CASE WHEN pp.Payment_Status = 'V' THEN
                                                                              1
                                                                          ELSE
                                                                              0
                                                                     END
                                                                   )
                           LEFT JOIN #cur_garn garn ON garn.pay_sheet_id = ISNULL(
                                                                                     ps.Pay_Sheet_Reprint_Id ,
                                                                                     ps.Pay_Sheet_Id
                                                                                 )
                                                       AND ISNULL(
                                                                     garn.is_void_check ,
                                                                     0
                                                                 ) = ( CASE WHEN pp.Payment_Status = 'V' THEN
                                                                                1
                                                                            ELSE
                                                                                0
                                                                       END
                                                                     )
                           LEFT JOIN #ytd_grs grs_ytd ON grs_ytd.pay_sheet_id = COALESCE(ps_reprint.Pay_Sheet_Id, ps.Pay_Sheet_Id, ps.Pay_Sheet_Reprint_Id)
                                                         AND grs_ytd.finalized_date = COALESCE(ig.Finalized_Date, ig_reissue.Finalized_Date)
                           LEFT JOIN #ytd_tax tax_ytd ON tax_ytd.pay_sheet_id = COALESCE(ps_reprint.Pay_Sheet_Id, ps.Pay_Sheet_Id, ps.Pay_Sheet_Reprint_Id)
                                                         AND tax_ytd.finalized_date = COALESCE(ig.Finalized_Date, ig_reissue.Finalized_Date)
                           LEFT JOIN #ytd_ded ded_ytd ON ded_ytd.pay_sheet_id = COALESCE(ps_reprint.Pay_Sheet_Id, ps.Pay_Sheet_Id, ps.Pay_Sheet_Reprint_Id)
                                                         AND ded_ytd.finalized_date = COALESCE(ig.Finalized_Date, ig_reissue.Finalized_Date)
                           LEFT JOIN #ytd_garn garn_ytd ON garn_ytd.pay_sheet_id = COALESCE(ps_reprint.Pay_Sheet_Id, ps.Pay_Sheet_Id, ps.Pay_Sheet_Reprint_Id)
                                                           AND garn_ytd.finalized_date = COALESCE(ig.Finalized_Date, ig_reissue.Finalized_Date)
                           LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type ON cont_type.Contract_Type_Id = proj.Contract_Type_Id
                                                                                 AND cont_type.Is_Deleted = 0
                    WHERE  (   ISNULL(@P_Ssn_From, '') = ''
                               OR @P_Ssn_From <= emp_m.SSN
                           )
                           AND (   ISNULL(@P_Ssn_To, '') = ''
                                   OR @P_Ssn_To >= emp_m.SSN
                               )
                           AND (   ISNULL(@P_Check_Number_From, '') = ''
                                   OR @P_Check_Number_From <= pp.Check_Number
                               )
                           AND (   ISNULL(@P_Check_Number_To, '') = ''
                                   OR @P_Check_Number_To >= pp.Check_Number
                               )
                           AND (   ISNULL(@P_Check_Date_From, '') = ''
                                   OR @P_Check_Date_From <= ps.Pay_Date
                               )
                           AND (   ISNULL(@P_Check_Date_To, '') = ''
                                   OR @P_Check_Date_To >= ps.Pay_Date
                               );

        --    allowances for res state, work states
        CREATE TABLE #zz_ig_employee_states
            (
                eor_employee_id BIGINT ,
                state VARCHAR(5) ,
                pay_sheet_id BIGINT ,
                info_date DATETIME
            );

        CREATE INDEX Ix1_zz_ig_employee_states
            ON #zz_ig_employee_states
            (
                eor_employee_id ,
                state
            );

        INSERT INTO #zz_ig_employee_states (   eor_employee_id ,
                                               state ,
                                               pay_sheet_id ,
                                               info_date
                                           )
                    --    res state
                    SELECT DISTINCT #tworking.eor_employee_id ,
                           #tworking.residence_state AS state ,
                           #tworking.pay_sheet_id ,
                           COALESCE(#tworking.finalized_date, #tworking.check_date) AS as_of_date
                    FROM   #tworking;

        CREATE TABLE #zz_ig_employee_state_w4
            (
                eor_employee_id BIGINT ,
                state VARCHAR(5) ,
                info_date DATETIME ,
                w4source VARCHAR(15) ,
                w4_key VARCHAR(100) ,
                w4_value VARCHAR(100)
            );

        CREATE INDEX Ix_#zz_ig_employee_state_w4
            ON #zz_ig_employee_state_w4
            (
                eor_employee_id ,
                state ,
                info_date
            );

        EXECUTE CapsPay.rp_get_allowances_for_states_records;

        UPDATE #tworking
        SET    #tworking.state_allowance = #zz_ig_employee_state_w4.w4_value
        FROM   #tworking t1
               INNER JOIN #zz_ig_employee_state_w4 ON #zz_ig_employee_state_w4.eor_employee_id = t1.eor_employee_id
                                                      AND #zz_ig_employee_state_w4.state = t1.residence_state
                                                      AND #zz_ig_employee_state_w4.info_date = COALESCE(t1.finalized_date, t1.check_date)
                                                      AND #zz_ig_employee_state_w4.w4_key IN ( 'Regular Allowances' ,
                                                                                               'Total Allowances'
                                                                                             );
        UPDATE #tworking
        SET    #tworking.state_allowance = 'Exempt'
        FROM   #tworking t1
               INNER JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state ON w4_state.Eor_Employee_Id = t1.eor_employee_id
                                                                       AND w4_state.State = t1.employee_state
        WHERE  w4_state.Internal_Param_Name = 'Exempt'
               AND Value = 'true';

        --  BUILD CHECK STUB NOTES
        SELECT *
        INTO   #tworkingclone2
        FROM   #tworking;

        UPDATE #tworking
        SET    split_payments_flag = 1
        FROM   #tworking
               INNER JOIN (   SELECT   pay_sheet_id
                              FROM     #tworkingclone2
                              WHERE    void_status <> 1
                              GROUP BY pay_sheet_id
                              HAVING   COUNT(*) > 1
                          ) c ON #tworking.pay_sheet_id = c.pay_sheet_id;

        IF @P_Show_Dd_Details = 0
            BEGIN
                UPDATE #tworking
                SET    direct_deposit_memo_amount = (   SELECT SUM(direct_deposit_amount)
                                                        FROM   #tworkingclone2
                                                        WHERE  #tworkingclone2.payment_type = 'D'
                                                               AND #tworkingclone2.pay_sheet_id = #tworking.pay_sheet_id
                                                               AND ISNULL(
                                                                             #tworkingclone2.void_status ,
                                                                             0
                                                                         ) = ISNULL(
                                                                                       #tworking.void_status ,
                                                                                       0
                                                                                   )
                                                    )
                WHERE  payment_type = 'C';

                --UPDATE #tworking
                --SET    check_stub_notes = (CASE
                --                             WHEN direct_deposit_memo_amount <> 0 THEN
                --                               CONCAT('Direct Deposit: ', #tworking.direct_deposit_memo_amount, ', ')
                --                             ELSE
                --                               ''
                --                           END)
                --WHERE  payment_type <> 'D';

                UPDATE #tworking
                SET    check_stub_notes = CONCAT(
                                                    'Split Payments, ' ,
                                                    check_stub_notes
                                                )
                WHERE  split_payments_flag = 1
                       AND payment_type = 'D';

                UPDATE #tworking
                SET    check_stub_notes = CONCAT(
                                                    'Net Check: ' ,
                                                    #tworking.check_amount,
                                                    ', ' ,
                                                    check_stub_notes
                                                )
                WHERE  payment_type = 'C';
            END;
        ELSE
            BEGIN
                WITH Ps_dd_bank_detials ( pay_sheet_id, amount, split )
                AS ( SELECT   ISNULL(t1.pay_sheet_reprint_id, t1.pay_sheet_id) AS pay_sheet_id ,
                              SUM(t1.direct_deposit_amount) AS amount ,
                              STUFF(
                                       (   SELECT CONCAT(
                                                            t2.dd_bank_name ,
                                                            ' : ' ,
                                                            t2.direct_deposit_amount,
                                                            '<br>'
                                                        )
                                           FROM   #tworkingclone2 t2
                                           WHERE  t2.pay_sheet_id = ISNULL(
                                                                              t1.pay_sheet_reprint_id ,
                                                                              t1.pay_sheet_id
                                                                          )
                                                  AND t2.payment_type = 'D'
                                                  AND t2.void_status = 0
                                           FOR XML PATH(''), TYPE
                                       ).value('.', 'VARCHAR(MAX)') ,
                                       1 ,
                                       0 ,
                                       ''
                                   ) AS split
                     FROM     #tworkingclone2 t1
                     WHERE    t1.payment_type = 'D'
                              AND void_status = 0
                     GROUP BY ISNULL(t1.pay_sheet_reprint_id, t1.pay_sheet_id)
                   )
                UPDATE #tworking
                SET    direct_deposit_memo_amount = CASE WHEN payment_type = 'D' THEN
                                                             clone.amount
                                                         ELSE 0
                                                    END ,
                       direct_deposit_split = CASE WHEN payment_type = 'C' THEN
                                                       CONCAT(
                                                                 clone.split ,
                                                                 'Net Check: ' ,
                                                                 #tworking.check_amount,
                                                                 '<br>'
                                                             )
                                                   ELSE clone.split
                                              END
                FROM   #tworking
                       INNER JOIN Ps_dd_bank_detials clone ON #tworking.pay_sheet_id = clone.pay_sheet_id;

                UPDATE #tworking
                SET    check_stub_notes = ( CASE WHEN direct_deposit_memo_amount <> 0 THEN
                                                     #tworking.direct_deposit_split
                                                 ELSE
                                                     CONCAT(
                                                               'Net Check: ' ,
                                                               #tworking.check_amount
                                                           )
                                            END
                                          )
                WHERE  payment_type = 'C';
            END;

        --To Get Deduction Row Count
        CREATE TABLE #tmp_working_pay_sheets
            (
                pay_sheet_id BIGINT ,
                pay_sheet_reprint_id BIGINT
            );

        CREATE INDEX Idx_#tmp_working_pay_sheets_pay_sheet_id
            ON #tmp_working_pay_sheets ( pay_sheet_id );

        CREATE INDEX Idx_#tmp_working_pay_sheets_pay_sheet_reprint_id
            ON #tmp_working_pay_sheets ( pay_sheet_reprint_id );

        INSERT #tmp_working_pay_sheets
               SELECT DISTINCT pay_sheet_id ,
                      pay_sheet_reprint_id
               FROM   #tworking;

        CREATE TABLE #tmp_working_pay_sheets_tc
            (
                pay_sheet_id BIGINT ,
                timecard_header_id BIGINT
            );

        INSERT #tmp_working_pay_sheets_tc
               SELECT ps.Pay_Sheet_Id ,
                      tch.Timecard_Header_Id
               FROM   CapsPay.Ps_Pay_Sheet ps
                      INNER JOIN #tmp_working_pay_sheets ON ps.Pay_Sheet_Id = #tmp_working_pay_sheets.pay_sheet_id
                      INNER JOIN CapsPay.Tc_Timecard_Header tch ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                   AND ps.Is_Deleted = 0
                                                                   AND tch.Is_Deleted = 0;

        INSERT INTO #tmp_working_pay_sheets_tc (   pay_sheet_id ,
                                                   timecard_header_id
                                               )
                    SELECT ps.Pay_Sheet_Id ,
                           tch.Timecard_Header_Id
                    FROM   CapsPay.Ps_Pay_Sheet ps
                           INNER JOIN #tmp_working_pay_sheets ON ps.Pay_Sheet_Id = #tmp_working_pay_sheets.pay_sheet_reprint_id
                           INNER JOIN CapsPay.Tc_Timecard_Header tch ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                        AND ps.Is_Deleted = 0
                                                                        AND tch.Is_Deleted = 0;

        --	ytds
        CREATE TABLE #ytd2_tax
            (
                pay_sheet_id BIGINT ,
                tax_type_id BIGINT ,
                finalized_date DATETIME ,
                tax_amount DECIMAL(18, 2)
            );

        CREATE INDEX Idx_ytd2_tax_pay_sheet_id
            ON #ytd2_tax ( pay_sheet_id );

        CREATE TABLE #ytd2_ded
            (
                pay_sheet_id BIGINT ,
                deduction_type_id BIGINT ,
                finalized_date DATETIME ,
                deduction_amount DECIMAL(18, 2)
            );

        CREATE INDEX Idx_ytd2_ded_pay_sheet_id
            ON #ytd2_ded ( pay_sheet_id );

        CREATE TABLE #ytd2_garn
            (
                pay_sheet_id BIGINT ,
                eor_employee_garnishment_id BIGINT ,
                finalized_date DATETIME ,
                garnishment_amount DECIMAL(18, 2)
            );

        CREATE INDEX Idx_ytd2_garn_pay_sheet_id
            ON #ytd2_garn ( pay_sheet_id );

        CREATE TABLE #ytd2_mtf
            (
                pay_sheet_id BIGINT ,
                eor_employee_minor_trust_fund_id BIGINT ,
                finalized_date DATETIME ,
                trust_fund_amount DECIMAL(18, 2)
            );

        CREATE INDEX Idx_ytd2_mtf_pay_sheet_id
            ON #ytd2_mtf ( pay_sheet_id );

        --	taxes
        INSERT #ytd2_tax
               SELECT   ps.Pay_Sheet_Id ,
                        tax.Tax_Type_Id ,
                        ig.Finalized_Date ,
                        SUM(tax.Amount) AS tax_amount
               FROM     CapsPay.Ps_Pay_Sheet tax_ps
                        INNER JOIN #tmp_working_pay_sheets ON tax_ps.Pay_Sheet_Id = #tmp_working_pay_sheets.pay_sheet_id
                        INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = tax_ps.Pay_Sheet_Id
                                                                     AND tch.Is_Deleted = 0
                        INNER JOIN CapsPay.Ps_Eor_Tax tax ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                                             AND tax.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group tax_ig ON tax_ig.Invoice_Group_Id = tax_ps.Invoice_Group_Id
                                                                      AND tax_ig.Is_Deleted = 0
                        INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = tax_ps.Eor_Employee_Id
                                                              -- 			AND ps.pay_date >= ps.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                              AND ps.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                  AND ig.Is_Deleted = 0
               WHERE    tax.Is_Employee_Tax = 1
                        AND tax_ps.Is_Deleted = 0
                        AND (   (   ps.Pay_Sheet_Id <> tax_ps.Pay_Sheet_Id
                                    AND tax_ig.Is_Finalized = 1
                                    AND ig.Finalized_Date >= tax_ig.Finalized_Date
                                    AND YEAR(ig.Finalized_Date) = YEAR(tax_ig.Finalized_Date)
                                    AND ps.Pay_Date >= tax_ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year					)					
                                )
                                OR ( ps.Pay_Sheet_Id = tax_ps.Pay_Sheet_Id )
                            )
               GROUP BY ps.Pay_Sheet_Id ,
                        tax.Tax_Type_Id ,
                        ig.Finalized_Date;

        --	deductions
        INSERT #ytd2_ded
               SELECT   ps.Pay_Sheet_Id ,
                        tc_ded.Deduction_Type_Id ,
                        ig.Finalized_Date ,
                        SUM(tc_ded.Amount) AS deduction_amount
               FROM     CapsPay.Tc_Timecard_Deduction tc_ded
                        INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tc_ded.Timecard_Header_Id
                                                                     AND tch.Is_Deleted = 0
                                                                     AND tc_ded.Is_Deleted = 0
                                                                     AND tc_ded.Is_Not_Taken = 0
                        INNER JOIN #tmp_working_pay_sheets_tc ON tch.Timecard_Header_Id = #tmp_working_pay_sheets_tc.timecard_header_id
                        INNER JOIN CapsPay.Ps_Pay_Sheet tc_ded_ps ON tc_ded_ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                     AND tc_ded_ps.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group tc_ded_ig ON tc_ded_ig.Invoice_Group_Id = tc_ded_ps.Invoice_Group_Id
                                                                         AND tc_ded_ig.Is_Deleted = 0
                        INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = tc_ded_ps.Eor_Employee_Id
                                                              -- 			AND ps.pay_date >= ps.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                              AND ps.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                  AND ig.Is_Deleted = 0
               WHERE    (   (   ps.Pay_Sheet_Id <> tc_ded_ps.Pay_Sheet_Id
                                AND tc_ded_ig.Is_Finalized = 1
                                AND ig.Finalized_Date >= tc_ded_ig.Finalized_Date
                                AND YEAR(ig.Finalized_Date) = YEAR(tc_ded_ig.Finalized_Date)
                                AND ps.Pay_Date >= ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year					)					
                            )
                            OR ( ps.Pay_Sheet_Id = tc_ded_ps.Pay_Sheet_Id )
                        )
               GROUP BY ps.Pay_Sheet_Id ,
                        tc_ded.Deduction_Type_Id ,
                        ig.Finalized_Date;

        --	garnishments
        INSERT #ytd2_garn
               SELECT   ps.Pay_Sheet_Id ,
                        ded.Eor_Employee_Garnishment_Id ,
                        ig.Finalized_Date ,
                        SUM(ded.Amount) AS garnishment_amount
               FROM     CapsPay.Ps_Deduction ded
                        INNER JOIN #tmp_working_pay_sheets ON ded.Pay_Sheet_Id = #tmp_working_pay_sheets.pay_sheet_id
                        INNER JOIN CapsPay.Ps_Pay_Sheet ded_ps ON ded_ps.Pay_Sheet_Id = ded.Pay_Sheet_Id
                                                                  AND ded_ps.Is_Deleted = 0
                                                                  AND ded.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ded_ig ON ded_ig.Invoice_Group_Id = ded_ps.Invoice_Group_Id
                                                                      AND ded_ig.Is_Deleted = 0
                        INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = ded_ps.Eor_Employee_Id
                                                              -- 			AND ps.pay_date >= ps.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                              AND ps.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                  AND ig.Is_Deleted = 0
               WHERE    ded.Eor_Employee_Garnishment_Id IS NOT NULL
                        AND (   (   ps.Pay_Sheet_Id <> ded_ps.Pay_Sheet_Id
                                    AND ded_ig.Is_Finalized = 1
                                    AND ded_ig.Is_Checks_Printed = 1
                                    AND ig.Finalized_Date >= ded_ig.Finalized_Date
                                    AND YEAR(ig.Finalized_Date) = YEAR(ded_ig.Finalized_Date)
                                    AND ps.Pay_Date >= ded_ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year					)					
                                )
                                OR ( ps.Pay_Sheet_Id = ded_ps.Pay_Sheet_Id )
                            )
               GROUP BY ps.Pay_Sheet_Id ,
                        ded.Eor_Employee_Garnishment_Id ,
                        ig.Finalized_Date;

        --	minor trusts
        INSERT #ytd2_mtf
               SELECT   ps.Pay_Sheet_Id ,
                        ded.Eor_Employee_Minor_Trust_Fund_Id ,
                        ig.Finalized_Date ,
                        SUM(ded.Amount) AS trust_fund_amount
               FROM     CapsPay.Ps_Deduction ded
                        INNER JOIN #tmp_working_pay_sheets ON ded.Pay_Sheet_Id = #tmp_working_pay_sheets.pay_sheet_id
                        INNER JOIN CapsPay.Ps_Pay_Sheet ded_ps ON ded_ps.Pay_Sheet_Id = ded.Pay_Sheet_Id
                                                                  AND ded_ps.Is_Deleted = 0
                                                                  AND ded.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ded_ig ON ded_ig.Invoice_Group_Id = ded_ps.Invoice_Group_Id
                                                                      AND ded_ig.Is_Deleted = 0
                        INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Eor_Employee_Id = ded_ps.Eor_Employee_Id
                                                              -- 			AND ps.pay_date >= ps.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                              AND ps.Is_Deleted = 0
                        INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                  AND ig.Is_Deleted = 0
               WHERE    ded.Eor_Employee_Minor_Trust_Fund_Id IS NOT NULL
                        AND (   (   ps.Pay_Sheet_Id <> ded_ps.Pay_Sheet_Id
                                    AND ded_ig.Is_Finalized = 1
                                    AND ded_ig.Is_Checks_Printed = 1
                                    AND ig.Finalized_Date >= ded_ig.Finalized_Date
                                    AND YEAR(ig.Finalized_Date) = YEAR(ded_ig.Finalized_Date)
                                    AND ps.Pay_Date >= ded_ps.Pay_Date -- Need to deal with the year end checks that are cut at year end for the following calender year					)					
                                )
                                OR ( ps.Pay_Sheet_Id = ded_ps.Pay_Sheet_Id )
                            )
               GROUP BY ps.Pay_Sheet_Id ,
                        ded.Eor_Employee_Minor_Trust_Fund_Id ,
                        ig.Finalized_Date;

        -- TAXES
        INSERT INTO #tmp_deduction_working (   pay_sheet_id ,
                                               ps_payment_id ,
                                               deduction_description ,
                                               current_deduction_amount ,
                                               ytd_deduction_amount
                                           )
                    SELECT ps.Pay_Sheet_Id ,
                           #tworking.ps_payment_id ,
                           tax_type.Description ,
                           tax.tax_amount AS current_deduction_amount ,
                           tax_ytd.tax_amount AS ytd_deduction_amount
                    FROM   CapsPay.Ps_Pay_Sheet ps
                           INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                     AND ig.Is_Deleted = 0
                           LEFT JOIN #ytd2_tax tax_ytd ON tax_ytd.pay_sheet_id = ps.Pay_Sheet_Id
                           INNER JOIN CapsPay.Pr_Tax_Type tax_type ON tax_type.Tax_Type_Id = tax_ytd.tax_type_id
                                                                      AND tax_type.Is_Deleted = 0
                           INNER JOIN #tworking ON #tworking.pay_sheet_id = ps.Pay_Sheet_Id
                                                   AND #tworking.void_status = 0
                           LEFT JOIN (   SELECT   tch.Pay_Sheet_Id ,
                                                  ISNULL(tcha.Is_Void_Check, 0) AS is_void_check ,
                                                  tax.Tax_Type_Id ,
                                                  SUM(tax.Amount) AS tax_amount
                                         FROM     #tmp_working_pay_sheets
                                                  INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = #tmp_working_pay_sheets.pay_sheet_id
                                                                                               AND tch.Is_Deleted = 0
                                                  INNER JOIN CapsPay.Ps_Eor_Tax tax ON tch.Timecard_Header_Id = tax.Timecard_Header_Id
                                                                                       AND tax.Is_Deleted = 0
                                                  LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                                                AND tch.Is_Deleted = 0
                                         WHERE    tax.Is_Employee_Tax = 1
                                         GROUP BY tch.Pay_Sheet_Id ,
                                                  ISNULL(tcha.Is_Void_Check, 0) ,
                                                  tax.Tax_Type_Id
                                     ) tax ON tax.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                              AND tax.Tax_Type_Id = tax_ytd.tax_type_id
                                              AND tax.is_void_check = #tworking.void_status;

        -- DEDUCTIONS
        INSERT INTO #tmp_deduction_working (   pay_sheet_id ,
                                               ps_payment_id ,
                                               deduction_description ,
                                               current_deduction_amount ,
                                               ytd_deduction_amount
                                           )
                    SELECT DISTINCT #tworking.pay_sheet_id ,
                           #tworking.ps_payment_id ,
                           ded_type.Description ,
                           ded.deduction_amount AS current_deduction_amount ,
                           ded_ytd.deduction_amount AS ytd_deduction_amount
                    FROM   CapsPay.Ps_Pay_Sheet ps
                           INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                     AND ig.Is_Deleted = 0
                           LEFT JOIN #ytd2_ded ded_ytd ON ded_ytd.pay_sheet_id = ps.Pay_Sheet_Id
                           INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON ded_type.Deduction_Type_Id = ded_ytd.deduction_type_id
                                                                            AND ded_type.Is_Deleted = 0
                           INNER JOIN #tworking ON ps.Pay_Sheet_Id IN ( #tworking.pay_sheet_id ,
                                                                        #tworking.pay_sheet_reprint_id
                                                                      )
                                                   AND #tworking.void_status = 0
                           LEFT JOIN (   SELECT   tch.Pay_Sheet_Id ,
                                                  ISNULL(tcha.Is_Void_Check, 0) AS is_void_check ,
                                                  tc_ded.Deduction_Type_Id ,
                                                  SUM(tc_ded.Amount) AS deduction_amount
                                         FROM     CapsPay.Tc_Timecard_Header tch
                                                  INNER JOIN #tmp_working_pay_sheets_tc ON tch.Timecard_Header_Id = #tmp_working_pay_sheets_tc.timecard_header_id
                                                  INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON tc_ded.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                                     AND tc_ded.Is_Deleted = 0
                                                                                                     AND tc_ded.Is_Not_Taken = 0
                                                  LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                                                AND tcha.Is_Deleted = 0
                                         GROUP BY tch.Pay_Sheet_Id ,
                                                  ISNULL(tcha.Is_Void_Check, 0) ,
                                                  tc_ded.Deduction_Type_Id
                                     ) ded ON ded.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                              AND ded.Deduction_Type_Id = ded_ytd.deduction_type_id
                                              AND ded.is_void_check = #tworking.void_status;

        -- GARNISHMENT
        INSERT INTO #tmp_deduction_working (   pay_sheet_id ,
                                               ps_payment_id ,
                                               deduction_description ,
                                               current_deduction_amount ,
                                               ytd_deduction_amount
                                           )
                    SELECT ps.Pay_Sheet_Id ,
                           #tworking.ps_payment_id ,
                           CONCAT(
                                     garn_type.Garnishment_Type ,
                                     ' - ' ,
                                     COALESCE(CASE WHEN eor_garn.Case_Identifier = '' THEN
                                                       NULL
                                                   ELSE
                                                       eor_garn.Case_Identifier
                                              END, CASE WHEN eor_garn.Order_Identifier = '' THEN
                                                            NULL
                                                        ELSE
                                                            eor_garn.Order_Identifier
                                                   END, CASE WHEN eor_garn.Identifier = '' THEN
                                                                 NULL
                                                             ELSE
                                                                 eor_garn.Identifier
                                                        END)
                                 ) AS deduction_description ,
                           ded.garnishment_amount AS current_deduction_amount ,
                           ded_ytd.garnishment_amount AS ytd_deduction_amount
                    FROM   CapsPay.Ps_Pay_Sheet ps
                           INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                     AND ig.Is_Deleted = 0
                           INNER JOIN #tworking ON #tworking.pay_sheet_id = ps.Pay_Sheet_Id
                           LEFT JOIN #ytd2_garn ded_ytd ON ded_ytd.pay_sheet_id = ps.Pay_Sheet_Id
                           INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eor_garn ON eor_garn.Eor_Employee_Garnishment_Id = ded_ytd.eor_employee_garnishment_id
                                                                                      AND eor_garn.Is_Deleted = 0
                           LEFT JOIN CapsPay.Pr_Garnishment_Type garn_type ON garn_type.Garnishment_Type_Id = garn_type.Garnishment_Type_Id
                                                                              AND garn_type.Is_Deleted = 0
                           LEFT JOIN (   SELECT   ded.Pay_Sheet_Id ,
                                                  IIF(
                                                      ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL ,
                                                      1 ,
                                                      0) AS is_void_check ,
                                                  ded.Eor_Employee_Garnishment_Id ,
                                                  SUM(ded.Amount) AS garnishment_amount
                                         FROM     CapsPay.Ps_Deduction ded
                                                  INNER JOIN #tmp_working_pay_sheets ON #tmp_working_pay_sheets.pay_sheet_id = ded.Pay_Sheet_Id
                                         WHERE    ded.Is_Deleted = 0
                                                  AND CAST(ded.Eor_Employee_Garnishment_Id AS BIT) <> 0
                                         GROUP BY ded.Pay_Sheet_Id ,
                                                  IIF(
                                                      ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL ,
                                                      1 ,
                                                      0) ,
                                                  ded.Eor_Employee_Garnishment_Id
                                     ) ded ON ded.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                              AND ded.Eor_Employee_Garnishment_Id = ded_ytd.eor_employee_garnishment_id
                                              AND ded.is_void_check = #tworking.void_status;

        -- TRUST FUND
        INSERT INTO #tmp_deduction_working (   pay_sheet_id ,
                                               ps_payment_id ,
                                               deduction_description ,
                                               current_deduction_amount ,
                                               ytd_deduction_amount
                                           )
                    SELECT ps.Pay_Sheet_Id ,
                           #tworking.ps_payment_id ,
                           CONCAT(
                                     'Trust Fund' ,
                                     ' - ' ,
                                     CASE WHEN COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name) = '' THEN
                                              NULL
                                          ELSE
                                              COALESCE(vendor2.Vendor_Name, vendor.Vendor_Name)
                                     END
                                 ) AS deduction_description ,
                           ded.trust_fund_amount AS current_deduction_amount ,
                           ded_ytd.trust_fund_amount AS ytd_deduction_amount
                    FROM   CapsPay.Ps_Pay_Sheet ps
                           INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                     AND ig.Is_Deleted = 0
                           INNER JOIN #tworking ON #tworking.pay_sheet_id = ps.Pay_Sheet_Id
                           LEFT JOIN #ytd2_mtf ded_ytd ON ded_ytd.pay_sheet_id = ps.Pay_Sheet_Id
                           INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eor_mtf ON eor_mtf.Eor_Employee_Minor_Trust_Fund_Id = ded_ytd.eor_employee_minor_trust_fund_id
                                                                                          AND eor_mtf.Is_Deleted = 0
                           LEFT JOIN CapsPay.Pr_Vendor vendor ON eor_mtf.Pr_Vendor_Id = vendor.Pr_Vendor_Id
                                                                 AND vendor.Is_Deleted = 0
                           LEFT JOIN CapsPay.Pr_Vendor vendor2 ON eor_mtf.Pr_Vendor2_Id = vendor2.Pr_Vendor_Id
                                                                  AND vendor2.Is_Deleted = 0
                           LEFT JOIN (   SELECT   ded.Pay_Sheet_Id ,
                                                  IIF(
                                                      ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL ,
                                                      1 ,
                                                      0) AS is_void_check ,
                                                  ded.Eor_Employee_Minor_Trust_Fund_Id ,
                                                  SUM(ded.Amount) AS trust_fund_amount
                                         FROM     CapsPay.Ps_Deduction ded
                                                  INNER JOIN #tmp_working_pay_sheets ON #tmp_working_pay_sheets.pay_sheet_id = ded.Pay_Sheet_Id
                                         WHERE    ded.Is_Deleted = 0
                                                  AND CAST(ded.Eor_Employee_Minor_Trust_Fund_Id AS BIT) <> 0
                                         GROUP BY ded.Pay_Sheet_Id ,
                                                  IIF(
                                                      ded.Ps_Deduction_Adjustment_From_Id IS NOT NULL ,
                                                      1 ,
                                                      0) ,
                                                  ded.Eor_Employee_Minor_Trust_Fund_Id
                                     ) ded ON ded.Pay_Sheet_Id = ps.Pay_Sheet_Id
                                              AND ded.Eor_Employee_Minor_Trust_Fund_Id = ded_ytd.eor_employee_minor_trust_fund_id
                                              AND ded.is_void_check = #tworking.void_status;

        -- Modified to display all the deductions on the check.	
        IF ( ISNULL(@P_Display_Deductions, 1) = 1 )
            UPDATE #tworking
            SET    deduction_rows = (   SELECT COUNT(*)
                                        FROM   #tmp_deduction_working
                                        WHERE  pay_sheet_id = #tworking.pay_sheet_id
                                               AND current_deductions != 0.00
                                               AND ps_payment_id = #tworking.ps_payment_id
                                               AND (   ( ISNULL(
                                                                   @P_Display_Deductions ,
                                                                   1
                                                               ) = 1
                                                       )
                                                       OR (   ISNULL(
                                                                        @P_Display_Deductions ,
                                                                        1
                                                                    ) = 0
                                                              AND ISNULL(
                                                                            current_deduction_amount ,
                                                                            0
                                                                        ) <> 0
                                                          )
                                                   )
                                               AND (   separate_expense_check_flag IS NULL
                                                       OR separate_expense_check_flag = 0
                                                   ) -- Don't print any deductions if it is a seperate expense check
                                    );
        ELSE
            UPDATE #tworking
            SET    deduction_rows = (   SELECT COUNT(*)
                                        FROM   #tmp_deduction_working
                                        WHERE  pay_sheet_id = #tworking.pay_sheet_id
                                               AND current_deductions != 0.00
                                               AND ps_payment_id = #tworking.ps_payment_id
                                               AND (   ( ISNULL(
                                                                   @P_Display_Deductions ,
                                                                   1
                                                               ) = 1
                                                       )
                                                       OR (   ISNULL(
                                                                        @P_Display_Deductions ,
                                                                        1
                                                                    ) = 0
                                                              AND ISNULL(
                                                                            current_deduction_amount ,
                                                                            0
                                                                        ) <> 0
                                                          )
                                                   )
                                               AND (   separate_expense_check_flag IS NULL
                                                       OR separate_expense_check_flag = 0
                                                   ) -- Don't print any deductions if it is a seperate expense check
                                    );

        -- To Get Earnings Row Count 
        INSERT INTO #tmp_earnings_working (   pay_sheet_id ,
                                              ps_payment_id ,
                                              void_status ,
                                              work_start_date ,
                                              work_end_date ,
                                              union_number ,
                                              work_state ,
                                              earnings_description ,
                                              units ,
                                              pen_units ,
                                              rate ,
                                              earnings_amount ,
                                              is_vacation ,
                                              is_holiday ,
                                              is_features
                                          )
                    SELECT tcg.Pay_Sheet_Id ,
                           #tworking.ps_payment_id ,
                           ISNULL(tcha.Is_Void_Check, 0) AS void_status ,
                           tcg.Work_Start_Date ,
                           tcg.Work_End_Date ,
                           Union_Id AS union_number ,
                           tcg.Work_State ,
                           CONCAT(RTRIM(tcg.occ_desc), ' - ', pt.Description) AS earnings_description ,
                           tcg.pay_units AS units ,
                           tcg.pension_hours AS pen_units ,
                           tcg.pay_rate AS rate ,
                           tcg.pay_amount AS earnings_amount ,
                           ISNULL(pt.Is_Vacation, 0) AS is_vacation ,
                           ISNULL(pt.Is_Holiday, 0) AS is_holiday ,
                           #tworking.is_features
                    FROM   #tmp_gross_lines tcg
                           INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcg.Timecard_Header_Id
                                                                        AND tch.Is_Deleted = 0
                           LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                         AND tcha.Is_Deleted = 0
                           INNER JOIN #tworking ON #tworking.pay_sheet_id = tcg.Pay_Sheet_Id
                                                   AND #tworking.void_status = ISNULL(
                                                                                         tcha.Is_Void_Check ,
                                                                                         0
                                                                                     )
                           INNER JOIN CapsPay.Pr_Pay_Type pt ON tcg.Pay_Type_Id = pt.Pay_Type_Id
                                                                AND pt.Is_Deleted = 0
                    WHERE  (   #tworking.separate_expense_check_flag IS NULL
                               OR (   #tworking.separate_expense_check_flag = 1
                                      AND (   tcg.Is_Expense = 1
                                              AND tcg.Is_Taxable = 0
                                          )
                                  )
                               OR (   #tworking.separate_expense_check_flag = 0
                                      AND NOT (   tcg.Is_Expense = 1
                                                  AND tcg.Is_Taxable = 0
                                              )
                                  )
                           );

        UPDATE #tworking
        SET    earnings_rows = e.rec_count ,
               earnings_total_units = e.units ,
               earnings_total_pen_units = e.pen_units ,
               earnings_total_amount = e.earnings_amount
        FROM   #tworking
               INNER JOIN (   SELECT   pay_sheet_id ,
                                       ps_payment_id ,
                                       void_status ,
                                       SUM(units) AS units ,
                                       SUM(pen_units) AS pen_units ,
                                       SUM(earnings_amount) AS earnings_amount ,
                                       COUNT(*) AS rec_count ,
                                       CASE WHEN MAX(is_features) = 0
                                                 AND @P_Show_Dd_Details = 1 THEN
                                                NULL
                                            ELSE
                                           (   SELECT COUNT(stapd.Processeed_History_Id)
                                               FROM   CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                                                      INNER JOIN (   SELECT   stapd.Eor_Employee_Id ,
                                                                              stapd.Client_Id ,
                                                                              Work_State ,
                                                                              City ,
                                                                              MAX(stapd.Processeed_History_Id) AS processeed_history_id
                                                                     FROM     CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                                                                              INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.Eor_Employee_Id = stapd.Eor_Employee_Id
                                                                              INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = sheet.Invoice_Group_Id
                                                                                                                        AND ig.Client_Id = stapd.Client_Id
                                                                     WHERE    sheet.Is_Deleted = 0
                                                                              AND ig.Is_Deleted = 0
                                                                              AND sheet.Pay_Sheet_Id = #tmp_earnings_working.pay_sheet_id
                                                                              AND stapd.Is_Eligible = 1
                                                                              AND stapd.Last_Run_Date <= sheet.Pay_Date
                                                                     GROUP BY stapd.Eor_Employee_Id ,
                                                                              stapd.Client_Id ,
                                                                              Work_State ,
                                                                              City
                                                                 ) t1 ON t1.processeed_history_id = stapd.Processeed_History_Id
                                           )
                                       END AS accrual_count
                              FROM     #tmp_earnings_working
                              GROUP BY pay_sheet_id ,
                                       ps_payment_id ,
                                       void_status
                          ) e ON #tworking.pay_sheet_id = e.pay_sheet_id
                                 AND #tworking.ps_payment_id = e.ps_payment_id
                                 AND #tworking.void_status = e.void_status;



        IF OBJECT_ID('tempdb..#tresultdedrows') IS NOT NULL
            DROP TABLE #tresultdedrows;

        CREATE TABLE #tresultdedrows
            (
                Sort_order DECIMAL(5, 2) ,
                Pay_sheet_id BIGINT ,
                Deduction_description VARCHAR(100) ,
                Current_deduction_amount DECIMAL(18, 2) ,
                Ytd_deduction_amount DECIMAL(18, 2) ,
                Is_ytd SMALLINT
            );





        IF OBJECT_ID('tempdb..#paysheetlistforearningrows') IS NOT NULL
            DROP TABLE #paysheetlistforearningrows;

        SELECT DISTINCT ROW_NUMBER() OVER ( ORDER BY pay_sheet_id ,
                                                     separate_expense_check_flag ,
                                                     void_status ,
                                                     check_page
                                          ) AS rownum ,
               *
        INTO   #paysheetlistforearningrows
        FROM   (   SELECT DISTINCT pay_sheet_id ,
                          separate_expense_check_flag ,
                          void_status ,
                          check_page
                   FROM   #tworking
               ) AS a;

        IF OBJECT_ID('tempdb..#bmpfeaturesearnings') IS NOT NULL
            DROP TABLE #bmpfeaturesearnings;

        CREATE TABLE #bmpfeaturesearnings
            (
                id INT ,
                work_start_date DATE ,
                work_end_date DATE ,
                union_number VARCHAR(50) ,
                work_state VARCHAR(20) ,
                sort_order SMALLINT ,
                earnings_description VARCHAR(128) ,
                tk1_name VARCHAR(50) ,
                tk1_val VARCHAR(250) ,
                units DECIMAL(18, 2) ,
                pen_units DECIMAL(18, 2) ,
                rate DECIMAL(20, 6) ,
                is_hide_rate SMALLINT ,
                earnings_amount DECIMAL(20, 6) ,
                is_accrual TINYINT
                    DEFAULT '0' ,
                pay_date DATE ,
                work_state1 VARCHAR(50) ,
                city1 VARCHAR(100) ,
                hours1 DECIMAL(8, 2) ,
                work_state2 VARCHAR(50) ,
                city2 VARCHAR(100) ,
                hours2 DECIMAL(8, 2) ,
                work_state3 VARCHAR(50) ,
                city3 VARCHAR(100) ,
                hours3 DECIMAL(8, 2) ,
                paysheetid INT
            );

        DECLARE @elist INT = 1;
        DECLARE @earn_pay_sheet_id INT;
        DECLARE @earn_is_sep_exp_check BIT;
        DECLARE @earn_void_status BIT;
        DECLARE @earn_return_rows SMALLINT;
        DECLARE @earn_check_page INT;

        IF (   @P_Is_Bmp = 1
               OR @P_Is_Features_Checks = 1
           )
            BEGIN
                WHILE ( @elist <= (   SELECT COUNT(*)
                                      FROM   #paysheetlistforearningrows
                                  )
                      )
                    BEGIN
                        SELECT @earn_pay_sheet_id = pay_sheet_id ,
                               @earn_is_sep_exp_check = separate_expense_check_flag ,
                               @earn_void_status = @earn_void_status ,
                               @earn_return_rows = @earn_return_rows ,
                               @earn_check_page = check_page
                        FROM   #paysheetlistforearningrows
                        WHERE  rownum = @elist;
                        IF ( @P_Is_Bmp = 1 )
                            BEGIN
                                INSERT INTO #bmpfeaturesearnings (   id ,
                                                                     work_start_date ,
                                                                     work_end_date ,
                                                                     union_number ,
                                                                     work_state ,
                                                                     sort_order ,
                                                                     earnings_description ,
                                                                     tk1_name ,
                                                                     tk1_val ,
                                                                     units ,
                                                                     pen_units ,
                                                                     rate ,
                                                                     is_hide_rate ,
                                                                     earnings_amount ,
                                                                     is_accrual ,
                                                                     pay_date ,
                                                                     work_state1 ,
                                                                     city1 ,
                                                                     hours1 ,
                                                                     work_state2 ,
                                                                     city2 ,
                                                                     hours2 ,
                                                                     work_state3 ,
                                                                     city3 ,
                                                                     hours3
                                                                 )
                                EXEC CapsPay.rp_print_pr_checks_earnings_bmp @P_Pay_Sheet_Id = @earn_pay_sheet_id ,                  -- bigint
                                                                             @P_Is_Separate_Expense_Check = @earn_is_sep_exp_check , -- bit
                                                                             @P_Void_Status = @earn_void_status ,                    -- int
                                                                             @P_Return_Rows = 10000 ,                                -- bigint
                                                                             @P_Check_Page = 1;                                      -- bigint
                            END;
                        ELSE
                            BEGIN
                                INSERT INTO #bmpfeaturesearnings (   id ,
                                                                     work_start_date ,
                                                                     work_end_date ,
                                                                     union_number ,
                                                                     work_state ,
                                                                     sort_order ,
                                                                     earnings_description ,
                                                                     tk1_name ,
                                                                     tk1_val ,
                                                                     units ,
                                                                     pen_units ,
                                                                     rate ,
                                                                     is_hide_rate ,
                                                                     earnings_amount ,
                                                                     is_accrual ,
                                                                     pay_date ,
                                                                     work_state1 ,
                                                                     city1 ,
                                                                     hours1 ,
                                                                     work_state2 ,
                                                                     city2 ,
                                                                     hours2 ,
                                                                     work_state3 ,
                                                                     city3 ,
                                                                     hours3
                                                                 )
                                EXEC CapsPay.rp_print_pr_checks_features_earnings @P_Pay_Sheet_Id = @earn_pay_sheet_id ,                  -- bigint
                                                                                  @P_Is_Separate_Expense_Check = @earn_is_sep_exp_check , -- bit
                                                                                  @P_Void_Status = @earn_void_status ,                    -- int
                                                                                  @P_Return_Rows = 10000 ,                                -- bigint
                                                                                  @P_Check_Page = 1;                                      -- bigint
                            END;

                        UPDATE #bmpfeaturesearnings
                        SET    paysheetid = @earn_pay_sheet_id
                        WHERE  paysheetid IS NULL;
                        SET @elist = @elist + 1;
                    END;
            END;

        UPDATE tp
        SET    tp.earnings_rows = a.er
        FROM   #tworking tp
               JOIN (   SELECT   t.pay_sheet_id ,
                                 COUNT(DISTINCT er.id) AS er
                        FROM     #tworking t
                                 JOIN #bmpfeaturesearnings er ON t.pay_sheet_id = er.paysheetid
                        WHERE    er.is_accrual = 0
                        GROUP BY t.pay_sheet_id
                    ) AS a ON a.pay_sheet_id = tp.pay_sheet_id;


        SET @elist = 1;
        WHILE ( @elist <= (   SELECT COUNT(*)
                              FROM   #paysheetlistforearningrows
                          )
              )
            BEGIN
                SELECT @earn_pay_sheet_id = pay_sheet_id ,
                       @earn_is_sep_exp_check = separate_expense_check_flag ,
                       @earn_void_status = @earn_void_status ,
                       @earn_return_rows = @earn_return_rows ,
                       @earn_check_page = check_page
                FROM   #paysheetlistforearningrows
                WHERE  rownum = @elist;

                INSERT INTO #tresultdedrows (   Sort_order ,
                                                Pay_sheet_id ,
                                                Deduction_description ,
                                                Current_deduction_amount ,
                                                Ytd_deduction_amount
                                            )
                EXEC CapsPay.rp_print_pr_checks_deductions @P_Pay_Sheet_Id = @earn_pay_sheet_id ,
                                                           @P_Is_Separate_Expense_Check = @earn_is_sep_exp_check ,
                                                           @P_Void_Status = @earn_void_status ,
                                                           @P_Return_Rows = 100000 ,
                                                           @P_Check_Page = 1 ,
                                                           @P_Column = 1 ,
                                                           @P_Display_Deductions = 1;

                SET @elist = @elist + 1;
            END;


        UPDATE tp
        SET    tp.deduction_rows = a.dedcount
        FROM   #tworking tp
               JOIN (   SELECT   Pay_sheet_id ,
                                 COUNT(Pay_sheet_id) AS dedcount
                        FROM     #tresultdedrows
                        GROUP BY Pay_sheet_id
                    ) AS a ON a.pay_sheet_id = tp.pay_sheet_id;


        -- To Get Fringe Row Count
        INSERT INTO #tmp_fringe_working (   tc_fringe_id ,
                                            pay_sheet_id ,
                                            ps_payment_id ,
                                            void_status ,
                                            is_holiday ,
                                            holiday_accrual_amount ,
                                            fringe_Sub_Type ,
                                            is_Bill_To_Client ,
                                            is_display_employer_contributions
                                        )
                    SELECT tcf.Tc_Fringe_Id ,
                           ps.Pay_Sheet_Id ,
                           #tworking.ps_payment_id ,
                           ISNULL(tcha.Is_Void_Check, 0) AS void_status ,
                           ISNULL(frt.Is_Holiday, 0) AS is_holiday ,
                           ( CASE WHEN frt.Is_Holiday = 1 THEN
                                      tcf.Fringe_Amount
                                  ELSE 0
                             END
                           ) AS holiday_accrual_amount ,
                           frt.Fringe_Sub_Type ,
                           frl.Is_Bill_To_Client ,
                           conr.Is_Display_Employer_Contributions
                    FROM   CapsPay.Tc_Fringe tcf
                           INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.Timecard_Day_Id = tcf.Timecard_Day_Id
                                                                     AND tcd.Is_Deleted = 0
                                                                     AND tcf.Is_Deleted = 0
                           INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Timecard_Header_Id = tcf.Timecard_Header_Id
                                                                        AND tch.Is_Deleted = 0
                           LEFT JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.Timecard_Header_Id = tch.Timecard_Header_Id
                                                                                   AND tcha.Is_Deleted = 0
                           INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Pay_Sheet_Id = tch.Pay_Sheet_Id
                                                                 AND ps.Is_Deleted = 0
                           INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.Invoice_Group_Id = ps.Invoice_Group_Id
                                                                     AND ig.Is_Deleted = 0
                           INNER JOIN #tworking ON #tworking.pay_sheet_id = ps.Pay_Sheet_Id
                                                   AND #tworking.void_status = ISNULL(
                                                                                         tcha.Is_Void_Check ,
                                                                                         0
                                                                                     )
                           INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.Fr_Fringe_Line_Id = tcf.Fr_Fringe_Line_Id
                                                                    AND frl.Is_Deleted = 0
                           INNER JOIN CapsPay.Fr_Fringe_Type frt ON frt.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
                                                                    AND frt.Is_Deleted = 0
                           INNER JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.Schedule_Occupation_Id = tcf.Schedule_Occupation_Id
                                                                                 AND schedocc.Is_Deleted = 0
                           INNER JOIN CapsPay.Hg_Schedule sched ON sched.Schedule_Id = schedocc.Schedule_Id
                                                                   AND sched.Is_Deleted = 0
                           INNER JOIN CapsPay.Hg_Union_Contract uncont ON uncont.Union_Contract_Id = sched.Union_Contract_Id
                                                                          AND uncont.Is_Deleted = 0
                           INNER JOIN CapsPay.Hg_Contract conr ON conr.Contract_Id = uncont.Contract_Id
                                                                  AND conr.Is_Deleted = 0;

        UPDATE #tworking
        SET    note_vacation_paid = 'Pay'
        FROM   #tworking
               INNER JOIN (   SELECT   pay_sheet_id ,
                                       ps_payment_id ,
                                       void_status ,
                                       SUM(is_vacation) AS vacation_count
                              FROM     #tmp_earnings_working
                              GROUP BY pay_sheet_id ,
                                       ps_payment_id ,
                                       void_status
                          ) e ON #tworking.pay_sheet_id = e.pay_sheet_id
                                 AND #tworking.ps_payment_id = e.ps_payment_id
                                 AND #tworking.void_status = e.void_status
        WHERE  e.vacation_count > 1;

        UPDATE #tworking
        SET    note_holiday_paid = holiday_accrual_amount
        FROM   #tworking
               INNER JOIN (   SELECT   pay_sheet_id ,
                                       ps_payment_id ,
                                       MAX(void_status) AS void_status ,
                                       COUNT(*) AS rec_count ,
                                       SUM(is_holiday) AS holiday_count ,
                                       SUM(holiday_accrual_amount) AS holiday_accrual_amount
                              FROM     #tmp_fringe_working
                              GROUP BY pay_sheet_id ,
                                       ps_payment_id --,
                          --void_status
                          ) e ON #tworking.pay_sheet_id = e.pay_sheet_id
                                 AND #tworking.ps_payment_id = e.ps_payment_id
                                 AND #tworking.void_status = e.void_status
        WHERE  e.holiday_count > 1;

        UPDATE #tworking
        SET    contributions_rows = rec_count
        FROM   #tworking
               INNER JOIN (   SELECT   c.pay_sheet_id ,
                                       c.ps_payment_id ,
                                       COUNT(*) AS rec_count
                              FROM     (   SELECT   pay_sheet_id ,
                                                    ps_payment_id ,
                                                    fringe_Sub_Type
                                           FROM     #tmp_fringe_working
                                           WHERE    is_Bill_To_Client = 1
                                                    AND is_display_employer_contributions = 1
                                           GROUP BY pay_sheet_id ,
                                                    ps_payment_id ,
                                                    fringe_Sub_Type
                                       ) c
                              GROUP BY c.pay_sheet_id ,
                                       c.ps_payment_id
                          ) e ON #tworking.pay_sheet_id = e.pay_sheet_id
                                 AND #tworking.ps_payment_id = e.ps_payment_id;

        IF @P_Show_Dd_Details = 0
            UPDATE #tworking
            SET    check_stub_notes = CONCAT(
                                                check_stub_notes ,
                                                'Vacation: ' ,
                                                note_vacation_paid ,
                                                ', Holiday: ' ,
                                                note_holiday_paid
                                            );
        ELSE
            UPDATE #tworking
            SET    check_stub_notes = CONCAT(
                                                check_stub_notes ,
                                                CASE WHEN note_vacation_paid = 'None' THEN
                                                         ''
                                                     ELSE
                                                         CONCAT(
                                                                   'Vacation: ' ,
                                                                   note_vacation_paid
                                                               )
                                                END,
                                                CASE WHEN note_vacation_paid != 'None'
                                                          AND note_holiday_paid != 'None' THEN
                                                         ', '
                                                     ELSE ''
                                                END,
                                                CASE WHEN note_holiday_paid != 'None' THEN
                                                         CONCAT(
                                                                   'Holiday: ' ,
                                                                   note_holiday_paid
                                                               )
                                                     ELSE ''
                                                END
                                            )
            WHERE  note_vacation_paid != 'None'
                   OR note_holiday_paid != 'None';

        -- Update check pages
        SET @V_Earnings_Rows_Per_Page = 15;
        SET @V_Deduction_Rows_Per_Page = 20;
        SET @V_Contribution_Rows_Per_Page = 5;

        UPDATE #tworking
        SET    check_page = 1 ,
               check_pages_total = ( CASE WHEN ( CEILING(ROUND(
                                                                  ( earnings_rows
                                                                    / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                                  ) ,
                                                                  2
                                                              )
                                                        ) > CEILING(ROUND(
                                                                             ( deduction_rows
                                                                               / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                             ) ,
                                                                             2
                                                                         )
                                                                   )
                                               ) THEN
                                              IIF(( CEILING(ROUND(
                                                                     ( earnings_rows
                                                                       / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                                     ) ,
                                                                     2
                                                                 )
                                                           )
                                                  ) > CEILING(ROUND(
                                                                       ( ISNULL(
                                                                                   contributions_rows ,
                                                                                   0
                                                                               )
                                                                         / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                       ) ,
                                                                       2
                                                                   )
                                                             ) ,
                                                  ( CEILING(ROUND(
                                                                     ( earnings_rows
                                                                       / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                                     ) ,
                                                                     2
                                                                 )
                                                           )
                                                  ) ,
                                                  CEILING(ROUND(
                                                                   ( ISNULL(
                                                                               contributions_rows ,
                                                                               0
                                                                           )
                                                                     / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                   ) ,
                                                                   2
                                                               )
                                                         ))
                                          ELSE
                                              IIF(( CEILING(ROUND(
                                                                     ( deduction_rows
                                                                       / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                     ) ,
                                                                     2
                                                                 )
                                                           )
                                                  ) > CEILING(ROUND(
                                                                       ( ISNULL(
                                                                                   contributions_rows ,
                                                                                   0
                                                                               )
                                                                         / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                       ) ,
                                                                       2
                                                                   )
                                                             ) ,
                                                  ( CEILING(ROUND(
                                                                     ( deduction_rows
                                                                       / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                     ) ,
                                                                     2
                                                                 )
                                                           )
                                                  ) ,
                                                  CEILING(ROUND(
                                                                   ( ISNULL(
                                                                               contributions_rows ,
                                                                               0
                                                                           )
                                                                     / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                   ) ,
                                                                   2
                                                               )
                                                         ))
                                     END
                                   )
        WHERE  ISNULL(split_payments_flag, 0) = 0;

        UPDATE t
        SET    t.check_page = tp.check_page ,
               t.check_pages_total = tp.check_pages_total
        FROM   #tworking t
               JOIN (   SELECT idtable ,
                               ROW_NUMBER() OVER ( PARTITION BY idclient ,
                                                                eor_employee_id ,
                                                                pay_sheet_id
                                                   ORDER BY ps_payment_id
                                                 ) AS check_page ,
                               ( CASE WHEN ( CEILING(ROUND(
                                                              ( earnings_rows
                                                                / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                              ) ,
                                                              2
                                                          )
                                                    ) > CEILING(ROUND(
                                                                         ( deduction_rows
                                                                           / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                         ) ,
                                                                         2
                                                                     )
                                                               )
                                           ) THEN
                                          IIF(( CEILING(ROUND(
                                                                 ( earnings_rows
                                                                   / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                                 ) ,
                                                                 2
                                                             )
                                                       )
                                              ) > CEILING(ROUND(
                                                                   ( ISNULL(
                                                                               contributions_rows ,
                                                                               0
                                                                           )
                                                                     / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                   ) ,
                                                                   2
                                                               )
                                                         ) ,
                                              ( CEILING(ROUND(
                                                                 ( earnings_rows
                                                                   / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                                 ) ,
                                                                 2
                                                             )
                                                       )
                                              ) ,
                                              CEILING(ROUND(
                                                               ( ISNULL(
                                                                           contributions_rows ,
                                                                           0
                                                                       )
                                                                 / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                               ) ,
                                                               2
                                                           )
                                                     ))
                                      ELSE
                                          IIF(( CEILING(ROUND(
                                                                 ( deduction_rows
                                                                   / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                 ) ,
                                                                 2
                                                             )
                                                       )
                                              ) > CEILING(ROUND(
                                                                   ( ISNULL(
                                                                               contributions_rows ,
                                                                               0
                                                                           )
                                                                     / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                   ) ,
                                                                   2
                                                               )
                                                         ) ,
                                              ( CEILING(ROUND(
                                                                 ( deduction_rows
                                                                   / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                 ) ,
                                                                 2
                                                             )
                                                       )
                                              ) ,
                                              CEILING(ROUND(
                                                               ( ISNULL(
                                                                           contributions_rows ,
                                                                           0
                                                                       )
                                                                 / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                               ) ,
                                                               2
                                                           )
                                                     ))
                                 END
                               ) AS check_pages_total
                        FROM   #tworking
                        WHERE  ISNULL(split_payments_flag, 0) = 1
                    ) AS tp ON tp.idtable = t.idtable
        WHERE  ISNULL(split_payments_flag, 0) = 1
               AND @P_Is_Bmp = 0
               AND @P_Is_Features_Checks = 0;

        UPDATE t
        SET    t.check_page = tp.check_page ,
               t.check_pages_total = tp.check_pages_total
        FROM   #tworking t
               JOIN (   SELECT idtable ,
                               DENSE_RANK() OVER ( PARTITION BY idclient ,
                                                                eor_employee_id ,
                                                                pay_sheet_id
                                                   ORDER BY IIF(
                                                                payment_type = 'D' ,
                                                                1 ,
                                                                2)
                                                 ) AS check_page ,
                               ( CASE WHEN ( CEILING(ROUND(
                                                              ( earnings_rows
                                                                / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                              ) ,
                                                              2
                                                          )
                                                    ) > CEILING(ROUND(
                                                                         ( deduction_rows
                                                                           / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                         ) ,
                                                                         2
                                                                     )
                                                               )
                                           ) THEN
                                          IIF(( CEILING(ROUND(
                                                                 ( earnings_rows
                                                                   / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                                 ) ,
                                                                 2
                                                             )
                                                       )
                                              ) > CEILING(ROUND(
                                                                   ( ISNULL(
                                                                               contributions_rows ,
                                                                               0
                                                                           )
                                                                     / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                   ) ,
                                                                   2
                                                               )
                                                         ) ,
                                              ( CEILING(ROUND(
                                                                 ( earnings_rows
                                                                   / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)
                                                                 ) ,
                                                                 2
                                                             )
                                                       )
                                              ) ,
                                              CEILING(ROUND(
                                                               ( ISNULL(
                                                                           contributions_rows ,
                                                                           0
                                                                       )
                                                                 / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                               ) ,
                                                               2
                                                           )
                                                     ))
                                      ELSE
                                          IIF(( CEILING(ROUND(
                                                                 ( deduction_rows
                                                                   / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                 ) ,
                                                                 2
                                                             )
                                                       )
                                              ) > CEILING(ROUND(
                                                                   ( ISNULL(
                                                                               contributions_rows ,
                                                                               0
                                                                           )
                                                                     / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                   ) ,
                                                                   2
                                                               )
                                                         ) ,
                                              ( CEILING(ROUND(
                                                                 ( deduction_rows
                                                                   / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)
                                                                 ) ,
                                                                 2
                                                             )
                                                       )
                                              ) ,
                                              CEILING(ROUND(
                                                               ( ISNULL(
                                                                           contributions_rows ,
                                                                           0
                                                                       )
                                                                 / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                               ) ,
                                                               2
                                                           )
                                                     ))
                                 END
                               ) AS check_pages_total
                        FROM   #tworking
                        WHERE  ISNULL(split_payments_flag, 0) = 1
                    ) AS tp ON tp.idtable = t.idtable
        WHERE  ISNULL(split_payments_flag, 0) = 1
               AND (   @P_Is_Bmp = 1
                       OR @P_Is_Features_Checks = 1
                   );

        SELECT *
        INTO   #tworkingclone
        FROM   #tworking;

        IF OBJECT_ID('tempdb..#empiteration') IS NOT NULL
            DROP TABLE #empiteration;
        SELECT * ,
               ROW_NUMBER() OVER ( ORDER BY eor_employee_id ) AS rownum
        INTO   #empiteration
        FROM   (   SELECT DISTINCT eor_employee_id
                   FROM   #tworking
               ) AS a;

        DECLARE @fr INT = 1;
        WHILE ( @fr <= (   SELECT MAX(rownum)
                           FROM   #empiteration
                       )
              )
            BEGIN
                -- Generate extra check pages
                SET @V_Max_Counter = IIF(
                                         @P_Is_Bmp = 0
                                         AND @P_Is_Features_Checks = 0 ,
                                         (   SELECT MAX(check_pages_total)
                                             FROM   #tworking t
                                                    JOIN #empiteration ei ON ei.eor_employee_id = t.eor_employee_id
                                             WHERE  ISNULL(
                                                              split_payments_flag ,
                                                              0
                                                          ) = 0
                                                    AND ei.rownum = @fr
                                         ) ,
                                         (   SELECT   MAX(check_pages_total)
                                                      - IIF(
                                                            MAX(t.split_payments_flag) = 1 ,
                                                            COUNT(t.check_page),
                                                            0)
                                             FROM     #tworking t
                                                      JOIN #empiteration ei ON ei.eor_employee_id = t.eor_employee_id
                                                                               AND ei.rownum = @fr
                                             GROUP BY t.pay_sheet_id
                                         ));

                IF ( @V_Max_Counter IS NULL )
                    BEGIN
                        SET @V_Max_Counter = (   SELECT   MAX(check_pages_total)
                                                          - IIF(
                                                                MAX(t.split_payments_flag) = 1 ,
                                                                COUNT(t.check_page),
                                                                0)
                                                 FROM     #tworking t
                                                          JOIN #empiteration ei ON ei.eor_employee_id = t.eor_employee_id
                                                                                   AND ei.rownum = @fr
                                                 GROUP BY t.pay_sheet_id
                                             );

                    END;
                SET @V_Max_Counter = IIF(@V_Max_Counter < 0 ,
                                         0 ,
                                         @V_Max_Counter);
                SET @V_Counter = 2;


                IF (   @P_Is_Bmp = 0
                       AND @P_Is_Features_Checks = 0
                       AND @V_Counter <= @V_Max_Counter
                   )
                    BEGIN
                        WHILE ( @V_Counter <= @V_Max_Counter )
                            BEGIN
                                INSERT INTO #tworking (   idclient ,
                                                          invoice_group_id ,
                                                          finalized_date ,
                                                          pay_sheet_id ,
                                                          ps_payment_id ,
                                                          payment_number ,
                                                          void_status ,
                                                          separate_expense_check_flag ,
                                                          employer_name ,
                                                          employer_fed_id ,
                                                          employer_address1 ,
                                                          employer_address2 ,
                                                          employer_city ,
                                                          employer_state ,
                                                          employer_zip ,
                                                          office_phone ,
                                                          department ,
                                                          is_pay_to_agent ,
                                                          idagent ,
                                                          agent_name ,
                                                          agent_address1 ,
                                                          agent_address2 ,
                                                          agent_city ,
                                                          agent_state ,
                                                          agent_zip ,
                                                          eor_employee_id ,
                                                          employee_number ,
                                                          employee_last_name ,
                                                          employee_first_name ,
                                                          employee_middle_initial ,
                                                          employee_name ,
                                                          employee_address1 ,
                                                          employee_address2 ,
                                                          employee_city ,
                                                          employee_state ,
                                                          employee_zip ,
                                                          social_security ,
                                                          employee_type ,
                                                          employee_fed_id ,
                                                          employee_corp_name ,
                                                          employee_corp_address1 ,
                                                          employee_corp_address2 ,
                                                          employee_corp_city ,
                                                          employee_corp_state ,
                                                          employee_corp_zip ,
                                                          home_division ,
                                                          home_department ,
                                                          pay_period_start ,
                                                          pay_period_end ,
                                                          check_pay_period_override ,
                                                          bank_id ,
                                                          bank_name ,
                                                          bank_city ,
                                                          bank_state ,
                                                          bank_route ,
                                                          bank_fraction ,
                                                          bank_account ,
                                                          payment_type ,
                                                          check_date ,
                                                          check_number ,
                                                          check_amount ,
                                                          check_amount_words ,
                                                          direct_deposit_amount ,
                                                          check_stub_notes ,
                                                          print_check_date ,
                                                          print_check_amount ,
                                                          current_taxable ,
                                                          current_nontaxable ,
                                                          current_earnings ,
                                                          current_deductions ,
                                                          net_pay ,
                                                          ytd_taxable ,
                                                          ytd_nontaxable ,
                                                          ytd_earnings ,
                                                          ytd_deductions ,
                                                          ytd_net_pay ,
                                                          customer_name ,
                                                          job_number ,
                                                          batch_number ,
                                                          job_type ,
                                                          job_name ,
                                                          job_client ,
                                                          client_job_number ,
                                                          marital_status_fed ,
                                                          marital_status_state ,
                                                          rec_studio ,
                                                          work_state ,
                                                          residence_state ,
                                                          fed_allowance ,
                                                          fed_additional_wh ,
                                                          state_allowance ,
                                                          state_additional_wh ,
                                                          pay_frequency ,
                                                          recording_city ,
                                                          payment_memo_line ,
                                                          office_memo_line ,
                                                          production_company_memo ,
                                                          div_dept_memo ,
                                                          void_watermark_text ,
                                                          earnings_total_units ,
                                                          earnings_total_pen_units ,
                                                          earnings_total_amount ,
                                                          deduction_rows ,
                                                          earnings_rows ,
                                                          contributions_rows ,
                                                          check_pages_total ,
                                                          check_page ,
                                                          split_payments_flag ,
                                                          direct_deposit_memo_amount ,
                                                          note_vacation_paid ,
                                                          note_holiday_paid ,
                                                          micr_line ,
                                                          is_features ,
                                                          is_corp ,
                                                          employee_mail_address1 ,
                                                          employee_mail_address2 ,
                                                          employee_mail_city ,
                                                          employee_mail_state ,
                                                          employee_mail_zip ,
                                                          is_paperless ,
                                                          billing_client_name ,
                                                          work_site_employer_address ,
                                                          productioncompany ,
                                                          controlling_employer_address
                                                      )
                                            SELECT idclient ,
                                                   invoice_group_id ,
                                                   finalized_date ,
                                                   pay_sheet_id ,
                                                   ps_payment_id ,
                                                   payment_number ,
                                                   void_status ,
                                                   separate_expense_check_flag ,
                                                   employer_name ,
                                                   employer_fed_id ,
                                                   employer_address1 ,
                                                   employer_address2 ,
                                                   employer_city ,
                                                   employer_state ,
                                                   employer_zip ,
                                                   office_phone ,
                                                   department ,
                                                   is_pay_to_agent ,
                                                   idagent ,
                                                   agent_name ,
                                                   agent_address1 ,
                                                   agent_address2 ,
                                                   agent_city ,
                                                   agent_state ,
                                                   agent_zip ,
                                                   t.eor_employee_id ,
                                                   employee_number ,
                                                   employee_last_name ,
                                                   employee_first_name ,
                                                   employee_middle_initial ,
                                                   employee_name ,
                                                   employee_address1 ,
                                                   employee_address2 ,
                                                   employee_city ,
                                                   employee_state ,
                                                   employee_zip ,
                                                   social_security ,
                                                   employee_type ,
                                                   employee_fed_id ,
                                                   employee_corp_name ,
                                                   employee_corp_address1 ,
                                                   employee_corp_address2 ,
                                                   employee_corp_city ,
                                                   employee_corp_state ,
                                                   employee_corp_zip ,
                                                   home_division ,
                                                   home_department ,
                                                   pay_period_start ,
                                                   pay_period_end ,
                                                   check_pay_period_override ,
                                                   bank_id ,
                                                   bank_name ,
                                                   bank_city ,
                                                   bank_state ,
                                                   bank_route ,
                                                   bank_fraction ,
                                                   bank_account ,
                                                   payment_type ,
                                                   check_date ,
                                                   check_number ,
                                                   check_amount ,
                                                   check_amount_words ,
                                                   direct_deposit_amount ,
                                                   check_stub_notes ,
                                                   print_check_date ,
                                                   print_check_amount ,
                                                   current_taxable ,
                                                   current_nontaxable ,
                                                   current_earnings ,
                                                   current_deductions ,
                                                   net_pay ,
                                                   ytd_taxable ,
                                                   ytd_nontaxable ,
                                                   ytd_earnings ,
                                                   ytd_deductions ,
                                                   ytd_net_pay ,
                                                   customer_name ,
                                                   job_number ,
                                                   batch_number ,
                                                   job_type ,
                                                   job_name ,
                                                   job_client ,
                                                   client_job_number ,
                                                   marital_status_fed ,
                                                   marital_status_state ,
                                                   rec_studio ,
                                                   work_state ,
                                                   residence_state ,
                                                   fed_allowance ,
                                                   fed_additional_wh ,
                                                   state_allowance ,
                                                   state_additional_wh ,
                                                   pay_frequency ,
                                                   recording_city ,
                                                   payment_memo_line ,
                                                   office_memo_line ,
                                                   production_company_memo ,
                                                   div_dept_memo ,
                                                   void_watermark_text ,
                                                   earnings_total_units ,
                                                   earnings_total_pen_units ,
                                                   earnings_total_amount ,
                                                   deduction_rows ,
                                                   earnings_rows ,
                                                   contributions_rows ,
                                                   check_pages_total ,
                                                   @V_Counter ,
                                                   split_payments_flag ,
                                                   direct_deposit_memo_amount ,
                                                   note_vacation_paid ,
                                                   note_holiday_paid ,
                                                   micr_line ,
                                                   is_features ,
                                                   is_corp ,
                                                   employee_mail_address1 ,
                                                   employee_mail_address2 ,
                                                   employee_mail_city ,
                                                   employee_mail_state ,
                                                   employee_mail_zip ,
                                                   is_paperless ,
                                                   billing_client_name ,
                                                   work_site_employer_address ,
                                                   productioncompany ,
                                                   controlling_employer_address
                                            FROM   #tworkingclone t
                                                   JOIN #empiteration er ON er.eor_employee_id = t.eor_employee_id
                                            WHERE  check_pages_total >= @V_Counter
                                                   AND er.rownum = @fr
                                                   AND ISNULL(
                                                                 split_payments_flag ,
                                                                 0
                                                             ) != 1;

                                SET @V_Counter = @V_Counter + 1;
                            END;
                    END;
                ELSE IF (   (   SELECT COUNT(*)
                                FROM   #tworking t
                                       JOIN #empiteration ei ON ei.eor_employee_id = t.eor_employee_id
                                WHERE  ei.rownum = @fr
                            ) < (   SELECT MAX(check_pages_total)
                                    FROM   #tworking t
                                           JOIN #empiteration ei ON ei.eor_employee_id = t.eor_employee_id
                                    WHERE  ei.rownum = @fr
                                )
                        )
                        AND ( @V_Counter <= @V_Max_Counter )
                         BEGIN
                             WHILE ( @V_Counter <= @V_Max_Counter )
                                 BEGIN
                                     INSERT INTO #tworking (   idclient ,
                                                               invoice_group_id ,
                                                               finalized_date ,
                                                               pay_sheet_id ,
                                                               ps_payment_id ,
                                                               payment_number ,
                                                               void_status ,
                                                               separate_expense_check_flag ,
                                                               employer_name ,
                                                               employer_fed_id ,
                                                               employer_address1 ,
                                                               employer_address2 ,
                                                               employer_city ,
                                                               employer_state ,
                                                               employer_zip ,
                                                               office_phone ,
                                                               department ,
                                                               is_pay_to_agent ,
                                                               idagent ,
                                                               agent_name ,
                                                               agent_address1 ,
                                                               agent_address2 ,
                                                               agent_city ,
                                                               agent_state ,
                                                               agent_zip ,
                                                               eor_employee_id ,
                                                               employee_number ,
                                                               employee_last_name ,
                                                               employee_first_name ,
                                                               employee_middle_initial ,
                                                               employee_name ,
                                                               employee_address1 ,
                                                               employee_address2 ,
                                                               employee_city ,
                                                               employee_state ,
                                                               employee_zip ,
                                                               social_security ,
                                                               employee_type ,
                                                               employee_fed_id ,
                                                               employee_corp_name ,
                                                               employee_corp_address1 ,
                                                               employee_corp_address2 ,
                                                               employee_corp_city ,
                                                               employee_corp_state ,
                                                               employee_corp_zip ,
                                                               home_division ,
                                                               home_department ,
                                                               pay_period_start ,
                                                               pay_period_end ,
                                                               check_pay_period_override ,
                                                               bank_id ,
                                                               bank_name ,
                                                               bank_city ,
                                                               bank_state ,
                                                               bank_route ,
                                                               bank_fraction ,
                                                               bank_account ,
                                                               payment_type ,
                                                               check_date ,
                                                               check_number ,
                                                               check_amount ,
                                                               check_amount_words ,
                                                               direct_deposit_amount ,
                                                               check_stub_notes ,
                                                               print_check_date ,
                                                               print_check_amount ,
                                                               current_taxable ,
                                                               current_nontaxable ,
                                                               current_earnings ,
                                                               current_deductions ,
                                                               net_pay ,
                                                               ytd_taxable ,
                                                               ytd_nontaxable ,
                                                               ytd_earnings ,
                                                               ytd_deductions ,
                                                               ytd_net_pay ,
                                                               customer_name ,
                                                               job_number ,
                                                               batch_number ,
                                                               job_type ,
                                                               job_name ,
                                                               job_client ,
                                                               client_job_number ,
                                                               marital_status_fed ,
                                                               marital_status_state ,
                                                               rec_studio ,
                                                               work_state ,
                                                               residence_state ,
                                                               fed_allowance ,
                                                               fed_additional_wh ,
                                                               state_allowance ,
                                                               state_additional_wh ,
                                                               pay_frequency ,
                                                               recording_city ,
                                                               payment_memo_line ,
                                                               office_memo_line ,
                                                               production_company_memo ,
                                                               div_dept_memo ,
                                                               void_watermark_text ,
                                                               earnings_total_units ,
                                                               earnings_total_pen_units ,
                                                               earnings_total_amount ,
                                                               deduction_rows ,
                                                               earnings_rows ,
                                                               contributions_rows ,
                                                               check_pages_total ,
                                                               check_page ,
                                                               split_payments_flag ,
                                                               direct_deposit_memo_amount ,
                                                               note_vacation_paid ,
                                                               note_holiday_paid ,
                                                               micr_line ,
                                                               is_features ,
                                                               is_corp ,
                                                               employee_mail_address1 ,
                                                               employee_mail_address2 ,
                                                               employee_mail_city ,
                                                               employee_mail_state ,
                                                               employee_mail_zip ,
                                                               is_paperless ,
                                                               billing_client_name ,
                                                               work_site_employer_address ,
                                                               productioncompany ,
                                                               controlling_employer_address
                                                           )
                                                 SELECT idclient ,
                                                        invoice_group_id ,
                                                        finalized_date ,
                                                        pay_sheet_id ,
                                                        ps_payment_id ,
                                                        payment_number ,
                                                        void_status ,
                                                        separate_expense_check_flag ,
                                                        employer_name ,
                                                        employer_fed_id ,
                                                        employer_address1 ,
                                                        employer_address2 ,
                                                        employer_city ,
                                                        employer_state ,
                                                        employer_zip ,
                                                        office_phone ,
                                                        department ,
                                                        is_pay_to_agent ,
                                                        idagent ,
                                                        agent_name ,
                                                        agent_address1 ,
                                                        agent_address2 ,
                                                        agent_city ,
                                                        agent_state ,
                                                        agent_zip ,
                                                        t.eor_employee_id ,
                                                        employee_number ,
                                                        employee_last_name ,
                                                        employee_first_name ,
                                                        employee_middle_initial ,
                                                        employee_name ,
                                                        employee_address1 ,
                                                        employee_address2 ,
                                                        employee_city ,
                                                        employee_state ,
                                                        employee_zip ,
                                                        social_security ,
                                                        employee_type ,
                                                        employee_fed_id ,
                                                        employee_corp_name ,
                                                        employee_corp_address1 ,
                                                        employee_corp_address2 ,
                                                        employee_corp_city ,
                                                        employee_corp_state ,
                                                        employee_corp_zip ,
                                                        home_division ,
                                                        home_department ,
                                                        pay_period_start ,
                                                        pay_period_end ,
                                                        check_pay_period_override ,
                                                        bank_id ,
                                                        bank_name ,
                                                        bank_city ,
                                                        bank_state ,
                                                        bank_route ,
                                                        bank_fraction ,
                                                        bank_account ,
                                                        payment_type ,
                                                        check_date ,
                                                        check_number ,
                                                        check_amount ,
                                                        check_amount_words ,
                                                        direct_deposit_amount ,
                                                        check_stub_notes ,
                                                        print_check_date ,
                                                        print_check_amount ,
                                                        current_taxable ,
                                                        current_nontaxable ,
                                                        current_earnings ,
                                                        current_deductions ,
                                                        net_pay ,
                                                        ytd_taxable ,
                                                        ytd_nontaxable ,
                                                        ytd_earnings ,
                                                        ytd_deductions ,
                                                        ytd_net_pay ,
                                                        customer_name ,
                                                        job_number ,
                                                        batch_number ,
                                                        job_type ,
                                                        job_name ,
                                                        job_client ,
                                                        client_job_number ,
                                                        marital_status_fed ,
                                                        marital_status_state ,
                                                        rec_studio ,
                                                        work_state ,
                                                        residence_state ,
                                                        fed_allowance ,
                                                        fed_additional_wh ,
                                                        state_allowance ,
                                                        state_additional_wh ,
                                                        pay_frequency ,
                                                        recording_city ,
                                                        payment_memo_line ,
                                                        office_memo_line ,
                                                        production_company_memo ,
                                                        div_dept_memo ,
                                                        void_watermark_text ,
                                                        earnings_total_units ,
                                                        earnings_total_pen_units ,
                                                        earnings_total_amount ,
                                                        deduction_rows ,
                                                        earnings_rows ,
                                                        contributions_rows ,
                                                        check_pages_total ,
                                                        @V_Counter ,
                                                        split_payments_flag ,
                                                        direct_deposit_memo_amount ,
                                                        note_vacation_paid ,
                                                        note_holiday_paid ,
                                                        micr_line ,
                                                        is_features ,
                                                        is_corp ,
                                                        employee_mail_address1 ,
                                                        employee_mail_address2 ,
                                                        employee_mail_city ,
                                                        employee_mail_state ,
                                                        employee_mail_zip ,
                                                        is_paperless ,
                                                        billing_client_name ,
                                                        work_site_employer_address ,
                                                        productioncompany ,
                                                        controlling_employer_address
                                                 FROM   #tworkingclone t
                                                        JOIN #empiteration er ON er.eor_employee_id = t.eor_employee_id
                                                 WHERE  check_pages_total >= @V_Counter
                                                        AND er.rownum = @fr;
                                     SET @V_Counter = @V_Counter + 1;
                                 END;
                         END;
                ELSE IF ( @V_Counter > @V_Max_Counter )
                         BEGIN
                             INSERT INTO #tworking (   idclient ,
                                                       invoice_group_id ,
                                                       finalized_date ,
                                                       pay_sheet_id ,
                                                       ps_payment_id ,
                                                       payment_number ,
                                                       void_status ,
                                                       separate_expense_check_flag ,
                                                       employer_name ,
                                                       employer_fed_id ,
                                                       employer_address1 ,
                                                       employer_address2 ,
                                                       employer_city ,
                                                       employer_state ,
                                                       employer_zip ,
                                                       office_phone ,
                                                       department ,
                                                       is_pay_to_agent ,
                                                       idagent ,
                                                       agent_name ,
                                                       agent_address1 ,
                                                       agent_address2 ,
                                                       agent_city ,
                                                       agent_state ,
                                                       agent_zip ,
                                                       eor_employee_id ,
                                                       employee_number ,
                                                       employee_last_name ,
                                                       employee_first_name ,
                                                       employee_middle_initial ,
                                                       employee_name ,
                                                       employee_address1 ,
                                                       employee_address2 ,
                                                       employee_city ,
                                                       employee_state ,
                                                       employee_zip ,
                                                       social_security ,
                                                       employee_type ,
                                                       employee_fed_id ,
                                                       employee_corp_name ,
                                                       employee_corp_address1 ,
                                                       employee_corp_address2 ,
                                                       employee_corp_city ,
                                                       employee_corp_state ,
                                                       employee_corp_zip ,
                                                       home_division ,
                                                       home_department ,
                                                       pay_period_start ,
                                                       pay_period_end ,
                                                       check_pay_period_override ,
                                                       bank_id ,
                                                       bank_name ,
                                                       bank_city ,
                                                       bank_state ,
                                                       bank_route ,
                                                       bank_fraction ,
                                                       bank_account ,
                                                       payment_type ,
                                                       check_date ,
                                                       check_number ,
                                                       check_amount ,
                                                       check_amount_words ,
                                                       direct_deposit_amount ,
                                                       check_stub_notes ,
                                                       print_check_date ,
                                                       print_check_amount ,
                                                       current_taxable ,
                                                       current_nontaxable ,
                                                       current_earnings ,
                                                       current_deductions ,
                                                       net_pay ,
                                                       ytd_taxable ,
                                                       ytd_nontaxable ,
                                                       ytd_earnings ,
                                                       ytd_deductions ,
                                                       ytd_net_pay ,
                                                       customer_name ,
                                                       job_number ,
                                                       batch_number ,
                                                       job_type ,
                                                       job_name ,
                                                       job_client ,
                                                       client_job_number ,
                                                       marital_status_fed ,
                                                       marital_status_state ,
                                                       rec_studio ,
                                                       work_state ,
                                                       residence_state ,
                                                       fed_allowance ,
                                                       fed_additional_wh ,
                                                       state_allowance ,
                                                       state_additional_wh ,
                                                       pay_frequency ,
                                                       recording_city ,
                                                       payment_memo_line ,
                                                       office_memo_line ,
                                                       production_company_memo ,
                                                       div_dept_memo ,
                                                       void_watermark_text ,
                                                       earnings_total_units ,
                                                       earnings_total_pen_units ,
                                                       earnings_total_amount ,
                                                       deduction_rows ,
                                                       earnings_rows ,
                                                       contributions_rows ,
                                                       check_pages_total ,
                                                       check_page ,
                                                       split_payments_flag ,
                                                       direct_deposit_memo_amount ,
                                                       note_vacation_paid ,
                                                       note_holiday_paid ,
                                                       micr_line ,
                                                       is_features ,
                                                       is_corp ,
                                                       employee_mail_address1 ,
                                                       employee_mail_address2 ,
                                                       employee_mail_city ,
                                                       employee_mail_state ,
                                                       employee_mail_zip ,
                                                       is_paperless ,
                                                       billing_client_name ,
                                                       work_site_employer_address ,
                                                       productioncompany ,
                                                       controlling_employer_address
                                                   )
                                         SELECT   idclient ,
                                                  invoice_group_id ,
                                                  finalized_date ,
                                                  pay_sheet_id ,
                                                  ps_payment_id ,
                                                  payment_number ,
                                                  void_status ,
                                                  separate_expense_check_flag ,
                                                  employer_name ,
                                                  employer_fed_id ,
                                                  employer_address1 ,
                                                  employer_address2 ,
                                                  employer_city ,
                                                  employer_state ,
                                                  employer_zip ,
                                                  office_phone ,
                                                  department ,
                                                  is_pay_to_agent ,
                                                  idagent ,
                                                  agent_name ,
                                                  agent_address1 ,
                                                  agent_address2 ,
                                                  agent_city ,
                                                  agent_state ,
                                                  agent_zip ,
                                                  t.eor_employee_id ,
                                                  employee_number ,
                                                  employee_last_name ,
                                                  employee_first_name ,
                                                  employee_middle_initial ,
                                                  employee_name ,
                                                  employee_address1 ,
                                                  employee_address2 ,
                                                  employee_city ,
                                                  employee_state ,
                                                  employee_zip ,
                                                  social_security ,
                                                  employee_type ,
                                                  employee_fed_id ,
                                                  employee_corp_name ,
                                                  employee_corp_address1 ,
                                                  employee_corp_address2 ,
                                                  employee_corp_city ,
                                                  employee_corp_state ,
                                                  employee_corp_zip ,
                                                  home_division ,
                                                  home_department ,
                                                  pay_period_start ,
                                                  pay_period_end ,
                                                  check_pay_period_override ,
                                                  bank_id ,
                                                  bank_name ,
                                                  bank_city ,
                                                  bank_state ,
                                                  bank_route ,
                                                  bank_fraction ,
                                                  bank_account ,
                                                  payment_type ,
                                                  check_date ,
                                                  check_number ,
                                                  check_amount ,
                                                  check_amount_words ,
                                                  direct_deposit_amount ,
                                                  check_stub_notes ,
                                                  print_check_date ,
                                                  print_check_amount ,
                                                  current_taxable ,
                                                  current_nontaxable ,
                                                  current_earnings ,
                                                  current_deductions ,
                                                  net_pay ,
                                                  ytd_taxable ,
                                                  ytd_nontaxable ,
                                                  ytd_earnings ,
                                                  ytd_deductions ,
                                                  ytd_net_pay ,
                                                  customer_name ,
                                                  job_number ,
                                                  batch_number ,
                                                  job_type ,
                                                  job_name ,
                                                  job_client ,
                                                  client_job_number ,
                                                  marital_status_fed ,
                                                  marital_status_state ,
                                                  rec_studio ,
                                                  work_state ,
                                                  residence_state ,
                                                  fed_allowance ,
                                                  fed_additional_wh ,
                                                  state_allowance ,
                                                  state_additional_wh ,
                                                  pay_frequency ,
                                                  recording_city ,
                                                  payment_memo_line ,
                                                  office_memo_line ,
                                                  production_company_memo ,
                                                  div_dept_memo ,
                                                  void_watermark_text ,
                                                  earnings_total_units ,
                                                  earnings_total_pen_units ,
                                                  earnings_total_amount ,
                                                  deduction_rows ,
                                                  earnings_rows ,
                                                  contributions_rows ,
                                                  check_pages_total ,
                                                  @V_Counter ,
                                                  split_payments_flag ,
                                                  direct_deposit_memo_amount ,
                                                  note_vacation_paid ,
                                                  note_holiday_paid ,
                                                  micr_line ,
                                                  is_features ,
                                                  is_corp ,
                                                  employee_mail_address1 ,
                                                  employee_mail_address2 ,
                                                  employee_mail_city ,
                                                  employee_mail_state ,
                                                  employee_mail_zip ,
                                                  is_paperless ,
                                                  billing_client_name ,
                                                  work_site_employer_address ,
                                                  productioncompany ,
                                                  controlling_employer_address
                                         FROM     #tworkingclone t
                                                  JOIN #empiteration er ON er.eor_employee_id = t.eor_employee_id
                                         WHERE    check_pages_total >= @V_Counter
                                                  AND er.rownum = @fr
                                         ORDER BY t.payment_type OFFSET 0 ROWS FETCH NEXT IIF(
                                                                                              @V_Counter > @V_Max_Counter ,
                                                                                              @V_Max_Counter ,
                                                                                              100)ROWS ONLY;
                         END;

                SET @fr = @fr + 1;
            END;
        -- Build MICR Line
        UPDATE #tworking
        SET    micr_line = CONCAT(
                                     RIGHT(REPLICATE(' ', 18)
                                           + LEFT(CONCAT(
                                                            'C' ,
                                                            ISNULL(
                                                                      check_number ,
                                                                      ''
                                                                  ) ,
                                                            'C'
                                                        ) ,18), 18) ,
                                     ' ' ,
                                     RIGHT(REPLICATE(' ', 11)
                                           + LEFT(CONCAT(
                                                            'A' ,
                                                            ISNULL(
                                                                      bank_route ,
                                                                      ''
                                                                  ) ,
                                                            'A'
                                                        ) ,11), 11),
                                     RIGHT(REPLICATE(' ', 15)
                                           + LEFT(CONCAT(
                                                            ISNULL(
                                                                      bank_account ,
                                                                      ''
                                                                  ) ,
                                                            'C'
                                                        ) ,15), 15)
                                 );

        IF OBJECT_ID('tempdb..#tworkingorig') IS NOT NULL
            DROP TABLE #tworkingorig;

        SELECT pay_sheet_id ,
               payment_type ,
               void_status ,
               split_payments_flag ,
               check_page ,
               void_watermark_text ,
               print_check_date ,
               print_check_amount ,
               check_amount_words ,
               micr_line
        INTO   #tworkingorig
        FROM   #tworking;

        --  PRINT VOID/TEST CONDITIONS
        UPDATE #tworking
        SET    void_watermark_text = 'VOID' ,
               print_check_date = '******************' ,
               print_check_amount = '**************************' ,
               check_amount_words = '**********************************************************************' ,
               micr_line = ''
        WHERE  ISNULL(payment_type, '') <> 'C'
               OR ISNULL(void_status, 0) <> 0
               OR check_page <> 1
               OR check_amount = 0
               OR ISNULL(@P_Print_Check, 0) = 0;

        -- To assign the watermark for TESTING period
        UPDATE #tworking
        SET    void_watermark_text = CASE WHEN @V_Is_Prod <> 0 THEN 'VOID'
                                          ELSE 'VOID/TEST'
                                     END
        WHERE  ISNULL(@P_Print_Check, 0) = 0
               AND ISNULL(void_watermark_text, '') <> 'VOID';

        IF OBJECT_ID('tempdb..#validatevoidstatus') IS NOT NULL
            DROP TABLE #validatevoidstatus;

        SELECT pay_sheet_id ,
               check_page ,
               ROW_NUMBER() OVER ( PARTITION BY pay_sheet_id
                                   ORDER BY check_page
                                 ) AS pagnumbypaymenttype
        INTO   #validatevoidstatus
        FROM   #tworking
        WHERE  payment_type = 'C'
               AND void_watermark_text LIKE 'VOID%'
               AND void_status = 0;

        UPDATE t
        SET    void_watermark_text = ot.void_watermark_text ,
               print_check_date = ot.print_check_date ,
               print_check_amount = ot.print_check_amount ,
               check_amount_words = ot.check_amount_words ,
               micr_line = ot.micr_line
        FROM   #tworking t
               JOIN #tworkingorig ot ON ot.pay_sheet_id = t.pay_sheet_id
                                        AND ot.payment_type = t.payment_type
                                        AND ot.check_page = t.check_page
                                        AND ot.void_status = t.void_status
               JOIN #validatevoidstatus vs ON vs.pay_sheet_id = t.pay_sheet_id
                                              AND vs.check_page = t.check_page
        WHERE  ISNULL(vs.pagnumbypaymenttype, 0) = 1
               AND ISNULL(t.check_page, 0) <> 1
               AND t.split_payments_flag = 1
               AND ISNULL(@P_Print_Check, 0) = 1;

        -- update tCurFedTaxable
        UPDATE #tworking
        SET    current_federal_taxable_wages = ( CASE WHEN #tmp_cur_fed_taxable.current_federal_taxable_wages IS NULL THEN
                                                          #tworking.current_taxable
                                                      ELSE
                                                          #tmp_cur_fed_taxable.current_federal_taxable_wages
                                                 END
                                               )
        FROM   #tworking
               LEFT JOIN #tmp_cur_fed_taxable ON #tworking.pay_sheet_id = #tmp_cur_fed_taxable.pay_sheet_id
                                                 AND ISNULL(
                                                               #tmp_cur_fed_taxable.is_void_check ,
                                                               0
                                                           ) = #tworking.void_status;

        -- Mark DONT PRINT checks
        SELECT *
        INTO   #tworkingclone4
        FROM   #tworking;

        /*UPDATE #tworking
SET    dont_print = 1
WHERE  void_status = 1
      OR (
         -- We don't want to print Direct Deposit Checks if it is not the only check in the pay sheet
         payment_type = 'D'
         AND EXISTS (SELECT 1
                     FROM   #tworkingclone4
                     WHERE  #tworkingclone4.payment_type <> 'D'
                            AND #tworkingclone4.pay_sheet_id = #tworking.pay_sheet_id
                            AND #tworkingclone4.ps_payment_id <> #tworking.ps_payment_id
                            AND #tworkingclone4.void_status <> '1'));*/
        IF @P_Show_Dd_Details = 1
            BEGIN
                UPDATE #tworking
                SET    dont_print = IIF(
                                        (   earnings_rows <= @V_Earnings_Rows_Per_Page
                                            AND deduction_rows <= @V_Deduction_Rows_Per_Page
                                        ) ,
                                        1 ,
                                        NULL)
                WHERE  void_status = 1
                       OR payment_type = 'D'
                          AND payment_number != (   SELECT   TOP 1 MIN(tc.payment_number)
                                                    FROM     #tworkingclone4 tc
                                                    WHERE    pay_sheet_id = tc.pay_sheet_id
                                                             AND tc.void_status <> '1'
                                                             AND tc.payment_type = 'D'
                                                    --AND tc.split_payments_flag!=1
                                                    GROUP BY tc.pay_sheet_id
                                                );
            END;
        ELSE
            BEGIN
                UPDATE #tworking
                SET    dont_print = 1
                WHERE  (   void_status = 1
                           OR (
                                  -- We don't want to print Direct Deposit Checks if it is not the only check in the pay sheet
                                  payment_type = 'D'
                                  AND EXISTS (   SELECT 1
                                                 FROM   #tworkingclone4
                                                 WHERE  #tworkingclone4.payment_type <> 'D'
                                                        AND #tworkingclone4.pay_sheet_id = #tworking.pay_sheet_id
                                                        AND #tworkingclone4.ps_payment_id <> #tworking.ps_payment_id
                                                        AND #tworkingclone4.void_status <> '1'
                                                        AND #tworkingclone4.split_payments_flag != 1
                                             )
                              )
                       );
            END;

        /*  10/09/2014 - Ticket #3221 - Wrong CORP address printed on check stub */
        UPDATE #tworking
        SET    employee_address1 = employee_corp_address1 ,
               employee_address2 = employee_corp_address2 ,
               employee_city = employee_corp_city ,
               employee_state = employee_corp_state ,
               employee_zip = employee_corp_zip
        WHERE  is_corp = 1
               AND is_pay_to_agent = 0;

        IF @P_Show_Dd_Details = 0
            UPDATE #tworking
            SET    is_paperless = 1 ,
                   void_watermark_text = 'PAPERLESS'
            FROM   #tworking
                   INNER JOIN (   SELECT   idtable
                                  FROM     #tworking
                                           INNER JOIN CapsPay.Ps_Payment payment ON payment.Ps_Payment_Id = #tworking.ps_payment_id
                                                                                    AND payment.Is_Deleted = 0
                                           INNER JOIN CapsPay.Eo_Eor_Employee_Payment empPayment ON empPayment.Eor_Employee_Id = #tworking.eor_employee_id
                                                                                                    AND payment.Bank_Name = empPayment.Bank_Name
                                                                                                    AND payment.Bank_Acct = empPayment.Bank_Acct
                                                                                                    AND empPayment.Is_Deleted = 0
                                  WHERE    ISNULL(dont_print, 0) = 0
                                           AND #tworking.payment_type = 'D'
                                  GROUP BY idtable
                                  HAVING   MIN(IIF(
                                                   empPayment.Is_Paperless_Check_Stub = 1 ,
                                                   1 ,
                                                   0)
                                              ) <> 0
                              ) t1 ON #tworking.idtable = t1.idtable;
        ELSE
            UPDATE #tworking
            SET    is_paperless = 1 ,
                   void_watermark_text = 'PAPERLESS'
            FROM   #tworking
                   INNER JOIN (   SELECT   idtable
                                  FROM     #tworking
                                           INNER JOIN CapsPay.Ps_Payment payment ON payment.Pay_Sheet_Id = #tworking.pay_sheet_id
                                                                                    AND payment.Is_Deleted = 0
                                           INNER JOIN CapsPay.Eo_Eor_Employee_Payment empPayment ON empPayment.Eor_Employee_Id = #tworking.eor_employee_id
                                                                                                    AND payment.Bank_Name = empPayment.Bank_Name
                                                                                                    AND payment.Bank_Acct = empPayment.Bank_Acct
                                                                                                    AND empPayment.Is_Deleted = 0
                                  WHERE    ISNULL(dont_print, 0) = 0
                                           AND #tworking.payment_type = 'D'
                                  GROUP BY idtable
                                  HAVING   MIN(IIF(
                                                   empPayment.Is_Paperless_Check_Stub = 1 ,
                                                   1 ,
                                                   0)
                                              ) <> 0
                              ) t1 ON #tworking.idtable = t1.idtable;


        SELECT DISTINCT a.check_number ,
               t.check_pages_total - rc AS pagediff
        INTO   #tmpagecheck
        FROM   (   SELECT   check_number ,
                            COUNT(check_number) AS rc
                   FROM     #tworking
                   GROUP BY check_number
               ) AS a
               JOIN #tworking t ON t.check_number = a.check_number
        WHERE  t.split_payments_flag = 1;

        SELECT * ,
               ROW_NUMBER() OVER ( ORDER BY check_number ) AS rownum
        INTO   #tmpagecheck1
        FROM   #tmpagecheck;

        DECLARE @I INT;
        DECLARE @J INT = 1;
        DECLARE @Numchecks INT;

        SELECT @Numchecks = COUNT(DISTINCT check_number)
        FROM   #tmpagecheck1;

        WHILE ( @J <= @Numchecks )
            BEGIN
                SET @I = (   SELECT pagediff
                             FROM   #tmpagecheck1
                             WHERE  pagediff > 0
                                    AND rownum = @J
                         );

                WHILE ( @I > 0 )
                    BEGIN
                        INSERT INTO #tworking (   idclient ,
                                                  invoice_group_id ,
                                                  finalized_date ,
                                                  pay_sheet_id ,
                                                  ps_payment_id ,
                                                  pay_sheet_reprint_id ,
                                                  payment_number ,
                                                  void_status ,
                                                  separate_expense_check_flag ,
                                                  employer_name ,
                                                  employer_fed_id ,
                                                  employer_address1 ,
                                                  employer_address2 ,
                                                  employer_city ,
                                                  employer_state ,
                                                  employer_zip ,
                                                  office_phone ,
                                                  department ,
                                                  is_pay_to_agent ,
                                                  idagent ,
                                                  agent_name ,
                                                  agent_address1 ,
                                                  agent_address2 ,
                                                  agent_city ,
                                                  agent_state ,
                                                  agent_zip ,
                                                  eor_employee_id ,
                                                  employee_number ,
                                                  employee_last_name ,
                                                  employee_first_name ,
                                                  employee_middle_initial ,
                                                  employee_name ,
                                                  employee_address1 ,
                                                  employee_address2 ,
                                                  employee_city ,
                                                  employee_state ,
                                                  employee_zip ,
                                                  social_security ,
                                                  employee_type ,
                                                  employee_fed_id ,
                                                  employee_corp_name ,
                                                  employee_corp_address1 ,
                                                  employee_corp_address2 ,
                                                  employee_corp_city ,
                                                  employee_corp_state ,
                                                  employee_corp_zip ,
                                                  home_division ,
                                                  home_department ,
                                                  pay_period_start ,
                                                  pay_period_end ,
                                                  check_pay_period_override ,
                                                  bank_id ,
                                                  bank_name ,
                                                  bank_city ,
                                                  bank_state ,
                                                  bank_route ,
                                                  bank_fraction ,
                                                  bank_account ,
                                                  payment_type ,
                                                  check_date ,
                                                  check_number ,
                                                  check_amount ,
                                                  check_amount_words ,
                                                  direct_deposit_amount ,
                                                  check_stub_notes ,
                                                  print_check_date ,
                                                  print_check_amount ,
                                                  current_federal_taxable_wages ,
                                                  current_taxable ,
                                                  current_nontaxable ,
                                                  current_earnings ,
                                                  current_deductions ,
                                                  net_pay ,
                                                  ytd_taxable ,
                                                  ytd_nontaxable ,
                                                  ytd_earnings ,
                                                  ytd_deductions ,
                                                  ytd_net_pay ,
                                                  customer_name ,
                                                  job_number ,
                                                  batch_number ,
                                                  job_type ,
                                                  job_name ,
                                                  job_client ,
                                                  client_job_number ,
                                                  marital_status_fed ,
                                                  marital_status_state ,
                                                  rec_studio ,
                                                  work_state ,
                                                  residence_state ,
                                                  fed_allowance ,
                                                  fed_additional_wh ,
                                                  state_allowance ,
                                                  state_additional_wh ,
                                                  pay_frequency ,
                                                  recording_city ,
                                                  payment_memo_line ,
                                                  office_memo_line ,
                                                  production_company_memo ,
                                                  div_dept_memo ,
                                                  void_watermark_text ,
                                                  earnings_total_units ,
                                                  earnings_total_pen_units ,
                                                  earnings_total_amount ,
                                                  deduction_rows ,
                                                  earnings_rows ,
                                                  contributions_rows ,
                                                  check_pages_total ,
                                                  check_page ,
                                                  split_payments_flag ,
                                                  direct_deposit_memo_amount ,
                                                  direct_deposit_split ,
                                                  note_vacation_paid ,
                                                  note_holiday_paid ,
                                                  micr_line ,
                                                  is_features ,
                                                  is_corp ,
                                                  employee_mail_address1 ,
                                                  employee_mail_address2 ,
                                                  employee_mail_city ,
                                                  employee_mail_state ,
                                                  employee_mail_zip ,
                                                  is_paperless ,
                                                  billing_client_name ,
                                                  work_site_employer_address ,
                                                  productioncompany ,
                                                  controlling_employer_address
                                              )
                                    SELECT idclient ,
                                           invoice_group_id ,
                                           finalized_date ,
                                           pay_sheet_id ,
                                           ps_payment_id ,
                                           pay_sheet_reprint_id ,
                                           payment_number ,
                                           void_status ,
                                           separate_expense_check_flag ,
                                           employer_name ,
                                           employer_fed_id ,
                                           employer_address1 ,
                                           employer_address2 ,
                                           employer_city ,
                                           employer_state ,
                                           employer_zip ,
                                           office_phone ,
                                           department ,
                                           COALESCE(is_pay_to_agent, 0) ,
                                           idagent ,
                                           agent_name ,
                                           agent_address1 ,
                                           agent_address2 ,
                                           agent_city ,
                                           agent_state ,
                                           agent_zip ,
                                           eor_employee_id ,
                                           employee_number ,
                                           employee_last_name ,
                                           employee_first_name ,
                                           employee_middle_initial ,
                                           employee_name ,
                                           employee_address1 ,
                                           employee_address2 ,
                                           employee_city ,
                                           employee_state ,
                                           employee_zip ,
                                           social_security ,
                                           employee_type ,
                                           employee_fed_id ,
                                           employee_corp_name ,
                                           employee_corp_address1 ,
                                           employee_corp_address2 ,
                                           employee_corp_city ,
                                           employee_corp_state ,
                                           employee_corp_zip ,
                                           home_division ,
                                           home_department ,
                                           pay_period_start ,
                                           pay_period_end ,
                                           check_pay_period_override ,
                                           bank_id ,
                                           bank_name ,
                                           bank_city ,
                                           bank_state ,
                                           bank_route ,
                                           bank_fraction ,
                                           bank_account ,
                                           payment_type ,
                                           check_date ,
                                           #tworking.check_number ,
                                           check_amount ,
                                           check_amount_words ,
                                           direct_deposit_amount ,
                                           check_stub_notes ,
                                           print_check_date ,
                                           print_check_amount ,
                                           current_federal_taxable_wages ,
                                           current_taxable ,
                                           current_nontaxable ,
                                           current_earnings ,
                                           current_deductions ,
                                           net_pay ,
                                           ytd_taxable ,
                                           ytd_nontaxable ,
                                           ytd_earnings ,
                                           ytd_deductions ,
                                           ytd_net_pay ,
                                           customer_name ,
                                           job_number ,
                                           batch_number ,
                                           job_type ,
                                           job_name ,
                                           job_client ,
                                           client_job_number ,
                                           marital_status_fed ,
                                           marital_status_state ,
                                           rec_studio ,
                                           work_state ,
                                           residence_state ,
                                           fed_allowance ,
                                           fed_additional_wh ,
                                           state_allowance ,
                                           state_additional_wh ,
                                           pay_frequency ,
                                           recording_city ,
                                           payment_memo_line ,
                                           office_memo_line ,
                                           production_company_memo ,
                                           div_dept_memo ,
                                           void_watermark_text ,
                                           earnings_total_units ,
                                           earnings_total_pen_units ,
                                           earnings_total_amount ,
                                           deduction_rows ,
                                           earnings_rows ,
                                           contributions_rows ,
                                           check_pages_total ,
                                           check_page + 1 ,
                                           split_payments_flag ,
                                           direct_deposit_memo_amount ,
                                           direct_deposit_split ,
                                           note_vacation_paid ,
                                           note_holiday_paid ,
                                           micr_line ,
                                           is_features ,
                                           is_corp ,
                                           employee_mail_address1 ,
                                           ISNULL(employee_mail_address2, '') ,
                                           employee_mail_city ,
                                           employee_mail_state ,
                                           employee_mail_zip ,
                                           ISNULL(is_paperless, 0) ,
                                           billing_client_name ,
                                           work_site_employer_address ,
                                           productioncompany ,
                                           controlling_employer_address
                                    FROM   #tworking
                                           JOIN #tmpagecheck1 t ON t.check_number = #tworking.check_number
                                                                   AND t.rownum = @J
                                    WHERE  check_page = (   SELECT MAX(check_page)
                                                            FROM   #tworking i
                                                            WHERE  i.check_number = #tworking.check_number
                                                        );

                        SET @I = @I - 1;
                    END;

                SET @J = @J + 1;
            END;



        UPDATE t
        SET    check_page = a.row_num
        FROM   #tworking t
               JOIN (   SELECT idtable ,
                               ROW_NUMBER() OVER ( PARTITION BY pay_sheet_id ,
                                                                eor_employee_id
                                                   ORDER BY IIF(
                                                                @P_Is_Bmp = 1
                                                                OR @P_Is_Features_Checks = 1 ,
                                                                IIF(
                                                                    payment_type = 'D' ,
                                                                    1 ,
                                                                    2),
                                                                CONVERT(
                                                                           VARCHAR ,
                                                                           payment_number
                                                                       ))
                                                 ) row_num
                        FROM   #tworking
                        WHERE  ISNULL(dont_print, 0) = 0
                    ) a ON a.idtable = t.idtable;

        UPDATE tmp
        SET    check_pages_total = maxpage.check_page
        FROM   #tworking tmp
               JOIN (   SELECT   t.pay_sheet_id ,
                                 MAX(t.check_page) AS check_page
                        FROM     #tworking t
                        WHERE    ISNULL(t.dont_print, 0) = 0
                        GROUP BY t.pay_sheet_id
                    ) AS maxpage ON maxpage.pay_sheet_id = tmp.pay_sheet_id
        WHERE  tmp.check_pages_total < maxpage.check_page;

        UPDATE t
        SET    t.check_pages_total = a.cp
        FROM   #tworking t
               JOIN (   SELECT   pay_sheet_id ,
                                 MAX(check_page) AS cp ,
                                 MAX(check_pages_total) AS cpt
                        FROM     #tworking
                        WHERE    ISNULL(dont_print, 0) = 0
                        GROUP BY pay_sheet_id
                    ) AS a ON a.pay_sheet_id = t.pay_sheet_id
        WHERE  a.cp < a.cpt
               AND (   @P_Is_Bmp = 1
                       OR @P_Is_Features_Checks = 1
                   );


        UPDATE #tworking
        SET    is_lastpage = 1
        FROM   #tworking
               JOIN (   SELECT   MAX(check_page) AS check_page ,
                                 pay_sheet_id ,
                                 MAX(ps_payment_id) AS ps_payment_id
                        FROM     #tworking
                        WHERE    ISNULL(#tworking.dont_print, 0) = 0
                        GROUP BY pay_sheet_id
                    ) s ON s.pay_sheet_id = #tworking.pay_sheet_id
                           AND s.check_page = #tworking.check_page
                           AND s.ps_payment_id = #tworking.ps_payment_id;

        -- Return final recordset
        SELECT   invoice_group_id AS idinvoice_group ,
                 finalized_date ,
                 pay_sheet_id AS idpay_sheet ,
                 ps_payment_id AS idps_payment ,
                 void_status ,
                 separate_expense_check_flag ,
                 employer_name ,
                 employer_fed_id ,
                 employer_address1 ,
                 employer_address2 ,
                 employer_city ,
                 employer_state ,
                 employer_zip ,
                 office_phone ,
                 department ,
                 COALESCE(is_pay_to_agent, 0) AS is_pay_to_agent ,
                 idagent ,
                 agent_name ,
                 agent_address1 ,
                 agent_address2 ,
                 agent_city ,
                 agent_state ,
                 agent_zip ,
                 eor_employee_id AS idEor_employee ,
                 employee_number ,
                 employee_name ,
                 -- Ticket -- 2138 - In the check report, we need a case statement so that if address line 2 starts with 'c/o', we show it above address line 1. 
                 -- 	employee_address1,
                 -- 	employee_address2,
                 ( CASE WHEN employee_address2 LIKE 'C/O%' THEN
                            employee_address2
                        ELSE employee_address1
                   END
                 ) AS employee_address1 ,
                 ( CASE WHEN employee_address2 LIKE 'C/O%' THEN
                            employee_address1
                        ELSE ISNULL(employee_address2, '')
                   END
                 ) AS employee_address2 ,
                 employee_city ,
                 employee_state ,
                 employee_zip ,
                 social_security ,
                 employee_type ,
                 employee_fed_id AS employee_fedid ,
                 employee_corp_name ,
                 employee_corp_address1 ,
                 employee_corp_address2 ,
                 employee_corp_city ,
                 employee_corp_state ,
                 employee_corp_zip ,
                 home_division ,
                 home_department ,
                 pay_period_start ,
                 pay_period_end ,
                 check_pay_period_override ,
                 bank_id AS idbank ,
                 bank_name ,
                 bank_city ,
                 bank_state ,
                 bank_route ,
                 bank_fraction ,
                 bank_account ,
                 payment_type ,
                 check_date ,
                 check_number ,
                 check_amount ,
                 check_amount_words ,
                 direct_deposit_amount ,
                 REPLACE(
                            REPLACE(
                                       IIF(RIGHT(check_stub_notes, 4) = '<br>' ,
                                           SUBSTRING(
                                                        check_stub_notes ,
                                                        1 ,
                                                        LEN(check_stub_notes)
                                                        - 4
                                                    ) ,
                                           check_stub_notes) ,
                                       '&lt;' ,
                                       '<'
                                   ) ,
                            '&gt;' ,
                            '>'
                        ) AS check_stub_notes ,
                 print_check_date ,
                 print_check_amount ,
                 current_federal_taxable_wages ,
                 current_taxable ,
                 current_nontaxable ,
                 current_earnings ,
                 current_deductions ,
                 net_pay ,
                 ytd_taxable ,
                 ytd_nontaxable ,
                 ytd_earnings ,
                 ytd_deductions ,
                 ytd_net_pay ,
                 customer_name ,
                 job_number ,
                 batch_number ,
                 job_type ,
                 job_name ,
                 job_client ,
                 client_job_number ,
                 marital_status_fed ,
                 marital_status_state ,
                 rec_studio ,
                 work_state ,
                 residence_state ,
                 fed_allowance ,
                 fed_additional_wh ,
                 state_allowance ,
                 state_additional_wh ,
                 pay_frequency ,
                 recording_city ,
                 payment_memo_line ,
                 office_memo_line ,
                 production_company_memo ,
                 div_dept_memo ,
                 void_watermark_text ,
                 earnings_total_units ,
                 earnings_total_pen_units ,
                 earnings_total_amount ,
                 deduction_rows ,
                 earnings_rows ,
                 contributions_rows ,
                 check_pages_total ,
                 check_page ,
                 split_payments_flag ,
                 direct_deposit_memo_amount ,
                 note_vacation_paid ,
                 note_holiday_paid ,
                 micr_line ,
                 is_features ,
                 --is_hide_rate,
                 is_corp ,
                 employee_mail_address1 ,
                 ISNULL(employee_mail_address2, '') AS employee_mail_address2 ,
                 employee_mail_city ,
                 employee_mail_state ,
                 employee_mail_zip ,
                 ISNULL(is_paperless, 0) AS is_paperless ,
                 billing_client_name ,
                 work_site_employer_address ,
                 productioncompany ,
                 controlling_employer_address ,
                 is_lastpage
        FROM     #tworking
        WHERE    ISNULL(dont_print, 0) = 0
        ORDER BY CASE WHEN @P_Order_By = 'Check' THEN check_number
                      WHEN @P_Order_By = 'LastFirst' THEN
                          CONCAT(employee_last_name, employee_first_name)
                      WHEN @P_Order_By = 'BatchLastFirst' THEN
                          CONCAT(
                                    batch_number ,
                                    employee_last_name ,
                                    employee_first_name
                                )
                      WHEN @P_Order_By = 'ProjectLastFirst' THEN
                          CONCAT(
                                    job_name ,
                                    employee_last_name ,
                                    employee_first_name
                                )
                      WHEN @P_Order_By = 'ClientLastFirst' THEN
                          CONCAT(
                                    customer_name ,
                                    employee_last_name ,
                                    employee_first_name
                                )
                      WHEN @P_Order_By = 'DDCheckLast' THEN
                          CONCAT(
                                    CASE WHEN payment_type = 'D' THEN 'a'
                                         ELSE 'b'
                                    END ,
                                    employee_last_name ,
                                    employee_first_name
                                )
                      ELSE check_number
                 END ,
                 check_number ,
                 employee_last_name ,
                 employee_first_name ,
                 employee_middle_initial ,
                 pay_sheet_id ,
                 check_page;

        ----------------------------------------------------------------------------------------------------
        -- Temp tables
        IF OBJECT_ID('tempdb..#tmp_filter_pr_invoice_group') IS NOT NULL
            DROP TABLE #tmp_filter_pr_invoice_group;

        IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
            DROP TABLE #tworking;

        IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
            DROP TABLE #tworkingclone;

        IF OBJECT_ID('tempdb..#tWorkingClone2') IS NOT NULL
            DROP TABLE #tworkingclone2;

        IF OBJECT_ID('tempdb..#tWorkingClone4') IS NOT NULL
            DROP TABLE #tworkingclone4;

        IF OBJECT_ID('tempdb..#tmp_deduction_working') IS NOT NULL
            DROP TABLE #tmp_deduction_working;

        IF OBJECT_ID('tempdb..#tmp_earnings_working') IS NOT NULL
            DROP TABLE #tmp_earnings_working;

        IF OBJECT_ID('tempdb..#tmp_fringe_working') IS NOT NULL
            DROP TABLE #tmp_fringe_working;

        IF OBJECT_ID('tempdb..#tmp_filter_ps_pay_sheet_master') IS NOT NULL
            DROP TABLE #tmp_filter_ps_pay_sheet_master;

        IF OBJECT_ID('tempdb..#temp_filter_eor_employee') IS NOT NULL
            DROP TABLE #temp_filter_eor_employee;

        IF OBJECT_ID('tempdb..#tmp_separate_exp_chk_flag') IS NOT NULL
            DROP TABLE #tmp_separate_exp_chk_flag;

        IF OBJECT_ID('tempdb..#tmp_cur_fed_taxable') IS NOT NULL
            DROP TABLE #tmp_cur_fed_taxable;

        IF OBJECT_ID('tempdb..#min_batch') IS NOT NULL
            DROP TABLE #min_batch;

        IF OBJECT_ID('tempdb..#cur_grs') IS NOT NULL
            DROP TABLE #cur_grs;

        IF OBJECT_ID('tempdb..#cur_grs_exp_ck') IS NOT NULL
            DROP TABLE #cur_grs_exp_ck;

        IF OBJECT_ID('tempdb..#cur_grs_not_exp_ck') IS NOT NULL
            DROP TABLE #cur_grs_not_exp_ck;

        IF OBJECT_ID('tempdb..#cur_tax') IS NOT NULL
            DROP TABLE #cur_tax;

        IF OBJECT_ID('tempdb..#cur_ded') IS NOT NULL
            DROP TABLE #cur_ded;

        IF OBJECT_ID('tempdb..#cur_garn') IS NOT NULL
            DROP TABLE #cur_garn;

        IF OBJECT_ID('tempdb..#ytd_grs') IS NOT NULL
            DROP TABLE #ytd_grs;

        IF OBJECT_ID('tempdb..#ytd_tax') IS NOT NULL
            DROP TABLE #ytd_tax;

        IF OBJECT_ID('tempdb..#ytd_ded') IS NOT NULL
            DROP TABLE #ytd_ded;

        IF OBJECT_ID('tempdb..#ytd_garn') IS NOT NULL
            DROP TABLE #ytd_garn;

        IF OBJECT_ID('tempdb..#zz_ig_employee_states') IS NOT NULL
            DROP TABLE #zz_ig_employee_states;

        IF OBJECT_ID('tempdb..#zz_ig_employee_state_w4') IS NOT NULL
            DROP TABLE #zz_ig_employee_state_w4;

        IF OBJECT_ID('tempdb..#tmp_working_pay_sheets') IS NOT NULL
            DROP TABLE #tmp_working_pay_sheets;

        IF OBJECT_ID('tempdb..#tmp_working_pay_sheets_tc') IS NOT NULL
            DROP TABLE #tmp_working_pay_sheets_tc;

        IF OBJECT_ID('tempdb..#ytd2_tax') IS NOT NULL
            DROP TABLE #ytd2_tax;

        IF OBJECT_ID('tempdb..#ytd2_ded') IS NOT NULL
            DROP TABLE #ytd2_ded;

        IF OBJECT_ID('tempdb..#ytd2_garn') IS NOT NULL
            DROP TABLE #ytd2_garn;

        IF OBJECT_ID('tempdb..#ytd2_mtf') IS NOT NULL
            DROP TABLE #ytd2_mtf;

        IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
            DROP TABLE #tmp_client_id;

        IF OBJECT_ID('tempdb..#tmp_gross_ytd_lines_ps') IS NOT NULL
            DROP TABLE #tmp_gross_ytd_lines_ps;
    ----------------------------------------------------------------------------------------------------
    END;
GO
