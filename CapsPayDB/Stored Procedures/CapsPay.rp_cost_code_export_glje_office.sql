SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_glje_office] @P_Invoice_Number_From BIGINT,
                                                          @P_Invoice_Number_To   BIGINT,
                                                          @P_Rpt_Format          VARCHAR(50),
                                                          @P_User_Id             BIGINT,
                                                          @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      --
      --Test Case
      --
      /*


      EXEC [CapsPay].[rp_cost_code_export_glje_office] @P_Invoice_Number_From = '1000808456',
                                                         @P_Invoice_Number_To = '1000808456'  ,
                                                         @P_Rpt_Format       = 'CSV',
                                                         @P_User_Id         =  707,
                                                         @P_Eor_Id          = 1
      

      
      EXEC [CapsPay].[rp_cost_code_export_glje_office] @P_Invoice_Number_From = '1000788922',
                                                         @P_Invoice_Number_To = '1000788922'  ,
                                                         @P_Rpt_Format       = 'CSV',
                                                         @P_User_Id         =  707,
                                                         @P_Eor_Id          = 1
      tax_type_id = 5066, New York MCTMT Tax
      */
      DECLARE @Spacing VARCHAR(8000);
      DECLARE @Field_Delimiter VARCHAR(8000);
	  DECLARE @Text_Field_Begin VARCHAR(8000);
	  DECLARE @Text_Field_End  VARCHAR(8000);

      DECLARE @Username VARCHAR(8000);

      IF UPPER(@P_Rpt_Format) = 'CSV'
	  BEGIN
        SET @Field_Delimiter =','
		SET @Text_Field_Begin = '"'
		SET @Text_Field_End = '",'
	  END
      ELSE
	  BEGIN
        SET @Field_Delimiter = ''
		SET @Text_Field_Begin = ''
		SET @Text_Field_End = ''
	  END


      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult;

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal;

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      IF OBJECT_ID('tempdb..#tmpTK') IS NOT NULL
        DROP TABLE #tmptk;

      IF OBJECT_ID('tempdb..#tmpTK1') IS NOT NULL
        DROP TABLE #tmptk1;

      IF OBJECT_ID('tempdb..#t_cost_codes') IS NOT NULL
        DROP TABLE #t_cost_codes;

      IF OBJECT_ID('tempdb..#t_cost_group') IS NOT NULL
        DROP TABLE #t_cost_group;

      IF OBJECT_ID('tempdb..#tcostcodes') IS NOT NULL
        DROP TABLE #tcostcodes;

      IF OBJECT_ID('tempdb..#tcostcodes_tcd') IS NOT NULL
        DROP TABLE #tcostcodes_tcd;

      SET @Spacing =68;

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
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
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
           work_state                VARCHAR(20),
		   occupation                VARCHAR(250),
		   employee_last_name        VARCHAR(45),
           line_no					 BIGINT IDENTITY NOT NULL
       )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(MAX),
           line_amount  DECIMAL(18, 2),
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
           work_state                VARCHAR(20),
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
           occupation                VARCHAR(250),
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
           costdesc                  VARCHAR(250),
           empyco                    VARCHAR(100),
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
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATE,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag TINYINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(40),
           is_holiday                INT,
           is_vacation               INT,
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


      SET @Username = (SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                       FROM   Capspay.Sys_Security_User
                       WHERE  is_deleted = 0
                              AND security_user_id = @P_User_Id)

      EXECUTE Capspay.rp_stt_cost_code_export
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

      UPDATE #tworking
      SET    #tworking.is_vacation = pt.is_vacation,
             #tworking.is_holiday = pt.is_holiday,
             #tworking.overhead_type_description = CASE
                                                     WHEN LEN(RTRIM(overhead_type_description)) = 0 THEN
                                                       LEFT(pt.description, 40)
                                                     ELSE
                                                       #tworking.overhead_type_description
                                                   END
      FROM   #tworking
             JOIN Capspay.Pr_Pay_Type pt ON #tworking.idpay_type = pt.pay_type_id
                                            AND pt.is_deleted = 0


      UPDATE #tworking
      SET    record_type = CASE
                             WHEN is_vacation = 1
                                  AND fringe_code IS NULL THEN
                               'Vacation Payout'
                             WHEN is_holiday = 1
                                  AND fringe_code IS NULL THEN
                               'Holiday Payout'
                             ELSE
                               record_type
                           END;


	  UPDATE #tworking SET tk2_val = '60050' WHERE record_type = 'earnings' AND ISNULL(tk2_val, '') = '' AND is_regular_pay = 1
	  UPDATE #tworking SET tk2_val = '60051' WHERE record_type = 'earnings' AND ISNULL(tk2_val, '') = '' AND is_ot_pay = 1 AND overhead_type_description IN('OVERTIME', 'TIME-AND-ONE-HALF');
	  UPDATE #tworking SET tk2_val = '60052' WHERE record_type = 'earnings' AND ISNULL(tk2_val, '') = '' AND is_ot_pay = 1 AND overhead_type_description = 'DOUBLE-TIME';
	  UPDATE #tworking SET tk2_val = '600543' WHERE record_type = 'earnings' AND ISNULL(tk2_val, '') = '' AND overhead_type_description = 'MEAL PENALTY';

	  UPDATE #tworking SET tk2_val = '60150' WHERE record_type = 'billing' AND ISNULL(tk2_val, '') = '' AND fringe_code = 'FICA'
	  UPDATE #tworking SET tk2_val = '60151' WHERE record_type = 'billing' AND ISNULL(tk2_val, '') = '' AND fringe_code = 'MED'
	  UPDATE #tworking SET tk2_val = '60152' WHERE record_type = 'billing' AND ISNULL(tk2_val, '') = '' AND fringe_code = 'FUI'
	  UPDATE #tworking SET tk2_val = '60153' WHERE record_type = 'billing' AND ISNULL(tk2_val, '') = '' AND fringe_code = 'SUI'
	  UPDATE #tworking SET tk2_val = '60554' WHERE record_type = 'billing' AND ISNULL(tk2_val, '') = '' AND fringe_code = 'WC'
	  UPDATE #tworking SET tk2_val = '60158' WHERE record_type = 'billing' AND ISNULL(tk2_val, '') = '' AND overhead_type = 'HAND'


      UPDATE #tworking
      SET    work_date = check_date
      WHERE  work_date IS NULL;

      UPDATE #tworking
      SET    week_ending_date = check_date
      WHERE  week_ending_date IS NULL;

	  UPDATE #tworking 
	  SET #tworking.Occupation = LEFT(ISNULL(occ.Description, ''), 250)
	  FROM #tworking JOIN Capspay.Hg_Schedule_Occupation occ
	  on #tworking.idscheduleoccupation = occ.Schedule_Occupation_Id;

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
                   work_state,
				   occupation,
				   employee_last_name)
      SELECT record_type,
             invoice_number,
             invoice_date,
             work_date,
             po_number,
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
             isnull(earnings_amount, 0) AS earnings_amount,
             check_number,
             check_date,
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
             week_ending_date,
             work_state,
			 occupation,
			 employee_last_name
      FROM   #tworking
	  ORDER BY invoice_date, invoice_number, employee_last_name, employee_first_name, social_security, tk1_val, tk2_val, tk3_val, tk4_val, tk5_val, tk6_val, tk7_val, tk8_val, tk9_val, tk10_val, tk1_val_fringe, record_type, fringe_code;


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
                   work_state,
				   occupation,
				   employee_last_name)
      SELECT 'Invoice Total',
             MAX(invoice_number),
             MAX(invoice_date),
             MAX(work_date),
             MAX(po_number) as po_number,
             '' AS cattype,
             '' AS tk1_val,
             '19911' AS tk2_val,
             '' AS tk3_val,
             '' AS tk4_val,
             '' AS tk5_val,
             '' AS tk6_val,
             '' AS tk7_val,
             '' AS tk8_val,
             '' AS tk9_val,
             '' AS tk10_val,
             '' AS tk1_val_fringe,
             '' AS fringe_code,
             '' AS social_security,
             '' AS formatted_social_security,
             '' AS masked_social_security,
             '' AS employee_name,
			 0.00 as earnings_units,
             0.00 as rate,
             SUM(isnull(transaction_amount, 0)) AS transaction_amount,
             SUM(isnull(overtime_amount, 0)) AS overtime_amount,
             SUM(isnull(earnings_amount, 0)) AS earnings_amount,
             '' AS check_number,
             MAX(check_date) AS check_date,
             '' AS employee_address1,
             '' AS employee_address2,
             '' AS employee_city,
             '' AS employee_state,
             '' AS employee_zip,
             SUM(isnull(fica, 0)) AS fica,
             SUM(isnull(medicare, 0)) AS medicare,
             SUM(isnull(fui, 0)) AS fui,
             SUM(isnull(sui, 0)) AS sui,
             SUM(isnull(wc, 0)) AS wc,
             SUM(isnull(handling_fee, 0)) AS phw,
             SUM(isnull(phw, 0)) AS phw,
             MAX(week_ending_date) AS week_ending_date,
             MAX(work_state) AS work_state,
			 '' AS occupation,
			 '' AS employee_last_name
      FROM   #tworking
	  



      ALTER TABLE #tresult
        ADD is_negative_line SMALLINT DEFAULT 1;

      UPDATE #tresult
      SET    is_negative_line = 1

      UPDATE #tresult
      SET    fringe_code = 'DEDUCTION'
      WHERE  isnull(fringe_code, '') = '';


		INSERT INTO #texport (data_record)
		SELECT
			CONCAT(
			@Text_Field_Begin,
			'DONOTIMPORT', 
			@Text_Field_End,
			@Text_Field_Begin,
			'JOURNAL',
			@Text_Field_End,
			@Text_Field_Begin,
			 'DATE',	
			@Text_Field_End,
			@Text_Field_Begin,
			'DESCRIPTION',	
			@Text_Field_End,
			@Text_Field_Begin,
			'REFERENCE_NO',	
			@Text_Field_End,
			@Text_Field_Begin,
			'LINE_NO',	
			@Text_Field_End,
			@Text_Field_Begin,
			'GLENTRY_PROJECTID',	
			@Text_Field_End,
			@Text_Field_Begin,
			'ACCT_NO',	
			@Text_Field_End,
			@Text_Field_Begin,
			'LOCATION_ID',	
			@Text_Field_End,
			@Text_Field_Begin,
			'DEPT_ID',
			@Text_Field_End,
			@Text_Field_Begin,
			'GLDIMREPORTING_LOCATION',	
			@Text_Field_End,
			@Text_Field_Begin,
			'GLDIMCLIENT',	
			@Text_Field_End,
			@Text_Field_Begin,
			'GLDIMREPORTING_UNIT',	
			@Text_Field_End,
			@Text_Field_Begin,
			'GLDIMARRANGEMENT',
			@Text_Field_End,
			@Text_Field_Begin,
			'GLENTRY_VENDORID',	
			@Text_Field_End,
			@Text_Field_Begin,
			'GLENTRY_EMPLOYEEID',	
			@Text_Field_End,
			@Text_Field_Begin,
			'GLENTRY_CLASSID',
			@Text_Field_End,
			@Text_Field_Begin,	
			'MEMO',	
			@Text_Field_End,
			@Text_Field_Begin,
			'DOCUMENT',	
			@Text_Field_End,
			@Text_Field_Begin,
			'DEBIT',	
			@Text_Field_End,
			@Text_Field_Begin,
			'CREDIT',	
			@Text_Field_End,
			@Text_Field_Begin,
			'STATE',	
			@Text_Field_End,
			@Text_Field_Begin,
			'Employee Name',
			@Text_Field_End,	
			@Text_Field_Begin,
			'Employee SSN',	
			@Text_Field_End,
			@Text_Field_Begin,
			'Employee Title',
			@Text_Field_End,
			@Text_Field_Begin,	
			'Employee Address Line 1',	
			@Text_Field_End,
			@Text_Field_Begin,
			'Employee Address Line 2',	
			@Text_Field_End,
			@Text_Field_Begin,
			'Employee City',
			@Text_Field_End,	
			@Text_Field_Begin,
			'Employee State', 
			@Text_Field_End,
			@Text_Field_Begin, 
			'Employee State Zip',
			@Text_Field_Begin
			)
		INSERT INTO #texport (data_record)
		SELECT 
			CONCAT(
			@Text_Field_Begin,
			LEFT('', 1),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT('CPJA', 4),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(FORMAT(invoice_date, 'MM/dd/yyyy'), 24),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT('CAPS Office Services Payroll', 80),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(CONVERT(VARCHAR(20), ISNULL(invoice_number, 0)), 20),
			@Text_Field_End,
			LEFT(CONVERT(VARCHAR(20), ISNULL(line_no, 0)), 20),
			@Field_Delimiter,
			@Text_Field_Begin,
			LEFT(ISNULL(pono, SPACE(24)), 24), 
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(ISNULL(tk2_val, SPACE(20)), 20),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(ISNULL(tk3_val, SPACE(20)), 20),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(ISNULL(tk4_val, SPACE(20)), 20),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(ISNULL(tk5_val, SPACE(20)), 20),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(ISNULL(tk6_val, SPACE(20)), 20),	
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(ISNULL(tk7_val, SPACE(20)), 20),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(ISNULL(tk8_val, SPACE(20)), 20),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT('NEWCAP001', 20),	
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(CONCAT(ISNULL(employee_last_name, ''), RIGHT(ISNULL(social_security, '0000'), 4)), 20),
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(CASE WHEN record_type IN ('Earnings', 'Fringe') THEN COALESCE(tk1_val_fringe, tk1_val, '') ELSE COALESCE(tk1_val, '') END, 20),
			@Text_Field_End,
			@Text_Field_Begin,
			CASE WHEN record_type IN ('Invoice Total') THEN
				LEFT(CONCAT('CAPS Office Services Payroll', ' ', CONVERT(VARCHAR(20), ISNULL(invoice_number, 0))), 1000)
			ELSE
				LEFT(CONCAT(ISNULL(employee_name, ''), ' ', 'SSN:', RIGHT(ISNULL(social_security, '0000'), 4), ' ', 'CAPS Office Services Payroll', ' ', CONVERT(VARCHAR(20), ISNULL(invoice_number, 0)), ' ', occupation), 1000)
			END,
			@Text_Field_End,
			@Text_Field_Begin,
			LEFT(CONVERT(VARCHAR(30), ISNULL(check_number, 0)), 30),	
			@Text_Field_End,
			CASE WHEN record_type IN ('Invoice Total') THEN 0 ELSE ISNULL(transaction_amount, 0) END,	
			@Field_Delimiter,
			CASE WHEN record_type IN ('Invoice Total') THEN transaction_amount ELSE 0.00 END,
			@Field_Delimiter,
			@Text_Field_Begin,
			LEFT('Draft', 6),	
			@Text_Field_End,
			@Text_Field_Begin,
			employee_name,	
			@Text_Field_End,
			@Text_Field_Begin,
			formatted_social_security,	
			@Text_Field_End,
			@Text_Field_Begin,
			occupation,	
			@Text_Field_End,
			@Text_Field_Begin,
			employee_address1,	
			@Text_Field_End,
			@Text_Field_Begin,
			employee_address2,	
			@Text_Field_End,
			@Text_Field_Begin,
			employee_city,	
			@Text_Field_End,
			@Text_Field_Begin,
			employee_state, 
			@Text_Field_End,
			@Text_Field_Begin,
			employee_zip,
			@Text_Field_Begin)
		FROM #tresult
		ORDER BY line_no;

		SELECT data_record FROM #texport ORDER BY rec_id;

      IF OBJECT_ID('tempdb..#tmpTK') IS NOT NULL
        DROP TABLE #tmptk;

      IF OBJECT_ID('tempdb..#tmpTK1') IS NOT NULL
        DROP TABLE #tmptk1;

      IF OBJECT_ID('tempdb..#t_cost_codes') IS NOT NULL
        DROP TABLE #t_cost_codes;

      IF OBJECT_ID('tempdb..#t_cost_group') IS NOT NULL
        DROP TABLE #t_cost_group;

      IF OBJECT_ID('tempdb..#tcostcodes') IS NOT NULL
        DROP TABLE #tcostcodes;
  END 
