SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_New] 

                                                @P_Eor_Id                TINYINT, 
                                                @P_User_Id               INT, 
                                                @P_Client_Id             VARCHAR(MAX),
                                                @P_Invoice_Group_Id_From BIGINT, 
                                                @P_Invoice_Group_Id_To   BIGINT, 
                                                @P_Batch_Id_From         BIGINT,
                                                @P_Batch_Id_To           BIGINT,
                                                @P_Ssn_From              VARCHAR(10),
                                                @P_Ssn_To                VARCHAR(10),
                                                @P_Check_Number_From     INT,
                                                @P_Check_Number_To       INT,
                                                @P_Check_Date_From       DATE,
                                                @P_Check_Date_To         DATE,
                                                @P_Print_Check           BIT = 1,
                                                @P_Display_Deductions    BIT = 1,-- Used for pDeductionsDisplay parameter in subreport stored procedure
                                                @P_Is_Sent_To_Gl_Only    VARCHAR(5), 
                                                @P_Order_By              VARCHAR(50), 
                                                @P_Show_Dd_Details       BIT = 1,
                                                @P_Is_Check_Stub         BIT = 0,
                                                @P_Is_Features_Checks    SMALLINT = 0,
                                                @P_Is_Bmp                BIT = 0,
												@p_Is_Gtn				 Bit=0

AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      DECLARE @V_Earnings_Rows_Per_Page INT = 15;

      DECLARE @V_Is_Prod INT = 1;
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
           idtable                       INT IDENTITY,
           idclient                      BIGINT,
           invoice_group_id              BIGINT,
           finalized_date                DATETIME,
           pay_sheet_id                  BIGINT,
           ps_payment_id                 BIGINT,
           pay_sheet_reprint_id          BIGINT NULL,
           payment_number                SMALLINT,
           void_status                   INT,
           separate_expense_check_flag   INT,
           employer_name                 VARCHAR(50),
           employer_fed_id               VARCHAR(10),
           employer_address1             VARCHAR(45),
           employer_address2             VARCHAR(45),
           employer_city                 VARCHAR(45),
           employer_state                VARCHAR(15),
           employer_zip                  VARCHAR(10),
           office_phone                  VARCHAR(20),
           department                    VARCHAR(50),
           is_pay_to_agent               SMALLINT,
           idagent                       BIGINT,
           agent_name                    VARCHAR(40),
           agent_address1                VARCHAR(40),
           agent_address2                VARCHAR(40),
           agent_city                    VARCHAR(20),
           agent_state                   VARCHAR(15),
           agent_zip                     VARCHAR(10),
           eor_employee_id               BIGINT,
           employee_number               VARCHAR(50),
           employee_last_name            VARCHAR(45),
           employee_first_name           VARCHAR(45),
           employee_middle_initial       VARCHAR(2),
           employee_name                 VARCHAR(500),
           employee_address1             VARCHAR(50),
           employee_address2             VARCHAR(50),
           employee_city                 VARCHAR(50),
           employee_state                VARCHAR(10),
           employee_zip                  VARCHAR(50),
           social_security               VARCHAR(50),
           employee_type                 VARCHAR(5),
           employee_fed_id               VARCHAR(11),
           employee_corp_name            VARCHAR(45),
           employee_corp_address1        VARCHAR(100),
           employee_corp_address2        VARCHAR(100),
           employee_corp_city            VARCHAR(50),
           employee_corp_state           VARCHAR(15),
           employee_corp_zip             VARCHAR(10),
           home_division                 VARCHAR(10),
           home_department               VARCHAR(10),
           pay_period_start              DATE,
           pay_period_end                DATE,
           check_pay_period_override     VARCHAR(25),
           bank_id                       BIGINT,
           bank_name                     VARCHAR(35),
           bank_city                     VARCHAR(20),
           bank_state                    VARCHAR(15),
           bank_route                    VARCHAR(9),
           bank_fraction                 VARCHAR(50),
           bank_account                  VARCHAR(20),
           payment_type                  VARCHAR(1),
           check_date                    DATE,
           check_number                  VARCHAR(50),
           check_amount                  DECIMAL(18, 2),
           check_amount_words            VARCHAR(1000),
           dd_bank_name                  VARCHAR(45),
           direct_deposit_amount         DECIMAL(18, 2),
           check_stub_notes              VARCHAR(1000),
           print_check_date              VARCHAR(50),
           print_check_amount            VARCHAR(100),
           current_federal_taxable_wages DECIMAL(18, 2),
           current_taxable               DECIMAL(18, 2),
           current_nontaxable            DECIMAL(18, 2),
           current_earnings              DECIMAL(18, 2),
           current_deductions            DECIMAL(18, 2),
           net_pay                       DECIMAL(18, 2),
           ytd_taxable                   DECIMAL(18, 2),
           ytd_nontaxable                DECIMAL(18, 2),
           ytd_earnings                  DECIMAL(18, 2),
           ytd_deductions                DECIMAL(18, 2),
           ytd_net_pay                   DECIMAL(18, 2),
           customer_name                 VARCHAR(100),
           job_number                    VARCHAR(50),
           batch_number                  BIGINT,
           job_type                      VARCHAR(50),
           job_name                      VARCHAR(50),
           job_client                    VARCHAR(150),
           client_job_number             VARCHAR(50),
           marital_status_fed            VARCHAR(50),
           marital_status_state          VARCHAR(50),
           rec_studio                    VARCHAR(50),
           work_state                    VARCHAR(500),
           residence_state               VARCHAR(50),
           fed_allowance                 VARCHAR(20),
           fed_additional_wh             DECIMAL(16, 2),
           state_allowance               VARCHAR(20),
           state_additional_wh           DECIMAL(9, 2),
           pay_frequency                 VARCHAR(50),
           recording_city                VARCHAR(50),
           payment_memo_line             VARCHAR(255),
           office_memo_line              VARCHAR(255),
           production_company_memo       VARCHAR(255),
           div_dept_memo                 VARCHAR(50),
           void_watermark_text           VARCHAR(100),
           earnings_total_units          DECIMAL(18, 2),
           earnings_total_pen_units      DECIMAL(18, 2),
           earnings_total_amount         DECIMAL(18, 2),
           deduction_rows                SMALLINT,
           earnings_rows                 SMALLINT,
           contributions_rows            SMALLINT,
           check_pages_total             SMALLINT,
           check_page                    SMALLINT,
           split_payments_flag           SMALLINT,
           direct_deposit_memo_amount    DECIMAL(18, 2),
           direct_deposit_split          VARCHAR(225),
           note_vacation_paid            VARCHAR(10) DEFAULT 'None',
           note_holiday_paid             VARCHAR(10) DEFAULT 'None',
           micr_line                     VARCHAR(255),
           dont_print                    SMALLINT,
           is_features                   SMALLINT,
           is_corp                       SMALLINT,
           employee_mail_address1        VARCHAR(100),
           employee_mail_address2        VARCHAR(100),
           employee_mail_city            VARCHAR(50),
           employee_mail_state           VARCHAR(15),
           employee_mail_zip             VARCHAR(10),
           is_paperless                  SMALLINT,
           billing_client_name           VARCHAR(100),
           work_site_employer_address    VARCHAR(255),
           productioncompany             VARCHAR(150),
           controlling_employer_address  VARCHAR(255),
		   is_reissue_prior_year_check   BIT,
           is_lastpage                   BIT,
		   worked_hours      DECIMAL(9,2),
		   non_worked_hours  DECIMAL(9,2),
		   proj_work_site_employer_address    VARCHAR(255),
           proj_productioncompany             VARCHAR(150),
		   proj_customer_name                 VARCHAR(100),
        );

      CREATE NONCLUSTERED COLUMNSTORE INDEX Idx_tworking_pay_sheet_id
        ON #tworking ( pay_sheet_id,ps_payment_id );

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        );

      SET @Sql = 'INSERT INTO #tmp_client_id Select '
                 + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ');

      EXEC sp_executesql
        @Sql;

      /*We need this here because when running report, crystal does a database verify
      with all NULL parameters and it takes a long time if this code isn't here*/
      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT invoice_group_id,
                   finalized_date,
                   pay_sheet_id,
                   ps_payment_id,
                   void_status,
                   separate_expense_check_flag,
                   employer_name,
                   employer_fed_id,
                   employer_address1,
                   employer_address2,
                   employer_city,
                   employer_state,
                   employer_zip,
                   office_phone,
                   department,
                   is_pay_to_agent,
                   idagent,
                   agent_name,
                   agent_address1,
                   agent_address2,
                   agent_city,
                   agent_state,
                   agent_zip,
                   eor_employee_id,
                   employee_number,
                   employee_name,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   social_security,
                   employee_type,
                   employee_fed_id,
                   employee_corp_name,
                   employee_corp_address1,
                   employee_corp_address2,
                   employee_corp_city,
                   employee_corp_state,
                   employee_corp_zip,
                   home_division,
                   home_department,
                   pay_period_start,
                   pay_period_end,
                   check_pay_period_override,
                   bank_id,
                   bank_name,
                   bank_city,
                   bank_state,
                   bank_route,
                   bank_fraction,
                   bank_account,
                   payment_type,
                   check_date,
                   check_number,
                   check_amount,
                   check_amount_words,
                   direct_deposit_amount,
                   check_stub_notes,
                   print_check_date,
                   print_check_amount,
                   current_federal_taxable_wages,
                   current_taxable,
                   current_nontaxable,
                   current_earnings,
                   current_deductions,
                   net_pay,
                   ytd_taxable,
                   ytd_nontaxable,
                   ytd_earnings,
                   ytd_deductions,
                   ytd_net_pay,
                   customer_name,
                   job_number,
                   batch_number,
                   job_type,
                   job_name,
                   job_client,
                   client_job_number,
                   marital_status_fed,
                   marital_status_state,
                   rec_studio,
                   work_state,
                   residence_state,
                   fed_allowance,
                   fed_additional_wh,
                   state_allowance,
                   state_additional_wh,
                   pay_frequency,
                   recording_city,
                   payment_memo_line,
                   office_memo_line,
                   production_company_memo,
                   div_dept_memo,
                   void_watermark_text,
                   earnings_total_units,
                   earnings_total_pen_units,
                   earnings_total_amount,
                   deduction_rows,
                   earnings_rows,
                   check_pages_total,
                   check_page,
                   split_payments_flag,
                   direct_deposit_memo_amount,
                   note_vacation_paid,
                   note_holiday_paid,
                   micr_line,
                   is_features,
                   is_corp,
                   employee_mail_address1,
                   employee_mail_address2,
                   employee_mail_city,
                   employee_mail_state,
                   employee_mail_zip,
                   billing_client_name,
                   work_site_employer_address,
                   productioncompany
            FROM   #tworking;

            RETURN;
        END;

      CREATE TABLE #tmp_deduction_working
        (
           pay_sheet_id             BIGINT,
           ps_payment_id            BIGINT,
           deduction_description    VARCHAR(100),
           current_deduction_amount DECIMAL(18, 2),
           ytd_deduction_amount     DECIMAL(18, 2)
        );

      CREATE NONCLUSTERED COLUMNSTORE INDEX  Ix_#tmp_deduction_working_pay_sheet_id
        ON #tmp_deduction_working ( pay_sheet_id,ps_payment_id );

      CREATE TABLE #tmp_earnings_working
        (
           pay_sheet_id         BIGINT,
           ps_payment_id        BIGINT,
           void_status          VARCHAR(1),
           work_start_date      DATE,
           work_end_date        DATE,
           union_number         VARCHAR(50),
           work_state           VARCHAR(20),
           earnings_description VARCHAR(100),
           units                DECIMAL(18, 2),
           pen_units            DECIMAL(18, 2),
           rate                 DECIMAL(18, 2),
           earnings_amount      DECIMAL(18, 2),
           is_vacation          SMALLINT,
           is_holiday           SMALLINT,
           is_features          SMALLINT		   
        );

      CREATE  NONCLUSTERED COLUMNSTORE INDEX Ix_#tmp_earnings_working_pay_sheet_id
        ON #tmp_earnings_working ( pay_sheet_id,ps_payment_id );

      CREATE TABLE #tmp_fringe_working
        (
           tc_fringe_id                      BIGINT,
           pay_sheet_id                      BIGINT,
           ps_payment_id                     BIGINT,
           void_status                       VARCHAR(1),
           is_holiday                        SMALLINT,
           holiday_accrual_amount            DECIMAL(18, 2),
           fringe_sub_type                   VARCHAR(100),
           is_bill_to_client                 BIT,
           is_display_employer_contributions BIT
        );

      CREATE  NONCLUSTERED COLUMNSTORE INDEX Ix_#tmp_fringe_working_pay_sheet_id
        ON #tmp_fringe_working ( pay_sheet_id ,ps_payment_id);


      CREATE TABLE #tmp_filter_pr_invoice_group
        (
           invoice_group_id BIGINT
        );

      CREATE INDEX Ix_#tmp_filter_pr_invoice_group_invoice_group_id
        ON #tmp_filter_pr_invoice_group ( invoice_group_id );

      CREATE TABLE #tmp_separate_exp_chk_flag
        (
           pay_sheet_id                BIGINT,
           ps_payment_id               BIGINT,
           separate_expense_check_flag INT
        );

      CREATE  NONCLUSTERED COLUMNSTORE INDEX Ix_#tmp_separate_exp_chk_flag_pay_sheet_id
        ON #tmp_separate_exp_chk_flag ( pay_sheet_id,ps_payment_id );


      CREATE TABLE #tmp_cur_fed_taxable
        (
           pay_sheet_id                  BIGINT,
           is_void_check                 SMALLINT,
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
/* New temp table to pass values for  child SP */
																					 
		
		IF OBJECT_ID('tempdb..#temp_Gtn') IS NOT NULL
        DROP TABLE #temp_Gtn;

		create table #temp_Gtn(Is_Gtn bit,invoice_group_id BIGINT );
		insert into #temp_Gtn
		SELECT IIF(@P_Is_Gtn=1,1,0),@P_Invoice_Group_Id_From												   

      IF @P_Is_Check_Stub = 1
        BEGIN
            INSERT INTO #tmp_filter_pr_invoice_group
                        (invoice_group_id)
            SELECT     DISTINCT
                       ps.invoice_group_id
            FROM       CapsPay.Ps_Payment pp
            INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = pp.pay_sheet_id
                                                  AND ps.is_deleted = 0
            WHERE      @P_Check_Number_To = pp.check_number
                       AND pp.is_deleted = 0;
        END;
/* Else case to accomodate new variable @P_Is_Gtn */	
		ELSE IF @P_Is_Gtn=1
		BEGIN
		INSERT INTO #tmp_filter_pr_invoice_group
                        (invoice_group_id) values(@P_Invoice_Group_Id_From);
		END			 

      ELSE
        BEGIN
            INSERT INTO #tmp_filter_pr_invoice_group
                        (invoice_group_id)
            SELECT     DISTINCT
                       ig.invoice_group_id
            FROM       CapsPay.Pr_Invoice_Group ig
            INNER JOIN CapsPay.Cl_Client cl ON ig.client_id = cl.client_id
            INNER JOIN CapsPay.Pr_Invoice inv ON inv.invoice_group_id = ig.invoice_group_id
                                                 AND inv.is_deleted = 0
                                                 AND ig.is_deleted = 0
            INNER JOIN CapsPay.Pa_Batch pb ON pb.invoice_id = inv.invoice_id
                                              AND pb.is_deleted = 0
            INNER JOIN CapsPay.Ps_Pay_Sheet ps ON inv.invoice_group_id = ps.invoice_group_id
                                                  AND ps.is_deleted = 0
            INNER JOIN CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps.eor_employee_id
            INNER JOIN CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                               AND emp_m.is_deleted = 0
            INNER JOIN CapsPay.Ps_Payment pp ON pp.pay_sheet_id = ps.pay_sheet_id
                                                AND pp.is_deleted = 0
            WHERE      (ISNULL(@P_Eor_Id, '') = ''
                         OR @P_Eor_Id = ig.eor_id)
                       AND (@P_Client_Id IS NULL
                             OR (cl.client_id IN (SELECT *
                                                  FROM   #tmp_client_id)))
                       AND (@P_Invoice_Group_Id_From IS NULL
                             OR ig.invoice_group_id BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To)
                       AND (ISNULL(@P_Batch_Id_From, '') = ''
                             OR @P_Batch_Id_From <= pb.batch_id)
                       AND (ISNULL(@P_Batch_Id_To, '') = ''
                             OR @P_Batch_Id_To >= pb.batch_id)
                       AND (ISNULL(@P_Ssn_From, '') = ''
                             OR @P_Ssn_From <= emp_m.ssn)
                       AND (ISNULL(@P_Ssn_To, '') = ''
                             OR @P_Ssn_To >= emp_m.ssn)
                       AND (ISNULL(@P_Check_Number_From, '') = ''
                             OR @P_Check_Number_From <= pp.check_number)
                       AND (ISNULL(@P_Check_Number_To, '') = ''
                             OR @P_Check_Number_To >= pp.check_number)
                       AND (ISNULL(@P_Check_Date_From, '') = ''
                             OR @P_Check_Date_From <= ps.pay_date)
                       AND (ISNULL(@P_Check_Date_To, '') = ''
                             OR @P_Check_Date_To >= ps.pay_date)
                       AND (ISNULL(@P_Is_Sent_To_Gl_Only, '') != 'true'
                             OR ig.is_sent_to_accounting = 1);
        END;
	
	--select * from #tmp_filter_pr_invoice_group

      CREATE TABLE #tmp_filter_ps_pay_sheet_master
        (
           pay_sheet_id BIGINT
        );

      CREATE INDEX Ix_#tmp_filter_ps_pay_sheet_master_pay_sheet_id
        ON #tmp_filter_ps_pay_sheet_master ( pay_sheet_id );

      INSERT #tmp_filter_ps_pay_sheet_master
      SELECT     pay_sheet_id
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN #tmp_filter_pr_invoice_group filt ON ps.invoice_group_id = filt.invoice_group_id
                                                      AND ps.is_deleted = 0;

	--SELECT * FROM #tmp_filter_ps_pay_sheet_master
	--END

IF EXISTS( SELECT          ps.pay_sheet_reprint_id
            FROM            CapsPay.Ps_Pay_Sheet ps
            INNER JOIN      #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = ps.pay_sheet_id
                                                                       AND ps.is_deleted = 0
            LEFT OUTER JOIN #tmp_filter_ps_pay_sheet_master filt_ps_reprint ON filt_ps_reprint.pay_sheet_id = ps.pay_sheet_reprint_id
            WHERE           ps.pay_sheet_reprint_id IS NOT NULL
                            AND filt_ps_reprint.pay_sheet_id IS NULL)
BEGIN
  INSERT INTO #tmp_filter_ps_pay_sheet_master
            SELECT          ps.pay_sheet_reprint_id
            FROM            CapsPay.Ps_Pay_Sheet ps
            INNER JOIN      #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = ps.pay_sheet_id
                                                                       AND ps.is_deleted = 0
            LEFT OUTER JOIN #tmp_filter_ps_pay_sheet_master filt_ps_reprint ON filt_ps_reprint.pay_sheet_id = ps.pay_sheet_reprint_id
            WHERE           ps.pay_sheet_reprint_id IS NOT NULL
                            AND filt_ps_reprint.pay_sheet_id IS NULL;
END												  
--SELECT * FROM #tmp_filter_ps_pay_sheet_master


      -- We need to add Pay_Sheet_Reprint_Id fields to the pay_sheet_id filter
      WHILE (@V_Is_Pay_Sheet_Reprint_Id > 0)
        BEGIN
            SET NOCOUNT OFF;

            INSERT INTO #tmp_filter_ps_pay_sheet_master
            SELECT          ps.pay_sheet_reprint_id
            FROM            CapsPay.Ps_Pay_Sheet ps
            INNER JOIN      #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = ps.pay_sheet_id
                                                                       AND ps.is_deleted = 0
            LEFT OUTER JOIN #tmp_filter_ps_pay_sheet_master filt_ps_reprint ON filt_ps_reprint.pay_sheet_id = ps.pay_sheet_reprint_id
            WHERE           ps.pay_sheet_reprint_id IS NOT NULL
                            AND filt_ps_reprint.pay_sheet_id IS NULL;

            SET @V_Is_Pay_Sheet_Reprint_Id = @@ROWCOUNT;
        END;

      SET NOCOUNT ON;

      INSERT #temp_filter_eor_employee
      SELECT     DISTINCT
                 ps.eor_employee_id
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
      ORDER      BY
        ps.eor_employee_id;

      INSERT INTO #tmp_separate_exp_chk_flag
                  (pay_sheet_id,
                   ps_payment_id,
                   separate_expense_check_flag)
      SELECT     ps.pay_sheet_id,
                 pp.ps_payment_id,
                 (CASE
                    WHEN EXISTS (SELECT 1
                                 FROM   CapsPay.Ps_Payment ipp
                                 WHERE  ipp.is_deleted = 0
                                        AND ipp.is_sep_expense = 1
                                        AND ipp.pay_sheet_id = ps.pay_sheet_id
                                        AND ipp.ps_payment_id = pp.ps_payment_id) THEN
                      1
                    WHEN EXISTS (SELECT 1
                                 FROM   CapsPay.Ps_Payment ipp
                                 WHERE  ipp.is_deleted = 0
                                        AND ipp.is_sep_expense = 1
                                        AND ipp.pay_sheet_id = ps.pay_sheet_id
                                        AND ipp.ps_payment_id <> pp.ps_payment_id) THEN
                      0
                    ELSE
                      NULL
                  END) AS separate_expense_check_flag
      FROM       #tmp_filter_pr_invoice_group filt_ig
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON filt_ig.invoice_group_id = ps.invoice_group_id
                                            AND ps.is_deleted = 0
      INNER JOIN CapsPay.Ps_Payment pp ON ps.pay_sheet_id = pp.pay_sheet_id
                                          AND pp.is_deleted = 0;

      INSERT INTO #tmp_cur_fed_taxable
                  (pay_sheet_id,
                   is_void_check,
                   current_federal_taxable_wages)
      SELECT          tch.pay_sheet_id,
                      ISNULL(tcha.is_void_check, 0) AS is_void_check,
                      SUM(tax.taxable_amount) AS taxable
      FROM            #tmp_filter_ps_pay_sheet_master filt_ps
      INNER JOIN      CapsPay.Tc_Timecard_Header tch ON filt_ps.pay_sheet_id = tch.pay_sheet_id
                                                        AND tch.is_deleted = 0
      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
      INNER JOIN      CapsPay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                                AND tax.is_deleted = 0
      INNER JOIN      CapsPay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = tax.tax_type_id
                                                      AND tax_type.is_deleted = 0
                                                      AND tax.is_deleted = 0
                                                      AND tax_type.tax_type = '00-000-0000-FIT-000'
      GROUP           BY
        tch.pay_sheet_id,
        ISNULL(tcha.is_void_check, 0);

																				 

      --	current transactions
      CREATE TABLE #min_batch
        (
           pay_sheet_id     BIGINT,
           batch_id         BIGINT,
           proj_name        VARCHAR(50),
           overide_job_name VARCHAR(150),
           is_features      SMALLINT
        );

      CREATE NONCLUSTERED COLUMNSTORE INDEX Ix_#min_batch_batch_id
        ON #min_batch ( batch_id,pay_sheet_id );


      CREATE TABLE #cur_grs
        (
           pay_sheet_id            BIGINT,
           is_void_check           SMALLINT,
           min_work_start_date     DATE,
           max_work_end_date       DATE,
           work_states             VARCHAR(2000),
           gross_amount            DECIMAL(18, 2),
           taxable_gross_amount    DECIMAL(18, 2),
           nontaxable_gross_amount DECIMAL(18, 2),
		   worked_hours      DECIMAL(9,2),
		   non_worked_hours  DECIMAL(9,2)
        );

      CREATE INDEX Idx_cur_grs_pay_sheet_id
        ON #cur_grs ( pay_sheet_id );

      CREATE TABLE #cur_grs_exp_ck
        (
           pay_sheet_id            BIGINT,
           is_void_check           SMALLINT,
           min_work_start_date     DATE,
           max_work_end_date       DATE,
           work_states             VARCHAR(2000),
           gross_amount            DECIMAL(18, 2),
           taxable_gross_amount    DECIMAL(18, 2),
           nontaxable_gross_amount DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#cur_grs_exp_ck_pay_sheet_id
        ON #cur_grs_exp_ck ( pay_sheet_id );

      CREATE TABLE #cur_grs_not_exp_ck
        (
           pay_sheet_id            BIGINT,
           is_void_check           SMALLINT,
           min_work_start_date     DATE,
           max_work_end_date       DATE,
           work_states             VARCHAR(2000),
           gross_amount            DECIMAL(18, 2),
           taxable_gross_amount    DECIMAL(18, 2),
           nontaxable_gross_amount DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#cur_grs_not_exp_ck_pay_sheet_id
        ON #cur_grs_not_exp_ck ( pay_sheet_id );

      CREATE TABLE #cur_tax
        (
           pay_sheet_id  BIGINT,
           is_void_check SMALLINT,
           tax_amount    DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#cur_tax_pay_sheet_id
        ON #cur_tax ( pay_sheet_id );

      CREATE TABLE #cur_ded
        (
           pay_sheet_id     BIGINT,
           is_void_check    SMALLINT,
           deduction_amount DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#cur_ded_pay_sheet_id
        ON #cur_ded ( pay_sheet_id );

      CREATE TABLE #cur_garn
        (
           pay_sheet_id       BIGINT,
           is_void_check      SMALLINT,
           garnishment_amount DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#cur_garn_pay_sheet_id
        ON #cur_garn ( pay_sheet_id );


      --	if multiple batches/projects, pick one
      INSERT #min_batch
      SELECT pay_sheet_id,
             COALESCE(batch_id, batch_id_min) AS batch_id,
             COALESCE(proj_name, proj_name_min) AS Proj_Name,
             --	job move?
             CASE
               WHEN COALESCE(proj_name, proj_name_min) != proj_name_orig THEN
                 CONCAT('** Job move from ', proj_name_orig, ' batch (', batch_id_orig, ') to ', proj_name)
               ELSE
                 NULL
             END AS overide_job_name,
             is_features
      FROM   (SELECT          tch.pay_sheet_id,
                              MIN(proj.proj_name) AS Proj_Name_min,
                              MIN(CASE
                                    WHEN ISNULL(tcha.is_negative_adjustment, 0) = 0 THEN
                                      proj.proj_name
                                    ELSE
                                      NULL
                                  END) AS Proj_Name,
                              MAX(proj_orig.proj_name) AS Proj_Name_orig,
                              MIN(pb.batch_id) AS batch_id_min,
                              MIN(CASE
                                    WHEN ISNULL(tcha.is_negative_adjustment, 0) = 0 THEN
                                      pb.batch_id
                                    ELSE
                                      NULL
                                  END) AS batch_id,
                              MIN(batch_orig.batch_id) AS batch_id_orig,
                              CASE
                                WHEN UPPER(RTRIM(LTRIM(MAX(cl.check_stub_detail)))) = 'FEATURE' THEN
                                  1
                                ELSE
                                  0
                              END AS is_features
              FROM            #tmp_filter_ps_pay_sheet_master filt_ps
              INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = filt_ps.pay_sheet_id
              LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
              INNER JOIN      CapsPay.Pa_Batch pb ON pb.batch_id = tch.batch_id
                                                     AND pb.is_deleted = 0
              INNER JOIN      CapsPay.Cl_Project proj ON pb.project_id = proj.project_id
                                                         AND proj.is_deleted = 0
              INNER JOIN      CapsPay.Cl_Client cl ON proj.client_id = cl.client_id
                                                      AND cl.is_deleted = 0
              LEFT JOIN       CapsPay.Su_Tracking_Key_Set tk_set ON cl.tracking_key_set_id = tk_set.tracking_key_set_id
                                                                    AND tk_set.is_deleted = 0
              LEFT OUTER JOIN CapsPay.Tc_Timecard_Header tch_orig ON tch_orig.timecard_header_id = tch.timecard_header_adjusted_from_id
                                                                     AND tch_orig.is_deleted = 0
              LEFT JOIN       CapsPay.Pa_Batch batch_orig ON tch_orig.batch_id = batch_orig.batch_id
                                                             AND batch_orig.is_deleted = 0
              LEFT JOIN       CapsPay.Cl_Project proj_orig ON batch_orig.project_id = proj_orig.project_id
                                                              AND proj_orig.is_deleted = 0
              GROUP           BY
               tch.pay_sheet_id) adj_proj;

      IF OBJECT_ID('tempdb..#tmp_gross_lines') IS NOT NULL
        DROP TABLE #tmp_gross_lines;

      SELECT gl.*
      INTO   #tmp_gross_lines
      FROM   (
             --Gross
             SELECT     tch.timecard_header_id,
                        tch.pay_sheet_id,
                        un.union_id,
                        sched_occ.[description] AS occ_desc,
                        COALESCE(tcg.pay_rate, tcd.pay_rate, tch.pay_rate) AS pay_rate,
                        ISNULL(tcg.work_start_date, tcd.g_date) AS Work_Start_Date,
                        ISNULL(tcg.work_end_date, tcd.g_date) AS Work_End_Date,
                        tcg.work_state,
                        tcg.g_hours AS pay_units,
                        tcg.g_gross AS pay_amount,
                        tcg.g_pension_hours AS pension_hours,
                        tcg.pay_type_id,
                        tcg.is_expense,
                        tcg.is_taxable
             FROM       #tmp_filter_ps_pay_sheet_master filt_ps
             INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
                                                   AND ps.is_deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                          AND tch.is_deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_header_id = tch.timecard_header_id
                                                       AND tcd.is_deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_day_id = tcd.timecard_day_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = ISNULL(tcg.schedule_occupation_id, tcd.schedule_occupation_id)
                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = COALESCE(tcg.project_location_id, tcd.project_location_id)
             INNER JOIN CapsPay.Su_Location loc ON loc.location_id = COALESCE(proj_loc.location_id, tcd.location_id)
                                                   AND loc.is_deleted = 0
             INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                     AND un.is_deleted = 0
             --Hour card expenses with timecard day is null
             UNION ALL
             SELECT     tch.timecard_header_id,
                        tch.pay_sheet_id,
                        un.union_id,
                        sched_occ.[description] AS occ_desc,
                        COALESCE(tcg.pay_rate, tch.pay_rate) AS pay_rate,
                        tcg.work_start_date AS Work_Start_Date,
                        tcg.work_end_date AS Work_End_Date,
                        tcg.work_state,
                        tcg.g_hours AS pay_units,
                        tcg.g_gross AS pay_amount,
                        tcg.g_pension_hours AS pension_hours,
                        tcg.pay_type_id,
                        tcg.is_expense,
                        tcg.is_taxable
             FROM       #tmp_filter_ps_pay_sheet_master filt_ps
             INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
                                                   AND ps.is_deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                          AND tch.is_deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                         AND tcg.is_deleted = 0
             INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = tcg.schedule_occupation_id
                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tcg.project_location_id
             INNER JOIN CapsPay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                   AND loc.is_deleted = 0
             INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = ISNULL(tcg.union_local_id, tch.union_local_id)
                                                     AND un.is_deleted = 0
             WHERE      tcg.timecard_day_id IS NULL
             --Expenses
             UNION ALL
             SELECT     tch.timecard_header_id,
                        tch.pay_sheet_id,
                        un.union_id,
                        sched_occ.[description] AS occ_desc,
                        tce.expense_rate AS pay_rate,
                        tce.expense_date AS Work_Start_Date,
                        tce.expense_date AS Work_End_Date,
                        loc.loc_state AS work_state,
                        tce.expense_quantity AS pay_units,
                        tce.expense_amount AS pay_amount,
                        IIF(tce.is_fringeable = 1, IIF(tce.expense_quantity = 0, 1.0, tce.expense_quantity), 0) AS pension_hours,
                        tce.pay_type_id,
                        tce.is_expense AS is_expense,
                        tce.is_taxable
             FROM       #tmp_filter_ps_pay_sheet_master filt_ps
             INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
                                                   AND ps.is_deleted = 0
             INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                          AND tch.is_deleted = 0
             INNER JOIN CapsPay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                  AND tce.is_deleted = 0
             INNER JOIN CapsPay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
             INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                    AND sched_occ.is_deleted = 0
             INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = ISNULL(tce.project_location_id, tch.project_location_id)
             INNER JOIN CapsPay.Su_Location loc ON loc.location_id = COALESCE(tce.location_id, proj_loc.location_id, tch.location_id)
                                                   AND loc.is_deleted = 0
             INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                     AND un.is_deleted = 0
             WHERE      tch.is_deleted = 0
                        AND ISNULL(tch.timecard_type_id, 0) != 5
              --Other Pay
              UNION ALL
              SELECT     tch.timecard_header_id,
                         tch.pay_sheet_id,
                         un.union_id,
                         sched_occ.[description] AS occ_desc,
                         tco.other_pay_rate AS pay_rate,
                         tco.other_pay_date AS Work_Start_Date,
                         tco.other_pay_date AS Work_End_Date,
                         loc.loc_state AS work_state,
                         tco.other_pay_quantity AS pay_units,
                         tco.other_pay_total_gross AS pay_amount,
                         IIF(tco.is_fringeable = 1, IIF(tco.other_pay_quantity = 0, 1.0, tco.other_pay_quantity), 0) AS pension_hours,
                         tco.pay_type_id,
                         is_expense AS is_expense,
                         is_taxable AS is_taxable
             FROM       #tmp_filter_ps_pay_sheet_master filt_ps
             INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
                                                   AND ps.is_deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                     AND tco.is_deleted = 0
              INNER JOIN CapsPay.Em_Occupation occ ON occ.occupation_id = tch.occupation_id
              INNER JOIN CapsPay.Hg_Schedule_Occupation sched_occ ON sched_occ.schedule_occupation_id = occ.schedule_occupation_id
                                                                     AND sched_occ.is_deleted = 0
              INNER JOIN CapsPay.Cl_Project_Location proj_loc ON proj_loc.project_location_id = tch.project_location_id
              INNER JOIN CapsPay.Su_Location loc ON loc.location_id = proj_loc.location_id
                                                    AND loc.is_deleted = 0
              INNER JOIN CapsPay.Ax_Union_Local un ON un.union_local_id = tch.union_local_id
                                                      AND un.is_deleted = 0
              WHERE      tch.is_deleted = 0
                         AND ISNULL(tch.timecard_type_id, 0) != 5) AS gl;

															   

      CREATE INDEX Ix_#tmp_gross_lines_pay_sheet_id
        ON #tmp_gross_lines ( pay_sheet_id );

      IF OBJECT_ID('tempdb..#pay_sheet_work_states') IS NOT NULL
        DROP TABLE #pay_sheet_work_states;

      SELECT DISTINCT
             tcg.pay_sheet_id,
             STUFF((SELECT DISTINCT
                           CONCAT(',', itcg.work_state)
                    FROM   #tmp_gross_lines itcg
                    WHERE  itcg.pay_sheet_id = tcg.pay_sheet_id
                    ORDER  BY
                     CONCAT(',', itcg.work_state)
                    FOR XML PATH('')), 1, 1, '') AS work_states
      INTO   #pay_sheet_work_states
      FROM   #tmp_gross_lines tcg;

      CREATE INDEX Ix_pay_sheet_work_states
        ON #pay_sheet_work_states ( pay_sheet_id );

      --	gross
      INSERT #cur_grs
      SELECT          tcg.pay_sheet_id,
                      ISNULL(tcha.is_void_check, 0) AS is_void_check,
                      MIN(tcg.work_start_date) AS min_work_start_date,
                      MAX(tcg.work_end_date) AS max_work_end_date,
                      ps_work_st.work_states,
                      SUM(tcg.pay_amount) AS gross_amount,
                      SUM(CASE
                            WHEN pt.is_taxable = 1 THEN
                              tcg.pay_amount
                            ELSE
                              0
                          END) AS taxable_gross_amount,
                      SUM(CASE
                            WHEN pt.is_taxable = 0 THEN
                              tcg.pay_amount
                            ELSE
                              0
                          END) AS nontaxable_gross_amount,
					 SUM(CASE
                            WHEN pt.Is_Pt_Worked_Hours = 1 THEN
                              tcg.pay_units
                            ELSE
                              0
                          END) worked_hours,
						  					 SUM(CASE
                            WHEN pt.Is_Pt_Non_Worked_Hours = 1 THEN
                              tcg.pay_units
                            ELSE
                              0
                          END) non_worked_hours
      FROM            #tmp_gross_lines tcg
      INNER JOIN      #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = tcg.pay_sheet_id
      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcg.timecard_header_id
      INNER JOIN      CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      LEFT OUTER JOIN #pay_sheet_work_states ps_work_st ON ps_work_st.pay_sheet_id = filt_ps.pay_sheet_id
      GROUP           BY
        tcg.pay_sheet_id,
        ISNULL(tcha.is_void_check, 0),
        ps_work_st.work_states;

      --	gross exp chk
      INSERT #cur_grs_exp_ck
      SELECT          tcg.pay_sheet_id,
                      ISNULL(tcha.is_void_check, 0) AS is_void_check,
                      MIN(tcg.work_start_date) AS min_work_start_date,
                      MAX(tcg.work_end_date) AS max_work_end_date,
                      ps_work_st.work_states,
                      SUM(tcg.pay_amount) AS gross_amount,
                      SUM(CASE
                            WHEN pt.is_taxable = 1 THEN
                              tcg.pay_amount
                            ELSE
                              0
                          END) AS taxable_gross_amount,
                      SUM(CASE
                            WHEN pt.is_taxable = 0 THEN
                              tcg.pay_amount
                            ELSE
                              0
                          END) AS nontaxable_gross_amount
      FROM            #tmp_gross_lines tcg
      INNER JOIN      #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = tcg.pay_sheet_id
      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tcg.timecard_header_id
      INNER JOIN      CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      LEFT OUTER JOIN #pay_sheet_work_states ps_work_st ON ps_work_st.pay_sheet_id = filt_ps.pay_sheet_id
      WHERE           tcg.is_expense = 1
                      AND tcg.is_taxable = 0
      GROUP           BY
        tcg.pay_sheet_id,
        ISNULL(tcha.is_void_check, 0),
        ps_work_st.work_states;

      --	gross not exp chk
      INSERT #cur_grs_not_exp_ck
      SELECT          tcg.pay_sheet_id,
                      ISNULL(tcha.is_void_check, 0) AS is_void_check,
                      MIN(tcg.work_start_date) AS min_work_start_date,
                      MAX(tcg.work_end_date) AS max_work_end_date,
                      ps_work_st.work_states AS work_states,
                      SUM(tcg.pay_amount) AS gross_amount,
                      SUM(CASE
                            WHEN pt.is_taxable = 1 THEN
                              tcg.pay_amount
                            ELSE
                              0
                          END) AS taxable_gross_amount,
                      SUM(CASE
                            WHEN pt.is_taxable = 0 THEN
                              tcg.pay_amount
                            ELSE
                              0
                          END) AS nontaxable_gross_amount
      FROM            #tmp_gross_lines tcg
      INNER JOIN      #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = tcg.pay_sheet_id
      INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                        AND tch.is_deleted = 0
      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
      INNER JOIN      CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
                                                AND pt.is_deleted = 0
      LEFT OUTER JOIN #pay_sheet_work_states ps_work_st ON ps_work_st.pay_sheet_id = filt_ps.pay_sheet_id
      WHERE           NOT (tcg.is_expense = 1
                           AND tcg.is_taxable = 0)
      GROUP           BY
        tcg.pay_sheet_id,
        ISNULL(tcha.is_void_check, 0),
        ps_work_st.work_states;

      --	tax
      INSERT #cur_tax
      SELECT          filt_ps.pay_sheet_id,
                      ISNULL(tcha.is_void_check, 0) AS is_void_check,
                      SUM(tax.amount) AS tax_amount
      FROM            #tmp_filter_ps_pay_sheet_master filt_ps
      INNER JOIN      CapsPay.Tc_Timecard_Header tch ON filt_ps.pay_sheet_id = tch.pay_sheet_id
                                                        AND tch.is_deleted = 0
      INNER JOIN      CapsPay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                                AND tax.is_deleted = 0
      INNER JOIN      CapsPay.Pr_Tax_Type pt ON tax.tax_type_id = pt.tax_type_id
                                                AND tax.is_employee_tax = 1
                                                AND pt.is_deleted = 0
      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tax.timecard_header_id
                                                                    AND tcha.is_deleted = 0
      GROUP           BY
        filt_ps.pay_sheet_id,
        ISNULL(tcha.is_void_check, 0);

      --	ded
      INSERT #cur_ded
      SELECT          tch.pay_sheet_id,
                      ISNULL(tcha.is_void_check, 0) AS is_void_check,
                      SUM(tc_ded.amount) AS deduction_amount
      FROM            CapsPay.Ps_Pay_Sheet ps
      INNER JOIN      #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = ps.pay_sheet_id
      INNER JOIN      CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                        AND tch.is_deleted = 0
      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
      INNER JOIN      CapsPay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                              AND tc_ded.is_deleted = 0
                                                              AND tc_ded.is_not_taken = 0
      INNER JOIN      CapsPay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                            AND ded_type.is_deleted = 0
      GROUP           BY
        tch.pay_sheet_id,
        ISNULL(tcha.is_void_check, 0);

      --	garn/mtf
      INSERT #cur_garn
      SELECT     ded.pay_sheet_id,
                 IIF(ded.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0) AS is_void_check,
                 SUM(ded.amount) AS garnishment_amount
      FROM       CapsPay.Ps_Deduction ded
      INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON filt_ps.pay_sheet_id = ded.pay_sheet_id
      WHERE      ded.is_deleted = 0
      GROUP      BY
        ded.pay_sheet_id,
        IIF(ded.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0); --	YTD tables

														 

      CREATE TABLE #ytd_grs
        (
           pay_sheet_id            BIGINT,
           finalized_date          DATETIME,
           gross_amount            DECIMAL(18, 2),
           taxable_gross_amount    DECIMAL(18, 2),
           nontaxable_gross_amount DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#ytd_grs_pay_sheet_id
        ON #ytd_grs ( pay_sheet_id );

      CREATE TABLE #ytd_tax
        (
           pay_sheet_id   BIGINT,
           finalized_date DATETIME,
           tax_amount     DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#ytd_tax_pay_sheet_id
        ON #ytd_tax ( pay_sheet_id );

      CREATE TABLE #ytd_ded
        (
           pay_sheet_id     BIGINT,
           finalized_date   DATETIME,
           deduction_amount DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#ytd_ded_pay_sheet_id
        ON #ytd_ded ( pay_sheet_id );

      CREATE TABLE #ytd_garn
        (
           pay_sheet_id       BIGINT,
           finalized_date     DATETIME,
           garnishment_amount DECIMAL(18, 2)
        );

      CREATE INDEX Ix_#ytd_garn_pay_sheet_id
        ON #ytd_garn ( pay_sheet_id );

      --	gross
      IF OBJECT_ID('tempdb..#tmp_emp_paysheet_gross') IS NOT NULL
        DROP TABLE #tmp_emp_paysheet_gross;

      SELECT     ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.pay_year,
                 ps.pay_period_d,
                 ps.invoice_group_id,
                 ig.finalized_date,
                 YEAR(ig.finalized_date) AS finalized_year,
				 CONVERT(BIGINT,NULL) AS Pay_Sheet_Reprint_Id
      INTO       #tmp_emp_paysheet_gross
      FROM       #tmp_filter_ps_pay_sheet_master filt_ps
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
      WHERE      ig.is_deleted = 0
                 AND ps.is_deleted = 0;

		UPDATE Empgross
		SET    empgross.pay_sheet_reprint_id = ps.pay_sheet_reprint_id
		FROM   #tmp_emp_paysheet_gross empgross
			   JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = empgross.pay_sheet_id 


      CREATE NONCLUSTERED COLUMNSTORE INDEX Ix_pay_sheet_id_tmp_emp_paysheet_gross
        ON #tmp_emp_paysheet_gross ( pay_sheet_id,eor_employee_id,invoice_group_id,finalized_year );
 															  

      --All ytd pay sheets of the current pay sheet employees
      SELECT pay_sheet_id,
             SUM(gross_amount) AS gross_amount,
             SUM(taxable_gross_amount) AS taxable_gross_amount,
             SUM(nontaxable_gross_amount) AS nontaxable_gross_amount,
             ISNULL(is_void_check, 0) AS is_void_check
      INTO   #tmp_gross_ytd_lines_ps
      FROM   (SELECT          tch.pay_sheet_id,
                              tcg.g_gross AS gross_amount,
                              CASE
                                WHEN pt.is_taxable = 1 THEN
                                  tcg.g_gross
                                ELSE
                                  0
                              END AS taxable_gross_amount,
                              CASE
                                WHEN pt.is_taxable = 0 THEN
                                  tcg.g_gross
                                ELSE
                                  0
                              END AS nontaxable_gross_amount,
                              tcha.is_void_check AS is_void_check
              FROM            (SELECT     DISTINCT
                                          ps.pay_sheet_id
                               FROM       CapsPay.Ps_Pay_Sheet ps
                               INNER JOIN #tmp_emp_paysheet_gross emp_ps ON emp_ps.eor_employee_id = ps.eor_employee_id
                               WHERE      ps.is_deleted = 0
							   AND ISNULL(ps.Pay_Sheet_Id,0) NOT IN (SELECT Pay_Sheet_Reprint_Id FROM #tmp_emp_paysheet_gross WHERE Pay_Sheet_Reprint_Id IS NOT NULL)) ps
              INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      CapsPay.Tc_Timecard_Gross tcg ON tcg.timecard_header_id = tch.timecard_header_id
                                                               AND tcg.is_deleted = 0
              INNER JOIN      CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tcg.pay_type_id
              LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
              UNION ALL
              SELECT          tch.pay_sheet_id,
                              tce.expense_amount AS gross_amount,
                              CASE
                                WHEN pt.is_taxable = 1 THEN
                                  tce.expense_amount
                                ELSE
                                  0
                              END AS taxable_gross_amount,
                              CASE
                                WHEN pt.is_taxable = 0 THEN
                                  tce.expense_amount
                                ELSE
                                  0
                              END AS nontaxable_gross_amount,
                              tcha.is_void_check AS is_void_check
              FROM            (SELECT     DISTINCT
                                          ps.pay_sheet_id
                               FROM       CapsPay.Ps_Pay_Sheet ps
                               INNER JOIN #tmp_emp_paysheet_gross emp_ps ON emp_ps.eor_employee_id = ps.eor_employee_id
                               WHERE      ps.is_deleted = 0
							   AND ISNULL(ps.Pay_Sheet_Id,0) NOT IN (SELECT Pay_Sheet_Reprint_Id FROM #tmp_emp_paysheet_gross WHERE Pay_Sheet_Reprint_Id IS NOT NULL)) ps
              INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      CapsPay.Tc_Expense tce ON tce.timecard_header_id = tch.timecard_header_id
                                                        AND tce.is_deleted = 0
              INNER JOIN      CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tce.pay_type_id
              LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0
              UNION ALL
              SELECT          tch.pay_sheet_id,
                              tco.other_pay_total_gross AS gross_amount,
                              CASE
                                WHEN pt.is_taxable = 1 THEN
                                  tco.other_pay_total_gross
                                ELSE
                                  0
                              END AS taxable_gross_amount,
                              CASE
                                WHEN pt.is_taxable = 0 THEN
                                  tco.other_pay_total_gross
                                ELSE
                                  0
                              END AS nontaxable_gross_amount,
                              tcha.is_void_check AS is_void_check
              FROM            (SELECT     DISTINCT
                                          ps.pay_sheet_id
                               FROM       CapsPay.Ps_Pay_Sheet ps
                               INNER JOIN #tmp_emp_paysheet_gross emp_ps ON emp_ps.eor_employee_id = ps.eor_employee_id
                               WHERE      ps.is_deleted = 0
							   AND ISNULL(ps.Pay_Sheet_Id,0) NOT IN (SELECT Pay_Sheet_Reprint_Id FROM #tmp_emp_paysheet_gross WHERE Pay_Sheet_Reprint_Id IS NOT NULL)) ps
              INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                                AND tch.is_deleted = 0
              INNER JOIN      CapsPay.Tc_Other_Pay tco ON tco.timecard_header_id = tch.timecard_header_id
                                                          AND tco.is_deleted = 0
              INNER JOIN      CapsPay.Pr_Pay_Type pt ON pt.pay_type_id = tco.pay_type_id
              LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                            AND tcha.is_deleted = 0) AS a
      GROUP  BY
        pay_sheet_id,
        is_void_check;

																  


      CREATE INDEX Ix_#tmp_gross_ytd_lines_ps_pay_sheet_id
        ON #tmp_gross_ytd_lines_ps ( pay_sheet_id );

																							 

      INSERT #ytd_grs
      SELECT     emp_ps.pay_sheet_id,
                 emp_ps.finalized_date,
                 SUM(tcg.gross_amount) AS gross_amount,
                 SUM(tcg.taxable_gross_amount) AS taxable_gross_amount,
                 SUM(tcg.nontaxable_gross_amount) AS nontaxable_gross_amount
      FROM       #tmp_gross_ytd_lines_ps tcg
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tcg.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
                                                AND ig.is_finalized = 1
                                                AND ig.is_checks_printed = 1
      INNER JOIN #tmp_emp_paysheet_gross emp_ps ON emp_ps.eor_employee_id = ps.eor_employee_id                                                   AND emp_ps.pay_date >= ps.pay_date -- Need to deal with the year end checks that are cut at year end for the following calender year
																																																																																																									   
                                                   AND emp_ps.finalized_date >= ig.finalized_date
                                                   AND emp_ps.finalized_year = YEAR(ig.finalized_date)
      WHERE      emp_ps.pay_sheet_id <> ps.pay_sheet_id
                  OR (emp_ps.pay_sheet_id = ps.pay_sheet_id AND emp_ps.Pay_Sheet_Reprint_Id IS NULL
                      AND tcg.is_void_check = 1) -- to pick up negative amounts resulting from adjustment transactions that will effect YTD amounts. 
      GROUP      BY
        emp_ps.pay_sheet_id,
        emp_ps.finalized_date;

      --	taxes
      IF OBJECT_ID('tempdb..#tmp_emp_paysheet_tax') IS NOT NULL
        DROP TABLE #tmp_emp_paysheet_tax;

      SELECT     ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.pay_year,
                 ps.pay_period_d,
                 ps.invoice_group_id,
                 ig.finalized_date,
                 YEAR(ig.finalized_date) AS finalized_year,ps.Pay_Sheet_Reprint_Id
      INTO       #tmp_emp_paysheet_tax
      FROM       #tmp_filter_ps_pay_sheet_master filt_ps
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
      WHERE      ig.is_deleted = 0
                 AND ps.is_deleted = 0;

      INSERT #ytd_tax
      SELECT          ps.pay_sheet_id,
                      ps.finalized_date,
                      SUM(tax.amount) AS tax_amount
      FROM            CapsPay.Ps_Eor_Tax tax
      INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tax.timecard_header_id
                                                        AND tch.is_deleted = 0
      INNER JOIN      CapsPay.Ps_Pay_Sheet tax_ps ON tax_ps.pay_sheet_id = tch.pay_sheet_id
                                                     AND tax_ps.is_deleted = 0
      INNER JOIN      CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = tax_ps.invoice_group_id
                                                     AND ig.is_deleted = 0
                                                     AND ig.is_finalized = 1
                                                     AND ig.is_checks_printed = 1
      INNER JOIN      #tmp_emp_paysheet_tax ps ON ps.eor_employee_id = tax_ps.eor_employee_id
                                                  AND ps.pay_date >= tax_ps.pay_date -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                  AND ps.finalized_date >= ig.finalized_date
                                                  AND ps.finalized_year = YEAR(ig.finalized_date)
      --		Add Comment below to fix issue on ticket -- 2007
      INNER JOIN      CapsPay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = tax.tax_type_id
                                                      AND tax.is_employee_tax = 1
                                                      AND tax_type.is_deleted = 0
                                                      AND tax.is_deleted = 0
      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
      WHERE           ps.pay_sheet_id <> tax_ps.pay_sheet_id AND ISNULL(ps.Pay_Sheet_Reprint_Id,ps.Pay_Sheet_Id)<>tax_ps.Pay_Sheet_Id
                       OR ((ps.pay_sheet_id = tax_ps.pay_sheet_id AND ps.Pay_Sheet_Reprint_Id IS NULL)
                           AND tcha.is_void_check = 1)
                          AND tax.is_deleted = 0
      -- AND tax.idPay_Card_Void IS NOT NULL)		-- to pick up negative amounts resulting from adjustment transactions that will effect YTD amounts
      GROUP           BY
        ps.pay_sheet_id,
        ps.finalized_date;


      --	deductions
      IF OBJECT_ID('tempdb..#tmp_emp_paysheet_ded') IS NOT NULL
        DROP TABLE #tmp_emp_paysheet_ded;

      SELECT     ps.pay_sheet_id,
                 ps.eor_employee_id,
                 ps.pay_date,
                 ps.pay_year,
                 ps.pay_period_d,
                 ps.invoice_group_id,
                 ig.finalized_date,
                 YEAR(ig.finalized_date) AS finalized_year,ps.Pay_Sheet_Reprint_Id
      INTO       #tmp_emp_paysheet_ded
      FROM       #tmp_filter_ps_pay_sheet_master filt_ps
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
      WHERE      ig.is_deleted = 0
                 AND ps.is_deleted = 0;

      INSERT #ytd_ded
      SELECT pay_sheet_id,
             finalized_date,
             SUM(deduction_amount) AS deduction_amount
      FROM   (SELECT     ps.pay_sheet_id,
                         ps.finalized_date,
                         tc_ded.amount AS deduction_amount
              FROM       CapsPay.Ps_Pay_Sheet tc_ded_ps
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tc_ded_ps.pay_sheet_id = tch.pay_sheet_id
                                                           AND tch.is_deleted = 0
                                                           AND tc_ded_ps.is_deleted = 0
              LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tch.timecard_header_id = tcha.timecard_header_id
                                                                       AND tcha.is_deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Deduction tc_ded ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                                 AND tc_ded.is_deleted = 0
                                                                 AND tc_ded.is_not_taken = 0
              INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = tc_ded_ps.invoice_group_id
                                                        AND ig.is_deleted = 0
                                                        AND ig.is_finalized = 1
                                                        AND ig.is_checks_printed = 1
              INNER JOIN #tmp_emp_paysheet_ded ps ON ps.eor_employee_id = tc_ded_ps.eor_employee_id
                                                     AND ps.pay_date >= tc_ded_ps.pay_date -- Need to deal with the year end checks that are cut at year end for the following calender year
                                                     AND ps.finalized_date >= ig.finalized_date
                                                     AND ps.finalized_year = YEAR(ig.finalized_date)
              INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                               AND ded_type.is_deleted = 0
              WHERE      ps.pay_sheet_id <> tc_ded_ps.pay_sheet_id AND ISNULL(ps.Pay_Sheet_Reprint_Id,ps.Pay_Sheet_Id)<>tc_ded_ps.pay_sheet_id
                          OR (ps.pay_sheet_id = tc_ded_ps.pay_sheet_id AND ps.Pay_Sheet_Reprint_Id IS NULL
                              AND tcha.is_void_check = 1) -- to pick up negative amounts resulting from adjustment transactions that will effect YTD amounts
              UNION ALL
              SELECT     DISTINCT
                         tchadjusted.pay_sheet_id,
                         ig.finalized_date,
                         ps.net_amount
              FROM       CapsPay.Ps_Pay_Sheet ps
              INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = ps.pay_sheet_id
                                                           AND tch.is_deleted = 0
              INNER JOIN CapsPay.Tc_Timecard_Header tchadjusted ON tchadjusted.timecard_header_adjusted_from_id = tch.timecard_header_id
                                                                   AND tchadjusted.is_deleted = 0
              JOIN       #cur_ded ON #cur_Ded.pay_sheet_id = tchadjusted.pay_sheet_id
              JOIN       CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tchadjusted.timecard_header_id
                                                                       AND tcha.is_deleted = 0
                                                                       AND tcha.is_negative_adjustment = 1
              JOIN       CapsPay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tchadjusted.timecard_header_id
                                                                 AND tc_ded.is_deleted = 0
              JOIN       CapsPay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = tc_ded.deduction_type_id
                                                               AND ded_type.is_deleted = 0
              JOIN       CapsPay.Ps_Pay_Sheet psadjusted ON psadjusted.pay_sheet_id = tchadjusted.pay_sheet_id
                                                            AND psadjusted.is_deleted = 0
              JOIN       CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = psadjusted.invoice_group_id
                                                        AND ig.is_deleted = 0
              WHERE      tc_ded.is_one_time_deduction = 1
                         AND ded_type.deduction_type = 'OSET') AS a
      GROUP  BY
        a.pay_sheet_id,
        a.finalized_date;

												 


													  

      --	garn/mtf
      INSERT #ytd_garn
      SELECT     ps.pay_sheet_id,
                 ps.finalized_date,
                 SUM(ded.amount) AS garnishment_amount
      FROM       CapsPay.Ps_Deduction ded
      INNER JOIN CapsPay.Ps_Pay_Sheet ded_ps ON ded_ps.pay_sheet_id = ded.pay_sheet_id
                                                AND ded_ps.is_deleted = 0
                                                AND ded.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ded_ps.invoice_group_id
                                                AND ig.is_deleted = 0
                                                AND ig.is_finalized = 1
                                                AND ig.is_checks_printed = 1
      INNER JOIN #tmp_emp_paysheet_tax ps ON ps.eor_employee_id = ded_ps.eor_employee_id
                                             AND ps.pay_date >= ded_ps.pay_date -- Need to deal with the year end checks that are cut at year end for the following calender year
                                             AND ps.finalized_date >= ig.finalized_date
                                             AND ps.finalized_year = YEAR(ig.finalized_date)
      WHERE      ps.pay_sheet_id <> ded_ps.pay_sheet_id AND ISNULL(ps.Pay_Sheet_Reprint_Id,ps.Pay_Sheet_Id)=ded_ps.Pay_Sheet_Id
                  OR (ps.pay_sheet_id = ded_ps.pay_sheet_id AND ps.Pay_Sheet_Reprint_Id IS NULL
                      AND IIF(ded.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0) = 1)
      -- AND ded.idPay_Card_Void IS NOT NULL)		-- to pick up negative amounts resulting from adjustment transactions that will effect YTD amounts
      GROUP      BY
        ps.pay_sheet_id,
        ps.finalized_date;

													


													   

      -- 	Main PAYCHECK information
      INSERT INTO #tworking
                  (idclient,
                   invoice_group_id,
                   finalized_date,
                   pay_sheet_id,
                   pay_sheet_reprint_id,
                   ps_payment_id,
                   payment_number,
                   void_status,
                   separate_expense_check_flag,
                   employer_name,
                   employer_fed_id,
                   employer_address1,
                   employer_address2,
                   employer_city,
                   employer_state,
                   employer_zip,
                   office_phone,
                   department,
                   is_pay_to_agent,
                   idagent,
                   agent_name,
                   agent_address1,
                   agent_address2,
                   agent_city,
                   agent_state,
                   agent_zip,
                   eor_employee_id,
                   employee_number,
                   employee_last_name,
                   employee_first_name,
                   employee_middle_initial,
                   employee_name,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   social_security,
                   employee_type,
                   employee_fed_id,
                   employee_corp_name,
                   employee_corp_address1,
                   employee_corp_address2,
                   employee_corp_city,
                   employee_corp_state,
                   employee_corp_zip,
                   home_division,
                   home_department,
                   pay_period_start,
                   pay_period_end,
                   check_pay_period_override,
                   bank_id,
                   bank_name,
                   bank_city,
                   bank_state,
                   bank_route,
                   bank_fraction,
                   bank_account,
                   payment_type,
                   check_date,
                   check_number,
                   check_amount,
                   check_amount_words,
                   dd_bank_name,
                   direct_deposit_amount,
                   check_stub_notes,
                   print_check_date,
                   print_check_amount,
                   current_taxable,
                   current_nontaxable,
                   current_earnings,
                   current_deductions,
                   net_pay,
                   ytd_taxable,
                   ytd_nontaxable,
                   ytd_earnings,
                   ytd_deductions,
                   ytd_net_pay,
                   customer_name,
                   job_number,
                   batch_number,
                   job_type,
                   job_name,
                   job_client,
                   client_job_number,
                   marital_status_fed,
                   marital_status_state,
                   rec_studio,
                   work_state,
                   residence_state,
                   fed_allowance,
                   fed_additional_wh,
                   state_allowance,
                   state_additional_wh,
                   pay_frequency,
                   recording_city,
                   payment_memo_line,
                   office_memo_line,
                   production_company_memo,
                   div_dept_memo,
                   is_features,
                   --  is_hide_rate,
                   is_corp,
                   employee_mail_address1,
                   employee_mail_address2,
                   employee_mail_city,
                   employee_mail_state,
                   employee_mail_zip,
                   billing_client_name,
                   work_site_employer_address,
                   productioncompany,
                   controlling_employer_address,
				   worked_hours,
				   non_worked_hours,
				   proj_work_site_employer_address,
				   proj_productioncompany,
				   proj_customer_name)
      SELECT          DISTINCT
                      ig.client_id,
                      ig.invoice_group_id,
                      ig.finalized_date,
                      ps_reprint.pay_sheet_id,
                      ps.pay_sheet_id,
                      pp.ps_payment_id,
                      pp.payment_number,
                      (CASE
                         WHEN pp.payment_status = 'V' THEN
                           1
                         ELSE
                           0
                       END) AS void_status,-- Added to accomodate void checks
                      exp_chk_flag.separate_expense_check_flag,
                      eor.corp_name AS employer_name,
                      eor.fed_id AS employer_fed_id,
                      ax_office_employer.addr_line_1 AS employer_address1,
                      ax_office_employer.addr_line_2 AS employer_address2,
                      ax_office_employer.addr_city AS employer_city,
                      ax_office_employer.addr_state AS employer_state,
                      ax_office_employer.addr_zip AS employer_zip,
                      ofc.phone AS office_phone,
                      proj.wcomp_type_code AS department,
                      ps_reprint.is_pay_to_agent AS is_pay_to_agent,
                      ps_reprint.agent_id AS idagent,
                      ISNULL(agent.agent_name, '') AS agent_name,
                      ISNULL(agent.addr_line_1, '') AS agent_address1,
                      ISNULL(agent.addr_line_2, '') AS agent_address2,
                      ISNULL(agent.city, '') AS agent_city,
                      ISNULL(agent.state, '') AS agent_state,
                      ISNULL(agent.zip, '') AS agent_zip,
                      emp.eor_employee_id,
                      (CASE
                         WHEN LEN(ps_reprint.ssn) = 9 THEN
                           CONCAT(LEFT(ps_reprint.ssn, 3), '-', SUBSTRING(ps_reprint.ssn, 4, 2), '-', RIGHT(ps_reprint.ssn, 4))
                         ELSE
                           ps_reprint.ssn
                       END) AS employee_number,
                      ISNULL(emp_m.last_name, '') AS employee_last_name,
                      ISNULL(emp_m.first_name, '') AS employee_first_name,
                      ISNULL(emp_m.middle_initial, '') AS employee_middle_initial,
                      (CASE
                         WHEN ISNULL(ps_reprint.payee, '') <> '' THEN
                           ps_reprint.payee
                         ELSE
                           CONCAT(ISNULL(emp_m.first_name, ''), (CASE
                                                                   WHEN ISNULL(emp_m.middle_initial, '') <> '' THEN
                                                                     CONCAT(' ', emp_m.middle_initial)
                                                                   ELSE
                                                                     ''
                                                                 END), ' ', ISNULL(emp_m.last_name, ''))
                       END) AS employee_name,
                      (CASE
                         WHEN ps_reprint.is_pay_to_agent = 1 THEN
                           ISNULL(agent.addr_line_1, '')
                         ELSE
                           ISNULL(emp_addr.addr_line_1, '')
                       END) AS employee_address1,
                      (CASE
                         WHEN ps_reprint.is_pay_to_agent = 1 THEN
                           ISNULL(agent.addr_line_2, '')
                         ELSE
                           ISNULL(emp_addr.addr_line_2, '')
                       END) AS employee_address2,
                      (CASE
                         WHEN ps_reprint.is_pay_to_agent = 1 THEN
                           ISNULL(agent.city, '')
                         ELSE
                           ISNULL(emp_addr.city, '')
                       END) AS employee_city,
                      (CASE
                         WHEN ps_reprint.is_pay_to_agent = 1 THEN
                           ISNULL(agent.state, '')
                         ELSE
                           ISNULL(emp_addr.state, '')
                       END) AS employee_state,
                      (CASE
                         WHEN ps_reprint.is_pay_to_agent = 1 THEN
                           ISNULL(agent.zip, '')
                         ELSE
                           ISNULL(emp_addr.zip, '')
                       END) AS employee_zip,
                      CONCAT('xxx-xx-', SUBSTRING(emp_m.ssn, 6, 4)) AS social_security,
                      ISNULL(emp_type.employee_type, '') AS employee_type,
                      ISNULL(loc_corp.fed_id, '') AS employee_fed_id,
                      ISNULL(loc_corp.corp_name, '') AS employee_corp_name,
                      ISNULL(loc_corp.addr_line_1, '') AS employee_corp_address1,
                      ISNULL(loc_corp.addr_line_2, '') AS employee_corp_address2,
                      ISNULL(loc_corp.city, '') AS employee_corp_city,
                      ISNULL(loc_corp.state, '') AS employee_corp_state,
                      ISNULL(loc_corp.zip, '') AS employee_corp_zip,
                      emp_m.home_division AS home_division,
                      emp_m.home_department AS home_department,
                      grs.min_work_start_date AS pay_period_start,
                      grs.max_work_end_date AS pay_period_end,
                      pb.check_pay_period_override,
                      bank.bank_id AS bank_id,
                      bank.bank_name AS bank_name,
                      bank.city AS bank_city,
                      bank.state AS bank_state,
                      bank.bank_route,
                      CONCAT(bank.branch_no, '-', SUBSTRING(bank.bank_route, 5, 4), '/', CONVERT(VARCHAR, CONVERT(INTEGER, SUBSTRING(bank.bank_route, 1, 4)))) AS bank_fraction,
                      bank.bank_account,
                      pp.payment_type,
                      ps_reprint.pay_date AS check_date,
                      pp.check_number,
                      (CASE
                         WHEN payment_type = 'C' THEN
                           pp.amount
                         ELSE
                           NULL
                       END) AS check_amount,
                      (CASE
                         WHEN payment_type = 'C' THEN
                           CONCAT('Sum of ', CapsPay.fn_rpt_number_to_word(CASE
                                                                             WHEN pp.amount <= 0 THEN
                                                                               0
                                                                             ELSE
                                                                               pp.amount
                                                                           END))
                         ELSE
                           ''
                       END) AS check_amount_words,
                      pp.bank_name AS dd_bank_name,
                      (CASE
                         WHEN payment_type = 'D' THEN
                           pp.amount
                         ELSE
                           NULL
                       END) AS direct_deposit_amount,
                      (CASE
                         WHEN payment_type = 'D' THEN
                           CONCAT('Direct Deposit: ', pp.amount, ', ')
                         ELSE
                           ''
                       END) AS check_stub_notes,
                      (CASE
                         WHEN payment_type = 'C' THEN
                           FORMAT(ps_reprint.pay_date, 'MM/dd/yyyy')
                         ELSE
                           NULL
                       END) AS print_check_date,
                      (CASE
                         WHEN payment_type = 'C' THEN
                           --CONCAT('$ ', dbo.swf_format(pp.amount, 2))
                           CONCAT('$ ', CONVERT(VARCHAR, CONVERT(MONEY, pp.amount), 1))
                         ELSE
                           NULL
                       END) AS print_check_amount,
                      (CASE
                         WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                           ISNULL(grs_exp_ck.taxable_gross_amount, 0)
                         WHEN exp_chk_flag.separate_expense_check_flag = 0 THEN
                           ISNULL(grs_not_exp_ck.taxable_gross_amount, 0)
                         ELSE
                           ISNULL(grs.taxable_gross_amount, 0)
                       END) AS current_taxable,
                      (CASE
                         WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                           ISNULL(grs_exp_ck.nontaxable_gross_amount, 0)
                         WHEN exp_chk_flag.separate_expense_check_flag = 0 THEN
                           ISNULL(grs_not_exp_ck.nontaxable_gross_amount, 0)
                         ELSE
                           ISNULL(grs.nontaxable_gross_amount, 0)
                       END) AS current_nontaxable,
                      (CASE
                         WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                           ISNULL(grs_exp_ck.gross_amount, 0)
                         WHEN exp_chk_flag.separate_expense_check_flag = 0 THEN
                           ISNULL(grs_not_exp_ck.gross_amount, 0)
                         ELSE
                           ISNULL(grs.gross_amount, 0)
                       END) AS current_earnings,
                      (CASE
                         WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                           0
                         ELSE
                           (ISNULL(tax.tax_amount, 0)
                            + ISNULL(ded.deduction_amount, 0)
                            + ISNULL(garn.garnishment_amount, 0))
                       END) AS current_deductions,
                      (CASE
                         WHEN exp_chk_flag.separate_expense_check_flag = 1 THEN
                           ISNULL(grs_exp_ck.gross_amount, 0)
                         WHEN exp_chk_flag.separate_expense_check_flag = 0 THEN
                           (ISNULL(grs_not_exp_ck.gross_amount, 0) - ISNULL(tax.tax_amount, 0) - ISNULL(ded.deduction_amount, 0) - ISNULL(garn.garnishment_amount, 0))
                         ELSE
                           (ISNULL(grs.gross_amount, 0) - ISNULL(tax.tax_amount, 0) - ISNULL(ded.deduction_amount, 0) - ISNULL(garn.garnishment_amount, 0))
                       END) AS net_amount,
                      (ISNULL(grs.taxable_gross_amount, 0)
                       + ISNULL(grs_ytd.taxable_gross_amount, 0)) AS ytd_taxable,
                      (ISNULL(grs.nontaxable_gross_amount, 0)
                       + ISNULL(grs_ytd.nontaxable_gross_amount, 0)) AS ytd_nontaxable,
                      (ISNULL(grs.gross_amount, 0)
                       + ISNULL(grs_ytd.gross_amount, 0)) AS ytd_earnings,
                      (ISNULL(tax.tax_amount, 0)
                       + ISNULL(ded.deduction_amount, 0)
                       + ISNULL(garn.garnishment_amount, 0)
                       + ISNULL(tax_ytd.tax_amount, 0)
                       + ISNULL(ded_ytd.deduction_amount, 0)
                       + ISNULL(garn_ytd.garnishment_amount, 0)) AS ytd_deductions,
                      (ISNULL(grs.gross_amount, 0) - ISNULL(tax.tax_amount, 0) - ISNULL(ded.deduction_amount, 0) - ISNULL(garn.garnishment_amount, 0) + ISNULL(grs_ytd.gross_amount, 0) -
                       ISNULL(tax_ytd.tax_amount, 0)
                        - ISNULL(ded_ytd.deduction_amount, 0) - ISNULL(garn_ytd.garnishment_amount, 0)) AS ytd_net_pay,
                      (CASE
                         WHEN ISNULL(cl_billing_contact.production_company, '') = '' THEN
                           cl.client_name
                         ELSE
                           cl_billing_contact.production_company
                       END) AS customer_name,
                      ig.project_id AS job_number,
                      #min_Batch.batch_id AS batch_number,
                      cont_type.contract_type AS job_type,
                      proj.proj_name AS job_name,
                      overide_job_name AS job_client,
                      proj.job_number AS client_job_number,
                      CASE WHEN eor_w4_fed.is_fwt_exempt = 1
                           AND eor_w4_fed.exempt_expiry >= ps_reprint.pay_date THEN 'Exempt' ELSE lkp.description end AS marital_status_fed,
                      COALESCE(su_lookup_filing_status.description, state_filing_status.statetaxitem) AS marital_status_state,
                      NULL AS rec_studio,
                      grs.work_states AS work_state,
                      emp_addr_res.state AS residence_state,
                      IIF (eor_w4_fed.is_fwt_exempt = 1
                           AND eor_w4_fed.exempt_expiry >= ps_reprint.pay_date, 'Exempt', CONVERT(VARCHAR(50), eor_w4_fed.num_allowances)) AS fed_allowance,
                      eor_w4_fed.additional_wh AS fed_additional_wh,
                      state_tax.statetaxitem AS state_allowance,
                      state_add_wh.statetaxitem AS state_additional_wh,
                      ps_reprint.pay_frequency,
                      NULL AS recording_city,
                      CONCAT(ISNULL(ps.check_memo, ''), CASE
                                                          WHEN ISNULL(ps.check_memo, '') <> ''
                                                               AND ISNULL(pp.memo_line, '') <> '' THEN
                                                            '; '
                                                          ELSE
                                                            ''
                                                        END, ISNULL(pp.memo_line, '')) AS payment_memo_line,
                      ofc.check_memo AS office_memo_line,
                      CASE
                        WHEN ISNULL(cl_billing_contact.production_company, '') = '' THEN
                          ''
                        ELSE
                          CONCAT(CASE
                                   WHEN ISNULL(cl_billing_contact.production_company, '') = '' THEN
                                     ''
                                   ELSE
                                     cl_billing_contact.production_company
                                 END, CASE
                                        WHEN ISNULL(cl_billing_contact.addr_line_1, '') = '' THEN
                                          ''
                                        ELSE
                                          CONCAT((CASE
                                                    WHEN ISNULL(cl_billing_contact.production_company, '') = '' THEN
                                                      ''
                                                    ELSE
                                                      ', '
                                                  END), cl_billing_contact.addr_line_1)
                                      END, CASE
                                             WHEN ISNULL(cl_billing_contact.addr_line_2, '') = '' THEN
                                               ''
                                             ELSE
                                               CONCAT(', ', cl_billing_contact.addr_line_2)
                                           END, CASE
                                                  WHEN ISNULL(cl_billing_contact.city, '') = '' THEN
                                                    ''
                                                  ELSE
                                                    CONCAT(', ', cl_billing_contact.city)
                                                END, CASE
                                                       WHEN ISNULL(cl_billing_contact.state, '') = '' THEN
                                                         ''
                                                       ELSE
                                                         CONCAT(', ', cl_billing_contact.state)
                                                     END, CASE
                                                            WHEN ISNULL(cl_billing_contact.zip, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              CONCAT(' ', cl_billing_contact.zip)
                                                          END)
                      END AS production_company_memo,
                      CONCAT('DIV. ', ISNULL(emp_m.home_division, ''), ' - DEPT. ', ISNULL(emp_m.home_department, ''), ' - ', (CASE
                                                                                                                                 WHEN pp.payment_type = 'D' THEN
                                                                                                                                   'Direct Deposit'
                                                                                                                                 ELSE
                                                                                                                                   ''
                                                                                                                               END)) AS div_dept_memo,
                      #min_Batch.is_features,
                      CASE ISNULL(COALESCE(ps.eor_loan_out_corp_id, ps_reprint.eor_loan_out_corp_id), 0)
                        WHEN 0 THEN
                          0
                        ELSE
                          1
                      END AS is_corp,
                      COALESCE(emp_addr_mail.addr_line_1, loc_corp.addr_line_1, emp_addr.addr_line_1) AS employee_mail_address1,
                      COALESCE(emp_addr_mail.addr_line_2, loc_corp.addr_line_2, emp_addr.addr_line_2) AS employee_mail_address2,
                      COALESCE(emp_addr_mail.city, loc_corp.city, emp_addr.city) AS employee_mail_city,
                      COALESCE(emp_addr_mail.state, loc_corp.state, emp_addr.state) AS employee_mail_state,
                      COALESCE(emp_addr_mail.zip, loc_corp.zip, emp_addr.zip) AS employee_mail_zip,
                      cl_billing_contact.production_company AS billing_client_name,
                      CASE
                        WHEN ISNULL(cl_billing_contact.worksite_employer, '') = '' THEN
                          ''
                        ELSE
                          CONCAT(CASE
                                   WHEN ISNULL(cl_billing_contact.worksite_employer, '') = '' THEN
                                     ''
                                   ELSE
                                     cl_billing_contact.worksite_employer
                                 END, CASE
                                        WHEN ISNULL(cl_billing_contact.check_addr_line_1, '') = '' THEN
                                          ''
                                        ELSE
                                          CONCAT((CASE
                                                    WHEN ISNULL(cl_billing_contact.worksite_employer, '') = '' THEN
                                                      ''
                                                    ELSE
                                                      ', '
                                                  END), cl_billing_contact.check_addr_line_1)
                                      END, CASE
                                             WHEN ISNULL(cl_billing_contact.check_addr_line_2, '') = '' THEN
                                               ''
                                             ELSE
                                               CONCAT(', ', cl_billing_contact.check_addr_line_2)
                                           END, CASE
                                                  WHEN ISNULL(cl_billing_contact.check_city, '') = '' THEN
                                                    ''
                                                  ELSE
                                                    CONCAT(', ', cl_billing_contact.check_city)
                                                END, CASE
                                                       WHEN ISNULL(cl_billing_contact.check_state, '') = '' THEN
                                                         ''
                                                       ELSE
                                                         CONCAT(', ', cl_billing_contact.check_state)
                                                     END, CASE
                                                            WHEN ISNULL(cl_billing_contact.check_zip, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              CONCAT(' ', cl_billing_contact.check_zip)
                                                          END)
                      END AS work_site_employer_Address,
                      CASE
                        WHEN ISNULL(cl_billing_contact.worksite_employer, '') != '' THEN
                          cl_billing_contact.worksite_employer
                        WHEN ISNULL(cl_billing_contact.production_company, '') != '' THEN
                          cl_billing_contact.production_company
                        ELSE
                          NULL
                      END AS productionCompany,
                      CONCAT(ISNULL(cl_billing_contact.addr_line_1, ''), IIF(ISNULL(cl_billing_contact.addr_line_1, '') != '', ', ', ''), ISNULL(cl_billing_contact.addr_line_2, ''),
                      IIF(
                      ISNULL(
      cl_billing_contact.addr_line_2, '') !=
      '',
      ', ', '')
      , ISNULL(cl_billing_contact.city, ''), IIF(ISNULL(cl_billing_contact.city, '') != '', ', ', ''), ISNULL(cl_billing_contact.state, ''), IIF(ISNULL(cl_billing_contact.state, '') != '', ', ', ''),
                      ISNULL
      (cl_billing_contact.zip, '')) AS controlling_employer_Address,
	  grs.worked_hours,
	  grs.non_worked_hours,
                      CASE
					  WHEN COALESCE(proj_billing_contact.worksite_employer,cl_billing_contact.worksite_employer, '') = '' THEN
                          ''
						 WHEN proj_billing_contact.Client_Billing_Contact_Id IS NOT NULL AND 
						 ISNULL(proj_billing_contact.worksite_employer, '') != '' THEN 
                          CONCAT(CASE
                                   WHEN ISNULL(proj_billing_contact.worksite_employer, '') = '' THEN
                                     ''
                                   ELSE
                                     proj_billing_contact.worksite_employer
                                 END, CASE
                                        WHEN ISNULL(proj_billing_contact.check_addr_line_1, '') = '' THEN
                                          ''
                                        ELSE
                                          CONCAT((CASE
                                                    WHEN ISNULL(proj_billing_contact.worksite_employer, '') = '' THEN
                                                      ''
                                                    ELSE
                                                      ', '
                                                  END), proj_billing_contact.check_addr_line_1)
                                      END, CASE
                                             WHEN ISNULL(proj_billing_contact.check_addr_line_2, '') = '' THEN
                                               ''
                                             ELSE
                                               CONCAT(', ', proj_billing_contact.check_addr_line_2)
                                           END, CASE
                                                  WHEN ISNULL(proj_billing_contact.check_city, '') = '' THEN
                                                    ''
                                                  ELSE
                                                    CONCAT(', ', proj_billing_contact.check_city)
                                                END, CASE
                                                       WHEN ISNULL(proj_billing_contact.check_state, '') = '' THEN
                                                         ''
                                                       ELSE
                                                         CONCAT(', ', proj_billing_contact.check_state)
                                                     END, CASE
                                                            WHEN ISNULL(proj_billing_contact.check_zip, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              CONCAT(' ', proj_billing_contact.check_zip)
                                                          END)


                       
                        WHEN proj_billing_contact.Client_Billing_Contact_Id IS NULL THEN  
                          CONCAT(CASE
                                   WHEN ISNULL(cl_billing_contact.worksite_employer, '') = '' THEN
                                     ''
                                   ELSE
                                     cl_billing_contact.worksite_employer
                                 END, CASE
                                        WHEN ISNULL(cl_billing_contact.check_addr_line_1, '') = '' THEN
                                          ''
                                        ELSE
                                          CONCAT((CASE
                                                    WHEN ISNULL(cl_billing_contact.worksite_employer, '') = '' THEN
                                                      ''
                                                    ELSE
                                                      ', '
                                                  END), cl_billing_contact.check_addr_line_1)
                                      END, CASE
                                             WHEN ISNULL(cl_billing_contact.check_addr_line_2, '') = '' THEN
                                               ''
                                             ELSE
                                               CONCAT(', ', cl_billing_contact.check_addr_line_2)
                                           END, CASE
                                                  WHEN ISNULL(cl_billing_contact.check_city, '') = '' THEN
                                                    ''
                                                  ELSE
                                                    CONCAT(', ', cl_billing_contact.check_city)
                                                END, CASE
                                                       WHEN ISNULL(cl_billing_contact.check_state, '') = '' THEN
                                                         ''
                                                       ELSE
                                                         CONCAT(', ', cl_billing_contact.check_state)
                                                     END, CASE
                                                            WHEN ISNULL(cl_billing_contact.check_zip, '') = '' THEN
                                                              ''
                                                            ELSE
                                                              CONCAT(' ', cl_billing_contact.check_zip)
                                                          END)
														  ELSE ''
                      END AS proj_work_site_employer_Address,
                      CASE
					  WHEN proj_billing_contact.Client_Billing_Contact_Id IS NOT NULL AND 
					  ISNULL(proj_billing_contact.worksite_employer, '') != '' THEN
                          proj_billing_contact.worksite_employer

                        WHEN proj_billing_contact.Client_Billing_Contact_Id IS NULL 
						AND ISNULL(cl_billing_contact.worksite_employer, '') != '' THEN
                          cl_billing_contact.worksite_employer

					  WHEN proj_billing_contact.Client_Billing_Contact_Id IS NOT NULL AND 
					  ISNULL(proj_billing_contact.production_company, '') != '' THEN
                          proj_billing_contact.production_company

                        WHEN proj_billing_contact.Client_Billing_Contact_Id IS NULL 
						AND ISNULL(cl_billing_contact.production_company, '') != '' THEN
                          cl_billing_contact.production_company

                        ELSE
                          NULL
                      END AS proj_productionCompany,
                      (CASE
                         WHEN proj_billing_contact.Client_Billing_Contact_Id IS NOT NULL
						 AND ISNULL(proj_billing_contact.production_company, '') != '' THEN
						 proj_billing_contact.production_company
						 WHEN proj_billing_contact.Client_Billing_Contact_Id IS NULL
						 AND ISNULL(cl_billing_contact.production_company, '') != '' THEN
						 cl_billing_contact.production_company
						 ELSE
						 cl.client_name
                       END) AS proj_customer_name
      FROM            CapsPay.Ps_Payment pp
      LEFT JOIN       CapsPay.Ps_Pay_Sheet ps_reprint ON ps_reprint.pay_sheet_id = pp.pay_sheet_id
                                                         AND ps_reprint.is_deleted = 0
                                                         AND pp.is_deleted = 0
      INNER JOIN      CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = COALESCE(ps_reprint.pay_sheet_reprint_id, pp.pay_sheet_id)
                                                 AND ps.is_deleted = 0
                                                 AND pp.is_deleted = 0
      INNER JOIN      CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps_reprint.invoice_group_id
                                                     AND ig.is_deleted = 0
      LEFT JOIN       CapsPay.Pr_Invoice_Group ig_reissue ON ig_reissue.invoice_group_id = ps.invoice_group_id
                                                             AND ig_reissue.is_deleted = 0
      INNER JOIN      #tmp_filter_pr_invoice_group filt_ig ON filt_ig.invoice_group_id = ig.invoice_group_id
      LEFT JOIN       #tmp_separate_exp_chk_flag exp_chk_flag ON exp_chk_flag.ps_payment_id = pp.ps_payment_id
      LEFT JOIN       CapsPay.Ax_Office ofc ON ofc.office_id = ig.office_id
                                               AND ofc.is_deleted = 0
      LEFT JOIN       CapsPay.Ax_Office ax_office_employer -- Ticket -- 2288
      ON ax_office_employer.office_id = COALESCE(ig.invoice_office_id, ig.office_id)
         AND ax_office_employer.is_deleted = 0
      LEFT JOIN       CapsPay.Eo_Eor_Employee emp ON emp.eor_employee_id = ps_reprint.eor_employee_id
      LEFT JOIN       CapsPay.Eo_Eor_Employee_Master emp_m ON emp_m.eor_employee_master_id = emp.eor_employee_master_id
                                                              AND emp_m.is_deleted = 0
      LEFT JOIN       CapsPay.Aa_Employee_Type emp_type ON emp_type.employee_type_id = ps_reprint.employee_type_id
      LEFT JOIN       CapsPay.Eo_Eor_Loan_Out_Corp loc_corp ON loc_corp.eor_loan_out_corp_id = ps_reprint.eor_loan_out_corp_id
      LEFT JOIN       CapsPay.Eo_Eor_Employee_W4_Fed eor_w4_fed ON eor_w4_fed.eor_employee_w4_fed_id = ps_reprint.eor_employee_w4_fed_id
      LEFT JOIN       CapsPay.Su_Lookup lkp ON lkp.lookup_name = 'FED_FILING_STATUS'
                                               AND lkp.value = eor_w4_fed.filing_status
      LEFT JOIN       (SELECT     ps.pay_sheet_id,
                                  MAX(w4_state_max.eor_employee_id) AS eor_employee_id,
                                  MAX(w4_state_max.effective_date) AS max_effective_date
                       FROM       CapsPay.Ps_Pay_Sheet ps
                       INNER JOIN #tmp_filter_ps_pay_sheet_master filt_ps ON ps.pay_sheet_id = filt_ps.pay_sheet_id
                       INNER JOIN CapsPay.Pr_Invoice_Group ig ON ps.invoice_group_id = ig.invoice_group_id
                                                                 AND ig.is_deleted = 0
                       INNER JOIN CapsPay.Eo_Eor_Employee_W4_State w4_state_max ON ps.eor_employee_id = w4_state_max.eor_employee_id
                       WHERE      w4_state_max.is_deleted = 0
                                  AND CAST(w4_state_max.effective_date AS DATE) <= ps.pay_date
                       GROUP      BY
                        ps.pay_sheet_id) w4_state_effective ON ps.pay_sheet_id = w4_state_effective.pay_sheet_id
      LEFT JOIN       (SELECT     eor_emp.eor_employee_id,
                                  w4_state.state,
                                  w4_state.effective_date,
                                  sym.description,
                                  ISNULL(w4_state.value, 0) AS stateTaxItem
                       FROM       #temp_filter_eor_employee filt
                       INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = filt.eor_employee_id
                       LEFT JOIN  CapsPay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                               AND w4_state.is_deleted = 0
                                                                               AND eor_emp.is_deleted = 0
                       LEFT JOIN  CapsPay.Symmetry_Taxes_State_Parms sym ON w4_state.state = sym.stateabbrev
                                                                       AND w4_state.internal_param_name = sym.internalparmname
                       WHERE      sym.description = 'Regular allowances') state_tax ON state_tax.eor_employee_id = w4_state_effective.eor_employee_id
                                                                                       AND state_tax.state = eor_w4_fed.res_state
                                                                                       AND state_tax.effective_date = w4_state_effective.max_effective_date
      LEFT JOIN       (SELECT     eor_emp.eor_employee_id,
                                  w4_state.state,
                                  w4_state.effective_date,
                                  sym.description,
                                  ISNULL(w4_state.value, 0) AS stateTaxItem
                       FROM       #temp_filter_eor_employee filt
                       INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = filt.eor_employee_id
                       LEFT JOIN  CapsPay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                               AND w4_state.is_deleted = 0
                                                                               AND eor_emp.is_deleted = 0
                       LEFT JOIN  CapsPay.Symmetry_Taxes_State_Parms sym ON w4_state.state = sym.stateabbrev
                                                                       AND w4_state.internal_param_name = sym.internalparmname
                       WHERE      sym.description = 'Filing Status') state_filing_status ON state_filing_status.eor_employee_id = w4_state_effective.eor_employee_id
                                                                                            AND state_filing_status.state = eor_w4_fed.res_state
                                                                                            AND state_filing_status.effective_date = w4_state_effective.max_effective_date
      LEFT JOIN       CapsPay.Su_Lookup su_lookup_filing_status ON su_lookup_filing_status.lookup_name = 'STATE_FILING_STATUS'
                                                                   AND su_lookup_filing_status.value = state_filing_status.statetaxitem
      LEFT JOIN       (SELECT     eor_emp.eor_employee_id,
                                  w4_state.state,
                                  w4_state.effective_date,
                                  sym.description,
                                  ISNULL(w4_state.value, 0) AS stateTaxItem
                       FROM       #temp_filter_eor_employee filt
                       INNER JOIN CapsPay.Eo_Eor_Employee eor_emp ON eor_emp.eor_employee_id = filt.eor_employee_id
                       LEFT JOIN  CapsPay.Eo_Eor_Employee_W4_State w4_state ON eor_emp.eor_employee_id = w4_state.eor_employee_id
                                                                               AND w4_state.is_deleted = 0
                                                                               AND eor_emp.is_deleted = 0
                       LEFT JOIN  CapsPay.Symmetry_Taxes_State_Parms sym ON w4_state.state = sym.stateabbrev
                                                                       AND w4_state.internal_param_name = sym.internalparmname
                       WHERE      sym.description = 'Additional Allowances') state_add_wh ON state_add_wh.eor_employee_id = w4_state_effective.eor_employee_id
                                                                                             AND state_add_wh.state = eor_w4_fed.res_state
                                                                                             AND state_add_wh.effective_date = w4_state_effective.max_effective_date
      LEFT JOIN       CapsPay.Eo_Eor_Employee_Address emp_addr ON emp_addr.eor_employee_address_id = COALESCE(ps_reprint.eor_employee_address_mail_id, ps_reprint.eor_employee_address_res_id)
      LEFT JOIN       CapsPay.Eo_Eor_Employee_Address emp_addr_res ON emp_addr_res.eor_employee_address_id = ps_reprint.eor_employee_address_res_id
      LEFT JOIN       CapsPay.Eo_Eor_Employee_Address emp_addr_mail ON emp_addr_mail.eor_employee_address_id = COALESCE(ps_reprint.eor_employee_address_mail_id,
                                                                                                               ps.eor_employee_address_mail_id)
      LEFT JOIN       CapsPay.Ax_Agent agent ON agent.agent_id = ps_reprint.agent_id
      LEFT JOIN       CapsPay.Aa_Eor eor ON eor.eor_id = ig.eor_id
      LEFT JOIN       CapsPay.Cl_Client cl ON cl.client_id = ig.client_id
      LEFT JOIN       CapsPay.Cl_Client_Billing_Contact cl_billing_contact ON cl_billing_contact.client_id = cl.client_id
                                                                              AND cl_billing_contact.addr_type = 'P'
                                                                              AND cl_billing_contact.is_deleted = 0
      LEFT JOIN       CapsPay.Aa_Bank bank ON bank.bank_id = COALESCE(pp.bank_id, ig.bank_id, ig.bank_dd_id)
      LEFT JOIN       #min_batch ON ps.pay_sheet_id = #min_Batch.pay_sheet_id
      LEFT JOIN       CapsPay.Pa_Batch pb ON #min_Batch.batch_id = pb.batch_id
                                             AND pb.is_deleted = 0
      LEFT JOIN       CapsPay.Cl_Project proj ON proj.project_id = COALESCE(pb.project_id, ig.project_id)
	  LEFT JOIN			CapsPay.Cl_Client_Billing_Contact proj_billing_contact ON proj_billing_contact.Client_Billing_Contact_Id = proj.Client_Billing_Contact_Id
						AND proj_billing_contact.Is_Deleted = 0
      LEFT JOIN       #cur_grs grs ON grs.pay_sheet_id = ISNULL(ps.pay_sheet_reprint_id, ps.pay_sheet_id)
                                      AND ISNULL(grs.is_void_check, 0) = (CASE
                                                                            WHEN pp.payment_status = 'V' THEN
                                                                              1
                                                                            ELSE
                                                                              0
                                                                          END)
      LEFT JOIN       #cur_grs_exp_ck grs_exp_ck ON grs_exp_ck.pay_sheet_id = ISNULL(ps.pay_sheet_reprint_id, ps.pay_sheet_id)
                                                    AND ISNULL(grs_exp_ck.is_void_check, 0) = (CASE
                                                                                                 WHEN pp.payment_status = 'V' THEN
                                                                                                   1
                                                                                                 ELSE
                                                                                                   0
                                                                                               END)
      LEFT JOIN       #cur_grs_not_exp_ck grs_not_exp_ck ON grs_not_exp_ck.pay_sheet_id = ps.pay_sheet_id
                                                            AND ISNULL(grs_not_exp_ck.is_void_check, 0) = (CASE
                                                                                                             WHEN pp.payment_status = 'V' THEN
                                                                                                               1
                                                                                                             ELSE
                                                                                                               0
                                                                                                           END)
      LEFT JOIN       #cur_tax tax ON tax.pay_sheet_id = ISNULL(ps.pay_sheet_reprint_id, ps.pay_sheet_id)
                                      AND ISNULL(tax.is_void_check, 0) = (CASE
                                                                            WHEN pp.payment_status = 'V' THEN
                                                                              1
                                                                            ELSE
                                                                              0
                                                                          END)
      LEFT JOIN       #cur_ded ded ON ded.pay_sheet_id = ISNULL(ps.pay_sheet_reprint_id, ps.pay_sheet_id)
                                      AND ISNULL(ded.is_void_check, 0) = (CASE
                                                                            WHEN pp.payment_status = 'V' THEN
                                                                              1
                                                                            ELSE
                                                                              0
                                                                          END)
      LEFT JOIN       #cur_garn garn ON garn.pay_sheet_id = ISNULL(ps.pay_sheet_reprint_id, ps.pay_sheet_id)
                                        AND ISNULL(garn.is_void_check, 0) = (CASE
                                                                               WHEN pp.payment_status = 'V' THEN
                                                                                 1
                                                                               ELSE
                                                                                 0
                                                                             END)
      LEFT JOIN       #ytd_grs grs_ytd ON grs_ytd.pay_sheet_id = COALESCE(ps_reprint.pay_sheet_id, ps.pay_sheet_id, ps.pay_sheet_reprint_id)
                                          AND grs_ytd.finalized_date = COALESCE(ig.finalized_date, ig_reissue.finalized_date)
      LEFT JOIN       #ytd_tax tax_ytd ON tax_ytd.pay_sheet_id = COALESCE(ps_reprint.pay_sheet_id, ps.pay_sheet_id, ps.pay_sheet_reprint_id)
                                          AND tax_ytd.finalized_date = COALESCE(ig.finalized_date, ig_reissue.finalized_date)
      LEFT JOIN       #ytd_ded ded_ytd ON ded_ytd.pay_sheet_id = COALESCE(ps_reprint.pay_sheet_id, ps.pay_sheet_id, ps.pay_sheet_reprint_id)
                                          AND ded_ytd.finalized_date = COALESCE(ig.finalized_date, ig_reissue.finalized_date)
      LEFT JOIN       #ytd_garn garn_ytd ON garn_ytd.pay_sheet_id = COALESCE(ps_reprint.pay_sheet_id, ps.pay_sheet_id, ps.pay_sheet_reprint_id)
                                            AND garn_ytd.finalized_date = COALESCE(ig.finalized_date, ig_reissue.finalized_date)
      LEFT OUTER JOIN CapsPay.Hg_Contract_Type cont_type ON cont_type.contract_type_id = proj.contract_type_id
                                                            AND cont_type.is_deleted = 0
      WHERE           (ISNULL(@P_Ssn_From, '') = ''
                        OR @P_Ssn_From <= emp_m.ssn)
                      AND (ISNULL(@P_Ssn_To, '') = ''
                            OR @P_Ssn_To >= emp_m.ssn)
                      AND (ISNULL(@P_Check_Number_From, '') = ''
                            OR @P_Check_Number_From <= pp.check_number)
                      AND (ISNULL(@P_Check_Number_To, '') = ''
                            OR @P_Check_Number_To >= pp.check_number)
                      AND (ISNULL(@P_Check_Date_From, '') = ''
                            OR @P_Check_Date_From <= ISNULL(ps_reprint.Pay_Date,ps.pay_date))
                      AND (ISNULL(@P_Check_Date_To, '') = ''
                            OR @P_Check_Date_To >= ISNULL(ps_reprint.Pay_Date,ps.pay_date));

												 




      --    allowances for res state, work states
      CREATE TABLE #zz_ig_employee_states
        (
           eor_employee_id BIGINT,
           state           VARCHAR(5),
           pay_sheet_id    BIGINT,
           info_date       DATETIME
        );

      CREATE INDEX Ix1_zz_ig_employee_states
        ON #zz_ig_employee_states ( eor_employee_id, state );

      INSERT INTO #zz_ig_employee_states
                  (eor_employee_id,
                   state,
                   pay_sheet_id,
                   info_date)
      --    res state
      SELECT DISTINCT
             #tworking.eor_employee_id,
             #tworking.residence_state AS state,
             #tworking.pay_sheet_id,
             COALESCE(#tworking.finalized_date, #tworking.check_date) AS as_of_date
      FROM   #tworking;

      CREATE TABLE #zz_ig_employee_state_w4
        (
           eor_employee_id BIGINT,
           state           VARCHAR(5),
           info_date       DATETIME,
           w4source        VARCHAR(15),
           w4_key          VARCHAR(100),
           w4_value        VARCHAR(100)
        );

      CREATE INDEX Ix_#zz_ig_employee_state_w4
        ON #zz_ig_employee_state_w4 ( eor_employee_id, state, info_date );

																				   

      EXECUTE CapsPay.rp_get_allowances_for_states_records WITH recompile;
	  

																				

      UPDATE t1
      SET    t1.state_allowance = #zz_Ig_Employee_State_W4.w4_value
      FROM   #tworking t1
             INNER JOIN #zz_ig_employee_state_w4 ON #zz_Ig_Employee_State_W4.eor_employee_id = t1.eor_employee_id
                                                    AND #zz_Ig_Employee_State_W4.state = t1.residence_state
                                                    AND #zz_Ig_Employee_State_W4.info_date = COALESCE(t1.finalized_date, t1.check_date)
                                                    Where #zz_Ig_Employee_State_W4.w4_key ='Total Allowances';
	  -------------------============#9688 - below update statement is to cover the employees who has regular allowances in CA State w4 form====-----
      UPDATE t1
      SET    t1.state_allowance = #zz_Ig_Employee_State_W4.w4_value
      FROM   #tworking t1
             INNER JOIN #zz_ig_employee_state_w4 ON #zz_Ig_Employee_State_W4.eor_employee_id = t1.eor_employee_id
                                                    AND #zz_Ig_Employee_State_W4.state = t1.residence_state
                                                    AND #zz_Ig_Employee_State_W4.info_date = COALESCE(t1.finalized_date, t1.check_date)
                                                    Where #zz_Ig_Employee_State_W4.w4_key ='Regular Allowances'
													AND #zz_ig_employee_state_w4.state='CA' AND (ISNULL(t1.state_allowance,'0')='' OR ISNULL(t1.state_allowance,'0')='0')
													AND ISNULL(#zz_ig_employee_state_w4.w4_value,'0')!='';
	  -------------------============#9688 - changes ==========================================================================================-----

		UPDATE #tworking
		SET    #tworking.state_allowance = 'Exempt'
		FROM   #tworking t1
			   INNER JOIN Capspay.Eo_Eor_Employee_W4_State w4_state ON w4_state.eor_employee_id = t1.eor_employee_id
																	   AND w4_state.state = t1.employee_state
			   LEFT JOIN CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State payState ON payState.pay_sheet_id = t1.pay_sheet_id
																				AND payState.is_deleted = 0
		WHERE  w4_state.internal_param_name = 'Exempt'
			   AND w4_state.value = 'true'
			   AND w4_state.is_deleted = 0
			   AND payState.pay_sheet_id IS NULL

		UPDATE t1
		SET    t1.state_allowance = (CASE
									   WHEN w4_state.internal_param_name = 'Exempt'
											AND w4_state.value = 'true' THEN
										 'Exempt'
									   WHEN w4_state.eor_employee_w4_state_id IS NULL
											AND fed.is_fwt_exempt = 1 THEN
										 'Exempt'
									   WHEN w4_state.eor_employee_w4_state_id IS NULL
											AND fed.is_fwt_exempt != 1 THEN
										 CONVERT(VARCHAR(20), fed.num_allowances)
									   ELSE
										 t1.state_allowance
									 END)
		FROM   #tworking t1
			   INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = t1.pay_sheet_id
													 AND ps.is_deleted = 0
			   INNER JOIN (SELECT t.pay_sheet_id,t.eor_employee_id,payw4state.Internal_Param_Name,IIF(payw4state.Eor_Employee_W4_State_Id IS NOT NULL,1,NULL) AS Eor_Employee_W4_State_Id,MAX(payw4state.Eor_Employee_Pay_Sheet_W4__Id) AS Eor_Employee_Pay_Sheet_W4__Id
			   FROM CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State payw4state
			   JOIN #tworking t ON t.eor_employee_id = payw4state.Eor_Employee_Id
			   AND t.pay_sheet_id = payw4state.Pay_sheet_id AND payw4state.Is_Deleted=0
			   GROUP BY t.pay_sheet_id,t.eor_employee_id,payw4state.Internal_Param_Name,IIF(payw4state.Eor_Employee_W4_State_Id IS NOT NULL,1,NULL))  AS pay_w4_state ON pay_w4_state.pay_sheet_id = ps.Pay_Sheet_Id
			   INNER JOIN CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State w4_state ON w4_state.Eor_Employee_Pay_Sheet_W4__Id = pay_w4_state.Eor_Employee_Pay_Sheet_W4__Id
			   AND w4_state.pay_sheet_id = t1.pay_sheet_id
			   AND w4_state.eor_employee_id = t1.eor_employee_id
			   INNER JOIN CapsPay.Eo_Eor_Employee_W4_Fed fed ON fed.eor_employee_id = t1.eor_employee_id
																AND fed.eor_employee_w4_fed_id = ps.eor_employee_w4_fed_id
																AND fed.is_deleted = 0
		WHERE  ((w4_state.internal_param_name = 'EXEMPT')
				 OR (w4_state.eor_employee_w4_state_id IS NULL
					 AND t1.employee_state IN (SELECT     DISTINCT
														  t1.stateabbrev AS state
											   FROM       CapsPay.Symmetry_Taxes_State_Parms t1
											   INNER JOIN capspay.Pr_Tax_States st ON t1.stateno = st.state_num
											   WHERE      t1.taxactivationdate <= GETDATE()
											              AND st.Is_Default_Fed_W4 = 1
														  AND t1.taxterminationdate >= GETDATE()
														  AND t1.stateabbrev NOT IN('', 'FED')
														  AND t1.internaluseonly = 0))) 

      --  BUILD CHECK STUB NOTES
      SELECT *
      INTO   #tworkingclone2
      FROM   #tworking;

      UPDATE #tworking
      SET    split_payments_flag = 1
      FROM   #tworking
             INNER JOIN (SELECT pay_sheet_id
                         FROM   #tworkingclone2
                         WHERE  void_status <> 1
                         GROUP  BY
                          pay_sheet_id
                         HAVING
                          COUNT(*) > 1) c ON #tworking.pay_sheet_id = c.pay_sheet_id;

      IF @P_Show_Dd_Details = 0
        BEGIN
            UPDATE #tworking
            SET    direct_deposit_memo_amount = (SELECT SUM(direct_deposit_amount)
                                                 FROM   #tworkingclone2
                                                 WHERE  #tworkingclone2.payment_type = 'D'
                                                        AND #tworkingclone2.pay_sheet_id = #tworking.pay_sheet_id
                                                        AND ISNULL(#tworkingclone2.void_status, 0) = ISNULL(#tworking.void_status, 0))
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
            SET    check_stub_notes = CONCAT('Split Payments, ', check_stub_notes)
            WHERE  split_payments_flag = 1
                   AND payment_type = 'D';

            UPDATE #tworking
            SET    check_stub_notes = CONCAT('Net Check: ', #tworking.check_amount, ', ', check_stub_notes)
            WHERE  payment_type = 'C';
        END;
      ELSE
        BEGIN
            WITH Ps_dd_bank_detials ( pay_sheet_id, amount, split )
                 AS (SELECT  t1.pay_sheet_id AS pay_sheet_id,
                            SUM(t1.direct_deposit_amount) AS amount,
                            STUFF((SELECT CONCAT(t2.dd_bank_name, ' : ', t2.direct_deposit_amount, '<br>')
                                   FROM   #tworkingclone2 t2
                                   WHERE  t2.pay_sheet_id = t1.pay_sheet_id
                                          AND t2.payment_type = 'D'
                                          AND t2.void_status = 0
                                   FOR XML PATH(''), TYPE).value('.', 'VARCHAR(MAX)'), 1, 0, '') AS split
                     FROM   #tworkingclone2 t1
                     WHERE  t1.payment_type = 'D'
                            AND void_status = 0
                     GROUP  BY
                       t1.pay_sheet_id)
            UPDATE #tworking
            SET    direct_deposit_memo_amount = CASE
                                                  WHEN payment_type = 'D' THEN
                                                    clone.amount
                                                  ELSE
                                                    0
                                                END,
                   direct_deposit_split = CASE
                                            WHEN payment_type = 'C' THEN
                                              CONCAT(clone.split, 'Net Check: ', #tworking.check_amount, '<br>')
                                            ELSE
                                              clone.split
                                          END
            FROM   #tworking
                   INNER JOIN Ps_dd_bank_detials clone ON #tworking.pay_sheet_id = clone.pay_sheet_id;

            UPDATE #tworking
            SET    check_stub_notes = (CASE
                                         WHEN direct_deposit_memo_amount <> 0 THEN
                                           #tworking.direct_deposit_split
                                         ELSE
                                           CONCAT('Net Check: ', #tworking.check_amount)
                                       END);
        END;

      --To Get Deduction Row Count
      CREATE TABLE #tmp_working_pay_sheets
        (
           pay_sheet_id         BIGINT,
           pay_sheet_reprint_id BIGINT
        );

      CREATE NONCLUSTERED COLUMNSTORE INDEX  Idx_#tmp_working_pay_sheets_pay_sheet_id
        ON #tmp_working_pay_sheets ( pay_sheet_id,pay_sheet_reprint_id );

      INSERT #tmp_working_pay_sheets
      SELECT DISTINCT
             pay_sheet_id,
             pay_sheet_reprint_id
      FROM   #tworking;

      CREATE TABLE #tmp_working_pay_sheets_tc
        (
           pay_sheet_id       BIGINT,
           timecard_header_id BIGINT
        );

      INSERT #tmp_working_pay_sheets_tc
      SELECT     ps.pay_sheet_id,
                 tch.timecard_header_id
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN #tmp_working_pay_sheets ON ps.pay_sheet_id = #tmp_Working_Pay_Sheets.pay_sheet_id
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
                                                   AND tch.is_deleted = 0;

      INSERT INTO #tmp_working_pay_sheets_tc
                  (pay_sheet_id,
                   timecard_header_id)
      SELECT     ps.pay_sheet_id,
                 tch.timecard_header_id
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN #tmp_working_pay_sheets ON ps.pay_sheet_id = #tmp_Working_Pay_Sheets.pay_sheet_reprint_id
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND ps.is_deleted = 0
                                                   AND tch.is_deleted = 0;

      --	ytds
      CREATE TABLE #ytd2_tax
        (
           pay_sheet_id   BIGINT,
           tax_type_id    BIGINT,
           finalized_date DATETIME,
           tax_amount     DECIMAL(18, 2)
        );

      CREATE INDEX Idx_ytd2_tax_pay_sheet_id
        ON #ytd2_tax ( pay_sheet_id );

      CREATE TABLE #ytd2_ded
        (
           pay_sheet_id      BIGINT,
           deduction_type_id BIGINT,
           finalized_date    DATETIME,
           deduction_amount  DECIMAL(18, 2)
        );

      CREATE INDEX Idx_ytd2_ded_pay_sheet_id
        ON #ytd2_ded ( pay_sheet_id );

      CREATE TABLE #ytd2_garn
        (
           pay_sheet_id                BIGINT,
           eor_employee_garnishment_id BIGINT,
           finalized_date              DATETIME,
           garnishment_amount          DECIMAL(18, 2)
        );

      CREATE INDEX Idx_ytd2_garn_pay_sheet_id
        ON #ytd2_garn ( pay_sheet_id );

      CREATE TABLE #ytd2_mtf
        (
           pay_sheet_id                     BIGINT,
           eor_employee_minor_trust_fund_id BIGINT,
           finalized_date                   DATETIME,
           trust_fund_amount                DECIMAL(18, 2)
        );

      CREATE INDEX Idx_ytd2_mtf_pay_sheet_id
        ON #ytd2_mtf ( pay_sheet_id );

																					 

      --	taxes
      INSERT #ytd2_tax
      SELECT     ps.pay_sheet_id,
                 tax.tax_type_id,
                 ig.finalized_date,
                 SUM(tax.amount) AS tax_amount
      FROM       CapsPay.Ps_Pay_Sheet tax_ps
      INNER JOIN #tmp_working_pay_sheets ON tax_ps.pay_sheet_id = #tmp_Working_Pay_Sheets.pay_sheet_id
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = tax_ps.pay_sheet_id
                                                   AND tch.is_deleted = 0
      INNER JOIN CapsPay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                           AND tax.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group tax_ig ON tax_ig.invoice_group_id = tax_ps.invoice_group_id
                                                    AND tax_ig.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = tax_ps.eor_employee_id
                                            -- 			AND ps.pay_date >= ps.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                            AND ps.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      WHERE      tax.is_employee_tax = 1
                 AND tax_ps.is_deleted = 0
                 AND ((ps.pay_sheet_id <> tax_ps.pay_sheet_id
                       AND tax_ig.is_finalized = 1
                       AND ig.finalized_date >= tax_ig.finalized_date
                       AND YEAR(ig.finalized_date) = YEAR(tax_ig.finalized_date)
                       AND ps.pay_date >= tax_ps.pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year					)					
                      )
                       OR (ps.pay_sheet_id = tax_ps.pay_sheet_id))
      GROUP      BY
        ps.pay_sheet_id,
        tax.tax_type_id,
        ig.finalized_date;

      --	deductions
      INSERT #ytd2_ded
      SELECT     ps.pay_sheet_id,
                 tc_ded.deduction_type_id,
                 ig.finalized_date,
                 SUM(tc_ded.amount) AS deduction_amount
      FROM       CapsPay.Tc_Timecard_Deduction tc_ded
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tc_ded.timecard_header_id
                                                   AND tch.is_deleted = 0
                                                   AND tc_ded.is_deleted = 0
                                                   AND tc_ded.is_not_taken = 0
      INNER JOIN #tmp_working_pay_sheets_tc ON tch.timecard_header_id = #tmp_Working_Pay_Sheets_Tc.timecard_header_id
      INNER JOIN CapsPay.Ps_Pay_Sheet tc_ded_ps ON tc_ded_ps.pay_sheet_id = tch.pay_sheet_id
                                                   AND tc_ded_ps.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group tc_ded_ig ON tc_ded_ig.invoice_group_id = tc_ded_ps.invoice_group_id
                                                       AND tc_ded_ig.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = tc_ded_ps.eor_employee_id
                                            -- 			AND ps.pay_date >= ps.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                            AND ps.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      WHERE      ((ps.pay_sheet_id <> tc_ded_ps.pay_sheet_id
                   AND tc_ded_ig.is_finalized = 1
                   AND ig.finalized_date >= tc_ded_ig.finalized_date
                   AND YEAR(ig.finalized_date) = YEAR(tc_ded_ig.finalized_date)
                   AND ps.pay_date >= ps.pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year					)					
                  )
                   OR (ps.pay_sheet_id = tc_ded_ps.pay_sheet_id))
      GROUP      BY
        ps.pay_sheet_id,
        tc_ded.deduction_type_id,
        ig.finalized_date;

      --	garnishments
      INSERT #ytd2_garn
      SELECT     ps.pay_sheet_id,
                 ded.eor_employee_garnishment_id,
                 ig.finalized_date,
                 SUM(ded.amount) AS garnishment_amount
      FROM       CapsPay.Ps_Deduction ded
      INNER JOIN #tmp_working_pay_sheets ON ded.pay_sheet_id = #tmp_Working_Pay_Sheets.pay_sheet_id
      INNER JOIN CapsPay.Ps_Pay_Sheet ded_ps ON ded_ps.pay_sheet_id = ded.pay_sheet_id
                                                AND ded_ps.is_deleted = 0
                                                AND ded.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ded_ig ON ded_ig.invoice_group_id = ded_ps.invoice_group_id
                                                    AND ded_ig.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = ded_ps.eor_employee_id
                                            -- 			AND ps.pay_date >= ps.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                            AND ps.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      WHERE      ded.eor_employee_garnishment_id IS NOT NULL
                 AND ((ps.pay_sheet_id <> ded_ps.pay_sheet_id
                       AND ded_ig.is_finalized = 1
                       AND ded_ig.is_checks_printed = 1
                       AND ig.finalized_date >= ded_ig.finalized_date
                       AND YEAR(ig.finalized_date) = YEAR(ded_ig.finalized_date)
                       AND ps.pay_date >= ded_ps.pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year					)					
                      )
                       OR (ps.pay_sheet_id = ded_ps.pay_sheet_id))
      GROUP      BY
        ps.pay_sheet_id,
        ded.eor_employee_garnishment_id,
        ig.finalized_date;

      --	minor trusts
      INSERT #ytd2_mtf
      SELECT     ps.pay_sheet_id,
                 ded.eor_employee_minor_trust_fund_id,
                 ig.finalized_date,
                 SUM(ded.amount) AS trust_fund_amount
      FROM       CapsPay.Ps_Deduction ded
      INNER JOIN #tmp_working_pay_sheets ON ded.pay_sheet_id = #tmp_Working_Pay_Sheets.pay_sheet_id
      INNER JOIN CapsPay.Ps_Pay_Sheet ded_ps ON ded_ps.pay_sheet_id = ded.pay_sheet_id
                                                AND ded_ps.is_deleted = 0
                                                AND ded.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ded_ig ON ded_ig.invoice_group_id = ded_ps.invoice_group_id
                                                    AND ded_ig.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.eor_employee_id = ded_ps.eor_employee_id
                                            -- 			AND ps.pay_date >= ps.pay_date  -- Need to deal with the year end checks that are cut at year end for the following calender year
                                            AND ps.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      WHERE      ded.eor_employee_minor_trust_fund_id IS NOT NULL
                 AND ((ps.pay_sheet_id <> ded_ps.pay_sheet_id
                       AND ded_ig.is_finalized = 1
                       AND ded_ig.is_checks_printed = 1
                       AND ig.finalized_date >= ded_ig.finalized_date
                       AND YEAR(ig.finalized_date) = YEAR(ded_ig.finalized_date)
                       AND ps.pay_date >= ded_ps.pay_date-- Need to deal with the year end checks that are cut at year end for the following calender year					)					
                      )
                       OR (ps.pay_sheet_id = ded_ps.pay_sheet_id))
      GROUP      BY
        ps.pay_sheet_id,
        ded.eor_employee_minor_trust_fund_id,
        ig.finalized_date;

																				

																		

      -- TAXES
      INSERT INTO #tmp_deduction_working
                  (pay_sheet_id,
                   ps_payment_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount)
      SELECT     ps.pay_sheet_id,
                 #tworking.ps_payment_id,
                 tax_type.description,
                 tax.tax_amount AS current_deduction_amount,
                 tax_ytd.tax_amount AS ytd_deduction_amount
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  #ytd2_tax tax_ytd ON tax_ytd.pay_sheet_id = ps.pay_sheet_id
      INNER JOIN CapsPay.Pr_Tax_Type tax_type ON tax_type.tax_type_id = tax_ytd.tax_type_id
                                                 AND tax_type.is_deleted = 0
      INNER JOIN #tworking ON #tworking.pay_sheet_id = ps.pay_sheet_id
                              AND #tworking.void_status = 0
      LEFT JOIN  (SELECT          tch.pay_sheet_id,
                                  ISNULL(tcha.is_void_check, 0) AS is_void_check,
                                  tax.tax_type_id,
                                  SUM(tax.amount) AS tax_amount
                  FROM            #tmp_working_pay_sheets
                  INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = #tmp_Working_Pay_Sheets.pay_sheet_id
                                                                    AND tch.is_deleted = 0
                  INNER JOIN      CapsPay.Ps_Eor_Tax tax ON tch.timecard_header_id = tax.timecard_header_id
                                                            AND tax.is_deleted = 0
                  LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tch.is_deleted = 0
                  WHERE           tax.is_employee_tax = 1
                  GROUP           BY
                   tch.pay_sheet_id,
                   ISNULL(tcha.is_void_check, 0),
                   tax.tax_type_id) tax ON tax.pay_sheet_id = ps.pay_sheet_id
                                           AND tax.tax_type_id = tax_ytd.tax_type_id
                                           AND tax.is_void_check = #tworking.void_status;

      -- DEDUCTIONS
      INSERT INTO #tmp_deduction_working
                  (pay_sheet_id,
                   ps_payment_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount)
      SELECT     DISTINCT
                 #tworking.pay_sheet_id,
                 #tworking.ps_payment_id,
                 ded_type.description,
                 ded.deduction_amount AS current_deduction_amount,
                 ded_ytd.deduction_amount AS ytd_deduction_amount
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      LEFT JOIN  #ytd2_ded ded_ytd ON ded_ytd.pay_sheet_id = ps.pay_sheet_id
      INNER JOIN CapsPay.Pr_Deduction_Type ded_type ON ded_type.deduction_type_id = ded_ytd.deduction_type_id
                                                       AND ded_type.is_deleted = 0
      INNER JOIN #tworking ON ps.pay_sheet_id IN (#tworking.pay_sheet_id, #tworking.pay_sheet_reprint_id)
                              AND #tworking.void_status = 0
      LEFT JOIN  (SELECT          tch.pay_sheet_id,
                                  ISNULL(tcha.is_void_check, 0) AS is_void_check,
                                  tc_ded.deduction_type_id,
                                  SUM(tc_ded.amount) AS deduction_amount
                  FROM            CapsPay.Tc_Timecard_Header tch
                  INNER JOIN      #tmp_working_pay_sheets_tc ON tch.timecard_header_id = #tmp_Working_Pay_Sheets_Tc.timecard_header_id
                  INNER JOIN      CapsPay.Tc_Timecard_Deduction tc_ded ON tc_ded.timecard_header_id = tch.timecard_header_id
                                                                          AND tc_ded.is_deleted = 0
                                                                          AND tc_ded.is_not_taken = 0
                  LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                                AND tcha.is_deleted = 0
                  GROUP           BY
                   tch.pay_sheet_id,
                   ISNULL(tcha.is_void_check, 0),
                   tc_ded.deduction_type_id) ded ON ded.pay_sheet_id = ps.pay_sheet_id
                                                    AND ded.deduction_type_id = ded_ytd.deduction_type_id
                                                    AND ded.is_void_check = #tworking.void_status;

      -- GARNISHMENT
      INSERT INTO #tmp_deduction_working
                  (pay_sheet_id,
                   ps_payment_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount)
      SELECT     ps.pay_sheet_id,
                 #tworking.ps_payment_id,
                 CONCAT(garn_type.garnishment_type, ' - ', COALESCE(CASE
                                                                      WHEN eor_garn.case_identifier = '' THEN
                                                                        NULL
                                                                      ELSE
                                                                        eor_garn.case_identifier
                                                                    END, CASE
                                                                           WHEN eor_garn.order_identifier = '' THEN
                                                                             NULL
                                                                           ELSE
                                                                             eor_garn.order_identifier
                                                                         END, CASE
                                                                                WHEN eor_garn.identifier = '' THEN
                                                                                  NULL
                                                                                ELSE
                                                                                  eor_garn.identifier
                                                                              END)) AS deduction_description,
                 ded.garnishment_amount AS current_deduction_amount,
                 ded_ytd.garnishment_amount AS ytd_deduction_amount
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN #tworking ON #tworking.pay_sheet_id = ps.pay_sheet_id
      LEFT JOIN  #ytd2_garn ded_ytd ON ded_ytd.pay_sheet_id = ps.pay_sheet_id
      INNER JOIN CapsPay.Eo_Eor_Employee_Garnishment eor_garn ON eor_garn.eor_employee_garnishment_id = ded_ytd.eor_employee_garnishment_id
                                                                 AND eor_garn.is_deleted = 0
      LEFT JOIN  CapsPay.Pr_Garnishment_Type garn_type ON garn_type.garnishment_type_id = garn_type.garnishment_type_id
                                                          AND garn_type.is_deleted = 0
      LEFT JOIN  (SELECT     ded.pay_sheet_id,
                             IIF(ded.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0) AS is_void_check,
                             ded.eor_employee_garnishment_id,
                             SUM(ded.amount) AS garnishment_amount
                  FROM       CapsPay.Ps_Deduction ded
                  INNER JOIN #tmp_working_pay_sheets ON #tmp_Working_Pay_Sheets.pay_sheet_id = ded.pay_sheet_id
                  WHERE      ded.is_deleted = 0
                             AND CAST(ded.eor_employee_garnishment_id AS BIT) <> 0
                  GROUP      BY
                   ded.pay_sheet_id,
                   IIF(ded.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0),
                   ded.eor_employee_garnishment_id) ded ON ded.pay_sheet_id = ps.pay_sheet_id
                                                           AND ded.eor_employee_garnishment_id = ded_ytd.eor_employee_garnishment_id
                                                           AND ded.is_void_check = #tworking.void_status;

      -- TRUST FUND
      INSERT INTO #tmp_deduction_working
                  (pay_sheet_id,
                   ps_payment_id,
                   deduction_description,
                   current_deduction_amount,
                   ytd_deduction_amount)
      SELECT     ps.pay_sheet_id,
                 #tworking.ps_payment_id,
                 CONCAT('Trust Fund', ' - ', CASE
                                               WHEN COALESCE(vendor2.vendor_name, vendor.vendor_name) = '' THEN
                                                 NULL
                                               ELSE
                                                 COALESCE(vendor2.vendor_name, vendor.vendor_name)
                                             END) AS deduction_description,
                 ded.trust_fund_amount AS current_deduction_amount,
                 ded_ytd.trust_fund_amount AS ytd_deduction_amount
      FROM       CapsPay.Ps_Pay_Sheet ps
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN #tworking ON #tworking.pay_sheet_id = ps.pay_sheet_id
      LEFT JOIN  #ytd2_mtf ded_ytd ON ded_ytd.pay_sheet_id = ps.pay_sheet_id
      INNER JOIN CapsPay.Eo_Eor_Employee_Minor_Trust_Fund eor_mtf ON eor_mtf.eor_employee_minor_trust_fund_id = ded_ytd.eor_employee_minor_trust_fund_id
                                                                     AND eor_mtf.is_deleted = 0
      LEFT JOIN  CapsPay.Pr_Vendor vendor ON eor_mtf.pr_vendor_id = vendor.pr_vendor_id
                                             AND vendor.is_deleted = 0
      LEFT JOIN  CapsPay.Pr_Vendor vendor2 ON eor_mtf.pr_vendor2_id = vendor2.pr_vendor_id
                                              AND vendor2.is_deleted = 0
      LEFT JOIN  (SELECT     ded.pay_sheet_id,
                             IIF(ded.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0) AS is_void_check,
                             ded.eor_employee_minor_trust_fund_id,
                             SUM(ded.amount) AS trust_fund_amount
                  FROM       CapsPay.Ps_Deduction ded
                  INNER JOIN #tmp_working_pay_sheets ON #tmp_Working_Pay_Sheets.pay_sheet_id = ded.pay_sheet_id
                  WHERE      ded.is_deleted = 0
                             AND CAST(ded.eor_employee_minor_trust_fund_id AS BIT) <> 0
                  GROUP      BY
                   ded.pay_sheet_id,
                   IIF(ded.ps_deduction_adjustment_from_id IS NOT NULL, 1, 0),
                   ded.eor_employee_minor_trust_fund_id) ded ON ded.pay_sheet_id = ps.pay_sheet_id
                                                                AND ded.eor_employee_minor_trust_fund_id = ded_ytd.eor_employee_minor_trust_fund_id
                                                                AND ded.is_void_check = #tworking.void_status;

      -- Modified to display all the deductions on the check.	
      IF (ISNULL(@P_Display_Deductions, 1) = 1)
        UPDATE #tworking
        SET    deduction_rows = (SELECT COUNT(*)
                                 FROM   #tmp_deduction_working
                                 WHERE  pay_sheet_id = #tworking.pay_sheet_id
                                        AND current_deductions != 0.00
                                        AND ps_payment_id = #tworking.ps_payment_id
                                        AND ((ISNULL(@P_Display_Deductions, 1) = 1)
                                              OR (ISNULL(@P_Display_Deductions, 1) = 0
                                                  AND ISNULL(current_deduction_amount, 0) <> 0))
                                        AND (separate_expense_check_flag IS NULL
                                              OR separate_expense_check_flag = 0) -- Don't print any deductions if it is a seperate expense check
                                );
      ELSE
        UPDATE #tworking
        SET    deduction_rows = (SELECT COUNT(*)
                                 FROM   #tmp_deduction_working
                                 WHERE  pay_sheet_id = #tworking.pay_sheet_id
                                        AND current_deductions != 0.00
                                        AND ps_payment_id = #tworking.ps_payment_id
                                        AND ((ISNULL(@P_Display_Deductions, 1) = 1)
                                              OR (ISNULL(@P_Display_Deductions, 1) = 0
                                                  AND ISNULL(current_deduction_amount, 0) <> 0))
                                        AND (separate_expense_check_flag IS NULL
                                              OR separate_expense_check_flag = 0) -- Don't print any deductions if it is a seperate expense check
                                );

																								

																	 

      -- To Get Earnings Row Count 
      INSERT INTO #tmp_earnings_working
                  (pay_sheet_id,
                   ps_payment_id,
                   void_status,
                   work_start_date,
                   work_end_date,
                   union_number,
                   work_state,
                   earnings_description,
                   units,
                   pen_units,
                   rate,
                   earnings_amount,
                   is_vacation,
                   is_holiday,
                   is_features)
      SELECT          tcg.pay_sheet_id,
                      #tworking.ps_payment_id,
                      ISNULL(tcha.is_void_check, 0) AS void_status,
                      tcg.work_start_date,
                      tcg.work_end_date,
                      union_id AS union_number,
                      tcg.work_state,
                      CONCAT(RTRIM(tcg.occ_desc), ' - ', pt.description) AS earnings_description,
                      tcg.pay_units AS units,
                      tcg.pension_hours AS pen_units,
                      tcg.pay_rate AS rate,
                      tcg.pay_amount AS earnings_amount,
                      ISNULL(pt.is_vacation, 0) AS is_vacation,
                      ISNULL(pt.is_holiday, 0) AS is_holiday,
                      #tworking.is_features
      FROM            #tmp_gross_lines tcg
      INNER JOIN      CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
                                                        AND tch.is_deleted = 0
      LEFT OUTER JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                                    AND tcha.is_deleted = 0
      INNER JOIN      #tworking ON #tworking.pay_sheet_id = tcg.pay_sheet_id
                                   AND #tworking.void_status = ISNULL(tcha.is_void_check, 0)
      INNER JOIN      CapsPay.Pr_Pay_Type pt ON tcg.pay_type_id = pt.pay_type_id
                                                AND pt.is_deleted = 0
      WHERE           (#tworking.separate_expense_check_flag IS NULL
                        OR (#tworking.separate_expense_check_flag = 1
                            AND (tcg.is_expense = 1
                                 AND tcg.is_taxable = 0))
                        OR (#tworking.separate_expense_check_flag = 0
                            AND NOT (tcg.is_expense = 1
                                     AND tcg.is_taxable = 0)));

      UPDATE #tworking
      SET    earnings_rows = e.rec_count,
             earnings_total_units = e.units,
             earnings_total_pen_units = e.pen_units,
             earnings_total_amount = e.earnings_amount
      FROM   #tworking
             INNER JOIN (SELECT pay_sheet_id,
                                ps_payment_id,
                                void_status,
                                SUM(units) AS units,
                                SUM(pen_units) AS pen_units,
                                SUM(earnings_amount) AS earnings_amount,
                                COUNT(*) AS rec_count,
                                CASE
                                  WHEN MAX(is_features) = 0
                                       AND @P_Show_Dd_Details = 1 THEN
                                    NULL
                                  ELSE
                                    (SELECT     COUNT(stapd.processeed_history_id)
                                     FROM       CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                                     INNER JOIN (SELECT     stapd.eor_employee_id,
                                                            stapd.client_id,
                                                            work_state,
                                                            city,
                                                            MAX(stapd.processeed_history_id) AS processeed_history_id
                                                 FROM       CapsPay.Sick_Time_Accrual_Processed_History_Data stapd
                                                 INNER JOIN CapsPay.Ps_Pay_Sheet sheet ON sheet.eor_employee_id = stapd.eor_employee_id
                                                 INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = sheet.invoice_group_id
                                                                                           AND ig.client_id = stapd.client_id
                                                 WHERE      sheet.is_deleted = 0
                                                            AND ig.is_deleted = 0
                                                            AND sheet.pay_sheet_id = #tmp_Earnings_Working.pay_sheet_id
                                                            AND stapd.is_eligible = 1
                                                            AND stapd.last_run_date <= sheet.pay_date
                                                 GROUP      BY
                                                  stapd.eor_employee_id,
                                                  stapd.client_id,
                                                  work_state,
                                                  city) t1 ON t1.processeed_history_id = stapd.processeed_history_id)
                                END AS accrual_count
                         FROM   #tmp_earnings_working
                         GROUP  BY
                          pay_sheet_id,
                          ps_payment_id,
                          void_status) e ON #tworking.pay_sheet_id = e.pay_sheet_id
                                            AND #tworking.ps_payment_id = e.ps_payment_id
                                            AND #tworking.void_status = e.void_status;

															   

      IF OBJECT_ID('tempdb..#tresultdedrows') IS NOT NULL
        DROP TABLE #tresultdedrows;

      CREATE TABLE #tresultdedrows
        (  invoice_group_id bigint,
		    --pay_sheet_id bigint,
			eor_employee_id bigint,						  
           sort_order               DECIMAL(5, 2),
           pay_sheet_id             BIGINT,
           deduction_description    VARCHAR(100),
           current_deduction_amount DECIMAL(18, 2),
           ytd_deduction_amount     DECIMAL(18, 2),
           is_ytd                   SMALLINT
        );

      IF OBJECT_ID('tempdb..#paysheetlistforearningrows') IS NOT NULL
        DROP TABLE #paysheetlistforearningrows;

      SELECT DISTINCT
             ROW_NUMBER()
               OVER (
                 ORDER BY pay_sheet_id, separate_expense_check_flag, void_status, check_page ) AS rownum,
             *
      INTO   #paysheetlistforearningrows
      FROM   (SELECT DISTINCT
                     pay_sheet_id,
                     separate_expense_check_flag,
                     void_status,
                     check_page
              FROM   #tworking) AS a;

      IF OBJECT_ID('tempdb..#bmpfeaturesearnings') IS NOT NULL
        DROP TABLE #bmpfeaturesearnings;

      IF OBJECT_ID('tempdb..#nonbmpearnings') IS NOT NULL
        DROP TABLE #nonbmpearnings;

      CREATE TABLE #bmpfeaturesearnings
        (
           id                   INT,
		   Invoice_group_id		BIGINT,
		   pay_sheet_id			BIGINT,
		   eor_employee_id		BIGINT,					 	 
		   work_start_date      DATE,
           work_end_date        DATE,
           union_number         VARCHAR(50),
           work_state           VARCHAR(20),
           sort_order           SMALLINT,
           earnings_description VARCHAR(128),
           tk1_name             VARCHAR(50),
           tk1_val              VARCHAR(250),
           units                DECIMAL(18, 2),
           pen_units            DECIMAL(18, 2),
           rate                 DECIMAL(20, 6),
           is_hide_rate         SMALLINT,
           earnings_amount      DECIMAL(20, 6),
           is_accrual           TINYINT DEFAULT '0',
           pay_date             DATE,
           work_state1          VARCHAR(50),
           city1                VARCHAR(100),
           hours1               DECIMAL(8, 2),
		   accrued_hours1       DECIMAL(8,2),
           work_state2          VARCHAR(50),
           city2                VARCHAR(100),
           hours2               DECIMAL(8, 2),
		   accrued_hours2       DECIMAL(8,2),
           work_state3          VARCHAR(50),
           city3                VARCHAR(100),
           hours3               DECIMAL(8, 2),
		   accrued_hours3       DECIMAL(8,2),
		   isShowLastPPBalance1 BIT DEFAULT ((0)),
		   isShowLastPPBalance2 BIT DEFAULT ((0)),
		   isShowLastPPBalance3 BIT DEFAULT ((0)),
		   Pay_Year INT NULL,
           paysheetid           INT,
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0))
        );

      CREATE TABLE #nonbmpearnings
        (
           id                   INT IDENTITY,
		   --Invoice_group_id		BIGINT,
		   --pay_sheet_id			BIGINT,
		   --eor_employee_id		BIGINT,				
           work_start_date      DATE,
           work_end_date        DATE,
           union_number         VARCHAR(50),
           work_state           VARCHAR(20),
           earnings_description VARCHAR(128),
           tk1_name             VARCHAR(50),
           tk1_val              VARCHAR(250),
           units                DECIMAL(18, 2),
           pen_units            DECIMAL(18, 2),
           rate                 DECIMAL(20, 6),
           earnings_amount      DECIMAL(20, 6),
           is_hide_rate         SMALLINT,
           is_accrual           TINYINT DEFAULT '0',
           pay_date             DATE,
           work_state1          VARCHAR(50),
           city1                VARCHAR(100),
           hours1               DECIMAL(8, 2),
		   accrued_hours1       DECIMAL(8,2),
           work_state2          VARCHAR(50),
           city2                VARCHAR(100),
           hours2               DECIMAL(8, 2),
		   accrued_hours2       DECIMAL(8, 2),
           work_state3          VARCHAR(50),
           city3                VARCHAR(100),
           hours3               DECIMAL(8, 2),
		   accrued_hours3       DECIMAL(18,6),
		   isShowLastPPBalance1 BIT DEFAULT ((0)),
		   isShowLastPPBalance2 BIT DEFAULT ((0)),
		   isShowLastPPBalance3 BIT DEFAULT ((0)),
           paysheetid               INT,
		   Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0))
        );

																																																							 
	  --SELECT * FROM #paysheetlistforearningrows																																																					 

      DECLARE @elist INT = 1;
      DECLARE @earn_pay_sheet_id INT;
      DECLARE @earn_is_sep_exp_check BIT;
      DECLARE @earn_void_status BIT;
      DECLARE @earn_return_rows SMALLINT;
      DECLARE @earn_check_page INT;

	  
      --IF ((@P_Is_Bmp = 1
      --     OR @P_Is_Features_Checks = 1) AND @p_Is_Gtn=1)
	    IF (@p_Is_Gtn=1)
        BEGIN
                        INSERT INTO #bmpfeaturesearnings
                                    (
									id,
									invoice_group_id,
									pay_sheet_id,
									eor_employee_id,
									work_start_date,
                                    work_end_date,
                                    union_number,
                                    work_state,
                                    sort_order,
                                    earnings_description,
                                    tk1_name,
                                    tk1_val,
                                    units,
                                    pen_units,
                                    rate,
                                    is_hide_rate,
                                    earnings_amount,
                                    is_accrual,
                                    pay_date,
                                    work_state1,
                                    city1,
                                    hours1,
									accrued_hours1,
                                    work_state2,
                                    city2,
                                    hours2,
									accrued_hours2,
                                    work_state3,
                                    city3,
                                    hours3,
									accrued_hours3,
									isShowLastPPBalance1,
									isShowLastPPBalance2,
									isShowLastPPBalance3,
									Pay_Year,
									Is_Covid_Sick_Time)

                        EXEC CapsPay.rp_print_pr_checks_earnings_bmp_New
						  @P_Invoice_Group_ID = @P_Invoice_Group_Id_From, --bigint
                          @P_Pay_Sheet_Id = NULL,-- bigint
                          @P_Is_Separate_Expense_Check = NULL,-- bit
                          @P_Void_Status = 0,-- int
                          @P_Return_Rows = 10000,-- bigint
                          @P_Check_Page = NULL
						  WITH recompile; -- bigint

			END

		ELSE

        WHILE (@elist <= (SELECT COUNT(*)
                            FROM   #paysheetlistforearningrows))
        BEGIN
                SELECT @earn_pay_sheet_id = pay_sheet_id,
                        @earn_is_sep_exp_check = separate_expense_check_flag,
                        @earn_void_status = @earn_void_status,
                        @earn_return_rows = @earn_return_rows,
                        @earn_check_page = check_page
                FROM   #paysheetlistforearningrows
                WHERE  rownum = @elist;

                IF (@p_Is_Gtn=0 AND @P_Is_Bmp = 1)
                BEGIN				 
                    INSERT INTO #bmpfeaturesearnings
                                (	id,
                                    invoice_group_id,
									pay_sheet_id,
									eor_employee_id,
									work_start_date,
                                    work_end_date,
                                    union_number,
                                    work_state,
                                    sort_order,
                                    earnings_description,
                                    tk1_name,
                                    tk1_val,
                                    units,
                                    pen_units,
                                    rate,
                                    is_hide_rate,
                                    earnings_amount,
                                    is_accrual,
                                    pay_date,
                                    work_state1,
                                    city1,
                                    hours1,
									accrued_hours1,
                                    work_state2,
                                    city2,
                                    hours2,
									accrued_hours2,
                                    work_state3,
                                    city3,
                                    hours3,
									accrued_hours3,
									isShowLastPPBalance1,
									isShowLastPPBalance2,
									isShowLastPPBalance3,
									Pay_Year,
									Is_Covid_Sick_Time)


                    EXEC CapsPay.rp_print_pr_checks_earnings_bmp_New
						@P_Invoice_Group_ID = @P_Invoice_Group_Id_From, --bigint
                        @P_Pay_Sheet_Id = @earn_pay_sheet_id,-- bigint
                        @P_Is_Separate_Expense_Check = @earn_is_sep_exp_check,-- bit
                        @P_Void_Status = 0,-- int
                        @P_Return_Rows = 10000,-- bigint
                        @P_Check_Page = 1
						WITH recompile; -- bigint
                END;

	
                ELSE
				IF (@P_Is_Bmp = 1 AND @P_Is_Features_Checks = 1 )
                BEGIN
                    INSERT INTO #bmpfeaturesearnings
                                (	id,
								    invoice_group_id,
									pay_sheet_id,
									eor_employee_id,
                                    work_start_date,
                                    work_end_date,
                                    union_number,
                                    work_state,
                                    sort_order,
                                    earnings_description,
                                    tk1_name,
                                    tk1_val,
                                    units,
                                    pen_units,
                                    rate,
                                    is_hide_rate,
                                    earnings_amount,
                                    is_accrual,
                                    pay_date,
                                    work_state1,
                                    city1,
                                    hours1,
									accrued_hours1,
                                    work_state2,
                                    city2,
                                    hours2,
									accrued_hours2,
                                    work_state3,
                                    city3,
                                    hours3,
									accrued_hours3,
									isShowLastPPBalance1,
									isShowLastPPBalance2,
									isShowLastPPBalance3,
									Is_Covid_Sick_Time)


                    EXEC CapsPay.rp_print_pr_checks_features_earnings
                        @P_Pay_Sheet_Id = @earn_pay_sheet_id,-- bigint
                        @P_Is_Separate_Expense_Check = @earn_is_sep_exp_check,-- bit
                        @P_Void_Status = 0,-- int
                        @P_Return_Rows = 10000,-- bigint
                        @P_Check_Page = 1
						WITH recompile; -- bigint
                END;

	

                UPDATE #bmpfeaturesearnings
                SET    paysheetid = @earn_pay_sheet_id
                WHERE  paysheetid IS NULL;

                SET @elist = @elist + 1;
            END

		  
		BEGIN
        WHILE (@elist <= (SELECT COUNT(*)
                            FROM   #paysheetlistforearningrows))
            BEGIN
                SELECT @earn_pay_sheet_id = pay_sheet_id,
                        @earn_is_sep_exp_check = separate_expense_check_flag,
                        @earn_void_status = @earn_void_status,
                        @earn_return_rows = @earn_return_rows,
                        @earn_check_page = check_page
                FROM   #paysheetlistforearningrows
                WHERE  rownum = @elist;

                --PRINT 'earnings'
                --PRINT @elist
                IF (@P_Is_Bmp = 0 AND @P_Is_Features_Checks = 0)
                BEGIN
                    INSERT INTO #nonbmpearnings
                                (	id,
                                    work_start_date,
                                    work_end_date,
                                    union_number,
                                    work_state,
                                    earnings_description,
                                    tk1_name,
                                    tk1_val,
                                    units,
                                    pen_units,
                                    rate,
                                    earnings_amount,
                                    is_hide_rate,
                                    is_accrual,
                                    pay_date,
                                    work_state1,
                                    city1,
                                    hours1,
									accrued_hours1,
                                    work_state2,
                                    city2,
                                    hours2,
									accrued_hours2,
                                    work_state3,
                                    city3,
                                    hours3,
									accrued_hours3,
									isShowLastPPBalance1,
									isShowLastPPBalance2,
									isShowLastPPBalance3,
									Is_Covid_Sick_Time)
                    EXEC CapsPay.rp_print_pr_checks_earnings
                        @P_Pay_Sheet_Id = @earn_pay_sheet_id,-- bigint
                        @P_Is_Separate_Expense_Check = @earn_is_sep_exp_check,-- bit
                        @P_Void_Status = 0,-- int
                        @P_Return_Rows = 10000,-- bigint
                        @P_Check_Page = 1
						WITH recompile; -- bigint
				
						   
                END

                UPDATE #nonbmpearnings
                SET    paysheetid = @earn_pay_sheet_id
                WHERE  paysheetid IS NULL;

                SET @elist = @elist + 1;

                PRINT @elist

                PRINT @earn_pay_sheet_id
            END
    END;



      UPDATE Tp
      SET    tp.earnings_rows = a.er
      FROM   #tworking tp
             JOIN (SELECT t.pay_sheet_id,
                          COUNT(DISTINCT er.id) AS er
                   FROM   #tworking t
                   JOIN   #bmpfeaturesearnings er ON t.pay_sheet_id = er.paysheetid
                   --WHERE    er.is_accrual = 0
                   GROUP  BY
                    t.pay_sheet_id) AS a ON a.pay_sheet_id = tp.pay_sheet_id;

      UPDATE Tp
      SET    tp.earnings_rows = a.er
      FROM   #tworking tp
             JOIN (SELECT t.pay_sheet_id,
                          COUNT(DISTINCT er.id) AS er
                   FROM   #tworking t
                   JOIN   #nonbmpearnings er ON t.pay_sheet_id = er.paysheetid
                   -- WHERE    er.is_accrual = 0
                   GROUP  BY
                    t.pay_sheet_id) AS a ON a.pay_sheet_id = tp.pay_sheet_id;

																													 

      SET @elist = 1;

																		 
-- deductions
      IF @p_Is_Gtn=1
        BEGIN
            INSERT INTO #tresultdedrows
                        (sort_order,
                         pay_sheet_id,
                         deduction_description,
                         current_deduction_amount,
                         ytd_deduction_amount)
            EXEC CapsPay.rp_print_pr_checks_deductions_by_Invoice_Group
			  @P_Invoice_Group_ID = @p_invoice_group_id_From,
              @P_Pay_Sheet_Id = NULL,
              @P_Is_Separate_Expense_Check = NULL,
              @P_Void_Status = 0,
              @P_Return_Rows = 100000,
              @P_Check_Page = 1,
              @P_Column = 1,
              @P_Display_Deductions = 1
			  WITH recompile;

            SET @elist = @elist + 1;
        END;
		ELSE
		 WHILE (@elist <= (SELECT COUNT(*)
                        FROM   #paysheetlistforearningrows where void_status = 0))
			BEGIN
            SELECT @earn_pay_sheet_id = pay_sheet_id,
                   @earn_is_sep_exp_check = separate_expense_check_flag,
                   @earn_void_status = @earn_void_status,
                   @earn_return_rows = @earn_return_rows,
                   @earn_check_page = check_page
            FROM   #paysheetlistforearningrows
            WHERE  rownum = @elist;

            INSERT INTO #tresultdedrows
						 
                        (sort_order,
                         pay_sheet_id,
                         deduction_description,
                         current_deduction_amount,
                         ytd_deduction_amount)
            EXEC CapsPay.rp_print_pr_checks_deductions_by_Invoice_Group
			  @P_Invoice_Group_ID = NULL,
              @P_Pay_Sheet_Id = @earn_pay_sheet_id,
              @P_Is_Separate_Expense_Check = @earn_is_sep_exp_check,
              @P_Void_Status = 0,
              @P_Return_Rows = 100000,
              @P_Check_Page = 1,
              @P_Column = 1,
              @P_Display_Deductions = 1
			  WITH recompile;
			  SET @elist = @elist + 1;
			  END
																	  

      UPDATE Tp
      SET    tp.deduction_rows = a.dedcount
      FROM   #tworking tp
             JOIN (SELECT pay_sheet_id,
                          COUNT(pay_sheet_id) AS dedcount
                   FROM   #tresultdedrows
                   GROUP  BY
                    pay_sheet_id) AS a ON a.pay_sheet_id = tp.pay_sheet_id;

																

      -- To Get Fringe Row Count
      INSERT INTO #tmp_fringe_working
                  (tc_fringe_id,
                   pay_sheet_id,
                   ps_payment_id,
                   void_status,
                   is_holiday,
                   holiday_accrual_amount,
                   fringe_sub_type,
                   is_bill_to_client,
                   is_display_employer_contributions)
      SELECT     tcf.tc_fringe_id,
                 ps.pay_sheet_id,
                 #tworking.ps_payment_id,
                 ISNULL(tcha.is_void_check, 0) AS void_status,
                 ISNULL(frt.is_holiday, 0) AS is_holiday,
                 (CASE
                    WHEN frt.is_holiday = 1 THEN
                      tcf.fringe_amount
                    ELSE
                      0
                  END) AS holiday_accrual_amount,
                 frt.fringe_sub_type,
                 frl.is_bill_to_client,
                 conr.is_display_employer_contributions
      FROM       CapsPay.Tc_Fringe tcf
      INNER JOIN CapsPay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = tcf.timecard_day_id
                                                AND tcd.is_deleted = 0
                                                AND tcf.is_deleted = 0
      INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcf.timecard_header_id
                                                   AND tch.is_deleted = 0
      LEFT JOIN  CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
                                                               AND tcha.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.pay_sheet_id = tch.pay_sheet_id
                                            AND ps.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ig ON ig.invoice_group_id = ps.invoice_group_id
                                                AND ig.is_deleted = 0
      INNER JOIN #tworking ON #tworking.pay_sheet_id = ps.pay_sheet_id
                              AND #tworking.void_status = ISNULL(tcha.is_void_check, 0)
      INNER JOIN CapsPay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id
                                               --AND frl.is_deleted = 0
      INNER JOIN CapsPay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id
                                               AND frt.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule_Occupation schedocc ON schedocc.schedule_occupation_id = tcf.schedule_occupation_id
                                                            AND schedocc.is_deleted = 0
      INNER JOIN CapsPay.Hg_Schedule sched ON sched.schedule_id = schedocc.schedule_id
                                              AND sched.is_deleted = 0
      INNER JOIN CapsPay.Hg_Union_Contract uncont ON uncont.union_contract_id = sched.union_contract_id
                                                     AND uncont.is_deleted = 0
      INNER JOIN CapsPay.Hg_Contract conr ON conr.contract_id = uncont.contract_id
                                             AND conr.is_deleted = 0

      UPDATE #tworking
      SET    note_vacation_paid = 'Pay'
      FROM   #tworking
             INNER JOIN (SELECT pay_sheet_id,
                                ps_payment_id,
                                void_status,
                                SUM(is_vacation) AS vacation_count
                         FROM   #tmp_earnings_working
                         GROUP  BY
                          pay_sheet_id,
                          ps_payment_id,
                          void_status) e ON #tworking.pay_sheet_id = e.pay_sheet_id
                                            AND #tworking.ps_payment_id = e.ps_payment_id
                                            AND #tworking.void_status = e.void_status
      WHERE  e.vacation_count > 1;

      UPDATE #tworking
      SET    note_holiday_paid = holiday_accrual_amount
      FROM   #tworking
             INNER JOIN (SELECT pay_sheet_id,
                                ps_payment_id,
                                MAX(void_status) AS void_status,
                                COUNT(*) AS rec_count,
                                SUM(is_holiday) AS holiday_count,
                                SUM(holiday_accrual_amount) AS holiday_accrual_amount
                         FROM   #tmp_fringe_working
                         GROUP  BY
                          pay_sheet_id,
                          ps_payment_id --,
                        --void_status
                        ) e ON #tworking.pay_sheet_id = e.pay_sheet_id
                               AND #tworking.ps_payment_id = e.ps_payment_id
                               AND #tworking.void_status = e.void_status
      WHERE  e.holiday_count > 1;

      UPDATE #tworking
      SET    contributions_rows = rec_count
      FROM   #tworking
             INNER JOIN (SELECT c.pay_sheet_id,
                                c.ps_payment_id,
                                COUNT(*) AS rec_count
                         FROM   (SELECT pay_sheet_id,
                                        ps_payment_id,
                                        fringe_sub_type
                                 FROM   #tmp_fringe_working
                                 WHERE  is_bill_to_client = 1
                                        AND is_display_employer_contributions = 1
                                 GROUP  BY
                                  pay_sheet_id,
                                  ps_payment_id,
                                  fringe_sub_type)c
                         GROUP  BY
                          c.pay_sheet_id,
                          c.ps_payment_id) e ON #tworking.pay_sheet_id = e.pay_sheet_id
                                                AND #tworking.ps_payment_id = e.ps_payment_id

      IF @P_Show_Dd_Details = 0
        UPDATE #tworking
        SET    check_stub_notes = CONCAT(check_stub_notes, 'Vacation: ', note_vacation_paid, ', Holiday: ', note_holiday_paid);
      ELSE
        UPDATE #tworking
        SET    check_stub_notes = CONCAT(check_stub_notes, CASE
                                                             WHEN note_vacation_paid = 'None' THEN
                                                               ''
                                                             ELSE
                                                               CONCAT('Vacation: ', note_vacation_paid)
                                                           END, CASE
                                                                  WHEN note_vacation_paid != 'None'
                                                                       AND note_holiday_paid != 'None' THEN
                                                                    ', '
                                                                  ELSE
                                                                    ''
                                                                END, CASE
                                                                       WHEN note_holiday_paid != 'None' THEN
                                                                         CONCAT('Holiday: ', note_holiday_paid)
                                                                       ELSE
                                                                         ''
                                                                     END)
        WHERE  note_vacation_paid != 'None'
                OR note_holiday_paid != 'None';

      -- Update check pages
      SET @V_Earnings_Rows_Per_Page = 15;
      SET @V_Deduction_Rows_Per_Page = 20;
      SET @V_Contribution_Rows_Per_Page = 5;

      UPDATE #tworking
      SET    check_page = 1,
             check_pages_total = (CASE
                                    WHEN (CEILING(ROUND((earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2)) > CEILING(
                                          ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2)))
                                  THEN
                                      IIF((CEILING(ROUND((earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2))) > CEILING(ROUND((ISNULL(contributions_rows, 0) / CAST(
                                                                                                                                             @V_Contribution_Rows_Per_Page AS DECIMAL)), 2)), (
                                      CEILING(
                                      ROUND((
                                        earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2))), CEILING(ROUND((ISNULL(contributions_rows, 0) / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)
                                                                                                                         ),
                                                                                                                   2))
                                      )
                                    ELSE
                                      IIF((CEILING(ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2))) > CEILING(ROUND((ISNULL(contributions_rows, 0) / CAST(
                                                                                                                                               @V_Contribution_Rows_Per_Page AS DECIMAL)), 2)), (
                                      CEILING(
                                             ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2))), CEILING(ROUND((ISNULL(contributions_rows, 0) / CAST(
                                                                                                                                        @V_Contribution_Rows_Per_Page AS DECIMAL
                                                                                                                                                                        )), 2)))
                                  END)
      WHERE  ISNULL(split_payments_flag, 0) = 0;

      UPDATE T
      SET    t.check_page = tp.check_page,
             t.check_pages_total = tp.check_pages_total
      FROM   #tworking t
             JOIN (SELECT idtable,
                          ROW_NUMBER()
                            OVER (
                              PARTITION BY idclient, eor_employee_id, pay_sheet_id
                              ORDER BY ps_payment_id ) AS check_page,
                          (CASE
                             WHEN (CEILING(ROUND((earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2)) > CEILING(ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2)))
                           THEN
                               IIF((CEILING(ROUND((earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2))) > CEILING(
                                   ROUND((ISNULL(contributions_rows, 0) / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)), 2))
                               , (
                               CEILING(
                               ROUND((
                                 earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2))), CEILING(ROUND((ISNULL(contributions_rows, 0) / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)), 2)))
                             ELSE
                               IIF((CEILING(ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2))) > CEILING(
                                   ROUND((ISNULL(contributions_rows, 0) / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)), 2)), (
                               CEILING(
                                      ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2))), CEILING(ROUND((ISNULL(contributions_rows, 0) / CAST(
                                                                                                                                 @V_Contribution_Rows_Per_Page AS DECIMAL
                                                                                                                                                                 )), 2))
                               )
                           END) AS check_pages_total
                   FROM   #tworking
                   WHERE  ISNULL(split_payments_flag, 0) = 1) AS tp ON tp.idtable = t.idtable
      WHERE  ISNULL(split_payments_flag, 0) = 1
             AND @P_Is_Bmp = 0
             AND @P_Is_Features_Checks = 0;

      UPDATE T
      SET    t.check_page = tp.check_page,
             t.check_pages_total = tp.check_pages_total
      FROM   #tworking t
             JOIN (SELECT idtable,
                          DENSE_RANK()
                            OVER (
                              PARTITION BY idclient, eor_employee_id, pay_sheet_id
                              ORDER BY IIF(payment_type='D', 1, 2) ) AS check_page,
                          (CASE
                             WHEN (CEILING(ROUND((earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2)) > CEILING(ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2)))
                           THEN
                               IIF((CEILING(ROUND((earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2))) > CEILING(
                                   ROUND((ISNULL(contributions_rows, 0) / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)), 2))
                               , (
                               CEILING(
                               ROUND((
                                 earnings_rows / CAST(@V_Earnings_Rows_Per_Page AS DECIMAL)), 2))), CEILING(ROUND((ISNULL(contributions_rows, 0) / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)), 2)))
                             ELSE
                               IIF((CEILING(ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2))) > CEILING(
                                   ROUND((ISNULL(contributions_rows, 0) / CAST(@V_Contribution_Rows_Per_Page AS DECIMAL)), 2)), (
                               CEILING(
                                      ROUND((deduction_rows / CAST(@V_Deduction_Rows_Per_Page AS DECIMAL)), 2))), CEILING(ROUND((ISNULL(contributions_rows, 0) / CAST(
                                                                                                                                 @V_Contribution_Rows_Per_Page AS DECIMAL
                                                                                                                                                                 )), 2))
                               )
                           END) AS check_pages_total
                   FROM   #tworking
                   WHERE  ISNULL(split_payments_flag, 0) = 1) AS tp ON tp.idtable = t.idtable
      WHERE  ISNULL(split_payments_flag, 0) = 1
             AND (@P_Is_Bmp = 1
                   OR @P_Is_Features_Checks = 1);

      SELECT *
      INTO   #tworkingclone
      FROM   #tworking;

      IF OBJECT_ID('tempdb..#empiteration') IS NOT NULL
        DROP TABLE #empiteration;

      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY eor_employee_id ) AS rownum
      INTO   #empiteration
      FROM   (SELECT DISTINCT
                     eor_employee_id,
					 pay_sheet_id
              FROM   #tworking) AS a;

														   


													

      DECLARE @fr INT = 1;

      WHILE (@fr <= (SELECT MAX(rownum)
                     FROM   #empiteration))
        BEGIN
            -- Generate extra check pages
            SET @V_Max_Counter = IIF(@P_Is_Bmp = 0
                                     AND @P_Is_Features_Checks = 0, (SELECT MAX(check_pages_total)
                                                                     FROM   #tworking t
                                                                     JOIN   #empiteration ei ON ei.eor_employee_id = t.eor_employee_id AND ei.pay_sheet_id=t.pay_sheet_id
                                                                     WHERE  ISNULL(split_payments_flag, 0) = 0
                                                                            AND ei.rownum = @fr), (SELECT MAX(check_pages_total) - IIF(MAX(t.split_payments_flag) = 1, COUNT(t.check_page), 0)
                                                                                                   FROM   #tworking t
                                                                                                   JOIN   #empiteration ei ON ei.eor_employee_id = t.eor_employee_id AND ei.pay_sheet_id=t.pay_sheet_id
                                                                                                                              AND ei.rownum = @fr
																															  AND ISNULL(t.void_status,0)=0
                                                                                                   GROUP  BY
                                                                                                    t.pay_sheet_id));

            IF(@V_Max_Counter IS NULL)
              BEGIN
                  SET @V_Max_Counter=(SELECT MAX(check_pages_total) - IIF(MAX(t.split_payments_flag) = 1, COUNT(t.check_page), 0)
                                      FROM   #tworking t
                                      JOIN   #empiteration ei ON ei.eor_employee_id = t.eor_employee_id AND ei.pay_sheet_id=t.pay_sheet_id
                                                                 AND ei.rownum = @fr
																 AND ISNULL(t.void_status,0)=0
                                      GROUP  BY
                                       t.pay_sheet_id)
              END

            SET @V_Max_Counter=IIF(@V_Max_Counter < 0, 0, @V_Max_Counter)
            SET @V_Counter = 2;

            IF (@P_Is_Bmp = 0
                AND @P_Is_Features_Checks = 0
                AND @V_Counter <= @V_Max_Counter)
              BEGIN
                  WHILE (@V_Counter <= @V_Max_Counter)
                    BEGIN
                        INSERT INTO #tworking
                                    (idclient,
                                     invoice_group_id,
                                     finalized_date,
                                     pay_sheet_id,
                                     ps_payment_id,
                                     payment_number,
                                     void_status,
                                     separate_expense_check_flag,
                                     employer_name,
                                     employer_fed_id,
                                     employer_address1,
                                     employer_address2,
                                     employer_city,
                                     employer_state,
                                     employer_zip,
                                     office_phone,
                                     department,
                                     is_pay_to_agent,
                                     idagent,
                                     agent_name,
                                     agent_address1,
                                     agent_address2,
                                     agent_city,
                                     agent_state,
                                     agent_zip,
                                     eor_employee_id,
                                     employee_number,
                                     employee_last_name,
                                     employee_first_name,
                                     employee_middle_initial,
                                     employee_name,
                                     employee_address1,
                                     employee_address2,
                                     employee_city,
                                     employee_state,
                                     employee_zip,
                                     social_security,
                                     employee_type,
                                     employee_fed_id,
                                     employee_corp_name,
                                     employee_corp_address1,
                                     employee_corp_address2,
                                     employee_corp_city,
                                     employee_corp_state,
                                     employee_corp_zip,
                                     home_division,
                                     home_department,
                                     pay_period_start,
                                     pay_period_end,
                                     check_pay_period_override,
                                     bank_id,
                                     bank_name,
                                     bank_city,
                                     bank_state,
                                     bank_route,
                                     bank_fraction,
                                     bank_account,
                                     payment_type,
                                     check_date,
                                     check_number,
                                     check_amount,
                                     check_amount_words,
                                     direct_deposit_amount,
                                     check_stub_notes,
                                     print_check_date,
                                     print_check_amount,
                                     current_taxable,
                                     current_nontaxable,
                                     current_earnings,
                                     current_deductions,
                                     net_pay,
                                     ytd_taxable,
                                     ytd_nontaxable,
                                     ytd_earnings,
                                     ytd_deductions,
                                     ytd_net_pay,
                                     customer_name,
                                     job_number,
                                     batch_number,
                                     job_type,
                                     job_name,
                                     job_client,
                                     client_job_number,
                                     marital_status_fed,
                                     marital_status_state,
                                     rec_studio,
                                     work_state,
                                     residence_state,
                                     fed_allowance,
                                     fed_additional_wh,
                                     state_allowance,
                                     state_additional_wh,
                                     pay_frequency,
                                     recording_city,
                                     payment_memo_line,
                                     office_memo_line,
                                     production_company_memo,
                                     div_dept_memo,
                                     void_watermark_text,
                                     earnings_total_units,
                                     earnings_total_pen_units,
                                     earnings_total_amount,
                                     deduction_rows,
                                     earnings_rows,
                                     contributions_rows,
                                     check_pages_total,
                                     check_page,
                                     split_payments_flag,
                                     direct_deposit_memo_amount,
                                     note_vacation_paid,
                                     note_holiday_paid,
                                     micr_line,
                                     is_features,
                                     is_corp,
                                     employee_mail_address1,
                                     employee_mail_address2,
                                     employee_mail_city,
                                     employee_mail_state,
                                     employee_mail_zip,
                                     is_paperless,
                                     billing_client_name,
                                     work_site_employer_address,
                                     productioncompany,
                                     controlling_employer_address,
									 worked_hours,
									 non_worked_hours,
									 proj_work_site_employer_address,
									 proj_productioncompany,
									 proj_customer_name)
                        SELECT idclient,
                               invoice_group_id,
                               finalized_date,
                               t.pay_sheet_id,
                               ps_payment_id,
                               payment_number,
                               void_status,
                               separate_expense_check_flag,
                               employer_name,
                               employer_fed_id,
                               employer_address1,
                               employer_address2,
                               employer_city,
                               employer_state,
                               employer_zip,
                               office_phone,
                               department,
                               is_pay_to_agent,
                               idagent,
                               agent_name,
                               agent_address1,
                               agent_address2,
                               agent_city,
                               agent_state,
                               agent_zip,
                               t.eor_employee_id,
                               employee_number,
                               employee_last_name,
                               employee_first_name,
                               employee_middle_initial,
                               employee_name,
                               employee_address1,
                               employee_address2,
                               employee_city,
                               employee_state,
                               employee_zip,
                               social_security,
                               employee_type,
                               employee_fed_id,
                               employee_corp_name,
                               employee_corp_address1,
                               employee_corp_address2,
                               employee_corp_city,
                               employee_corp_state,
                               employee_corp_zip,
                               home_division,
                               home_department,
                               pay_period_start,
                               pay_period_end,
                               check_pay_period_override,
                               bank_id,
                               bank_name,
                               bank_city,
                               bank_state,
                               bank_route,
                               bank_fraction,
                               bank_account,
                               payment_type,
                               check_date,
                               check_number,
                               check_amount,
                               check_amount_words,
                               direct_deposit_amount,
                               check_stub_notes,
                               print_check_date,
                               print_check_amount,
                               current_taxable,
                               current_nontaxable,
                               current_earnings,
                               current_deductions,
                               net_pay,
                               ytd_taxable,
                               ytd_nontaxable,
                               ytd_earnings,
                               ytd_deductions,
                               ytd_net_pay,
                               customer_name,
                               job_number,
                               batch_number,
                               job_type,
                               job_name,
                               job_client,
                               client_job_number,
                               marital_status_fed,
                               marital_status_state,
                               rec_studio,
                               work_state,
                               residence_state,
                               fed_allowance,
                               fed_additional_wh,
                               state_allowance,
                               state_additional_wh,
                               pay_frequency,
                               recording_city,
                               payment_memo_line,
                               office_memo_line,
                               production_company_memo,
                               div_dept_memo,
                               void_watermark_text,
                               earnings_total_units,
                               earnings_total_pen_units,
                               earnings_total_amount,
                               deduction_rows,
                               earnings_rows,
                               contributions_rows,
                               check_pages_total,
                               @V_Counter,
                               split_payments_flag,
                               direct_deposit_memo_amount,
                               note_vacation_paid,
                               note_holiday_paid,
                               micr_line,
                               is_features,
                               is_corp,
                               employee_mail_address1,
                               employee_mail_address2,
                               employee_mail_city,
                               employee_mail_state,
                               employee_mail_zip,
                               is_paperless,
                               billing_client_name,
                               work_site_employer_address,
                               productioncompany,
                               controlling_employer_address,
							   t.worked_hours,
							   t.non_worked_hours,
							   t.proj_work_site_employer_address,
							   t.proj_productioncompany,
							   t.proj_customer_name
                        FROM   #tworkingclone t
                        JOIN   #empiteration er ON er.eor_employee_id = t.eor_employee_id
						 AND er.pay_sheet_id=t.pay_sheet_id
                        WHERE  check_pages_total >= @V_Counter
                               AND er.rownum = @fr
							   AND ISNULL(t.void_status,0)=0
                               AND ISNULL(split_payments_flag, 0) != 1;

                        SET @V_Counter = @V_Counter + 1;
                    END;
              END
	
            ELSE IF ((SELECT COUNT(*)
                 FROM   #tworking t
                 JOIN   #empiteration ei ON ei.eor_employee_id = t.eor_employee_id
				  AND ei.pay_sheet_id=t.pay_sheet_id
                 WHERE  ei.rownum = @fr
				 AND ISNULL(t.void_status,0)=0) < (SELECT MAX(check_pages_total)
                                            FROM   #tworking t
                                            JOIN   #empiteration ei ON ei.eor_employee_id = t.eor_employee_id AND ei.pay_sheet_id=t.pay_sheet_id
                                            WHERE  ei.rownum = @fr))
               AND (@V_Counter <= @V_Max_Counter)
              BEGIN
                  WHILE (@V_Counter <= @V_Max_Counter)
                    BEGIN
                        INSERT INTO #tworking
                                    (idclient,
                                     invoice_group_id,
                                     finalized_date,
                                     pay_sheet_id,
                                     ps_payment_id,
                                     payment_number,
                                     void_status,
                                     separate_expense_check_flag,
                                     employer_name,
                                     employer_fed_id,
                                     employer_address1,
                                     employer_address2,
                                     employer_city,
                                     employer_state,
                                     employer_zip,
                                     office_phone,
                                     department,
                                     is_pay_to_agent,
                                     idagent,
                                     agent_name,
                                     agent_address1,
                                     agent_address2,
                                     agent_city,
                                     agent_state,
                                     agent_zip,
                                     eor_employee_id,
                                     employee_number,
                                     employee_last_name,
                                     employee_first_name,
                                     employee_middle_initial,
                                     employee_name,
                                     employee_address1,
                                     employee_address2,
                                     employee_city,
                                     employee_state,
                                     employee_zip,
                                     social_security,
                                     employee_type,
                                     employee_fed_id,
                                     employee_corp_name,
                                     employee_corp_address1,
                                     employee_corp_address2,
                                     employee_corp_city,
                                     employee_corp_state,
                                     employee_corp_zip,
                                     home_division,
                                     home_department,
                                     pay_period_start,
                                     pay_period_end,
                                     check_pay_period_override,
                                     bank_id,
                                     bank_name,
                                     bank_city,
                                     bank_state,
                                     bank_route,
                                     bank_fraction,
                                     bank_account,
                                     payment_type,
                                     check_date,
                                     check_number,
                                     check_amount,
                                     check_amount_words,
                                     direct_deposit_amount,
                                     check_stub_notes,
                                     print_check_date,
                                     print_check_amount,
                                     current_taxable,
                                     current_nontaxable,
                                     current_earnings,
                                     current_deductions,
                                     net_pay,
                                     ytd_taxable,
                                     ytd_nontaxable,
                                     ytd_earnings,
                                     ytd_deductions,
                                     ytd_net_pay,
                                     customer_name,
                                     job_number,
                                     batch_number,
                                     job_type,
                                     job_name,
                                     job_client,
                                     client_job_number,
                                     marital_status_fed,
                                     marital_status_state,
                                     rec_studio,
                                     work_state,
                                     residence_state,
                                     fed_allowance,
                                     fed_additional_wh,
                                     state_allowance,
                                     state_additional_wh,
                                     pay_frequency,
                                     recording_city,
                                     payment_memo_line,
                                     office_memo_line,
                                     production_company_memo,
                                     div_dept_memo,
                                     void_watermark_text,
                                     earnings_total_units,
                                     earnings_total_pen_units,
                                     earnings_total_amount,
                                     deduction_rows,
                                     earnings_rows,
                                     contributions_rows,
                                     check_pages_total,
                                     check_page,
                                     split_payments_flag,
                                     direct_deposit_memo_amount,
                                     note_vacation_paid,
                                     note_holiday_paid,
                                     micr_line,
                                     is_features,
                                     is_corp,
                                     employee_mail_address1,
                                     employee_mail_address2,
                                     employee_mail_city,
                                     employee_mail_state,
                                     employee_mail_zip,
                                     is_paperless,
                                     billing_client_name,
                                     work_site_employer_address,
                                     productioncompany,
                                     controlling_employer_address,
									 worked_hours,
									 non_worked_hours,
									 proj_work_site_employer_address,
									 proj_productioncompany,
									 proj_customer_name)
                        SELECT idclient,
                               invoice_group_id,
                               finalized_date,
                               t.pay_sheet_id,
                               ps_payment_id,
                               payment_number,
                               void_status,
                               separate_expense_check_flag,
                               employer_name,
                               employer_fed_id,
                               employer_address1,
                               employer_address2,
                               employer_city,
                               employer_state,
                               employer_zip,
                               office_phone,
                               department,
                               is_pay_to_agent,
                               idagent,
                               agent_name,
                               agent_address1,
                               agent_address2,
                               agent_city,
                               agent_state,
                               agent_zip,
                               t.eor_employee_id,
                               employee_number,
                               employee_last_name,
                               employee_first_name,
                               employee_middle_initial,
                               employee_name,
                               employee_address1,
                               employee_address2,
                               employee_city,
                               employee_state,
                               employee_zip,
                               social_security,
                               employee_type,
                               employee_fed_id,
                               employee_corp_name,
                               employee_corp_address1,
                               employee_corp_address2,
                               employee_corp_city,
                               employee_corp_state,
                               employee_corp_zip,
                               home_division,
                               home_department,
                               pay_period_start,
                               pay_period_end,
                               check_pay_period_override,
                               bank_id,
                               bank_name,
                               bank_city,
                               bank_state,
                               bank_route,
                               bank_fraction,
                               bank_account,
                               payment_type,
                               check_date,
                               check_number,
                               check_amount,
                               check_amount_words,
                               direct_deposit_amount,
                               check_stub_notes,
                               print_check_date,
                               print_check_amount,
                               current_taxable,
                               current_nontaxable,
                               current_earnings,
                               current_deductions,
                               net_pay,
                               ytd_taxable,
                               ytd_nontaxable,
                               ytd_earnings,
                               ytd_deductions,
                               ytd_net_pay,
                               customer_name,
                               job_number,
                               batch_number,
                               job_type,
                               job_name,
                               job_client,
                               client_job_number,
                               marital_status_fed,
                               marital_status_state,
                               rec_studio,
                               work_state,
                               residence_state,
                               fed_allowance,
                               fed_additional_wh,
                               state_allowance,
                               state_additional_wh,
                               pay_frequency,
                               recording_city,
                               payment_memo_line,
                               office_memo_line,
                               production_company_memo,
                               div_dept_memo,
                               void_watermark_text,
                               earnings_total_units,
                               earnings_total_pen_units,
                               earnings_total_amount,
                               deduction_rows,
                               earnings_rows,
                               contributions_rows,
                               check_pages_total,
                               @V_Counter,
                               split_payments_flag,
                               direct_deposit_memo_amount,
                               note_vacation_paid,
                               note_holiday_paid,
                               micr_line,
                               is_features,
                               is_corp,
                               employee_mail_address1,
                               employee_mail_address2,
                               employee_mail_city,
                               employee_mail_state,
                               employee_mail_zip,
                               is_paperless,
                               billing_client_name,
                               work_site_employer_address,
                               productioncompany,
                               controlling_employer_address,
							   worked_hours,
							   non_worked_hours,
							   proj_work_site_employer_address,
							   proj_productioncompany,
							   proj_customer_name
                        FROM   #tworkingclone t
                        JOIN   #empiteration er ON er.eor_employee_id = t.eor_employee_id AND er.pay_sheet_id=t.pay_sheet_id
                        WHERE  check_pages_total >= @V_Counter
                               AND er.rownum = @fr
							   AND ISNULL(t.void_status,0)=0
                     ORDER  BY t.payment_type OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY ;
                        SET @V_Counter = @V_Counter + 1;
                    END
              END
            ELSE IF (@V_Counter > @V_Max_Counter)
              BEGIN
                  INSERT INTO #tworking
                              (idclient,
                               invoice_group_id,
                               finalized_date,
                               pay_sheet_id,
                               ps_payment_id,
                               payment_number,
                               void_status,
                               separate_expense_check_flag,
                               employer_name,
                               employer_fed_id,
                               employer_address1,
                               employer_address2,
                               employer_city,
                               employer_state,
                               employer_zip,
                               office_phone,
                               department,
                               is_pay_to_agent,
                               idagent,
                               agent_name,
                               agent_address1,
                               agent_address2,
                               agent_city,
                               agent_state,
                               agent_zip,
                               eor_employee_id,
                               employee_number,
                               employee_last_name,
                               employee_first_name,
                               employee_middle_initial,
                               employee_name,
                               employee_address1,
                               employee_address2,
                               employee_city,
                               employee_state,
                               employee_zip,
                               social_security,
                               employee_type,
                               employee_fed_id,
                               employee_corp_name,
                               employee_corp_address1,
                               employee_corp_address2,
                               employee_corp_city,
                               employee_corp_state,
                               employee_corp_zip,
                               home_division,
                               home_department,
                               pay_period_start,
                               pay_period_end,
                               check_pay_period_override,
                               bank_id,
                               bank_name,
                               bank_city,
                               bank_state,
                               bank_route,
                               bank_fraction,
                               bank_account,
                               payment_type,
                               check_date,
                               check_number,
                               check_amount,
                               check_amount_words,
                               direct_deposit_amount,
                               check_stub_notes,
                               print_check_date,
                               print_check_amount,
                               current_taxable,
                               current_nontaxable,
                               current_earnings,
                               current_deductions,
                               net_pay,
                               ytd_taxable,
                               ytd_nontaxable,
                               ytd_earnings,
                               ytd_deductions,
                               ytd_net_pay,
                               customer_name,
                               job_number,
                               batch_number,
                               job_type,
                               job_name,
                               job_client,
                               client_job_number,
                               marital_status_fed,
                               marital_status_state,
                               rec_studio,
                               work_state,
                               residence_state,
                               fed_allowance,
                               fed_additional_wh,
                               state_allowance,
                               state_additional_wh,
                               pay_frequency,
                               recording_city,
                               payment_memo_line,
                               office_memo_line,
                               production_company_memo,
                               div_dept_memo,
                               void_watermark_text,
                               earnings_total_units,
                               earnings_total_pen_units,
                               earnings_total_amount,
                               deduction_rows,
                               earnings_rows,
                               contributions_rows,
                               check_pages_total,
                               check_page,
                               split_payments_flag,
                               direct_deposit_memo_amount,
                               note_vacation_paid,
                               note_holiday_paid,
                               micr_line,
                               is_features,
                               is_corp,
                               employee_mail_address1,
                               employee_mail_address2,
                               employee_mail_city,
                               employee_mail_state,
                               employee_mail_zip,
                               is_paperless,
                               billing_client_name,
                               work_site_employer_address,
                               productioncompany,
                               controlling_employer_address,
							   worked_hours,
							   non_worked_hours,
							   proj_work_site_employer_address,
							   proj_productioncompany,
							   proj_customer_name)
                  SELECT idclient,
                         invoice_group_id,
                         finalized_date,
                         t.pay_sheet_id,
                         ps_payment_id,
                         payment_number,
                         void_status,
                         separate_expense_check_flag,
                         employer_name,
                         employer_fed_id,
                         employer_address1,
                         employer_address2,
                         employer_city,
                         employer_state,
                         employer_zip,
                         office_phone,
                         department,
                         is_pay_to_agent,
                         idagent,
                         agent_name,
                         agent_address1,
                         agent_address2,
                         agent_city,
                         agent_state,
                         agent_zip,
                         t.eor_employee_id,
                         employee_number,
                         employee_last_name,
                         employee_first_name,
                         employee_middle_initial,
                         employee_name,
                         employee_address1,
                         employee_address2,
                         employee_city,
                         employee_state,
                         employee_zip,
                         social_security,
                         employee_type,
                         employee_fed_id,
                         employee_corp_name,
                         employee_corp_address1,
                         employee_corp_address2,
                         employee_corp_city,
                         employee_corp_state,
                         employee_corp_zip,
                         home_division,
                         home_department,
                         pay_period_start,
                         pay_period_end,
                         check_pay_period_override,
                         bank_id,
                         bank_name,
                         bank_city,
                         bank_state,
                         bank_route,
                         bank_fraction,
                         bank_account,
                         payment_type,
                         check_date,
                         check_number,
                         check_amount,
                         check_amount_words,
                         direct_deposit_amount,
                         check_stub_notes,
                         print_check_date,
                         print_check_amount,
                         current_taxable,
                         current_nontaxable,
                         current_earnings,
                         current_deductions,
                         net_pay,
                         ytd_taxable,
                         ytd_nontaxable,
                         ytd_earnings,
                         ytd_deductions,
                         ytd_net_pay,
                         customer_name,
                         job_number,
                         batch_number,
                         job_type,
                         job_name,
                         job_client,
                         client_job_number,
                         marital_status_fed,
                         marital_status_state,
                         rec_studio,
                         work_state,
                         residence_state,
                         fed_allowance,
                         fed_additional_wh,
                         state_allowance,
                         state_additional_wh,
                         pay_frequency,
                         recording_city,
                         payment_memo_line,
                         office_memo_line,
                         production_company_memo,
                         div_dept_memo,
                         void_watermark_text,
                         earnings_total_units,
                         earnings_total_pen_units,
                         earnings_total_amount,
                         deduction_rows,
                         earnings_rows,
                         contributions_rows,
                         check_pages_total,
                         @V_Counter,
                         split_payments_flag,
                         direct_deposit_memo_amount,
                         note_vacation_paid,
                         note_holiday_paid,
                         micr_line,
                         is_features,
                         is_corp,
                         employee_mail_address1,
                         employee_mail_address2,
                         employee_mail_city,
                         employee_mail_state,
                         employee_mail_zip,
                         is_paperless,
                         billing_client_name,
                         work_site_employer_address,
                         productioncompany,
                         controlling_employer_address,
						 worked_hours,
						 non_worked_hours,
						 proj_work_site_employer_address,
						 proj_productioncompany,
						 proj_customer_name
                  FROM   #tworkingclone t
                  JOIN   #empiteration er ON er.eor_employee_id = t.eor_employee_id AND er.pay_sheet_id=t.pay_sheet_id
                  WHERE  check_pages_total >= @V_Counter
                         AND er.rownum = @fr
						 AND ISNULL(t.void_status,0)=0
                  ORDER  BY
                    t.payment_type
			   OFFSET 0 ROWS FETCH NEXT IIF(@V_Counter>@V_Max_Counter,@V_Max_Counter,100) ROWS ONLY;
              END;

            SET @fr = @fr + 1;
        END;

												  

													 

      -- Build MICR Line
      UPDATE #tworking
      SET    micr_line = CONCAT(RIGHT(REPLICATE(' ', 18)
                                      + LEFT(CONCAT( 'C', ISNULL( check_number, '' ), 'C' ), 18), 18), ' ', RIGHT(REPLICATE(' ', 11)
                                                                                                                  + LEFT(CONCAT( 'A', ISNULL( bank_route, '' ), 'A' ), 11), 11), RIGHT(
                                            REPLICATE(' ', 15)
                                            + LEFT(CONCAT( ISNULL( bank_account, '' ), 'C' ), 15), 15));

      IF OBJECT_ID('tempdb..#tworkingorig') IS NOT NULL
        DROP TABLE #tworkingorig

      SELECT pay_sheet_id,
             payment_type,
             void_status,
             split_payments_flag,
             check_page,
             void_watermark_text,
             print_check_date,
             print_check_amount,
             check_amount_words,
             micr_line
      INTO   #tworkingorig
      FROM   #tworking

      --  PRINT VOID/TEST CONDITIONS
      UPDATE #tworking
      SET    void_watermark_text = 'VOID',
             print_check_date = '******************',
             print_check_amount = '**************************',
             check_amount_words = '**********************************************************************',
             micr_line = ''
      WHERE  ISNULL(payment_type, '') <> 'C'
              OR ISNULL(void_status, 0) <> 0
              OR check_page <> 1
              OR check_amount = 0
              OR ISNULL(@P_Print_Check, 0) = 0;

      -- To assign the watermark for TESTING period
      UPDATE #tworking
      SET    void_watermark_text = CASE
                                     WHEN @V_Is_Prod <> 0 THEN
                                       'VOID'
                                     ELSE
                                       'VOID/TEST'
                                   END
      WHERE  ISNULL(@P_Print_Check, 0) = 0
             AND ISNULL(void_watermark_text, '') <> 'VOID';

      IF OBJECT_ID('tempdb..#validatevoidstatus') IS NOT NULL
        DROP TABLE #validatevoidstatus

      SELECT pay_sheet_id,
             check_page,
             ROW_NUMBER()
               OVER(
                 PARTITION BY pay_sheet_id
                 ORDER BY check_page) AS pagnumbypaymenttype
      INTO   #validatevoidstatus
      FROM   #tworking
      WHERE  payment_type = 'C'
             AND void_watermark_text LIKE 'VOID%'
             AND void_status = 0

      -- update tCurFedTaxable
      UPDATE #tworking
      SET    current_federal_taxable_wages = (CASE
                                                WHEN #tmp_Cur_Fed_Taxable.current_federal_taxable_wages IS NULL THEN
                                                  #tworking.current_taxable
                                                ELSE
                                                  #tmp_Cur_Fed_Taxable.current_federal_taxable_wages
                                              END)
      FROM   #tworking
             LEFT JOIN #tmp_cur_fed_taxable ON #tworking.pay_sheet_id = #tmp_Cur_Fed_Taxable.pay_sheet_id
                                               AND ISNULL(#tmp_Cur_Fed_Taxable.is_void_check, 0) = #tworking.void_status;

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
                   SET    dont_print = iif (void_status = 1, 1,IIF((earnings_rows <= @V_Earnings_Rows_Per_Page
                                   AND deduction_rows <= @V_Deduction_Rows_Per_Page), 1, NULL))
            WHERE  (void_status = 1
                    OR (payment_type = 'D'
                       AND payment_number != (SELECT TOP 1 MIN(tc.payment_number)
                                              FROM   #tworkingclone4 tc
                                              WHERE  pay_sheet_id = tc.pay_sheet_id
                                                     AND tc.void_status <> '1'
                                                     AND tc.payment_type = 'D'
                                              --AND tc.split_payments_flag!=1
                                              GROUP  BY
                                               tc.pay_sheet_id)));

		/********************************************this code is specific to bmp multiple dd and checks scenario******************************************************************************************/
                           IF OBJECT_ID('tempdb..#tmp_bmp_multi_dd_check_min_paynum') IS NOT NULL
                                  DROP TABLE #tmp_bmp_multi_dd_check_min_paynum;

                           IF OBJECT_ID('tempdb..#tmp_bmp_multi_dd') IS NOT NULL
                                  DROP TABLE #tmp_bmp_multi_dd;

                           SELECT   pay_sheet_id
                           INTO     #tmp_bmp_multi_dd
                           FROM     #tworking
                           WHERE    (@P_Is_Bmp = 1
                                         OR @P_Is_Features_Checks = 1)
                                         AND ISNULL(dont_print, 0) = 0
                                         AND ISNULL(split_payments_flag, 0) = 1
                           GROUP BY pay_sheet_id
                           HAVING   COUNT(*) > MAX(check_pages_total);


                           SELECT   ot.pay_sheet_id ,
                                         MIN(t.payment_number) AS payment_number
                           INTO     #tmp_bmp_multi_dd_check_min_paynum
                           FROM     #tworking t
                                         JOIN #tmp_bmp_multi_dd ot ON ot.pay_sheet_id = t.pay_sheet_id
                           WHERE    t.payment_type = 'D'
                           GROUP BY ot.pay_sheet_id;


                           UPDATE t
                           SET    t.dont_print = 1
                           FROM   #tworking t
                                     JOIN #tmp_bmp_multi_dd_check_min_paynum minpaynum ON minpaynum.pay_sheet_id = t.pay_sheet_id
                                                                                                                                  AND minpaynum.payment_number != t.payment_number
                           WHERE  ISNULL(dont_print, 0) = 0
                                     AND t.payment_type = 'D'
                                     AND EXISTS (   SELECT 1
                                                                FROM   #tworking di
                                                                WHERE  ISNULL(di.split_payments_flag, 0) = 1
                                                                           AND ISNULL(dont_print, 0) = 0
                                                                           AND di.payment_type = 'D'
                                                                           AND t.pay_sheet_id = di.pay_sheet_id
                                                         )
                                     --AND EXISTS (   SELECT 1
                                     --                           FROM   #tworking di
                                     --                           WHERE  ISNULL(di.split_payments_flag, 0) = 1
                                     --                                      AND ISNULL(dont_print, 0) = 0
                                     --                                      AND di.payment_type = 'C'
                                     --                                      AND t.pay_sheet_id = di.pay_sheet_id
                                     --                    );
/**************************************************************************************************************************************************************************************************/

        END;
      ELSE
        BEGIN
            UPDATE #tworking
            SET    dont_print = 1
            WHERE  (void_status = 1
                     OR (
                        -- We don't want to print Direct Deposit Checks if it is not the only check in the pay sheet
                        payment_type = 'D'
                        AND EXISTS (SELECT 1
                                    FROM   #tworkingclone4
                                    WHERE  #tworkingclone4.payment_type <> 'D'
                                           AND #tworkingclone4.pay_sheet_id = #tworking.pay_sheet_id
                                           AND #tworkingclone4.ps_payment_id <> #tworking.ps_payment_id
                                           AND #tworkingclone4.void_status <> '1'
                                           AND #tworkingclone4.split_payments_flag != 1)));
        END;

      /*  10/09/2014 - Ticket #3221 - Wrong CORP address printed on check stub */
      UPDATE #tworking
      SET    employee_address1 = employee_corp_address1,
             employee_address2 = employee_corp_address2,
             employee_city = employee_corp_city,
             employee_state = employee_corp_state,
             employee_zip = employee_corp_zip
      WHERE  is_corp = 1
             AND is_pay_to_agent = 0;

      IF @P_Show_Dd_Details = 0
        UPDATE #tworking
        SET    is_paperless = 1,
               void_watermark_text = 'PAPERLESS'
        FROM   #tworking
               INNER JOIN (SELECT     idtable
                           FROM       #tworking
                           INNER JOIN CapsPay.Ps_Payment payment ON payment.ps_payment_id = #tworking.ps_payment_id
                                                                    AND payment.is_deleted = 0
                           INNER JOIN CapsPay.Eo_Eor_Employee_Payment empPayment ON empPayment.eor_employee_id = #tworking.eor_employee_id
                                                                                    AND payment.bank_name = empPayment.bank_name
                                                                                    AND payment.bank_acct = empPayment.bank_acct
                                                                                    AND empPayment.is_deleted = 0
                           WHERE      ISNULL(dont_print, 0) = 0
                                      AND #tworking.payment_type = 'D'
                           GROUP      BY
                            idtable
                           HAVING
                            MIN(IIF(empPayment.is_paperless_check_stub = 1, 1, 0)) <> 0) t1 ON #tworking.idtable = t1.idtable;
      ELSE
        UPDATE #tworking
        SET    is_paperless = 1,
               void_watermark_text = 'PAPERLESS'
        FROM   #tworking
               INNER JOIN (SELECT     idtable
                           FROM       #tworking
                           INNER JOIN CapsPay.Ps_Payment payment ON payment.ps_payment_id = #tworking.ps_payment_id
                                                                    AND payment.is_deleted = 0
                           INNER JOIN CapsPay.Eo_Eor_Employee_Payment empPayment ON empPayment.eor_employee_id = #tworking.eor_employee_id
                                                                                    AND payment.bank_name = empPayment.bank_name
                                                                                    AND payment.bank_acct = empPayment.bank_acct
                                                                                    AND empPayment.is_deleted = 0
                           WHERE      ISNULL(dont_print, 0) = 0
                                      AND #tworking.payment_type = 'D'
                           GROUP      BY
                            idtable
                           HAVING
                            MIN(IIF(empPayment.is_paperless_check_stub = 1, 1, 0)) <> 0) t1 ON #tworking.idtable = t1.idtable;

      SELECT DISTINCT
             a.check_number,
             t.check_pages_total - rc AS pagediff
      INTO   #tmpagecheck
      FROM   (SELECT check_number,
                     COUNT(check_number) AS rc
              FROM   #tworking
			  where isnull(dont_print, 0) = 0
              GROUP  BY
               check_number) AS a
      JOIN   #tworking t ON t.check_number = a.check_number
      WHERE  t.split_payments_flag = 1 and isnull(dont_print, 0) = 0;

      SELECT *,
             ROW_NUMBER()
               OVER (
                 ORDER BY check_number ) AS rownum
      INTO   #tmpagecheck1
      FROM   #tmpagecheck;

														 


													  

      DECLARE @I INT;
      DECLARE @J INT = 1;
      DECLARE @Numchecks INT;

      SELECT @Numchecks = COUNT(DISTINCT check_number)
      FROM   #tmpagecheck1;

      WHILE (@J <= @Numchecks)
        BEGIN
            SET @I = (SELECT pagediff
                      FROM   #tmpagecheck1
                      WHERE  pagediff > 0
                             AND rownum = @J);

            WHILE (@I > 0)
              BEGIN
                  INSERT INTO #tworking
                              (idclient,
                               invoice_group_id,
                               finalized_date,
                               pay_sheet_id,
                               ps_payment_id,
                               pay_sheet_reprint_id,
                               payment_number,
                               void_status,
                               separate_expense_check_flag,
                               employer_name,
                               employer_fed_id,
                               employer_address1,
                               employer_address2,
                               employer_city,
                               employer_state,
                               employer_zip,
                               office_phone,
                               department,
                               is_pay_to_agent,
                               idagent,
                               agent_name,
                               agent_address1,
                               agent_address2,
                               agent_city,
                               agent_state,
                               agent_zip,
                               eor_employee_id,
                               employee_number,
                               employee_last_name,
                               employee_first_name,
                               employee_middle_initial,
                               employee_name,
                               employee_address1,
                               employee_address2,
                               employee_city,
                               employee_state,
                               employee_zip,
                               social_security,
                               employee_type,
                               employee_fed_id,
                               employee_corp_name,
                               employee_corp_address1,
                               employee_corp_address2,
                               employee_corp_city,
                               employee_corp_state,
                               employee_corp_zip,
                               home_division,
                               home_department,
                               pay_period_start,
                               pay_period_end,
                               check_pay_period_override,
                               bank_id,
                               bank_name,
                               bank_city,
                               bank_state,
                               bank_route,
                               bank_fraction,
                               bank_account,
                               payment_type,
                               check_date,
                               check_number,
                               check_amount,
                               check_amount_words,
                               direct_deposit_amount,
                               check_stub_notes,
                               print_check_date,
                               print_check_amount,
                               current_federal_taxable_wages,
                               current_taxable,
                               current_nontaxable,
                               current_earnings,
                               current_deductions,
                               net_pay,
                               ytd_taxable,
                               ytd_nontaxable,
                               ytd_earnings,
                               ytd_deductions,
                               ytd_net_pay,
                               customer_name,
                               job_number,
                               batch_number,
                               job_type,
                               job_name,
                               job_client,
                               client_job_number,
                               marital_status_fed,
                               marital_status_state,
                               rec_studio,
                               work_state,
                               residence_state,
                               fed_allowance,
                               fed_additional_wh,
                               state_allowance,
                               state_additional_wh,
                               pay_frequency,
                               recording_city,
                               payment_memo_line,
                               office_memo_line,
                               production_company_memo,
                               div_dept_memo,
                               void_watermark_text,
                               earnings_total_units,
                               earnings_total_pen_units,
                               earnings_total_amount,
                               deduction_rows,
                               earnings_rows,
                               contributions_rows,
                               check_pages_total,
                               check_page,
                               split_payments_flag,
                               direct_deposit_memo_amount,
                               direct_deposit_split,
                               note_vacation_paid,
                               note_holiday_paid,
                               micr_line,
                               is_features,
                               is_corp,
                               employee_mail_address1,
                               employee_mail_address2,
                               employee_mail_city,
                               employee_mail_state,
                               employee_mail_zip,
                               is_paperless,
                               billing_client_name,
                               work_site_employer_address,
                               productioncompany,
                               controlling_employer_address,
							   worked_hours,
							   non_worked_hours,
							   proj_work_site_employer_address,
							   proj_productioncompany,
							   proj_customer_name)
                  SELECT idclient,
                         invoice_group_id,
                         finalized_date,
                         pay_sheet_id,
                         ps_payment_id,
                         pay_sheet_reprint_id,
                         payment_number,
                         void_status,
                         separate_expense_check_flag,
                         employer_name,
                         employer_fed_id,
                         employer_address1,
                         employer_address2,
                         employer_city,
                         employer_state,
                         employer_zip,
                         office_phone,
                         department,
                         COALESCE(is_pay_to_agent, 0),
                         idagent,
                         agent_name,
                         agent_address1,
                         agent_address2,
                         agent_city,
                         agent_state,
                         agent_zip,
                         eor_employee_id,
                         employee_number,
                         employee_last_name,
                         employee_first_name,
                         employee_middle_initial,
                         employee_name,
                         employee_address1,
                         employee_address2,
                         employee_city,
                         employee_state,
                         employee_zip,
                         social_security,
                         employee_type,
                         employee_fed_id,
                         employee_corp_name,
                         employee_corp_address1,
                         employee_corp_address2,
                         employee_corp_city,
                         employee_corp_state,
                         employee_corp_zip,
                         home_division,
                         home_department,
                         pay_period_start,
                         pay_period_end,
                         check_pay_period_override,
                         bank_id,
                         bank_name,
                         bank_city,
                         bank_state,
                         bank_route,
                         bank_fraction,
                         bank_account,
                         payment_type,
                         check_date,
                         #tworking.check_number,
                         check_amount,
                         check_amount_words,
                         direct_deposit_amount,
                         check_stub_notes,
                         print_check_date,
                         print_check_amount,
                         current_federal_taxable_wages,
                         current_taxable,
                         current_nontaxable,
                         current_earnings,
                         current_deductions,
                         net_pay,
                         ytd_taxable,
                         ytd_nontaxable,
                         ytd_earnings,
                         ytd_deductions,
                         ytd_net_pay,
                         customer_name,
                         job_number,
                         batch_number,
                         job_type,
                         job_name,
                         job_client,
                         client_job_number,
                         marital_status_fed,
                         marital_status_state,
                         rec_studio,
                         work_state,
                         residence_state,
                         fed_allowance,
                         fed_additional_wh,
                         state_allowance,
                         state_additional_wh,
                         pay_frequency,
                         recording_city,
                         payment_memo_line,
                         office_memo_line,
                         production_company_memo,
                         div_dept_memo,
                         void_watermark_text,
                         earnings_total_units,
                         earnings_total_pen_units,
                         earnings_total_amount,
                         deduction_rows,
                         earnings_rows,
                         contributions_rows,
                         check_pages_total,
                         check_page + 1,
                         split_payments_flag,
                         direct_deposit_memo_amount,
                         direct_deposit_split,
                         note_vacation_paid,
                         note_holiday_paid,
                         micr_line,
                         is_features,
                         is_corp,
                         employee_mail_address1,
                         ISNULL(employee_mail_address2, ''),
                         employee_mail_city,
                         employee_mail_state,
                         employee_mail_zip,
                         ISNULL(is_paperless, 0),
                         billing_client_name,
                         work_site_employer_address,
                         productioncompany,
                         controlling_employer_address,
						 worked_hours,
						 non_worked_hours,
						 proj_work_site_employer_address,
						 proj_productioncompany,
						 proj_customer_name
                  FROM   #tworking
                  JOIN   #tmpagecheck1 t ON t.check_number = #tworking.check_number
                                            AND t.rownum = @J
                  WHERE  check_page = (SELECT MAX(check_page)
                                       FROM   #tworking i
                                       WHERE  i.check_number = #tworking.check_number)

				  ORDER  BY #tworking.payment_type OFFSET 0 ROWS FETCH NEXT 1 ROW ONLY ;
                  SET @I = @I - 1;
              END;

            SET @J = @J + 1;
        END;

												 

      UPDATE T
      SET    check_page = a.row_num
      FROM   #tworking t
             JOIN (SELECT idtable,
                          ROW_NUMBER()
                            OVER (
                              PARTITION BY pay_sheet_id, eor_employee_id
                              ORDER BY IIF( @P_Is_Bmp = 1 OR @P_Is_Features_Checks = 1, IIF( payment_type = 'D', 1, 2), CONVERT( VARCHAR, payment_number )),idtable ) row_num
                   FROM   #tworking
                   WHERE  ISNULL(dont_print, 0) = 0) a ON a.idtable = t.idtable;

      UPDATE Tmp
      SET    check_pages_total = maxpage.check_page
      FROM   #tworking tmp
             JOIN (SELECT t.pay_sheet_id,
                          MAX(t.check_page) AS check_page
                   FROM   #tworking t
                   WHERE  ISNULL(t.dont_print, 0) = 0
                   GROUP  BY
                    t.pay_sheet_id) AS maxpage ON maxpage.pay_sheet_id = tmp.pay_sheet_id
      WHERE  Tmp.check_pages_total < maxpage.check_page;

      UPDATE T
      SET    t.check_pages_total = a.cp
      FROM   #tworking t
             JOIN (SELECT pay_sheet_id,
                          MAX(check_page) AS cp,
                          MAX(check_pages_total) AS cpt
                   FROM   #tworking
                   WHERE  ISNULL(dont_print, 0) = 0
                   GROUP  BY
                    pay_sheet_id) AS a ON a.pay_sheet_id = t.pay_sheet_id
      WHERE  a.cp < a.cpt
             AND (@P_Is_Bmp = 1
                   OR @P_Is_Features_Checks = 1);

	  UPDATE T
      SET    void_watermark_text = ot.void_watermark_text,
             print_check_date = ot.print_check_date,
             print_check_amount = ot.print_check_amount,
             check_amount_words = ot.check_amount_words,
             micr_line = ot.micr_line
      FROM   #tworking t
             JOIN #tworkingorig ot ON ot.pay_sheet_id = t.pay_sheet_id
                                      AND ot.payment_type = t.payment_type
                                      AND ot.check_page = t.check_page
                                      AND ot.void_status = t.void_status
             JOIN #validatevoidstatus vs ON vs.pay_sheet_id = t.pay_sheet_id
                                            AND vs.check_page = t.check_page
      WHERE  ISNULL(vs.pagnumbypaymenttype, 0) = 1
             AND ISNULL(T.check_page, 0) <> 1
             AND T.split_payments_flag = 1
             AND ISNULL(@P_Print_Check, 0) = 1

      UPDATE #tworking
      SET    is_lastpage = 1
      FROM   #tworking
             JOIN (SELECT MAX(check_page) AS check_page,
                          pay_sheet_id,
                          MAX(ps_payment_id) AS ps_payment_id
                   FROM   #tworking
                   WHERE  ISNULL(#tworking.dont_print, 0) = 0
                   GROUP  BY
                    pay_sheet_id) s ON s.pay_sheet_id = #tworking.pay_sheet_id
                                       AND s.check_page = #tworking.check_page
                                       AND s.ps_payment_id = #tworking.ps_payment_id;
		UPDATE Wt
		SET    wt.is_lastpage = 1
		FROM   #tworking wt
			   JOIN (SELECT ot.pay_sheet_id,
							MAX(ot.check_page) AS check_page
					 FROM   #tworking ot
					 JOIN   (SELECT pay_sheet_id
							 FROM   #tworking t
							 GROUP  BY
							  pay_sheet_id
							 HAVING
							  SUM(iif(is_lastpage = 1, 1, 0)) = 0) AS a ON ot.pay_sheet_id = a.pay_sheet_id
					 GROUP  BY
					  ot.pay_sheet_id) AS b ON wt.pay_sheet_id = b.pay_sheet_id
											   AND wt.check_page = b.check_page 

		UPDATE #tworking
		SET    is_reissue_prior_year_check = 1
		FROM   #tworking tw
			   JOIN CapsPay.Tc_Timecard_Header tch ON tch.pay_sheet_id = tw.pay_sheet_id
													  AND tch.is_deleted = 0
			   JOIN CapsPay.Tc_Timecard_Header_Adjustment tcha ON tcha.timecard_header_id = tch.timecard_header_id
																  AND tcha.is_deleted = 0
		WHERE  tcha.adjustment_type = 'REISSUE_CHECK_PRIOR'; 


		Create table #results
          ( result_id BIGINT IDENTITY(1,1) NOT NULL,
		    record_type varchar(15) NULL,
		   invoice_group_id              BIGINT,
		   pay_sheet_id                  BIGINT,
		   eor_employee_id               BIGINT,
		   main_finalized_date                DATETIME,
           main_ps_payment_id                 BIGINT,
           main_void_status                   INT,
           main_separate_expense_check_flag   INT,
           main_employer_name                 VARCHAR(50),
           main_employer_fed_id               VARCHAR(10),
           main_employer_address1             VARCHAR(45),
           main_employer_address2             VARCHAR(45),
           main_employer_city                 VARCHAR(45),
           main_employer_state                VARCHAR(15),
           main_employer_zip                  VARCHAR(10),
           main_office_phone                  VARCHAR(20),
           main_department                    VARCHAR(50),
           main_is_pay_to_agent               SMALLINT,
           main_idagent                       BIGINT,
           main_agent_name                    VARCHAR(40),
           main_agent_address1                VARCHAR(40),
           main_agent_address2                VARCHAR(40),
           main_agent_city                    VARCHAR(20),
           main_agent_state                   VARCHAR(15),
           main_agent_zip                     VARCHAR(10),
           main_employee_number               VARCHAR(50),
           main_employee_name                 VARCHAR(500),
           main_employee_address1             VARCHAR(50),
           main_employee_address2             VARCHAR(50),
           main_employee_city                 VARCHAR(50),
           main_employee_state                VARCHAR(10),
           main_employee_zip                  VARCHAR(50),
           main_social_security               VARCHAR(50),
           main_employee_type                 VARCHAR(5),
           main_employee_fed_id               VARCHAR(11),
           main_employee_corp_name            VARCHAR(45),
           main_employee_corp_address1        VARCHAR(100),
           main_employee_corp_address2        VARCHAR(100),
           main_employee_corp_city            VARCHAR(50),
           main_employee_corp_state           VARCHAR(15),
           main_employee_corp_zip             VARCHAR(10),
           main_home_division                 VARCHAR(10),
           main_home_department               VARCHAR(10),
           main_pay_period_start              DATE,
           main_pay_period_end                DATE,
           main_check_pay_period_override     VARCHAR(25),
           main_bank_id                       BIGINT,
           main_bank_name                     VARCHAR(35),
           main_bank_city                     VARCHAR(20),
           main_bank_state                    VARCHAR(15),
           main_bank_route                    VARCHAR(9),
           main_bank_fraction                 VARCHAR(50),
           main_bank_account                  VARCHAR(20),
           main_payment_type                  VARCHAR(1),
           main_check_date                    DATE,
           main_check_number                  VARCHAR(50),
           main_check_amount                  DECIMAL(18, 2),
           main_check_amount_words            VARCHAR(1000),
           --main_dd_bank_name                  VARCHAR(45),
           main_direct_deposit_amount         DECIMAL(18, 2),
           main_check_stub_notes              VARCHAR(1000),
           main_print_check_date              VARCHAR(50),
           main_print_check_amount            VARCHAR(100),
           main_current_federal_taxable_wages DECIMAL(18, 2),
           main_current_taxable               DECIMAL(18, 2),
           main_current_nontaxable            DECIMAL(18, 2),
           main_current_earnings              DECIMAL(18, 2),
           main_current_deductions            DECIMAL(18, 2),
           main_net_pay                       DECIMAL(18, 2),
           main_ytd_taxable                   DECIMAL(18, 2),
           main_ytd_nontaxable                DECIMAL(18, 2),
           main_ytd_earnings                  DECIMAL(18, 2),
           main_ytd_deductions                DECIMAL(18, 2),
           main_ytd_net_pay                   DECIMAL(18, 2),
           main_customer_name                 VARCHAR(100),
           main_job_number                    VARCHAR(50),
           main_batch_number                  BIGINT,
           main_job_type                      VARCHAR(50),
           main_job_name                      VARCHAR(50),
           main_job_client                    VARCHAR(150),
           main_client_job_number             VARCHAR(50),
           main_marital_status_fed            VARCHAR(50),
           main_marital_status_state          VARCHAR(50),
           main_rec_studio                    VARCHAR(50),
           main_work_state                    VARCHAR(500),
           main_residence_state               VARCHAR(50),
           main_fed_allowance                 VARCHAR(20),
           main_fed_additional_wh             DECIMAL(16, 2),
           main_state_allowance               VARCHAR(20),
           main_state_additional_wh           DECIMAL(9, 2),
           main_pay_frequency                 VARCHAR(50),
           main_recording_city                VARCHAR(50),
           main_payment_memo_line             VARCHAR(255),
           main_office_memo_line              VARCHAR(255),
           main_production_company_memo       VARCHAR(255),
           main_div_dept_memo                 VARCHAR(50),
           main_void_watermark_text           VARCHAR(100),
           main_earnings_total_units          DECIMAL(18, 2),
           main_earnings_total_pen_units      DECIMAL(18, 2),
           main_earnings_total_amount         DECIMAL(18, 2),
           main_deduction_rows                SMALLINT,
           main_earnings_rows                 SMALLINT,
           main_contributions_rows            SMALLINT,
           main_check_pages_total             SMALLINT,
           main_check_page                    SMALLINT,
           main_split_payments_flag           SMALLINT,
           main_direct_deposit_memo_amount    DECIMAL(18, 2),
           --main_direct_deposit_split          VARCHAR(225),
           main_note_vacation_paid            VARCHAR(10) DEFAULT 'None',
           main_note_holiday_paid             VARCHAR(10) DEFAULT 'None',
           main_micr_line                     VARCHAR(255),
           main_is_features                   SMALLINT,
           main_is_corp                       SMALLINT,
           main_employee_mail_address1        VARCHAR(100),
           main_employee_mail_address2        VARCHAR(100),
           main_employee_mail_city            VARCHAR(50),
           main_employee_mail_state           VARCHAR(15),
           main_employee_mail_zip             VARCHAR(10),
           main_is_paperless                  SMALLINT,
           main_billing_client_name           VARCHAR(100),
           main_work_site_employer_address    VARCHAR(255),
           main_productioncompany             VARCHAR(150),
           main_controlling_employer_address  VARCHAR(255),
		   main_is_reissue_prior_year_check   BIT,
           main_is_lastpage                   BIT,
		   main_worked_hours      DECIMAL(9,2),
		   main_non_worked_hours  DECIMAL(9,2),
		   main_proj_work_site_employer_address    VARCHAR(255),
           main_proj_productioncompany             VARCHAR(150),
           main_proj_customer_name                 VARCHAR(100),
		   ear_work_start_date      DATE,
           ear_work_end_date        DATE,
           ear_union_number         VARCHAR(50),
           ear_work_state           VARCHAR(20),
           ear_sort_order           SMALLINT,
           ear_earnings_description VARCHAR(128),
           ear_tk1_name             VARCHAR(50),
           ear_tk1_val              VARCHAR(250),
           ear_units                DECIMAL(18, 2),
           ear_pen_units            DECIMAL(18, 2),
           ear_rate                 DECIMAL(20, 6),
           ear_is_hide_rate         SMALLINT,
           ear_earnings_amount      DECIMAL(20, 6),
           ear_is_accrual           TINYINT DEFAULT '0',
           ear_pay_date             DATE,
           ear_work_state1          VARCHAR(50),
           ear_city1                VARCHAR(100),
           ear_hours1               DECIMAL(8, 2),
		   ear_accrued_hours1       DECIMAL(8,2),
           ear_work_state2          VARCHAR(50),
           ear_city2                VARCHAR(100),
           ear_hours2               DECIMAL(8, 2),
		   ear_accrued_hours2       DECIMAL(8,2),
           ear_work_state3          VARCHAR(50),
           ear_city3                VARCHAR(100),
           ear_hours3               DECIMAL(8, 2),
		   ear_accrued_hours3       DECIMAL(8,2),
		   ear_isShowLastPPBalance1 BIT DEFAULT ((0)),
		   ear_isShowLastPPBalance2 BIT DEFAULT ((0)),
		   ear_isShowLastPPBalance3 BIT DEFAULT ((0)),
		   ear_Pay_Year INT NULL,
           ear_Is_Covid_Sick_Time BIT NOT NULL DEFAULT((0)),
		   ded_sort_order               DECIMAL(5, 2),
           ded_pay_sheet_id             BIGINT,
           ded_deduction_description    VARCHAR(100),
           ded_current_deduction_amount DECIMAL(18, 2),
           ded_ytd_deduction_amount     DECIMAL(18, 2),
           ded_is_ytd                   SMALLINT)


		  insert into #results
		    (record_type,
		    [invoice_group_id]
           ,[pay_sheet_id]
           ,[eor_employee_id]
           ,[main_finalized_date]
           ,[main_ps_payment_id]
           ,[main_void_status]
           ,[main_separate_expense_check_flag]
           ,[main_employer_name]
           ,[main_employer_fed_id]
           ,[main_employer_address1]
           ,[main_employer_address2]
           ,[main_employer_city]
           ,[main_employer_state]
           ,[main_employer_zip]
           ,[main_office_phone]
           ,[main_department]
           ,[main_is_pay_to_agent]
           ,[main_idagent]	
           ,[main_agent_name]
           ,[main_agent_address1]
           ,[main_agent_address2]
           ,[main_agent_city]
           ,[main_agent_state]
           ,[main_agent_zip]
           ,[main_employee_number]
           ,[main_employee_name]
           ,[main_employee_address1]
           ,[main_employee_address2]
           ,[main_employee_city]
           ,[main_employee_state]
           ,[main_employee_zip]
		   ,main_social_security
           ,main_employee_type
           ,main_employee_fed_id
           ,main_employee_corp_name
           ,main_employee_corp_address1
           ,main_employee_corp_address2
           ,main_employee_corp_city
          , main_employee_corp_state
          , main_employee_corp_zip
           ,[main_home_division]
           ,[main_home_department]
           ,[main_pay_period_start]
           ,[main_pay_period_end]
           ,[main_check_pay_period_override]
           ,[main_bank_id]
           ,[main_bank_name]
           ,[main_bank_city]
           ,[main_bank_state]
           ,[main_bank_route]
           ,[main_bank_fraction]
           ,[main_bank_account]
           ,[main_payment_type]
           ,[main_check_date]
           ,[main_check_number]
           ,[main_check_amount]
		   ,main_check_amount_words
           ,[main_direct_deposit_amount]
           ,[main_check_stub_notes]
           ,[main_print_check_date]
           ,[main_print_check_amount]
           ,[main_current_federal_taxable_wages]
           ,[main_current_taxable]
           ,[main_current_nontaxable]
           ,[main_current_earnings]
           ,[main_current_deductions]
           ,[main_net_pay]
           ,[main_ytd_taxable]
           ,[main_ytd_nontaxable]
           ,[main_ytd_earnings]
           ,[main_ytd_deductions]
           ,[main_ytd_net_pay]
           ,[main_customer_name]
           ,[main_job_number]
           ,[main_batch_number]
           ,[main_job_type]
           ,[main_job_name]
           ,[main_job_client]
           ,[main_client_job_number]
           ,[main_marital_status_fed]
           ,[main_marital_status_state]
           ,[main_rec_studio]
           ,[main_work_state]
           ,[main_residence_state]
           ,[main_fed_allowance]
           ,[main_fed_additional_wh]
           ,[main_state_allowance]
           ,[main_state_additional_wh]
           ,[main_pay_frequency]
           ,[main_recording_city]
           ,[main_payment_memo_line]
           ,[main_office_memo_line]
           ,[main_production_company_memo]
           ,[main_div_dept_memo]
           ,[main_void_watermark_text]
           ,[main_earnings_total_units]
           ,[main_earnings_total_pen_units]
           ,[main_earnings_total_amount]
           ,[main_deduction_rows]
           ,[main_earnings_rows]
           ,[main_contributions_rows]
           ,[main_check_pages_total]
           ,[main_check_page]
           ,[main_split_payments_flag]
           ,[main_direct_deposit_memo_amount]
           --,[main_direct_deposit_split]
           ,[main_note_vacation_paid]
           ,[main_note_holiday_paid]
           ,[main_micr_line]
           ,[main_is_features]
           ,[main_is_corp]
           ,[main_employee_mail_address1]
           ,[main_employee_mail_address2]
           ,[main_employee_mail_city]
           ,[main_employee_mail_state]
           ,[main_employee_mail_zip]
           ,[main_is_paperless]
           ,[main_billing_client_name]
           ,[main_work_site_employer_address]
           ,[main_productioncompany]
           ,[main_controlling_employer_address]
           ,[main_is_reissue_prior_year_check]
           ,[main_is_lastpage]
           ,[main_worked_hours]
           ,[main_non_worked_hours]
           ,[main_proj_work_site_employer_address]
           ,[main_proj_productioncompany]
		   ,[main_proj_customer_name])
		SELECT 'Main' As Record_type,
			 invoice_group_id AS idinvoice_group,
		     pay_sheet_id AS idpay_sheet,
			 eor_employee_id AS idEor_employee,
             finalized_date,
             ps_payment_id AS idps_payment,
             void_status,
             separate_expense_check_flag,
             employer_name,
             employer_fed_id,
             employer_address1,
             employer_address2,
             employer_city,
             employer_state,
             employer_zip,
             office_phone,
             department,
             COALESCE(is_pay_to_agent, 0) AS is_pay_to_agent,
             idagent,
             agent_name,
             agent_address1,
             agent_address2,
             agent_city,
             agent_state,
             agent_zip,
             employee_number,
             employee_name,
            (CASE
                WHEN employee_address2 LIKE 'C/O%' THEN
                  employee_address2
                ELSE
                  employee_address1
              END) AS employee_address1,
             (CASE
                WHEN employee_address2 LIKE 'C/O%' THEN
                  employee_address1
                ELSE
                  ISNULL(employee_address2, '')
              END) AS employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             social_security,
             employee_type,
             IIF(ISNULL(employee_fed_id,'')!='',CONCAT('xx-xxx',RIGHT(employee_fed_id,4)),employer_fed_id) AS employee_fedid,
             employee_corp_name,
             employee_corp_address1,
             employee_corp_address2,
             employee_corp_city,
             employee_corp_state,
             employee_corp_zip,
             home_division,
             home_department,
             pay_period_start,
             pay_period_end,
             check_pay_period_override,
             bank_id AS idbank,
             bank_name,
             bank_city,
             bank_state,
             bank_route,
             bank_fraction,
             bank_account,
             payment_type,
             check_date,
             check_number,
             check_amount,
             check_amount_words,
             direct_deposit_amount,
             REPLACE(REPLACE(IIF(RIGHT(check_stub_notes, 4) = '<br>', SUBSTRING(check_stub_notes, 1, LEN(check_stub_notes) - 4), check_stub_notes), '&lt;', '<'), '&gt;', '>') AS check_stub_notes,
             print_check_date,
             print_check_amount,
             current_federal_taxable_wages,
             current_taxable,
             current_nontaxable,
             current_earnings,
             current_deductions,
             net_pay,
             ytd_taxable,
             ytd_nontaxable,
             ytd_earnings,
             ytd_deductions,
             ytd_net_pay,
             customer_name,
             job_number,
             batch_number,
             job_type,
             job_name,
             job_client,
             client_job_number,
             marital_status_fed,
             marital_status_state,
             rec_studio,
             work_state,
             residence_state,
             fed_allowance,
             fed_additional_wh,
             state_allowance,
             state_additional_wh,
             pay_frequency,
             recording_city,
             payment_memo_line,
             office_memo_line,
             production_company_memo,
             div_dept_memo,
             void_watermark_text,
             earnings_total_units,
             earnings_total_pen_units,
             earnings_total_amount,
             deduction_rows,
             earnings_rows,
             contributions_rows,
             check_pages_total,
             check_page,
             split_payments_flag,
             direct_deposit_memo_amount,
             note_vacation_paid,
             note_holiday_paid,
             micr_line,
             is_features,
             --is_hide_rate,
             is_corp,
             employee_mail_address1,
             ISNULL(employee_mail_address2, '') AS employee_mail_address2,
             employee_mail_city,
             employee_mail_state,
             employee_mail_zip,
             ISNULL(is_paperless, 0) AS is_paperless,
             billing_client_name,
             work_site_employer_address,
             productioncompany,
             controlling_employer_address,
			 ISNULL(is_reissue_prior_year_check, 0) AS is_reissue_prior_year_check,
             is_lastpage,
			 worked_hours,
			 non_worked_hours,
			 proj_work_site_employer_address,
			 proj_productioncompany,
			 proj_customer_name
      FROM   #tworking
      WHERE  ISNULL(dont_print, 0) = 0
	  AND CASE WHEN ISNULL(@P_Print_Check,0)=1 AND ISNULL(is_paperless, 0)=1 THEN 0 ELSE 1 END=1
      ORDER  BY
        CASE
          WHEN @P_Order_By = 'Check' THEN
            check_number
          WHEN @P_Order_By = 'LastFirst' THEN
            CONCAT(employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'BatchLastFirst' THEN
            CONCAT(batch_number, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'ProjectLastFirst' THEN
            CONCAT(job_name, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'ClientLastFirst' THEN
            CONCAT(customer_name, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'DDCheckLast' THEN
            CONCAT(CASE
                     WHEN payment_type = 'D' THEN
                       'a'
                     ELSE
                       'b'
                   END, employee_last_name, employee_first_name)
          ELSE
            check_number
        END,
        check_number,
        employee_last_name,
        employee_first_name,
        employee_middle_initial,
        pay_sheet_id,
        check_page;
		

		Insert into #results
		(  record_type,
		   invoice_group_id,
		   pay_sheet_id,
		   eor_employee_id
		   ,[ear_work_start_date]
           ,[ear_work_end_date]
           ,[ear_union_number]
           ,[ear_work_state]
           ,[ear_sort_order]
           ,[ear_earnings_description]
           ,[ear_tk1_name]
           ,[ear_tk1_val]
           ,[ear_units]
           ,[ear_pen_units]
           ,[ear_rate]
           ,[ear_is_hide_rate]
           ,[ear_earnings_amount]
           ,[ear_is_accrual]
           ,[ear_pay_date]
           ,[ear_work_state1]
           ,[ear_city1]
           ,[ear_hours1]
           ,[ear_accrued_hours1]
           ,[ear_work_state2]
           ,[ear_city2]
           ,[ear_hours2]
           ,[ear_accrued_hours2]
           ,[ear_work_state3]
           ,[ear_city3]
           ,[ear_hours3]
           ,[ear_accrued_hours3]
           ,[ear_isShowLastPPBalance1]
           ,[ear_isShowLastPPBalance2]
           ,[ear_isShowLastPPBalance3]
           ,[ear_Pay_Year]
           ,[ear_Is_Covid_Sick_Time])
		   select
		'earning-bmp' As record_type,
		NULL As invoice_group_id,
		NULL As pay_sheet_id,
        NULL As eor_employee_id,
        work_start_date,
        work_end_date,
        union_number,
        work_state,
        sort_order,
        earnings_description,
        tk1_name,
        tk1_val,
        units,
        pen_units,
        rate,
        is_hide_rate,
        earnings_amount,
        is_accrual,
        pay_date,
        work_state1,
        city1,
        hours1,
		accrued_hours1,
        work_state2,
        city2,
        hours2,
		accrued_hours2,
        work_state3,
        city3,
        hours3,
		accrued_hours3,
		isShowLastPPBalance1,
		isShowLastPPBalance2,
		isShowLastPPBalance3,
		Pay_Year,
		Is_Covid_Sick_Time
FROM #bmpfeaturesearnings;

	insert into #results
	(record_type,
	invoice_group_id,
	pay_sheet_id,
	eor_employee_id,
	ded_sort_order,
	ded_pay_sheet_id,
	ded_deduction_description,
	ded_current_deduction_amount,
	ded_ytd_deduction_amount,
	ded_is_ytd)
	select 
	'deduction' As record_type,
	NULL As invoice_group_id,
	NULL As pay_sheet_id,
	NULL As eor_employee_id,
	sort_order,
	pay_sheet_id,
	deduction_description,
	current_deduction_amount,
	ytd_deduction_amount,
	is_ytd
	from #tresultdedrows														 

IF OBJECT_ID('tempdb..#tworking_pp') IS NOT NULL
BEGIN

INSERT INTO #tworking_pp
      -- Return final recordset
      SELECT invoice_group_id AS idinvoice_group,
             finalized_date,
             pay_sheet_id AS idpay_sheet,
             ps_payment_id AS idps_payment,
             void_status,
             separate_expense_check_flag,
             employer_name,
             employer_fed_id,
             employer_address1,
             employer_address2,
             employer_city,
             employer_state,
             employer_zip,
             office_phone,
             department,
             COALESCE(is_pay_to_agent, 0) AS is_pay_to_agent,
             idagent,
             agent_name,
             agent_address1,
             agent_address2,
             agent_city,
             agent_state,
             agent_zip,
             eor_employee_id AS idEor_employee,
             employee_number,
             employee_name,
             -- Ticket -- 2138 - In the check report, we need a case statement so that if address line 2 starts with 'c/o', we show it above address line 1. 
             -- 	employee_address1,
             -- 	employee_address2,
             (CASE
                WHEN employee_address2 LIKE 'C/O%' THEN
                  employee_address2
                ELSE
                  employee_address1
              END) AS employee_address1,
             (CASE
                WHEN employee_address2 LIKE 'C/O%' THEN
                  employee_address1
                ELSE
                  ISNULL(employee_address2, '')
              END) AS employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             social_security,
             employee_type,
             IIF(ISNULL(employee_fed_id,'')!='',CONCAT('xx-xxx',RIGHT(employee_fed_id,4)),employer_fed_id) AS employee_fedid,
             employee_corp_name,
             employee_corp_address1,
             employee_corp_address2,
             employee_corp_city,
             employee_corp_state,
             employee_corp_zip,
             home_division,
             home_department,
             pay_period_start,
             pay_period_end,
             check_pay_period_override,
             bank_id AS idbank,
             bank_name,
             bank_city,
             bank_state,
             bank_route,
             bank_fraction,
             bank_account,
             payment_type,
             check_date,
             check_number,
             check_amount,
             check_amount_words,
             direct_deposit_amount,
             REPLACE(REPLACE(IIF(RIGHT(check_stub_notes, 4) = '<br>', SUBSTRING(check_stub_notes, 1, LEN(check_stub_notes) - 4), check_stub_notes), '&lt;', '<'), '&gt;', '>') AS check_stub_notes,
             print_check_date,
             print_check_amount,
             current_federal_taxable_wages,
             current_taxable,
             current_nontaxable,
             current_earnings,
             current_deductions,
             net_pay,
             ytd_taxable,
             ytd_nontaxable,
             ytd_earnings,
             ytd_deductions,
             ytd_net_pay,
             customer_name,
             job_number,
             batch_number,
             job_type,
             job_name,
             job_client,
             client_job_number,
             marital_status_fed,
             marital_status_state,
             rec_studio,
             work_state,
             residence_state,
             fed_allowance,
             fed_additional_wh,
             state_allowance,
             state_additional_wh,
             pay_frequency,
             recording_city,
             payment_memo_line,
             office_memo_line,
             production_company_memo,
             div_dept_memo,
             void_watermark_text,
             earnings_total_units,
             earnings_total_pen_units,
             earnings_total_amount,
             deduction_rows,
             earnings_rows,
             contributions_rows,
             check_pages_total,
             check_page,
             split_payments_flag,
             direct_deposit_memo_amount,
             note_vacation_paid,
             note_holiday_paid,
             micr_line,
             is_features,
             --is_hide_rate,
             is_corp,
             employee_mail_address1,
             ISNULL(employee_mail_address2, '') AS employee_mail_address2,
             employee_mail_city,
             employee_mail_state,
             employee_mail_zip,
             ISNULL(is_paperless, 0) AS is_paperless,
             billing_client_name,
             work_site_employer_address,
             productioncompany,
             controlling_employer_address,
			 ISNULL(is_reissue_prior_year_check, 0) AS is_reissue_prior_year_check,
             is_lastpage,
			 worked_hours,
			 non_worked_hours
      FROM   #tworking
      WHERE  ISNULL(dont_print, 0) = 0
	  AND CASE WHEN ISNULL(@P_Print_Check,0)=1 AND ISNULL(is_paperless, 0)=1 THEN 0 ELSE 1 END=1
      ORDER  BY
        CASE
          WHEN @P_Order_By = 'Check' THEN
            check_number
          WHEN @P_Order_By = 'LastFirst' THEN
            CONCAT(employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'BatchLastFirst' THEN
            CONCAT(batch_number, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'ProjectLastFirst' THEN
            CONCAT(job_name, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'ClientLastFirst' THEN
            CONCAT(customer_name, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'DDCheckLast' THEN
            CONCAT(CASE
                     WHEN payment_type = 'D' THEN
                       'a'
                     ELSE
                       'b'
                   END, employee_last_name, employee_first_name)
          ELSE
            check_number
        END,
        check_number,
        employee_last_name,
        employee_first_name,
        employee_middle_initial,
        pay_sheet_id,
        check_page;
END
Else
BEGIN

      -- Return final recordset
      SELECT invoice_group_id AS idinvoice_group,
             finalized_date,
             pay_sheet_id AS idpay_sheet,
             ps_payment_id AS idps_payment,
             void_status,
             separate_expense_check_flag,
             employer_name,
             employer_fed_id,
             employer_address1,
             employer_address2,
             employer_city,
             employer_state,
             employer_zip,
             office_phone,
             department,
             COALESCE(is_pay_to_agent, 0) AS is_pay_to_agent,
             idagent,
             agent_name,
             agent_address1,
             agent_address2,
             agent_city,
             agent_state,
             agent_zip,
             eor_employee_id AS idEor_employee,
             employee_number,
             employee_name,
             -- Ticket -- 2138 - In the check report, we need a case statement so that if address line 2 starts with 'c/o', we show it above address line 1. 
             -- 	employee_address1,
             -- 	employee_address2,
             (CASE
                WHEN employee_address2 LIKE 'C/O%' THEN
                  employee_address2
                ELSE
                  employee_address1
              END) AS employee_address1,
             (CASE
                WHEN employee_address2 LIKE 'C/O%' THEN
                  employee_address1
                ELSE
                  ISNULL(employee_address2, '')
              END) AS employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             social_security,
             employee_type,
             IIF(ISNULL(employee_fed_id,'')!='',CONCAT('xx-xxx',RIGHT(employee_fed_id,4)),employer_fed_id) AS employee_fedid,
             employee_corp_name,
             employee_corp_address1,
             employee_corp_address2,
             employee_corp_city,
             employee_corp_state,
             employee_corp_zip,
             home_division,
             home_department,
             pay_period_start,
             pay_period_end,
             check_pay_period_override,
             bank_id AS idbank,
             bank_name,
             bank_city,
             bank_state,
             bank_route,
             bank_fraction,
             bank_account,
             payment_type,
             check_date,
             check_number,
             check_amount,
             check_amount_words,
             direct_deposit_amount,
             REPLACE(REPLACE(IIF(RIGHT(check_stub_notes, 4) = '<br>', SUBSTRING(check_stub_notes, 1, LEN(check_stub_notes) - 4), check_stub_notes), '&lt;', '<'), '&gt;', '>') AS check_stub_notes,
             print_check_date,
             print_check_amount,
             current_federal_taxable_wages,
             current_taxable,
             current_nontaxable,
             current_earnings,
             current_deductions,
             net_pay,
             ytd_taxable,
             ytd_nontaxable,
             ytd_earnings,
             ytd_deductions,
             ytd_net_pay,
             customer_name,
             job_number,
             batch_number,
             job_type,
             job_name,
             job_client,
             client_job_number,
             marital_status_fed,
             marital_status_state,
             rec_studio,
             work_state,
             residence_state,
             fed_allowance,
             fed_additional_wh,
             state_allowance,
             state_additional_wh,
             pay_frequency,
             recording_city,
             payment_memo_line,
             office_memo_line,
             production_company_memo,
             div_dept_memo,
             void_watermark_text,
             earnings_total_units,
             earnings_total_pen_units,
             earnings_total_amount,
             deduction_rows,
             earnings_rows,
             contributions_rows,
             check_pages_total,
             check_page,
             split_payments_flag,
             direct_deposit_memo_amount,
             note_vacation_paid,
             note_holiday_paid,
             micr_line,
             is_features,
             --is_hide_rate,
             is_corp,
             employee_mail_address1,
             ISNULL(employee_mail_address2, '') AS employee_mail_address2,
             employee_mail_city,
             employee_mail_state,
             employee_mail_zip,
             ISNULL(is_paperless, 0) AS is_paperless,
             billing_client_name,
             work_site_employer_address,
             productioncompany,
             controlling_employer_address,
			 ISNULL(is_reissue_prior_year_check, 0) AS is_reissue_prior_year_check,
             is_lastpage,
			 worked_hours,
			 non_worked_hours,
			 proj_work_site_employer_address,
			 proj_productioncompany,
			 proj_customer_name
      FROM   #tworking
      WHERE  ISNULL(dont_print, 0) = 0
	  AND CASE WHEN ISNULL(@P_Print_Check,0)=1 AND ISNULL(is_paperless, 0)=1 THEN 0 ELSE 1 END=1
      ORDER  BY
        CASE
          WHEN @P_Order_By = 'Check' THEN
            check_number
          WHEN @P_Order_By = 'LastFirst' THEN
            CONCAT(employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'BatchLastFirst' THEN
            CONCAT(batch_number, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'ProjectLastFirst' THEN
            CONCAT(job_name, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'ClientLastFirst' THEN
            CONCAT(customer_name, employee_last_name, employee_first_name)
          WHEN @P_Order_By = 'DDCheckLast' THEN
            CONCAT(CASE
                     WHEN payment_type = 'D' THEN
                       'a'
                     ELSE
                       'b'
                   END, employee_last_name, employee_first_name)
          ELSE
            check_number
        END,
        check_number,
        employee_last_name,
        employee_first_name,
        employee_middle_initial,
        pay_sheet_id,
        check_page;
END

			 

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

	 IF OBJECT_ID('tempdb..#results') IS NOT NULL
        DROP TABLE #results;
		
  ----------------------------------------------------------------------------------------------------
  
  
  END;

  

GO


