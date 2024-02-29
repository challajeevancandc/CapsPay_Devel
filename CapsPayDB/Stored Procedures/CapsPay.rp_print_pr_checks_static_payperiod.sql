SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_print_pr_checks_static_payperiod] @P_Eor_Id                TINYINT,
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
                                                                 @P_Show_Dd_Details       BIT,
                                                                 @P_Is_Check_Stub         BIT = 0,
                                                                 @P_Is_Features_Checks    SMALLINT = 0,
                                                                 @P_Is_Bmp                BIT = 0,
				     						                     @P_Is_GTN				 BIT = 0,
											                     @P_Report_Id             INT

/*
@P_Report_Id = 1 Payroll Check Generic - Static Pay Period
@P_Report_Id = 2 Payroll Check Generic -Semi-monthly --- or Paycheck_features - Semi-Monthly
@P_Report_Id = 3 Payroll Check Generic - Biweekly (Sun-sat)
@P_Report_Id = 4 Payroll Check Generic - Weekly (Mon-Sun)
@P_Report_Id = 5 Payroll Check Generic - Biweekly (Sun-sat)
@P_Report_Id = 6 Payroll Check Generic - Biweekly (Sat-Fri)
@P_Report_Id = 7 Payroll Check Generic - Biweekly (Thu-wed)
@P_Report_Id = 8 Payroll Check Generic - Biweekly (Mon-Sun)
@P_Report_Id = 9 Payroll Check Generic - weekly (Thu-wed)
@P_Report_Id = 10 Payroll Check Generic - Biweekly (Mon-Sun-12/26/2022)
@P_Report_Id = 11 Payroll Check Generic - weekly (Sat-Fri)
@P_Report_Id = 13 Payroll Check Generic - Weekly (Tues-Mon)



*/
 AS
 BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

IF OBJECT_ID('tempdb..#tworking_pp') IS NOT NULL
  DROP TABLE #tworking_pp; 

  DECLARE @Year_End INT 

SET @Year_End=YEAR(GETDATE())+5

IF @P_Show_Dd_Details IS NULL
 SET @P_Show_Dd_Details = 0;


		IF @P_Invoice_Group_Id_From IS NULL 
		SET @P_Is_GTN=0;

CREATE TABLE #tworking_pp
        (
           id BIGINT IDENTITY(1,1) PRIMARY KEY,
           idinvoice_group              BIGINT,
           finalized_date                DATETIME,
           idpay_sheet                  BIGINT,
           idps_payment                 BIGINT,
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
           idEor_employee               BIGINT,
           employee_number               VARCHAR(50),
           employee_name                 VARCHAR(500),
           employee_address1             VARCHAR(50),
           employee_address2             VARCHAR(50),
           employee_city                 VARCHAR(50),
           employee_state                VARCHAR(10),
           employee_zip                  VARCHAR(50),
           social_security               VARCHAR(50),
           employee_type                 VARCHAR(5),
           employee_fedid               VARCHAR(11),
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
           idbank                       BIGINT,
           bank_name                     VARCHAR(78),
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
           direct_deposit_amount         DECIMAL(18, 2),
           check_stub_notes              VARCHAR(8000),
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
           job_name_aeg_check_stub       VARCHAR(50),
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
           note_vacation_paid            VARCHAR(10) DEFAULT 'None',
           note_holiday_paid             VARCHAR(10) DEFAULT 'None',
           micr_line                     VARCHAR(255),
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
		   worked_hours					 DECIMAL(9,2),
		   non_worked_hours				 DECIMAL(9,2),
		   proj_work_site_employer_address    VARCHAR(255),
           proj_productioncompany             VARCHAR(150),
		   proj_customer_name                 VARCHAR(100),
		   Is_Staffing                        BIT
        );

EXECUTE CapsPay.rp_print_pr_checks
    @P_Eor_Id,
    @P_User_Id,
    @P_Client_Id,
    @P_Invoice_Group_Id_From, 
    @P_Invoice_Group_Id_To,
    @P_Batch_Id_From,
    @P_Batch_Id_To,
    @P_Ssn_From,
    @P_Ssn_To,
    @P_Check_Number_From,
    @P_Check_Number_To,
    @P_Check_Date_From,
    @P_Check_Date_To,
    @P_Print_Check,
    @P_Display_Deductions,
    @P_Is_Sent_To_Gl_Only,
    @P_Order_By, -- varchar(50)
    @P_Show_Dd_Details, -- bit
    @P_Is_Check_Stub, -- bit
    @P_Is_Features_Checks, -- smallint
    @P_Is_Bmp,
	@P_Is_GTN; -- bit;


--@P_Report_Id = 1 Payroll Check Generic - Static Pay Period
IF (@P_Report_Id = 1)
BEGIN
    UPDATE #tworking_pp
    SET pay_period_start = DATEADD(DAY, (-1 * DATEPART(WEEKDAY, pay_period_start)) + 1, pay_period_start),
        pay_period_end = DATEADD(DAY, 7 - DATEPART(WEEKDAY, pay_period_end), pay_period_end);
END;

--@P_Report_Id = 2 Payroll Check Generic -Semi-monthly
IF (@P_Report_Id = 2 OR @P_Report_Id = 12)
BEGIN
UPDATE #tworking_pp
SET pay_period_start = CASE
                           WHEN DATEPART(DAY, pay_period_start) <= 15 THEN
                               DATEADD(DAY, 1 - DATEPART(DAY, pay_period_start), pay_period_start)
                           ELSE
                               DATEADD(DAY, 16 - DATEPART(DAY, pay_period_start), pay_period_start)
                       END,
    pay_period_end = CASE
                         WHEN DATEPART(DAY, pay_period_end) <= 15 THEN
                             DATEADD(DAY, 15 - DATEPART(DAY, pay_period_end), pay_period_end)
                         ELSE
                             EOMONTH(pay_period_end)
                     END;

END;

--@P_Report_Id = 3 Payroll Check Generic - Biweekly (Sun-sat)
IF (@P_Report_Id = 3)
BEGIN
    DECLARE @biweek_start_date DATE = '12/26/2021';
    DECLARE @start_date DATE = @biweek_start_date;
    DECLARE @end_date DATE = DATEADD(DAY, 13, @biweek_start_date);

    DROP TABLE IF EXISTS #biweekly_dates;

    CREATE TABLE #biweekly_dates
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        bi_weekly_start_date DATE,
        bi_weekly_end_date DATE
    );
    WHILE (YEAR(@end_date) <= @Year_End)
    BEGIN
        INSERT INTO #biweekly_dates
        (
            bi_weekly_start_date,
            bi_weekly_end_date
        )
        VALUES
        (   @start_date, -- bi_weekly_start_date - date
            @end_date    -- bi_weekly_end_date - date
            );

        SET @start_date = DATEADD(DAY, 14, @start_date);
        SET @end_date = DATEADD(DAY, 14, @end_date);

    END;
 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_start_date ELSE wp.pay_period_start END
   FROM #biweekly_dates WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_end_date ELSE wp.pay_period_end END
   FROM #biweekly_dates WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);
END;

--@P_Report_Id = 4 Payroll Check Generic - Weekly (Mon-Sun)
IF (@P_Report_Id = 4)
BEGIN

    UPDATE #tworking_pp
    SET pay_period_start = DATEADD(
                                      DAY,
                                      2
                                      - IIF(DATEPART(WEEKDAY, pay_period_start) = 1,
                                            DATEPART(WEEKDAY, pay_period_start) + 7,
                                            DATEPART(WEEKDAY, pay_period_start)),
                                      pay_period_start
                                  ),
        pay_period_end = DATEADD(
                                    DAY,
                                    8
                                    - IIF(DATEPART(WEEKDAY, pay_period_end) = 1,
                                          DATEPART(WEEKDAY, pay_period_end) - 7 * -1,
                                          DATEPART(WEEKDAY, pay_period_end)),
                                    pay_period_end
                                );
END;

--@P_Report_Id = 5 Payroll Check Generic - Biweekly (Sun-sat)
IF (@P_Report_Id = 5)
BEGIN
    DECLARE @biweek_start_date2 DATE = '01/01/2023';
    DECLARE @start_date2 DATE = @biweek_start_date2;
    DECLARE @end_date2 DATE = DATEADD(DAY, 13, @biweek_start_date2);

    DROP TABLE IF EXISTS #biweekly_dates2;

    CREATE TABLE #biweekly_dates2
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        bi_weekly_start_date DATE,
        bi_weekly_end_date DATE
    );
    WHILE (YEAR(@end_date2) <= @Year_End)
    BEGIN
        INSERT INTO #biweekly_dates2
        (
            bi_weekly_start_date,
            bi_weekly_end_date
        )
        VALUES
        (   @start_date2, -- bi_weekly_start_date - date
            @end_date2    -- bi_weekly_end_date - date
            );

        SET @start_date2 = DATEADD(DAY, 14, @start_date2);
        SET @end_date2 = DATEADD(DAY, 14, @end_date2);

    END;
 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_start_date ELSE wp.pay_period_start END
   FROM #biweekly_dates2 WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_end_date ELSE wp.pay_period_end END
   FROM #biweekly_dates2 WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);
END;

--@P_Report_Id = 6 Payroll Check Generic - Biweekly (Sat-Fri)
IF (@P_Report_Id = 6)
BEGIN
    DECLARE @biweek_start_date2_Sat_Fri DATE = '12/31/2022';
    DECLARE @start_date2_Sat_Fri DATE = @biweek_start_date2_Sat_Fri;
    DECLARE @end_date2_Sat_Fri DATE = DATEADD(DAY, 13, @biweek_start_date2_Sat_Fri);

    DROP TABLE IF EXISTS #biweekly_dates2_Sat_Fri;

    CREATE TABLE #biweekly_dates2_Sat_Fri
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        bi_weekly_start_date DATE,
        bi_weekly_end_date DATE
    );
    WHILE (YEAR(@end_date2_Sat_Fri) <= @Year_End)
    BEGIN
        INSERT INTO #biweekly_dates2_Sat_Fri
        (
            bi_weekly_start_date,
            bi_weekly_end_date
        )
        VALUES
        (   @start_date2_Sat_Fri, -- bi_weekly_start_date - date
            @end_date2_Sat_Fri    -- bi_weekly_end_date - date
            );

        SET @start_date2_Sat_Fri = DATEADD(DAY, 14, @start_date2_Sat_Fri);
        SET @end_date2_Sat_Fri = DATEADD(DAY, 14, @end_date2_Sat_Fri);
	
    END;
 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_start_date ELSE wp.pay_period_start END
   FROM #biweekly_dates2_Sat_Fri WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_end_date ELSE wp.pay_period_end END
   FROM #biweekly_dates2_Sat_Fri WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);
END;

--@P_Report_Id = 7 Payroll Check Generic - Biweekly (Thu-wed)
IF (@P_Report_Id = 7)
BEGIN
    DECLARE @biweek_start_date2_Thurs_Wed DATE = '2022-12-22';
    DECLARE @start_date2_Thurs_Wed DATE = @biweek_start_date2_Thurs_Wed;
    DECLARE @end_date2_Thurs_Wed DATE = DATEADD(DAY, 13, @biweek_start_date2_Thurs_Wed);

    DROP TABLE IF EXISTS #biweekly_dates2_Thurs_Wed;

    CREATE TABLE #biweekly_dates2_Thurs_Wed
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        bi_weekly_start_date DATE,
        bi_weekly_end_date DATE
    );
    WHILE (YEAR(@end_date2_Thurs_Wed) <= @Year_End)
    BEGIN
        INSERT INTO #biweekly_dates2_Thurs_Wed
        (
            bi_weekly_start_date,
            bi_weekly_end_date
        )
        VALUES
        (   @start_date2_Thurs_Wed, -- bi_weekly_start_date - date
            @end_date2_Thurs_Wed    -- bi_weekly_end_date - date
            );

        SET @start_date2_Thurs_Wed = DATEADD(DAY, 14, @start_date2_Thurs_Wed);
        SET @end_date2_Thurs_Wed = DATEADD(DAY, 14, @end_date2_Thurs_Wed);
	
    END;
 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_start_date ELSE wp.pay_period_start END
   FROM #biweekly_dates2_Thurs_Wed WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_end_date ELSE wp.pay_period_end END
   FROM #biweekly_dates2_Thurs_Wed WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);
END;

--@P_Report_Id = 8 Payroll Check Generic - Biweekly (Mon-Sun)
IF (@P_Report_Id = 8)
BEGIN
    DECLARE @biweek_start_date2_Mon_Sun	 DATE = '12/19/2022';
    DECLARE @start_date2_Mon_Sun DATE = @biweek_start_date2_Mon_Sun;
    DECLARE @end_date2_Mon_Sun DATE = DATEADD(DAY, 13, @biweek_start_date2_Mon_Sun);

    DROP TABLE IF EXISTS #biweekly_dates2_Mon_Sun;

    CREATE TABLE #biweekly_dates2_Mon_Sun
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        bi_weekly_start_date DATE,
        bi_weekly_end_date DATE
    );
    WHILE (YEAR(@end_date2_Mon_Sun) <= @Year_End)
    BEGIN
        INSERT INTO #biweekly_dates2_Mon_Sun
        (
            bi_weekly_start_date,
            bi_weekly_end_date
        )
        VALUES
        (   @start_date2_Mon_Sun, -- bi_weekly_start_date - date
            @end_date2_Mon_Sun    -- bi_weekly_end_date - date
            );

        SET @start_date2_Mon_Sun = DATEADD(DAY, 14, @start_date2_Mon_Sun);
        SET @end_date2_Mon_Sun = DATEADD(DAY, 14, @end_date2_Mon_Sun);
	
    END;
 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_start_date ELSE wp.pay_period_start END
   FROM #biweekly_dates2_Mon_Sun WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_end_date ELSE wp.pay_period_end END
   FROM #biweekly_dates2_Mon_Sun WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);
END;

--@P_Report_Id = 9 Payroll Check Generic - weekly (Thu-wed)
IF (@P_Report_Id = 9)
BEGIN
    DECLARE @week_start_date_Thurs_Wed DATE = '2022-12-22';
    DECLARE @start_date_Thurs_Wed DATE = @week_start_date_Thurs_Wed;
    DECLARE @end_date_Thurs_Wed DATE = DATEADD(DAY, 6, @week_start_date_Thurs_Wed);

    DROP TABLE IF EXISTS #weekly_dates2_Thurs_Wed;

    CREATE TABLE #weekly_dates2_Thurs_Wed
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        weekly_start_date DATE,
        weekly_end_date DATE
    );
    WHILE (YEAR(@end_date_Thurs_Wed) <= @Year_End)
    BEGIN
        INSERT INTO #weekly_dates2_Thurs_Wed
        (
            weekly_start_date,
            weekly_end_date
        )
        VALUES
        (   @start_date_Thurs_Wed, -- weekly_start_date - date
            @end_date_Thurs_Wed    -- weekly_end_date - date
            );

        SET @start_date_Thurs_Wed = DATEADD(DAY, 7, @start_date_Thurs_Wed);
        SET @end_date_Thurs_Wed = DATEADD(DAY, 7, @end_date_Thurs_Wed);
	
    END;
	 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.weekly_start_date AND wd.weekly_end_date then WD.weekly_start_date ELSE wp.pay_period_start END
   FROM #weekly_dates2_Thurs_Wed WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN weekly_start_date AND weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.weekly_start_date AND wd.weekly_end_date then WD.weekly_end_date ELSE wp.pay_period_end END
   FROM #weekly_dates2_Thurs_Wed WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN weekly_start_date AND weekly_end_date);
END;

--@P_Report_Id = 10 Payroll Check Generic - Biweekly (Mon-Sun-12/26/2022)
IF (@P_Report_Id = 10)
BEGIN
	DECLARE @biweek_start_date_Mon_Sun	 DATE = '12/26/2022';
    DECLARE @start_date_Mon_Sun DATE = @biweek_start_date_Mon_Sun;
    DECLARE @end_date_Mon_Sun DATE = DATEADD(DAY, 13, @biweek_start_date_Mon_Sun);

    DROP TABLE IF EXISTS #biweekly_date_Mon_Sun;

    CREATE TABLE #biweekly_date_Mon_Sun
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        bi_weekly_start_date DATE,
        bi_weekly_end_date DATE
    );
    WHILE (YEAR(@end_date_Mon_Sun) <= @Year_End)
    BEGIN
        INSERT INTO #biweekly_date_Mon_Sun
        (
            bi_weekly_start_date,
            bi_weekly_end_date
        )
        VALUES
        (   @start_date_Mon_Sun, -- bi_weekly_start_date - date
            @end_date_Mon_Sun    -- bi_weekly_end_date - date
            );

        SET @start_date_Mon_Sun = DATEADD(DAY, 14, @start_date_Mon_Sun);
        SET @end_date_Mon_Sun = DATEADD(DAY, 14, @end_date_Mon_Sun);
	
    END;
	 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_start_date ELSE wp.pay_period_start END
   FROM #biweekly_date_Mon_Sun WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.bi_weekly_start_date AND wd.bi_weekly_end_date then WD.bi_weekly_end_date ELSE wp.pay_period_end END
   FROM #biweekly_date_Mon_Sun WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN bi_weekly_start_date AND bi_weekly_end_date);
END;
	
	
--@P_Report_Id = 11 Payroll Check Generic - weekly (Sat-Fri)
IF (@P_Report_Id = 11)
BEGIN
    DECLARE @week_start_date2_Sat_Fri DATE = '12/31/2022';
    DECLARE @start_date2_week_Sat_Fri DATE = @week_start_date2_Sat_Fri;
    DECLARE @end_date2_week_Sat_Fri DATE = DATEADD(DAY, 6, @week_start_date2_Sat_Fri);

    DROP TABLE IF EXISTS #weekly_dates2_Sat_Fri;

    CREATE TABLE #weekly_dates2_Sat_Fri
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        weekly_start_date DATE,
        weekly_end_date DATE
    );
    WHILE (YEAR(@end_date2_week_Sat_Fri) <= @Year_End)
    BEGIN
        INSERT INTO #weekly_dates2_Sat_Fri
        (
            weekly_start_date,
            weekly_end_date
        )
        VALUES
        (   @start_date2_week_Sat_Fri, -- weekly_start_date - date
            @end_date2_week_Sat_Fri    -- weekly_end_date - date
            );

        SET @start_date2_week_Sat_Fri = DATEADD(DAY, 7, @start_date2_week_Sat_Fri);
        SET @end_date2_week_Sat_Fri = DATEADD(DAY, 7, @end_date2_week_Sat_Fri);
	
    END;

 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.weekly_start_date AND wd.weekly_end_date then WD.weekly_start_date ELSE wp.pay_period_start END
   FROM #weekly_dates2_Sat_Fri WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN weekly_start_date AND weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.weekly_start_date AND wd.weekly_end_date then WD.weekly_end_date ELSE wp.pay_period_end END
   FROM #weekly_dates2_Sat_Fri WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN weekly_start_date AND weekly_end_date);

END;
	
--@P_Report_Id = 13 Payroll Check Generic - Weekly (Tues-Mon)
IF (@P_Report_Id = 13)
BEGIN
    DECLARE @week_start_date2_Tues_Mon DATE = '01/02/2024';
    DECLARE @start_date2_week_Tues_Mon DATE = @week_start_date2_Tues_Mon;
    DECLARE @end_date2_week_Tues_Mon DATE = DATEADD(DAY, 6, @week_start_date2_Tues_Mon);

    DROP TABLE IF EXISTS #weekly_dates2_Tues_Mon;

    CREATE TABLE #weekly_dates2_Tues_Mon
    (
        id INT IDENTITY(1, 1) PRIMARY KEY,
        weekly_start_date DATE,
        weekly_end_date DATE
    );
    WHILE (YEAR(@end_date2_week_Tues_Mon) <= @Year_End)
    BEGIN
        INSERT INTO #weekly_dates2_Tues_Mon
        (
            weekly_start_date,
            weekly_end_date
        )
        VALUES
        (   @start_date2_week_Tues_Mon, -- weekly_start_date - date
            @end_date2_week_Tues_Mon    -- weekly_end_date - date
            );

        SET @start_date2_week_Tues_Mon = DATEADD(DAY, 7, @start_date2_week_Tues_Mon);
        SET @end_date2_week_Tues_Mon = DATEADD(DAY, 7, @end_date2_week_Tues_Mon);
	
    END;

 UPDATE WP SET 
  pay_period_start= CASE WHEN wp.pay_period_start BETWEEN wd.weekly_start_date AND wd.weekly_end_date then WD.weekly_start_date ELSE wp.pay_period_start END
   FROM #weekly_dates2_Tues_Mon WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_start
    BETWEEN weekly_start_date AND weekly_end_date);

 UPDATE WP SET 
  pay_period_end = CASE WHEN wp.pay_period_end BETWEEN wd.weekly_start_date AND wd.weekly_end_date then WD.weekly_end_date ELSE wp.pay_period_end END
   FROM #weekly_dates2_Tues_Mon WD
        JOIN #tworking_pp WP
            ON 1 = 1
    WHERE (wp.pay_period_end
    BETWEEN weekly_start_date AND weekly_end_date);

	END;

SELECT *
FROM #tworking_pp
ORDER BY id;

IF OBJECT_ID('tempdb..#tworking_pp') IS NOT NULL
DROP TABLE #tworking_pp;
DROP TABLE IF EXISTS #biweekly_dates;
DROP TABLE IF EXISTS #biweekly_dates2;
DROP TABLE IF EXISTS #biweekly_dates2_Sat_Fri;
DROP TABLE IF EXISTS #biweekly_dates2_Thurs_Wed;
DROP TABLE IF EXISTS #biweekly_dates2_Mon_Sun;
DROP TABLE IF EXISTS #weekly_dates2_Thurs_Wed;
DROP TABLE IF EXISTS #biweekly_date_Mon_Sun;
DROP TABLE IF EXISTS #weekly_dates2_Sat_Fri;

END;