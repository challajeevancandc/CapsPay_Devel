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
@P_Report_Id = 2 Payroll Check Generic -Semi-monthly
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
  
  DROP TABLE IF EXISTS #tworking_pp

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
		   Is_Staffing                        BIT,
		   is_pay_period                      BIT DEFAULT((0))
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

	SET @P_Report_Id = CASE @P_Report_Id
    WHEN 1 THEN 1054
    WHEN 2 THEN 1078
    WHEN 3 THEN 1079
    WHEN 4 THEN 1080
    WHEN 5 THEN 1086
    WHEN 6 THEN 1097
    WHEN 7 THEN 1099
    WHEN 8 THEN 1100
    WHEN 9 THEN 1098
    WHEN 10 THEN 1101
    WHEN 11 THEN 1104
    WHEN 13 THEN 1122
    ELSE @P_Report_Id -- fallback to original value if no match
END;
UPDATE
        p
SET
        p.pay_period_start = ps.Pay_Period_Start_Date,
        p.pay_period_end = ps.Pay_Period_End_Date,
        p.is_pay_period = 1
FROM
        #tworking_pp         p
    JOIN
        CapsPay.Ps_Pay_Sheet ps
            ON ps.Pay_Sheet_Id = p.idpay_sheet
               AND ps.Is_Deleted = 0
WHERE
        ps.Pay_Period_Start_Date IS NOT NULL
        AND ps.Pay_Period_End_Date IS NOT NULL
		AND ps.Report_Id=@P_Report_Id;

IF EXISTS (
	SELECT 1
	FROM #tworking_pp
	WHERE ISNULL(is_pay_period,0)=0)
	BEGIN 

DROP TABLE IF EXISTS #pay_periods_from_helper;
CREATE TABLE #pay_periods_from_helper
    (
        Pay_Sheet_Id     BIGINT,
        pay_period_start DATE,
        pay_period_end   DATE
    );

DROP TABLE IF EXISTS #PayPeriodInput;

-- Prepare data for looping
SELECT DISTINCT
       ROW_NUMBER() OVER (ORDER BY tmp.idpay_sheet) AS RowNum,
       tmp.idpay_sheet  ,
       tmp.idinvoice_group 
INTO #PayPeriodInput
FROM #tworking_pp tmp

DECLARE @MaxRow INT = (SELECT MAX(RowNum) FROM #PayPeriodInput);
DECLARE @i INT = 1;

DECLARE @Pay_Sheet_Id BIGINT, @Invoice_Group_Id BIGINT, @Report_Id INT;
SET @Report_Id=@P_Report_Id
WHILE @i <= @MaxRow
BEGIN
    SELECT
        @Pay_Sheet_Id = idpay_sheet,
        @Invoice_Group_Id = idinvoice_group
    FROM #PayPeriodInput
    WHERE RowNum = @i;

    INSERT INTO #pay_periods_from_helper (Pay_Sheet_Id, pay_period_start, pay_period_end)
    EXEC [CapsPay].[usp_update_check_report_ids_in_pay_sheet]
        @P_Invoice_Group_Id = @Invoice_Group_Id,
        @P_Report_Id = @Report_Id,
        @P_Report_Group_Id = NULL,
        @P_Pay_Sheet_Id = @Pay_Sheet_Id,
        @P_Output = 1;

    SET @i += 1;
END;

UPDATE
        tmp
SET
        tmp.pay_period_start = helper.pay_period_start,
        tmp.pay_period_end = helper.pay_period_end
FROM
        #tworking_pp             tmp
    JOIN
        #pay_periods_from_helper helper
            ON tmp.idpay_sheet = helper.Pay_Sheet_Id;
	SELECT *
	FROM #tworking_pp
	ORDER BY id;
	END 
	 ELSE 
	 BEGIN
	SELECT *
	FROM #tworking_pp
	ORDER BY id;
END 

DROP TABLE IF EXISTS #tworking_pp;
DROP TABLE IF EXISTS #biweekly_dates;
DROP TABLE IF EXISTS #biweekly_dates2;
DROP TABLE IF EXISTS #biweekly_dates2_Sat_Fri;
DROP TABLE IF EXISTS #biweekly_dates2_Thurs_Wed;
DROP TABLE IF EXISTS #biweekly_dates2_Mon_Sun;
DROP TABLE IF EXISTS #weekly_dates2_Thurs_Wed;
DROP TABLE IF EXISTS #biweekly_date_Mon_Sun;
DROP TABLE IF EXISTS #weekly_dates2_Sat_Fri;

END;