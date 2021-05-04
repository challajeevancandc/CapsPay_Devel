SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_telemax4] 

														 @P_Invoice_Number_From VARCHAR(50),
                                                         @P_Invoice_Number_To   VARCHAR(50),
                                                         @P_Rpt_Format          VARCHAR(50),
                                                         @P_User_Id             BIGINT,
                                                         @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
	  
      DECLARE
        @Field_Delimiter               VARCHAR(256),
        @Str_Field_Delimiter_Fbeginend VARCHAR(256),
        @Str_Field_Delimiter_Fterm     VARCHAR(256),
        @Str_Field_Delimiter_Rterm     VARCHAR(256);
      DECLARE @Swgv_Username VARCHAR(8000)
	  /*

DECLARE @RC int
DECLARE @P_Invoice_Number_From varchar(50)=1000933934
DECLARE @P_Invoice_Number_To varchar(50)=1000933934
DECLARE @P_Rpt_Format varchar(50)='XLSX'
DECLARE @P_User_Id bigint=707
DECLARE @P_Eor_Id bigint=1

EXECUTE @RC = [CapsPay].[rp_cost_code_export_telemax4] 
   @P_Invoice_Number_From
  ,@P_Invoice_Number_To
  ,@P_Rpt_Format
  ,@P_User_Id
  ,@P_Eor_Id
GO




	  */

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tPayments') IS NOT NULL
        DROP TABLE #tpayments

      IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
        DROP TABLE #tmpkeys3

      IF OBJECT_ID('tempdb..#tDirectDeposit') IS NOT NULL
        DROP TABLE #tdirectdeposit

	IF OBJECT_ID('tempdb..#tExport1') IS NOT NULL
		DROP TABLE #tExport1

	IF OBJECT_ID('tempdb..#tresultfringe') IS NOT NULL
		DROP TABLE #tresultfringe


      CREATE TABLE #tresult
        (
           record_type               VARCHAR(50),
           invoice_number            VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           pono                      VARCHAR(20),
           cattype                   VARCHAR(10),
           tk1_val                   VARCHAR(20),
           tk2_val                   VARCHAR(20),
           tk3_val                   VARCHAR(20),
           tk4_val                   VARCHAR(20),
           tk5_val                   VARCHAR(20),
           tk6_val                   VARCHAR(20),
           tk7_val                   VARCHAR(20),
           tk8_val                   VARCHAR(20),
           tk9_val                   VARCHAR(20),
           tk10_val                  VARCHAR(20),
           tk1_val_fringe            VARCHAR(20),
           fringe_code               VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           employee_name             VARCHAR(100),
           earnings_units            DECIMAL(18, 2) DEFAULT 0,
           rate                      DECIMAL(20, 6),
           transaction_amount        DECIMAL(18, 2),
           overtime_amount           DECIMAL(18, 2) DEFAULT 0,
           earnings_amount           DECIMAL(18, 2) DEFAULT 0,
           check_number              INT,
           check_date                DATE,
           employee_address1         VARCHAR(40),
           employee_address2         VARCHAR(40),
           employee_city             VARCHAR(30),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           fica                      DECIMAL(18, 2) DEFAULT 0,
           medicare                  DECIMAL(18, 2) DEFAULT 0,
           fui                       DECIMAL(18, 2) DEFAULT 0,
           sui                       DECIMAL(18, 2) DEFAULT 0,
           wc                        DECIMAL(18, 2) DEFAULT 0,
           handling_fee              DECIMAL(18, 2) DEFAULT 0,
           phw                       DECIMAL(18, 2) DEFAULT 0,
           week_ending_date          DATE,
           check_week_ending_date    DATE,
           ideor_employee            BIGINT,
           employee_last_name        VARCHAR(45),
           employee_first_name       VARCHAR(45),
           costdesc                  VARCHAR(45),
           ocdesc                    VARCHAR(250),
           net_pay                   DECIMAL(18, 2),
           record_number             BIGINT,
           has_direct_deposit        BIGINT,
           payment_description       VARCHAR(40),
           ee_phone1                 VARCHAR(20)
        )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(2000),
           PRIMARY KEY(rec_id)
        )

      CREATE TABLE #tworking
        (
           recid                     BIGINT IDENTITY NOT NULL,
           ideor                     BIGINT,
           record_type               VARCHAR(50),
           idpay_card_gross          BIGINT,
           idpay_card_gross_related  BIGINT,
           idpay_card                BIGINT,
           idinvoice                 BIGINT,
           idtimecard_billing        BIGINT,
           idtimecard_header         BIGINT,
           idtimecard_day            BIGINT,
           idpay_sheet               BIGINT,
           idtc_fringe               BIGINT,
           idinvoice_group           BIGINT,
           idbatch                   BIGINT,
           idbatch_billing           BIGINT,
           ideor_employee            BIGINT,
           invoice_number            VARCHAR(255),
           idclient                  BIGINT,
           client_name               VARCHAR(100),
           client_cost_code_label    VARCHAR(50),
           project_name              VARCHAR(45),
           idproject                 VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           original_work_date        DATE,
           idcost_code               BIGINT,
           idcost_group              BIGINT,
           idcat_type                BIGINT,
           idfee_type                BIGINT,
           cost_code                 VARCHAR(100),
           tk1_val                   VARCHAR(20),
           tk2_val                   VARCHAR(20),
           tk3_val                   VARCHAR(20),
           tk4_val                   VARCHAR(20),
           tk5_val                   VARCHAR(20),
           tk6_val                   VARCHAR(20),
           tk7_val                   VARCHAR(20),
           tk8_val                   VARCHAR(20),
           tk9_val                   VARCHAR(20),
           tk10_val                  VARCHAR(20),
           tk1_val_fringe            VARCHAR(20),
           idscheduleoccupation      VARCHAR(15),
           occupation                VARCHAR(50),
           idunionlocal              BIGINT,
           union_name                VARCHAR(50),
           is_corp                   TINYINT,
           employee_first_name       VARCHAR(45),
           employee_last_name        VARCHAR(45),
           employee_middle_initial   VARCHAR(2),
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           idpay_type                BIGINT,
           pay_type                  VARCHAR(20),
           is_regular_pay            TINYINT,
           is_ot_pay                 TINYINT,
           rate                      DECIMAL(20, 6),
           regular_unit              DECIMAL(18, 2) DEFAULT 0,
           regular_amount            DECIMAL(18, 2) DEFAULT 0,
           overtime_unit             DECIMAL(18, 2) DEFAULT 0,
           overtime_amount           DECIMAL(18, 2) DEFAULT 0,
           other_unit                DECIMAL(18, 2) DEFAULT 0,
           other_amount              DECIMAL(18, 2) DEFAULT 0,
           reimbursable_unit         DECIMAL(18, 2) DEFAULT 0,
           reimbursable_amount       DECIMAL(18, 2) DEFAULT 0,
           earnings_units            DECIMAL(18, 2) DEFAULT 0,
           earnings_amount           DECIMAL(18, 2) DEFAULT 0,
           billing_amount            DECIMAL(18, 2) DEFAULT 0,
           fringe_amount             DECIMAL(18, 2) DEFAULT 0,
           transaction_amount        DECIMAL(18, 2) DEFAULT 0,
           fica                      DECIMAL(18, 2) DEFAULT 0,
           medicare                  DECIMAL(18, 2) DEFAULT 0,
           fui                       DECIMAL(18, 2) DEFAULT 0,
           sui                       DECIMAL(18, 2) DEFAULT 0,
           wc                        DECIMAL(18, 2) DEFAULT 0,
           other_tax                 DECIMAL(18, 2) DEFAULT 0,
           phw                       DECIMAL(18, 2) DEFAULT 0,
           vacation                  DECIMAL(18, 2) DEFAULT 0,
           vacation_paid             DECIMAL(18, 2) DEFAULT 0,
           holiday                   DECIMAL(18, 2) DEFAULT 0,
           holiday_paid              DECIMAL(18, 2) DEFAULT 0,
           other2                    DECIMAL(18, 2) DEFAULT 0,
           handling_fee              DECIMAL(18, 2) DEFAULT 0,
           cattype                   VARCHAR(10),
           catdesc                   VARCHAR(40),
           po_number                 VARCHAR(20),
           custprdno                 VARCHAR(20),
           prddesc                   VARCHAR(40),
           costdesc                  VARCHAR(40),
           empyco                    VARCHAR(40),
           fedid                     VARCHAR(11),
           process_center_name       VARCHAR(50),
           pc_addr_line_1            VARCHAR(50),
           pc_addr_line_2            VARCHAR(50),
           pc_addr_city              VARCHAR(50),
           pc_addr_state             VARCHAR(50),
           pc_addr_zip               VARCHAR(50),
           pc_country                VARCHAR(50),
           pc_phone                  VARCHAR(50),
           amount_paid               DECIMAL(18, 2),
           check_number              INT,
           check_date                DATE,
           check_week_ending_date    DATE,
           employee_address1         VARCHAR(40),
           employee_address2         VARCHAR(40),
           employee_city             VARCHAR(30),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATE,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag TINYINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(40),
           PRIMARY KEY (recid)
        )

      CREATE INDEX Idx_tworking_idpay_sheet
        ON #tworking (idpay_sheet)

      CREATE INDEX Idx_tworking_idpaycardgross
        ON #tworking (idpay_card_gross)

      CREATE INDEX Idx_tworking_recordtype
        ON #tworking (record_type, idpay_card_gross)

      CREATE INDEX Idx_tworking_idinvoicegroup
        ON #tworking (idinvoice_group)

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT data_record
            FROM   #texport
            ORDER  BY
              record_order,
              rec_id

            RETURN
        END

      SET @Field_Delimiter = ',';
      SET @Str_Field_Delimiter_Fbeginend = '"';
      SET @Str_Field_Delimiter_Fterm = '",';
      SET @Str_Field_Delimiter_Rterm = '"';
      SET @Swgv_Username = CAST((SELECT isnull(CONVERT(VARCHAR, first_name), '')
                                        + ' ' + isnull(CONVERT(VARCHAR, last_name), '')
                                 FROM   Capspay.Sys_Security_User
                                 WHERE  is_deleted = 0
                                        AND security_user_id = @P_User_Id) AS VARCHAR(8000))

      EXECUTE [CapsPay].rp_stt_cost_code_export
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_Number_From,
        @P_Invoice_Number_To,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Eor_Id

      ALTER TABLE #tworking
        ADD ocdesc VARCHAR(250)

      UPDATE #tworking
      SET    #tworking.ocdesc = h.description
      FROM   #tworking
             JOIN Capspay.Hg_Schedule_Occupation h ON #tworking.idscheduleoccupation = h.schedule_occupation_id;

      UPDATE #tworking
      SET    check_week_ending_date = DATEADD(Dd, 7 - (DATEPART(Dw, check_date)), check_date);

      ALTER TABLE #tworking
        ADD payment_description VARCHAR(40);

      UPDATE #tworking
      SET    payment_description = pt.description
      FROM   #tworking
             JOIN Capspay.Pr_Pay_Type pt ON #tworking.idpay_type = pt.pay_type_id;

      SELECT DISTINCT
             w.idpay_sheet,
             p.check_number,
             p.net_amount AS net_pay,
             0 AS has_direct_deposit
      INTO   #tpayments
      FROM   #tworking w
      JOIN   CapsPay.Ps_Pay_Sheet p ON w.idpay_sheet = p.pay_sheet_id;

      ALTER TABLE #tpayments
        ADD record_number INT IDENTITY PRIMARY KEY

      ALTER TABLE #tworking
        ADD net_pay DECIMAL(18, 2)

      ALTER TABLE #tworking
        ADD record_number BIGINT

      ALTER TABLE #tworking
        ADD has_direct_deposit BIGINT

      SELECT DISTINCT
             idpay_sheet
      INTO   #tmpkeys3
      FROM   #tworking

      SELECT    t.idpay_sheet,
                isnull(COUNT(*), 0) AS dd_count
      INTO      #tdirectdeposit
      FROM      #tmpkeys3 t
      LEFT JOIN CapsPay.Ps_Payment c ON t.idpay_sheet = c.pay_sheet_id
                                AND c.is_deleted = 0
      WHERE     c.payment_type = 'D'
      GROUP     BY
        t.idpay_sheet

      UPDATE #tworking
      SET    has_direct_deposit = p.dd_count
      FROM   #tworking w
             JOIN #tdirectdeposit p ON w.idpay_sheet = p.idpay_sheet

      UPDATE #tworking
      SET    net_pay = p.net_pay,
             record_number = p.record_number
      FROM   #tworking w
             JOIN #tpayments p ON w.idpay_sheet = p.idpay_sheet

      UPDATE #tworking
      SET    has_direct_deposit = 0
      WHERE  has_direct_deposit IS NULL;

      INSERT INTO #tresult
                  (record_type,
                   invoice_number,
                   invoice_date,
                   work_date,
                   pono,
                   cattype,
                   tk1_val,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val,
                   tk1_val_fringe,
                   fringe_code,
                   social_security,
                   formatted_social_security,
                   masked_social_security,
                   employee_name,
                   earnings_units,
                   rate,
                   transaction_amount,
                   overtime_amount,
                   earnings_amount,
                   check_number,
                   check_date,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   fica,
                   medicare,
                   fui,
                   sui,
                   wc,
                   handling_fee,
                   phw,
                   week_ending_date,
                   check_week_ending_date,
                   ideor_employee,
                   employee_last_name,
                   employee_first_name,
                   costdesc,
                   ocdesc,
                   net_pay,
                   record_number,
                   has_direct_deposit,
                   payment_description,
                   ee_phone1)
      SELECT    record_type,
                invoice_number,
                invoice_date,
                work_date,
                po_number,
                cattype,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk1_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk1_val, '')), 3)
                  ELSE
                    COALESCE(tk1_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk2_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk2_val, '')), 3)
                  ELSE
                    COALESCE(tk2_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk3_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk3_val, '')), 3)
                  ELSE
                    COALESCE(tk3_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk4_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk4_val, '')), 3)
                  ELSE
                    COALESCE(tk4_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk5_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk5_val, '')), 3)
                  ELSE
                    COALESCE(tk5_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk6_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk6_val, '')), 3)
                  ELSE
                    COALESCE(tk6_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk7_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk7_val, '')), 3)
                  ELSE
                    COALESCE(tk7_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk8_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk8_val, '')), 3)
                  ELSE
                    COALESCE(tk8_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk9_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk9_val, '')), 3)
                  ELSE
                    COALESCE(tk9_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk10_val, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk10_val, '')), 3)
                  ELSE
                    COALESCE(tk10_val, '')
                END,
                CASE
                  WHEN LEN(RTRIM(LTRIM(COALESCE(tk1_val_fringe, '')))) BETWEEN 1 AND 3 THEN
                    RIGHT(concat('000', COALESCE(tk1_val_fringe, '')), 3)
                  ELSE
                    COALESCE(tk1_val_fringe, '')
                END,
                fringe_code,
                social_security,
                formatted_social_security,
                masked_social_security,
                employee_name,
                (CASE
                   WHEN is_standard_earnings_flag = 1 THEN
                     isnull(earnings_units, 0)
                   ELSE
                     0
                 END) AS earnings_units,
                (CASE
                   WHEN is_standard_earnings_flag = 1 THEN
                     rate
                   ELSE
                     0
                 END) AS rate,
                isnull(transaction_amount, 0) AS transaction_amount,
                isnull(overtime_amount, 0) AS overtime_amount,
                isnull((CASE
                          WHEN record_type = 'Earnings' THEN
                            transaction_amount
                          ELSE
                            0
                        END), 0) AS earnings_amount,
                check_number,
                COALESCE(check_date, invoice_date),
                employee_address1,
                employee_address2,
                employee_city,
                employee_state,
                employee_zip,
                isnull(fica, 0) AS fica,
                isnull(medicare, 0) AS medicare,
                isnull(fui, 0) AS fui,
                isnull(sui, 0) AS sui,
                isnull(wc, 0) AS wc,
                isnull(handling_fee, 0) AS phw,
                isnull(phw, 0) AS phw,
                COALESCE(week_ending_date, invoice_date),
                COALESCE(check_week_ending_date, invoice_date),
                #tworking.ideor_employee,
                employee_last_name,
                employee_first_name,
                costdesc,
                ocdesc,
                net_pay,
                record_number,
                has_direct_deposit,
                payment_description,
                eem.phone1
      FROM      #tworking
      LEFT JOIN CapsPay.Eo_Eor_Employee ee ON #tworking.ideor_employee = ee.eor_employee_id
                                      AND ee.is_deleted = 0
      LEFT JOIN CapsPay.Eo_Eor_Employee_Master eem ON ee.eor_employee_master_id = eem.eor_employee_master_id
                                              AND eem.is_deleted = 0;

      SELECT invoice_number,
             work_date AS work_date,
             pono,
             MAX(cattype) AS cattype,
             tk1_val,
             tk2_val,
             tk3_val,
             tk4_val,
             tk5_val,
             tk6_val,
             tk7_val,
             tk8_val,
             tk9_val,
             tk10_val,
             social_security,
             formatted_social_security,
             masked_social_security,
             employee_name,
             SUM(earnings_units) AS earnings_units,
             max(rate) as rate,
             SUM(overtime_amount) AS overtime_amount,
             SUM(earnings_amount) AS earnings_amount,
             check_number,
             check_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             SUM(fica) AS fica,
             SUM(medicare) AS medicare,
             SUM(fui) AS fui,
             SUM(sui) AS sui,
             SUM(wc) AS wc,
             SUM(handling_fee) AS handling_fee,
             SUM(phw) AS phw,
             MAX(week_ending_date) AS week_ending_date,
             MAX(check_week_ending_date) AS check_week_ending_date,
             ideor_employee,
             employee_last_name,
             employee_first_name,
             MAX(costdesc) AS costdesc,
             MAX(ocdesc) AS ocdesc,
             MAX(net_pay) net_pay,
             MAX(record_number) AS record_number,
             MAX(has_direct_deposit) AS has_direct_deposit,
             MAX(ocdesc) AS payment_description,
             ee_phone1
      INTO   #tresultfinal
      FROM   #tresult
      WHERE  #tresult.record_type NOT IN ('Billing', 'Fringe', 'BatchBilling')
      GROUP  BY
        invoice_number,
        pono,
        tk1_val,
        tk2_val,
        tk3_val,
        tk4_val,
        tk5_val,
        tk6_val,
        tk7_val,
        tk8_val,
        tk9_val,
        tk10_val,
        social_security,
        formatted_social_security,
        masked_social_security,
        employee_name,
        check_number,
        check_date,
        employee_address1,
        employee_address2,
        employee_city,
        employee_state,
        employee_zip,
        ideor_employee,
        employee_last_name,
        employee_first_name,
        ee_phone1,
		work_date;

      SELECT invoice_number,
             work_date AS work_date,
             pono,
             MAX(cattype) AS cattype,
             MAX(tk1_val) AS tk1_val,
             MAX(tk2_val) AS tk2_val,
             MAX(tk3_val) AS tk3_val,
             MAX(tk4_val) AS tk4_val,
             MAX(tk5_val) AS tk5_val,
             MAX(tk6_val) AS tk6_val,
             MAX(tk7_val) AS tk7_val,
             MAX(tk8_val) AS tk8_val,
             MAX(tk9_val) AS tk9_val,
             MAX(tk10_val) AS tk10_val,
             social_security,
             formatted_social_security,
             CONCAT('xxx-xx-', right(rtrim(isnull(social_security, '9999')), 4)) AS masked_social_security,
             SPACE(40) AS employee_name,
             SUM(earnings_units) AS earnings_units,
             MAX(rate) AS rate,
             SUM(overtime_amount) AS overtime_amount,
             SUM(earnings_amount) AS earnings_amount,
             check_number,
             MAX(check_date) AS check_date,
             SPACE(40) AS employee_address1,
             SPACE(40) AS employee_address2,
             SPACE(35) AS employee_city,
             SPACE(2) AS employee_state,
             SPACE(15) AS employee_zip,
             SUM(fica) AS fica,
             SUM(medicare) AS medicare,
             SUM(fui) AS fui,
             SUM(sui) AS sui,
             SUM(wc) AS wc,
             SUM(handling_fee) AS handling_fee,
             SUM(phw) AS phw,
             MAX(week_ending_date) AS week_ending_date,
             MAX(check_week_ending_date) AS check_week_ending_date,
             -1 AS ideor_employee,
             employee_last_name,
             employee_first_name,
             MAX(costdesc) AS costdesc,
             'FRINGE' AS ocdesc,
             MAX(net_pay) net_pay,
             MAX(record_number) AS record_number,
             MAX(has_direct_deposit) AS has_direct_deposit,
             SPACE(35) AS payment_description,
             SPACE(15) AS ee_phone1,
             MAX(record_type) AS record_type,
             tk1_val_fringe,
             'FRINGE' AS fringe_code,
             SUM(transaction_amount) transaction_amount
      INTO   #tresultfringe
      FROM   #tresult
      WHERE  #tresult.record_type IN ('Billing', 'Fringe', 'BatchBilling')
      GROUP  BY
        invoice_number,
        pono,
        tk1_val_fringe,
		work_date, 
		formatted_social_security,
		social_security,
		masked_social_security,
		employee_last_name,
		employee_first_name,
		check_number

	IF @P_Rpt_Format = 'XLSX'
	BEGIN
	/* recordset format */
			SELECT CONVERT(BIGINT, 0) as record_order,
             tk1_val as [ACCOUNT],
			 social_security as [EMPNUM],
			earnings_amount as [AMOUNT],
			CONVERT(DECIMAL(18,2), 0) AS [CREDIT],
			SPACE(10) as [WEEKEND],
			employee_last_name AS [LASTNAME],
			employee_first_name AS [FIRSTNAME],
			social_security AS [SSN],
			SPACE(200) AS [PAYCODE], 
			invoice_number AS [INVNO],
			space(45) AS [ACCTDESC],
			record_number AS [TTXNNO],
			SPACE(45) AS [TPERIOD], 
			SPACE(45) AS  [TEXPPER], 
			SPACE(5) AS  [P2GL],
			pono AS [EPISODE],
			tk3_val AS [SETCODE],
			tk4_val AS [LOCATION],
			SPACE(2) AS  [CURRENCY],
			tk2_val AS [FRECODE],
			check_number AS [CHECKNO],
			net_pay AS [NETPAY],
			SPACE(9) AS [DD],
			tk1_val AS [COSTITEM],
		    rate AS [HOURRATE],
			SPACE(6) AS [OCCODE], 
		    earnings_units AS [WORKHOUR],
			SPACE(6) AS [PACODE], 
			ocdesc AS [OCDESC],
			payment_description AS [PAYDESC],
			employee_address1 AS [ADDRESS1],
			employee_address2 AS [ADDRESS2],
			employee_city AS [CITY],
			employee_state AS [STATE],
			employee_zip AS [ZIP],
			space(10) AS [CHECK_DATE],
			space(6) AS   [DIRECTDEPO],
			ee_phone1 AS [PHONE],
			CONVERT(BIGINT, 0) AS [rec_id]
			INTO #texport1
			FROM   #tresult
			WHERE 1 = 2;
			-- select * from #tresultfinal
      INSERT INTO #texport1
             ([record_order],
            [ACCOUNT],
			[EMPNUM],
			[AMOUNT],
			[CREDIT],
			[WEEKEND],
			[LASTNAME],
			[FIRSTNAME],
			[SSN],
			[PAYCODE], 
			[INVNO],
			[ACCTDESC],
			[TTXNNO],
			[TPERIOD], 
			[TEXPPER], 
			[P2GL],
			[EPISODE],
			[SETCODE],
			[LOCATION],
			[CURRENCY],
			[FRECODE],
			[CHECKNO],
			[NETPAY],
			[DD],
			[COSTITEM],
		    [HOURRATE],
			[OCCODE], 
		    [WORKHOUR],
			[PACODE], 
			[OCDESC],
			[PAYDESC],
			[ADDRESS1],
			[ADDRESS2],
			[CITY],
			[STATE],
			[ZIP],
			[CHECK_DATE],
			[DIRECTDEPO],
			[PHONE],
			[rec_id])
      SELECT 1,
             RTRIM(isnull(#tresultfinal.tk1_val, '')),
			 RTRIM(isnull(#tresultfinal.social_security, '')),
			 CONVERT(VARCHAR, isnull(#tresultfinal.earnings_amount, 0)),
			 '0.00',
			 CASE WHEN #tresultfinal.work_date IS NULL THEN   SPACE(8)   ELSE format(#tresultfinal.work_date, 'MM/dd/yy') END,
			 RTRIM(isnull(#tresultfinal.employee_last_name, '')),
			 RTRIM(isnull(#tresultfinal.employee_first_name, '')),
			 RTRIM([CapsPay].rpad(isnull(#tresultfinal.social_security, ''), 11, ' ')),
			 RTRIM([CapsPay].rpad((CASE WHEN #tresultfinal.check_week_ending_date IS NULL THEN 'PR WE0000-' ELSE concat('PR WE ', format(#tresultfinal.check_week_ending_date, 'MMddyy'), ' ', isnull(#tresultfinal.employee_last_name, ''), ' ',
				  isnull(#tresultfinal.employee_first_name, '') ) END), 200, ' ')),
			RTRIM([CapsPay].rpad(RIGHT(RTRIM(LTRIM(isnull(#tresultfinal.invoice_number, ''))), 6), 10, ' ')),
			RTRIM([CapsPay].rpad(isnull('', ''), 45, ' ')), 
			RTRIM([CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresultfinal.record_number, 0)), 45, ' ')),
			RTRIM([CapsPay].rpad(isnull('0', ''), 45, ' ')), 
			RTRIM([CapsPay].rpad(isnull('0', ''), 45, ' ')),
			[CapsPay].rpad(isnull(' ', ''), 5, ' '), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.pono, ''), 20, ' ')),
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.tk3_val, ''), 20, ' ')),
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.tk4_val, ''), 20, ' ')),
			RTRIM(RTRIM([CapsPay].rpad(isnull('US', ''), 6, ' '))), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.tk2_val, ''), 20, ' ')),
			concat('', RTRIM([CapsPay].rpad(isnull(#tresultfinal.check_number, ''), 10, ' '))),
			[CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresultfinal.net_pay, 0)), 15, ' '),
			[CapsPay].rpad(isnull(CASE #tresultfinal.has_direct_deposit WHEN 0 THEN 'FALSE' ELSE 'TRUE ' END, ''), 9, ' '), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.tk1_val, ''), 15, ' ')), 
			[CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresultfinal.rate, 0)), 9, ' '), 
			[CapsPay].rpad(isnull(' ', ''), 6, ' '), 
			[CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresultfinal.earnings_units, 0)), 6, ' '), 
			[CapsPay].rpad(isnull(' ', ''), 6, ' '), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.ocdesc, ''), 45, ' ')), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.payment_description, ''), 45, ' ')),
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.employee_address1, ''), 50, ' ')), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.employee_address2, ''), 50, ' ')), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.employee_city, ''), 50, ' ')), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.employee_state, ''), 2, ' ')),
			RTRIM([CapsPay].rpad(SUBSTRING(isnull(#tresultfinal.employee_zip, ''), 1, 5), 16, ' ')), 
			(CASE WHEN #tresultfinal.check_date IS NULL THEN SPACE(8) ELSE format(#tresultfinal.check_date, 'MM/dd/yy') END),
			RTRIM([CapsPay].rpad(isnull(' ', ''), 6, ' ')), 
			RTRIM([CapsPay].rpad(isnull(#tresultfinal.ee_phone1, ''), 20, ' ')),
			record_number
  FROM   #tresultfinal
  ORDER  BY
  #tresultfinal.invoice_number,
  #tresultfinal.social_security,
  #tresultfinal.work_date,
  #tresultfinal.cattype,
  #tresultfinal.ocdesc,
  #tresultfinal.payment_description;



      INSERT INTO #texport1
             ([record_order],
            [ACCOUNT],
			[EMPNUM],
			[AMOUNT],
			[CREDIT],
			[WEEKEND],
			[LASTNAME],
			[FIRSTNAME],
			[SSN],
			[PAYCODE], 
			[INVNO],
			[ACCTDESC],
			[TTXNNO],
			[TPERIOD], 
			[TEXPPER], 
			[P2GL],
			[EPISODE],
			[SETCODE],
			[LOCATION],
			[CURRENCY],
			[FRECODE],
			[CHECKNO],
			[NETPAY],
			[DD],
			[COSTITEM],
		    [HOURRATE],
			[OCCODE], 
		    [WORKHOUR],
			[PACODE], 
			[OCDESC],
			[PAYDESC],
			[ADDRESS1],
			[ADDRESS2],
			[CITY],
			[STATE],
			[ZIP],
			[CHECK_DATE],
			[DIRECTDEPO],
			[PHONE],
			[rec_id])
      SELECT 2 AS record_order,
             RTRIM([CapsPay].rpad(isnull(#tresult.tk1_val_fringe, ''), 15, ' ')), 
             RTRIM(isnull(#tresult.social_security, '')), 
			 CONVERT(VARCHAR, isnull(#tresult.transaction_amount, 0)), 
			 '0.00',
             (CASE WHEN #tresult.work_date IS NULL THEN SPACE(8) ELSE format(#tresult.work_date, 'MM/dd/yy') END),
			 RTRIM(isnull(#tresult.employee_last_name, '')),
             RTRIM(isnull(#tresult.employee_first_name, '')),
			 RTRIM([CapsPay].rpad(isnull(#tresult.social_security, ''), 11, ' ')),
             RTRIM([CapsPay].rpad((CASE WHEN #tresult.check_week_ending_date IS NULL THEN 'WE 0000-' ELSE concat(isnull(#tresult.fringe_code, ''), ' WE ', format(COALESCE(#tresult.check_week_ending_date, #tresult.week_ending_date), 'MMddyy'), ' ',
             isnull(#tresult.employee_last_name, ''), ' ', isnull(#tresult.employee_first_name, '')) END), 200, ' ')),
			 RTRIM([CapsPay].rpad(RIGHT(RTRIM(LTRIM(isnull(#tresult.invoice_number, ''))), 6), 10, ' ')), 
			 RTRIM([CapsPay].rpad(isnull('', ''), 45, ' ')),
			 RTRIM([CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresult.record_number, 0)), 45, ' ')), 
			 RTRIM([CapsPay].rpad(isnull('0', ''), 45, ' ')), 
			 RTRIM([CapsPay].rpad(isnull('0', ''), 45, ' ')), 
			 [CapsPay].rpad(isnull(' ', ''), 5, ' '), 
             RTRIM([CapsPay].rpad(isnull(#tresult.pono, ''), 20, ' ')),
			 RTRIM([CapsPay].rpad(isnull(#tresult.tk3_val, ''), 20, ' ')), 
			 RTRIM([CapsPay].rpad(isnull(#tresult.tk4_val, ''), 20, ' ')),
             RTRIM([CapsPay].rpad(isnull('US', ''), 6, ' ')), 
			 RTRIM([CapsPay].rpad(isnull(#tresult.tk2_val, ''), 20, ' ')),
			 concat('', RTRIM([CapsPay].rpad(isnull(#tresult.check_number, ''), 10, ' '))),
             [CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresult.net_pay, 0)), 15, ' '), 
             [CapsPay].rpad(isnull(CASE #tresult.has_direct_deposit WHEN 0 THEN 'FALSE' ELSE 'TRUE ' END, ''), 9, ' '), 
			 RTRIM([CapsPay].rpad(isnull(#tresult.tk1_val_fringe, ''), 15, ' ')), 
             [CapsPay].rpad(isnull('0', ''), 9, ' '), 
			 [CapsPay].rpad(isnull(' ', ''), 6, ' '), 
			 [CapsPay].rpad(isnull('0', ''), 6, ' '),
             [CapsPay].rpad(isnull(' ', ''), 6, ' '), 
			 RTRIM([CapsPay].rpad(isnull(#tresult.ocdesc, ''), 45, ' ')), 
             RTRIM([CapsPay].rpad(isnull(#tresult.fringe_code, ''), 45, ' ')),
			 RTRIM([CapsPay].rpad(isnull(#tresult.employee_address1, ''), 50, ' ')), 
			 RTRIM([CapsPay].rpad(isnull(#tresult.employee_address2, ''), 50, ' ')),
			 RTRIM([CapsPay].rpad(isnull(#tresult.employee_city, ''), 50, ' ')),
			 RTRIM([CapsPay].rpad(isnull(#tresult.employee_state, ''), 2, ' ')), 
			 RTRIM([CapsPay].rpad(SUBSTRING(isnull(#tresult.employee_zip, ''), 1, 5), 16, ' ')), 
			 (CASE WHEN #tresult.check_date IS NULL THEN SPACE(8) ELSE format(#tresult.check_date, 'MM/dd/yy') END),
			 RTRIM([CapsPay].rpad(isnull(' ', ''), 6, ' ')), 
			 RTRIM([CapsPay].rpad(isnull(#tresult.ee_phone1, ''), 20, ' ')),
			 record_number
FROM   #tresultfringe #tresult
WHERE  #tresult.record_type IN ('Billing', 'Fringe', 'BatchBilling')
ORDER  BY
#tresult.invoice_number,
#tresult.social_security,
#tresult.fringe_code,
#tresult.cattype,
#tresult.tk1_val,
#tresult.work_date,
#tresult.transaction_amount;


      INSERT INTO #texport1
             ([record_order],
            [ACCOUNT],
			[EMPNUM],
			[AMOUNT],
			[CREDIT],
			[WEEKEND],
			[LASTNAME],
			[FIRSTNAME],
			[SSN],
			[PAYCODE], 
			[INVNO],
			[ACCTDESC],
			[TTXNNO],
			[TPERIOD], 
			[TEXPPER], 
			[P2GL],
			[EPISODE],
			[SETCODE],
			[LOCATION],
			[CURRENCY],
			[FRECODE],
			[CHECKNO],
			[NETPAY],
			[DD],
			[COSTITEM],
		    [HOURRATE],
			[OCCODE], 
		    [WORKHOUR],
			[PACODE], 
			[OCDESC],
			[PAYDESC],
			[ADDRESS1],
			[ADDRESS2],
			[CITY],
			[STATE],
			[ZIP],
			[CHECK_DATE],
			[DIRECTDEPO],
			[PHONE],
			[rec_id])
SELECT 4,
'30930', 
'', 
'0',
CONVERT(VARCHAR, isnull((isnull(transaction_amount, 0)), 0)),
CASE WHEN check_date IS NULL THEN SPACE(8) ELSE format(check_date, 'MM/dd/yy') END, 
'',
'',
'',
'',
RTRIM([CapsPay].rpad(RIGHT(RTRIM(LTRIM(isnull((invoice_number), ''))), 6), 10, ' ')),
' ',
'0', 
'0', 
'0', 
' ',
' ',
' ',
' ',
'US',
' ',
'0',
'0',
'FALSE',
' ',
'0',
' ',
'0',
' ',
'',
'',
'',
'',
'',
'',
'',
CASE WHEN check_date IS NULL THEN SPACE(8) ELSE format(check_date, 'MM/dd/yy') END, 
'',
'',
999999999
FROM   (SELECT MAX(check_week_ending_date) check_week_ending_date,
SUM(transaction_amount) transaction_amount,
MAX(invoice_number) invoice_number,
MAX(check_date) check_date
FROM   (SELECT MAX(#tresultfinal.check_week_ending_date) check_week_ending_date,
SUM(earnings_amount) transaction_amount,
MAX(invoice_number) invoice_number,
MAX(#tresultfinal.check_date) check_date
FROM   #tresultfinal
UNION ALL
SELECT MAX(check_week_ending_date) check_week_ending_date,
SUM(transaction_amount) transaction_amount,
MAX(#tresult.invoice_number) invoice_number,
MAX(#tresult.check_date) check_date
FROM   #tresult
WHERE  #tresult.record_type IN ('Billing', 'Fringe', 'BatchBilling')) t1) t2;

SELECT      [ACCOUNT],
			[EMPNUM],
			[AMOUNT],
			[CREDIT],
			[WEEKEND],
			[LASTNAME],
			[FIRSTNAME],
			[SSN],
			[PAYCODE], 
			[INVNO],
			[ACCTDESC],
			[TTXNNO],
			[TPERIOD], 
			[TEXPPER], 
			[P2GL],
			[EPISODE],
			[SETCODE],
			[LOCATION],
			[CURRENCY],
			[FRECODE],
			[CHECKNO],
			[NETPAY],
			[DD],
			[COSTITEM],
		    [HOURRATE],
			[OCCODE], 
		    [WORKHOUR],
			[PACODE], 
			[OCDESC],
			[PAYDESC],
			[ADDRESS1],
			[ADDRESS2],
			[CITY],
			[STATE],
			[ZIP],
			[CHECK_DATE],
			[DIRECTDEPO],
			[PHONE]
FROM   #texport1
ORDER  BY
rec_id,
TTXNNO,
record_order
	END
	ELSE
	BEGIN
	/* text/csv/abc format */
      INSERT #texport
             (record_order,
              data_record)
      SELECT 0 AS record_order,
             concat('ACCOUNT', @Field_Delimiter, 'EMPNUM', @Field_Delimiter, 'AMOUNT', @Field_Delimiter, 'CREDIT', @Field_Delimiter, 'WEEKEND', @Field_Delimiter, 'LASTNAME', @Field_Delimiter,
             'FIRSTNAME',
             @Field_Delimiter, 'SSN', @Field_Delimiter, 'PAYCODE', @Field_Delimiter, 'INVNO', @Field_Delimiter, 'ACCTDESC', @Field_Delimiter, 'TTXNNO', @Field_Delimiter, 'TPERIOD', @Field_Delimiter,
             'TEXPPER',
             @Field_Delimiter, 'P2GL', @Field_Delimiter, 'EPISODE', @Field_Delimiter, 'SETCODE', @Field_Delimiter, 'LOCATION', @Field_Delimiter, 'CURRENCY', @Field_Delimiter, 'FRECODE',
             @Field_Delimiter
             ,
             'CHECKNO'
             , @Field_Delimiter, 'NETPAY', @Field_Delimiter, 'DD', @Field_Delimiter, 'COSTITEM', @Field_Delimiter, 'HOURRATE', @Field_Delimiter, 'OCCODE', @Field_Delimiter, 'WORKHOUR',
             @Field_Delimiter,
             'PACODE',
             @Field_Delimiter, 'OCDESC', @Field_Delimiter, 'PAYDESC', @Field_Delimiter, 'ADDRESS1', @Field_Delimiter, 'ADDRESS2', @Field_Delimiter, 'CITY', @Field_Delimiter, 'STATE', @Field_Delimiter,
             'ZIP'
             ,
             @Field_Delimiter, 'CHECK_DATE', @Field_Delimiter, 'DIRECTDEPO', @Field_Delimiter, 'PHONE', @Field_Delimiter, '');

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat(@Str_Field_Delimiter_Fbeginend, RTRIM(isnull(#tresultfinal.tk1_val, '')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
             isnull(
  #tresultfinal.social_security,
  ''
  )),
  @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, CONVERT(VARCHAR, isnull(#tresultfinal.earnings_amount, 0)), @Field_Delimiter, '0.00', @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, (CASE
  WHEN #tresultfinal.work_date IS NULL THEN
  SPACE(8)
  ELSE
  format(#tresultfinal.work_date, 'MM/dd/yy')
  END), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(isnull(#tresultfinal.employee_last_name, '')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
  @Str_Field_Delimiter_Fbeginend, RTRIM(isnull(#tresultfinal.employee_first_name, '')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
  [CapsPay].rpad(isnull(#tresultfinal.social_security, ''), 11, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
  [CapsPay].rpad((CASE
  WHEN #tresultfinal.check_week_ending_date IS NULL THEN
  'PR WE0000-'
  ELSE
  concat('PR WE ', format(#tresultfinal.check_week_ending_date, 'MMddyy'), ' ', isnull(#tresultfinal.employee_last_name, ''), ' ',
  isnull(#tresultfinal.employee_first_name, '')
  )
  END), 200, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, RTRIM([CapsPay].rpad(RIGHT(RTRIM(LTRIM(isnull(#tresultfinal.invoice_number, ''))), 6), 10, ' ')),
  @Field_Delimiter,
  @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull('', ''), 45, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
  RTRIM([CapsPay].rpad(CONVERT(VARCHAR, isnull(
  #tresultfinal.record_number, 0)), 45, ' ')),
  @Field_Delimiter,
  RTRIM([CapsPay].rpad(isnull('0', ''), 45, ' ')), @Field_Delimiter, RTRIM([CapsPay].rpad(isnull('0', ''), 45, ' ')), @Field_Delimiter, [CapsPay].rpad(isnull(' ', ''), 5, ' '), @Field_Delimiter,
  @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresultfinal.pono, ''), 20, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
  [CapsPay].rpad(isnull(#tresultfinal.tk3_val, ''), 20, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
  [CapsPay].rpad(isnull(#tresultfinal.tk4_val, ''), 20, ' ')),
  @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(RTRIM([CapsPay].rpad(isnull('US', ''), 6, ' '))), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
  @Str_Field_Delimiter_Fbeginend,RTRIM(  [CapsPay].rpad(isnull(#tresultfinal.tk2_val, ''), 20, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, concat('', RTRIM([CapsPay].rpad(isnull(#tresultfinal.check_number, ''), 10, ' '))),
  @Str_Field_Delimiter_Fbeginend
  , @Field_Delimiter, [CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresultfinal.net_pay, 0)), 15, ' '), @Field_Delimiter,
  [CapsPay].rpad(isnull(CASE #tresultfinal.has_direct_deposit
  WHEN 0 THEN
  'FALSE'
  ELSE
  'TRUE '
  END, ''), 9, ' '), @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresultfinal.tk1_val, ''), 15, ' ')), @Str_Field_Delimiter_Fbeginend,
  @Field_Delimiter,
  -- [CapsPay].RPAD(CONVERT(VARCHAR, CONVERT(DECIMAL(9, 6), ISNULL(#tResultFinal.rate,0))),9,' '),@field_delimiter,			
  [CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresultfinal.rate, 0)), 9, ' '), @Field_Delimiter, [CapsPay].rpad(isnull(' ', ''), 6, ' '), @Field_Delimiter,
  [CapsPay].rpad(CONVERT(VARCHAR, isnull(
  #tresultfinal.earnings_units, 0)), 6, ' '), @Field_Delimiter, [CapsPay].rpad(isnull(' ', ''), 6, ' '), @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
  [CapsPay].rpad(isnull(#tresultfinal.ocdesc, ''), 45, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
  [CapsPay].rpad(isnull(
  #tresultfinal.payment_description, ''), 45, ' ')),
  @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresultfinal.employee_address1, ''), 50, ' ')), @Str_Field_Delimiter_Fbeginend,
  @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresultfinal.employee_address2, ''), 50, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
  @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresultfinal.employee_city, ''), 50, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
  [CapsPay].rpad(isnull(#tresultfinal.employee_state, ''), 2, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
  [CapsPay].rpad(SUBSTRING(isnull(
  #tresultfinal.employee_zip, ''), 1, 5), 16, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, (CASE
  WHEN #tresultfinal.check_date IS NULL THEN
  SPACE(8)
  ELSE
  format(#tresultfinal.check_date, 'MM/dd/yy')
  END), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(' ', ''), 6, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
  @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresultfinal.ee_phone1, ''), 20, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
  --	'\n\r'
  --	'\r'
  '')
  FROM   #tresultfinal
  ORDER  BY
  #tresultfinal.invoice_number,
  #tresultfinal.social_security,
  #tresultfinal.work_date,
  #tresultfinal.cattype,
  #tresultfinal.ocdesc,
  #tresultfinal.payment_description;

      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             concat(
             -- @Str_Field_Delimiter_Fbeginend, RTRIM(isnull(#tresult.tk1_val, '')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, 
             @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresult.tk1_val_fringe, ''), 15, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend,
             RTRIM(isnull(#tresult.social_security, '')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, CONVERT(VARCHAR, isnull(#tresult.transaction_amount, 0)), @Field_Delimiter, '0.00',
             @Field_Delimiter,
             @Str_Field_Delimiter_Fbeginend, (CASE
             WHEN #tresult.work_date IS NULL THEN
               SPACE(8)
             ELSE
               format(#tresult.work_date, 'MM/dd/yy')
             END), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(isnull(#tresult.employee_last_name, '')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
             @Str_Field_Delimiter_Fbeginend, RTRIM(isnull(#tresult.employee_first_name, '')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(
             isnull(#tresult.social_security, ''), 11, ' ')),
             @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
             [CapsPay].rpad((CASE
             WHEN #tresult.check_week_ending_date IS NULL THEN
             'WE 0000-'
             ELSE
             concat(isnull(#tresult.fringe_code, ''), ' WE ', format(COALESCE(#tresult.check_week_ending_date, #tresult.week_ending_date), 'MMddyy'), ' ',
             isnull(#tresult.employee_last_name, ''), ' ', isnull(
             #tresult.employee_first_name, ''))
             END), 200, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
             [CapsPay].rpad(RIGHT(RTRIM(LTRIM(isnull(#tresult.invoice_number, ''))), 6), 10, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
             [CapsPay].rpad(
                   isnull('', ''), 45, ' '))
             , @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, RTRIM([CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresult.record_number, 0)), 45, ' ')), @Field_Delimiter, RTRIM(
             [CapsPay].rpad(isnull('0', ''), 45, ' ')), @Field_Delimiter, RTRIM([CapsPay].rpad(isnull('0', ''), 45, ' ')), @Field_Delimiter, [CapsPay].rpad(isnull(' ', ''), 5, ' '), @Field_Delimiter,
             @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresult.pono, ''), 20, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
             [CapsPay].rpad(isnull(#tresult.tk3_val, ''), 20, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM(
             [CapsPay].rpad(isnull(#tresult.tk4_val, ''), 20, ' ')),
             @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull('US', ''), 6, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
			 @Str_Field_Delimiter_Fbeginend, RTRIM(  [CapsPay].rpad(isnull(#tresult.tk2_val, ''), 20, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, concat('', RTRIM([CapsPay].rpad(isnull(#tresult.check_number, ''), 10, ' '))),
             @Str_Field_Delimiter_Fbeginend
             ,
             @Field_Delimiter, [CapsPay].rpad(CONVERT(VARCHAR, isnull(#tresult.net_pay, 0)), 15, ' '), @Field_Delimiter,
             [CapsPay].rpad(isnull(CASE #tresult.has_direct_deposit
             WHEN 0 THEN
             'FALSE'
             ELSE
             'TRUE '
             END, ''), 9, ' '), @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresult.tk1_val_fringe, ''), 15, ' ')), @Str_Field_Delimiter_Fbeginend,
             @Field_Delimiter, [CapsPay].rpad(isnull('0', ''), 9, ' '), @Field_Delimiter, [CapsPay].rpad(isnull(' ', ''), 6, ' '), @Field_Delimiter, [CapsPay].rpad(isnull('0', ''), 6, ' '),
             @Field_Delimiter
             ,
             [CapsPay].rpad(isnull(' ', ''), 6, ' '), @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresult.ocdesc, ''), 45, ' ')), @Str_Field_Delimiter_Fbeginend,
             @Field_Delimiter
             , @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresult.fringe_code, ''), 45, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM
             (
             [CapsPay].rpad(isnull(#tresult.employee_address1, ''), 50, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(
isnull(#tresult.employee_address2,
''), 50, ' ')),
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresult.employee_city, ''), 50, ' ')), @Str_Field_Delimiter_Fbeginend,
@Field_Delimiter,
@Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresult.employee_state, ''), 2, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM (
[CapsPay].rpad(SUBSTRING(isnull(#tresult.employee_zip, ''), 1, 5), 16, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, (CASE
WHEN #tresult.check_date IS NULL THEN
SPACE(8)
ELSE
format(#tresult.check_date, 'MM/dd/yy')
END), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(' ', ''), 6, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
@Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(isnull(#tresult.ee_phone1, ''), 20, ' ')), @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
--	'\n\r'
--	'\r'
'')
FROM   #tresultfringe #tresult
WHERE  #tresult.record_type IN ('Billing', 'Fringe', 'BatchBilling')
ORDER  BY
#tresult.invoice_number,
#tresult.social_security,
#tresult.fringe_code,
#tresult.cattype,
#tresult.tk1_val,
#tresult.work_date,
#tresult.transaction_amount;

INSERT #texport
(record_order,
data_record)
SELECT 4,
concat(@Str_Field_Delimiter_Fbeginend, '30930', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, '0',
@Field_Delimiter, CONVERT(VARCHAR, isnull((isnull(transaction_amount, 0)), 0)), @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, CASE
WHEN check_date IS NULL THEN
SPACE(8)
ELSE
format(check_date, 'MM/dd/yy')
END, @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '',
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '',
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, RTRIM([CapsPay].rpad(RIGHT(RTRIM(LTRIM(isnull((invoice_number), ''))), 6), 10, ' ')),
@Str_Field_Delimiter_Fbeginend,
@Field_Delimiter, @Str_Field_Delimiter_Fbeginend, ' ', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, '0', @Field_Delimiter, '0', @Field_Delimiter, '0', @Field_Delimiter, ' ',
@Field_Delimiter,
@Str_Field_Delimiter_Fbeginend, ' ', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, ' ', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
@Str_Field_Delimiter_Fbeginend, ' ', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, 'US', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, 
@Str_Field_Delimiter_Fbeginend, ' ', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter,
@Str_Field_Delimiter_Fbeginend, '0', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, '0', @Field_Delimiter, 'FALSE', @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, ' ',
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, '0', @Field_Delimiter, ' ', @Field_Delimiter, '0', @Field_Delimiter, ' ', @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '',
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '',
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '',
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '',
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, CASE
WHEN check_date IS NULL THEN
SPACE(8)
ELSE
format(check_date, 'MM/dd/yy')
END, @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @Field_Delimiter, @Str_Field_Delimiter_Fbeginend, '',
@Str_Field_Delimiter_Fbeginend, @Field_Delimiter, '')
FROM   (SELECT MAX(check_week_ending_date) check_week_ending_date,
SUM(transaction_amount) transaction_amount,
MAX(invoice_number) invoice_number,
MAX(check_date) check_date
FROM   (SELECT MAX(#tresultfinal.check_week_ending_date) check_week_ending_date,
SUM(earnings_amount) transaction_amount,
MAX(invoice_number) invoice_number,
MAX(#tresultfinal.check_date) check_date
FROM   #tresultfinal
UNION ALL
SELECT MAX(check_week_ending_date) check_week_ending_date,
SUM(transaction_amount) transaction_amount,
MAX(#tresult.invoice_number) invoice_number,
MAX(#tresult.check_date) check_date
FROM   #tresult
WHERE  #tresult.record_type IN ('Billing', 'Fringe', 'BatchBilling')) t1) t2;

SELECT data_record
FROM   #texport
ORDER  BY
record_order,
rec_id
END


IF OBJECT_ID('tempdb..#tExport1') IS NOT NULL
DROP TABLE #tExport1

IF OBJECT_ID('tempdb..#tresultfringe') IS NOT NULL
DROP TABLE #tresultfringe

IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
DROP TABLE #tresult

IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
DROP TABLE #tresultfinal

IF OBJECT_ID('tempdb..#tResultFringe') IS NOT NULL
DROP TABLE #tresultfringe

IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
DROP TABLE #texport

IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
DROP TABLE #tworking

IF OBJECT_ID('tempdb..#tPayments') IS NOT NULL
DROP TABLE #tpayments

IF OBJECT_ID('tempdb..#tmpKeys3') IS NOT NULL
DROP TABLE #tmpkeys3

IF OBJECT_ID('tempdb..#tDirectDeposit') IS NOT NULL
DROP TABLE #tdirectdeposit
END
GO
GRANT EXECUTE ON  [CapsPay].[rp_cost_code_export_telemax4] TO [db_executor]
GO
