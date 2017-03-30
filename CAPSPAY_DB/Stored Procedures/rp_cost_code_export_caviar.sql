SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER OFF
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_caviar] @P_Invoice_Number_From VARCHAR(50),
                                                   @P_Invoice_Number_To   VARCHAR(50),
                                                   @P_Rpt_Format       VARCHAR(50),
                                                   @P_User_Id       BIGINT,
                                                   @P_Eor_Id          BIGINT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

/*
	EXEC [CapsPay].[rp_cost_code_export_caviar] @P_Invoice_Number_From = '1000665093',
	@P_Invoice_Number_To  = '1000665093',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id = 1; 

*/
      DECLARE @Swgv_Field_Delimiter VARCHAR(20)
      DECLARE @Swgv_Username VARCHAR(100)
      DECLARE @Swgv_Detline VARCHAR(8000);

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultClone') IS NOT NULL
        DROP TABLE #tresultclone

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tresultearnings

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tresultfringes

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      CREATE TABLE #tresult
        (
           record_type               VARCHAR(50),
           invoice_number            VARCHAR(255),
           invoice_date              DATETIME,
           work_date                 DATETIME,
           pono                      VARCHAR(20),
           tk1_val                   VARCHAR(15),
           tk2_val                   VARCHAR(15),
           tk3_val                   VARCHAR(15),
           tk4_val                   VARCHAR(15),
           tk5_val                   VARCHAR(15),
           tk6_val                   VARCHAR(15),
           tk7_val                   VARCHAR(15),
           tk8_val                   VARCHAR(15),
           tk9_val                   VARCHAR(15),
           tk10_val                  VARCHAR(15),
           tk1_val_fringe            VARCHAR(20),
           tk1                       VARCHAR(20),
           fringe_code               VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           ideor_employee            BIGINT,
           employee_name             VARCHAR(100),
           occupation                VARCHAR(50),
           idclient                  BIGINT,
           am_customer_num           VARCHAR(15),
           earnings_units            DECIMAL(18, 2) DEFAULT 0,
           rate                      DECIMAL(20, 6),
           transaction_amount        DECIMAL(18, 2),
           overtime_amount           DECIMAL(18, 2) DEFAULT 0,
           earnings_amount           DECIMAL(18, 2) DEFAULT 0,
           vacation                  DECIMAL(18, 2) DEFAULT 0,
           holiday                   DECIMAL(18, 2) DEFAULT 0,
           check_number              INT,
           check_date                DATETIME,
           check_week_ending_date    DATETIME,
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
           week_ending_date          DATETIME,
           original_week_ending_date DATETIME,
           fringe_section_category   VARCHAR(50),
           cattype                   VARCHAR(10),
		   employee_phone			 VARCHAR(20),
		   employee_birthdate        DATETIME,
		   class_abs                 INT,
		   class_flag                CHAR(1),
		   transaction_amount_abs	 DECIMAL(18, 2),
		   transaction_amount_flag   CHAR(1),
		   earnings_units_abs        DECIMAL(18, 2),
		   earnings_units_flag       CHAR(1),
		   rate_abs                  DECIMAL(18, 2),
		   rate_flag                 CHAR(1),
		   transaction_amount_2_abs	 DECIMAL(18, 2),
		   transaction_amount_2_flag CHAR(1),
        )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(1000),
           PRIMARY KEY(rec_id)
        );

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
           invoice_date              DATETIME,
           work_date                 DATETIME,
           original_work_date        DATETIME,
           idcost_code               BIGINT,
           idcost_group              BIGINT,
           idcat_type                BIGINT,
           idfee_type                BIGINT,
           cost_code                 VARCHAR(100),
           tk1_val                   VARCHAR(15),
           tk2_val                   VARCHAR(15),
           tk3_val                   VARCHAR(15),
           tk4_val                   VARCHAR(15),
           tk5_val                   VARCHAR(15),
           tk6_val                   VARCHAR(15),
           tk7_val                   VARCHAR(15),
           tk8_val                   VARCHAR(15),
           tk9_val                   VARCHAR(15),
           tk10_val                  VARCHAR(15),
           tk1_val_fringe            VARCHAR(20),
           idscheduleoccupation      VARCHAR(15),
           occupation                VARCHAR(50),
           idunionlocal              BIGINT,
           union_name                VARCHAR(50),
           is_corp                   SMALLINT,
           employee_first_name       VARCHAR(45),
           employee_last_name        VARCHAR(45),
           employee_middle_initial   VARCHAR(2),
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           idpay_type                BIGINT,
           pay_type                  VARCHAR(20),
           is_regular_pay            SMALLINT,
           is_ot_pay                 SMALLINT,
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
           check_date                DATETIME,
           check_week_ending_date    DATETIME,
           employee_address1         VARCHAR(40),
           employee_address2         VARCHAR(40),
           employee_city             VARCHAR(30),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATETIME,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag SMALLINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(40),
           PRIMARY KEY(recid)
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

      IF UPPER(@P_Rpt_Format) = 'CSV'
        SET @Swgv_Field_Delimiter = CHAR(9);
      ELSE
        SET @Swgv_Field_Delimiter = CHAR(9);

      SET @Swgv_Username = (SELECT concat(isnull((first_name), ''), ' ', isnull((last_name), ''))
                            FROM   [CapsPay].Sys_Security_User
                            WHERE  Is_deleted = 0
                                   AND Security_User_Id = @P_User_Id)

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



	  /* Caviar fix to remove the leading "C" from the job number: "CO-12345" to match the format Entertainment Partners used */
	  UPDATE #tworking SET po_number = SUBSTRING(po_number, 2, LEN(po_number)) WHERE LEFT(po_number, 1) = 'C' AND SUBSTRING(po_number, 3, 1) = '-';

      INSERT INTO #tresult
                  (record_type,
                   invoice_number,
                   invoice_date,
                   work_date,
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
                   tk1_val_fringe,
                   tk1,
                   fringe_code,
                   social_security,
                   formatted_social_security,
                   masked_social_security,
                   ideor_employee,
                   employee_name,
                   occupation,
                   idclient,
                   am_customer_num,
                   earnings_units,
                   rate,
                   transaction_amount,
                   overtime_amount,
                   earnings_amount,
                   vacation,
                   holiday,
                   check_number,
                   check_date,
                   check_week_ending_date,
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
                   original_week_ending_date,
                   fringe_section_category,
                   cattype,
				   class_abs,
				   class_flag,
				   transaction_amount_abs,
				   transaction_amount_flag,
				   earnings_units_abs,
				   earnings_units_flag,
				   rate_abs,
				   rate_flag,
				   transaction_amount_2_abs,
				   transaction_amount_2_flag)
      SELECT    record_type,
                invoice_number,
                invoice_date,
                work_date,
                po_number,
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
                (CASE
                   WHEN record_type = 'earnings' THEN
                     isnull((tk1_val), '')
                   ELSE
                     isnull((tk1_val_fringe), '')
                 END) AS tk1,
                fringe_code,
                social_security,
                SUBSTRING(formatted_social_security+SPACE(11), 1, 7) + 'xxxx',
                masked_social_security,
                idEor_employee,
                employee_name,
                occupation,
                Cl_Client.Client_Id,
                Cl_Client.am_customer_num,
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
                isnull(vacation, 0) AS vacation,
                isnull(holiday, 0) AS holiday,
                check_number,
                check_date,
                check_week_ending_date,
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
                week_ending_date AS original_week_ending_date,
                (CASE
                   WHEN isnull((record_type), '') = 'Earnings' THEN
                     ''
                   WHEN isnull(handling_fee, 0) <> 0 THEN
                     'HANDLING FEES'
                   WHEN (isnull(fica, 0) = 0
                         AND isnull(medicare, 0) = 0
                         AND isnull(fui, 0) = 0
                         AND isnull(sui, 0) = 0
                         AND isnull(wc, 0) = 0
                         AND isnull(phw, 0) = 0) THEN
                     'FRINGES'
                   ELSE
                     'PAYROLL FRINGES'
                 END) AS fringe_section_category,
                isnull(cattype, ' '),
			    CASE WHEN overtime_amount > 0 THEN 0 ELSE 1 END,
				' ',
				ABS(ISNULL(transaction_amount, 0)),
				CASE WHEN ISNULL(transaction_amount, 0) < 0 THEN '}' ELSE '0' END,
				ABS(ISNULL(earnings_units, 0)),
				CASE WHEN ISNULL(earnings_units, 0) < 0 THEN '}' ELSE '0' END,
				ABS(ISNULL(rate, 0)),
				CASE WHEN ISNULL(rate, 0) < 0 THEN '}' ELSE '0' END,
				ABS(ISNULL(transaction_amount, 0)),
				CASE WHEN ISNULL(transaction_amount, 0) < 0 THEN '}' ELSE '0' END
      FROM      #tworking
      LEFT JOIN Cl_Client ON Cl_Client.Client_Id = #tworking.idclient;

	  -- ALTER TABLE #tresult ADD employee_phone CHAR(20);
	  -- ALTER TABLE #tresult ADD employee_birthdate DATETIME;

	  UPDATE #tresult 
	  SET #tresult.employee_phone = ISNULL(eem.Phone1, SPACE(15)), 
		#tresult.employee_birthdate = eem.Birth_Date
	  FROM #tresult
	  JOIN capspay.eo_eor_employee ee
			on #tresult.ideor_employee = ee.eor_employee_id
			and ee.is_deleted = 0
	  JOIN capspay.eo_eor_employee_master eem
		on ee.eor_employee_master_id = eem.eor_employee_master_id;


      SELECT *
      INTO   #tresultclone
      FROM   #tresult

      -- Assign Rate for Billing records
      UPDATE #tresult
      SET    rate = clone.rate
      FROM   #tresult
             INNER JOIN(SELECT ideor_employee,
                               work_date,
                               tk1_val,
                               MAX(rate) AS rate
                        FROM   #tresultclone
                        WHERE  record_type = 'Earnings'
                        GROUP  BY
                         ideor_employee,
                         work_date,
                         tk1_val) clone ON clone.ideor_employee = #tresult.ideor_employee
                                           AND clone.work_date = #tresult.work_date
                                           AND clone.tk1_val = #tresult.tk1_val
      WHERE  record_type = 'Billing'

      SELECT invoice_number,
             invoice_date,
             pono,
             idclient,
             am_customer_num,
             tk1,
             social_security,
             formatted_social_security,
             masked_social_security,
             employee_name,
             occupation,
             SUM(transaction_amount) AS transaction_amount,
             SUM(earnings_amount) AS earnings_amount,
             check_number,
             check_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             fringe_section_category,
             cattype,
			 MIN(ISNULL(rate, 0.00)) as rate,
			 employee_phone,
			 employee_birthdate,
			 max(class_abs) as class_abs,
			 max(class_flag) as class_flag,
			 sum(earnings_units) as earnings_units,
			 sum(transaction_amount_abs) as transaction_amount_abs,
			 max(transaction_amount_flag) as transaction_amount_flag,
			 sum(earnings_units_abs) earnings_units_abs,
			 MAX(earnings_units_flag) as earnings_units_flag,
			 MAX(rate_abs) as rate_abs,
			 MAX(rate_flag) as rate_flag,
			 SUM(transaction_amount_2_abs) transaction_amount_2_abs,
			 MAX(transaction_amount_2_flag) transaction_amount_2_flag,
			 work_date
      INTO   #tresultearnings
      FROM   #tresult
      WHERE  record_type = 'Earnings'
      GROUP  BY
        invoice_number,
        invoice_date,
        pono,
        idclient,
        am_customer_num,
        tk1,
        social_security,
        formatted_social_security,
        masked_social_security,
        employee_name,
        occupation,
        check_number,
        check_date,
        employee_address1,
        employee_address2,
        employee_city,
        employee_state,
        employee_zip,
        fringe_section_category,
        cattype,
		rate,
		employee_phone,
		employee_birthdate,
		work_date;

      SELECT invoice_number,
             invoice_date,
             pono,
             idclient,
             am_customer_num,
             tk1,
             social_security,
             formatted_social_security,
             masked_social_security,
             fringe_section_category,
             SUM(transaction_amount) AS transaction_amount,
             check_number,
             check_date,
             cattype,
             occupation,
             employee_name,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
			 MIN(ISNULL(rate, 0.00)) as rate,
			 employee_phone,
			 employee_birthdate,
			 max(class_abs) as class_abs,
			 max(class_flag) as class_flag,
			 sum(earnings_units) as earnings_units,
			 sum(transaction_amount_abs) as transaction_amount_abs,
			 max(transaction_amount_flag) as transaction_amount_flag,
			 sum(earnings_units_abs) earnings_units_abs,
			 MAX(earnings_units_flag) as earnings_units_flag,
			 MAX(rate_abs) as rate_abs,
			 MAX(rate_flag) as rate_flag,
			 SUM(transaction_amount_2_abs) transaction_amount_2_abs,
			 MAX(transaction_amount_2_flag) transaction_amount_2_flag,
			 work_date
      INTO   #tresultfringes
      FROM   #tresult
      WHERE  isnull((record_type), '') <> 'Earnings'
      GROUP  BY
			 invoice_number,
             invoice_date,
             pono,
             idclient,
             am_customer_num,
             tk1,
             social_security,
             formatted_social_security,
             masked_social_security,
             fringe_section_category,
             check_number,
             check_date,
             cattype,
             occupation,
             employee_name,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
			 employee_phone,
			 employee_birthdate,
			 work_date

	  ALTER TABLE #tresultearnings ADD transaction_cents CHAR(1);
	  ALTER TABLE #tresultfringes ADD transaction_cents CHAR(1);
	  UPDATE #tresultearnings SET transaction_cents = ISNULL(RIGHT(FORMAT(transaction_amount, '###,###,##0.00'), 1), 0)
	  UPDATE #tresultfringes SET transaction_cents = ISNULL(RIGHT(FORMAT(transaction_amount, '###,###,##0.00'), 1), 0)

	  UPDATE #tresultearnings SET transaction_amount_flag = transaction_cents;
	  UPDATE #tresultfringes  SET transaction_amount_flag = transaction_cents;


	  UPDATE #tresultearnings 
	  SET transaction_amount_flag = 
		CASE 
			WHEN transaction_cents = 0 THEN '}'
			WHEN transaction_cents = 1 THEN 'J'
			WHEN transaction_cents = 2 THEN 'K'
			WHEN transaction_cents = 3 THEN 'L'
			WHEN transaction_cents = 4 THEN 'M'
			WHEN transaction_cents = 5 THEN 'N'
			WHEN transaction_cents = 6 THEN 'O'
			WHEN transaction_cents = 7 THEN 'P'
			WHEN transaction_cents = 8 THEN 'Q'
			WHEN transaction_cents = 9 THEN 'R'
		END
	  WHERE transaction_amount < 0;

	  UPDATE #tresultfringes
	  SET transaction_amount_flag = 
		CASE 
			WHEN transaction_cents = 0 THEN '}'
			WHEN transaction_cents = 1 THEN 'J'
			WHEN transaction_cents = 2 THEN 'K'
			WHEN transaction_cents = 3 THEN 'L'
			WHEN transaction_cents = 4 THEN 'M'
			WHEN transaction_cents = 5 THEN 'N'
			WHEN transaction_cents = 6 THEN 'O'
			WHEN transaction_cents = 7 THEN 'P'
			WHEN transaction_cents = 8 THEN 'Q'
			WHEN transaction_cents = 9 THEN 'R'
		END
	  WHERE transaction_amount < 0;

      SET @Swgv_Detline = '\t'; -- CAST(0 AS VARCHAR(8000))
      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat(
			 '"',
			 LEFT(isnull(#tresultearnings.invoice_number, SPACE(10)) + SPACE(10), 10),
			 (CASE
             WHEN #tresultearnings.work_date IS NULL THEN
               SPACE(8)
             ELSE
               LEFT(CONVERT(VARCHAR, #tresultearnings.work_date, 1)+SPACE(8), 8)
             END), 
			 SUBSTRING(ISNULL(#tresultearnings.pono, '')+SPACE(10), 1, 7),
			 SUBSTRING(CONCAT(isnull(#tresultearnings.cattype, ' '), SPACE(10)), 1, 1), 
			 ': ',
			 substring(CONCAT(isnull(#tresultearnings.occupation, ''), SPACE(30)), 1, 7), 
			 '12',
			 RIGHT('0000' + isnull((#tresultearnings.tk1), '0000') , 4),
			 SUBSTRING(isnull((#tresultearnings.formatted_social_security), SPACE(11)), 1, 11),
			substring(isnull(CONVERT(VARCHAR, #tresultearnings.employee_name), SPACE(25))+SPACE(25), 1, 25),
			'00010',
			CASE WHEN isnull(#tresultearnings.transaction_amount, 0) < 0 THEN '}' ELSE '' END,
			/*  SELECT SUBSTRING(FORMAT(ISNULL(80000000, 0), '00000'), 1, 5)  
			 SELECT SUBSTRING(FORMAT(ISNULL(-80000000, 0), '00000'), 1, 5)  
				SELECT SUBSTRING(FORMAT(ISNULL(0, 0), '00000'), 1, 5)  
				SELECT SUBSTRING(FORMAT(ISNULL(NULL, 0), '00000'), 1, 5)  
				SELECT CONVERT(VARCHAR(20), ISNULL(40.0, 0))
				SELECT RIGHT(CONCAT('00000000', REPLACE(FORMAT(ISNULL(40.255, 0), '000000000000.00'), '.', '')), 8)
			*/
			-- SUBSTRING(CONVERT(VARCHAR(20), ISNULL(#tresultearnings.earnings_units, 0)), 1, 8),
			RIGHT(CONCAT('00000000', REPLACE(FORMAT(ISNULL(#tresultearnings.earnings_units, 0), '000000000000.00'), '.', '')), 7),
			CASE WHEN isnull(#tresultearnings.transaction_amount, 0) < 0 THEN '}' ELSE '' END,
			SUBSTRING(CONCAT(CONVERT(VARCHAR(20), ISNULL(#tresultearnings.rate, 0)), '/HR', SPACE(15)), 1, 8),
			CASE WHEN isnull(#tresultearnings.transaction_amount, 0) < 0 THEN '}' ELSE '' END,
			'000000000',
		    CASE WHEN isnull(#tresultearnings.transaction_amount, 0) < 0 THEN '}' ELSE '0' END,
			-- SUBSTRING(FORMAT(isnull(#tresultearnings.transaction_amount, 0), '00000000'), 1, 9), 
			RIGHT(CONCAT('0000000000', REPLACE(FORMAT(ISNULL(#tresultearnings.transaction_amount, 0), '000000000000.00'), '.', '')), 9),
			CASE WHEN isnull(#tresultearnings.transaction_amount, 0) < 0 THEN '}' ELSE '' END,
			RIGHT('0000000000' + isnull(CONVERT(VARCHAR, #tresultearnings.check_number), ''), 10), 
			 (CASE                                                                                                                                                                                            
				WHEN
					#tresultearnings.check_date IS NULL THEN SPACE(8)
				ELSE format(#tresultearnings.check_date, 'MM/dd/yy')
             END), 
			 SUBSTRING(isnull((#tresultearnings.employee_address1), SPACE(50)) + SPACE(50), 1, 50), 
			 SUBSTRING(isnull((#tresultearnings.employee_address2), SPACE(50)) + SPACE(50), 1, 50), 
			 SUBSTRING(isnull((#tresultearnings.employee_city), SPACE(50)) + SPACE(50), 1, 50), 
			 SUBSTRING(isnull((#tresultearnings.employee_state), SPACE(2)) + SPACE(2), 1, 2), 
             SUBSTRING(LEFT(isnull(#tresultearnings.employee_zip, SPACE(15)), 5) + SPACE(15), 1, 15), 
			 SPACE(31),
			 SUBSTRING(isnull((#tresultearnings.employee_phone), SPACE(16)) + SPACE(16), 1, 16), 
			 SUBSTRING(convert(char(4), isnull((YEAR(#tresultearnings.employee_birthdate)), SPACE(4))) + SPACE(4), 1, 4), 
			 SPACE(160),
			 '"')
      FROM   #tresultearnings
      ORDER  BY
        #tresultearnings.invoice_number,
        #tresultearnings.fringe_section_category,
        #tresultearnings.social_security,
        #tresultearnings.tk1,
		#tresultearnings.work_date

      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             concat(
			 '"',
			 LEFT(isnull(#tresultfringes.invoice_number, SPACE(10)) + SPACE(10), 10),
			 (CASE
             WHEN #tresultfringes.work_date IS NULL THEN
               SPACE(8)
             ELSE
               LEFT(CONVERT(VARCHAR, #tresultfringes.work_date, 1)+SPACE(8), 8)
             END), 
			 SUBSTRING(CONCAT(ISNULL(#tresultfringes.pono, ''), SPACE(10)), 1, 7),
			 SUBSTRING(CONCAT(isnull(#tresultfringes.cattype, ' '), SPACE(10)), 1, 1), 
			 ': ',
			 substring(CONCAT(isnull(#tresultfringes.occupation, ''), SPACE(30)), 1, 7), 
			 '12',
			 RIGHT('0000' + isnull((#tresultfringes.tk1), '0000') , 4),
			SUBSTRING(isnull((#tresultfringes.formatted_social_security), SPACE(11)), 1, 11),
			SUBSTRING(isnull(CONVERT(VARCHAR, #tresultfringes.employee_name), SPACE(25)) + SPACE(25), 1, 25),
			'00010',
			CASE WHEN isnull(#tresultfringes.transaction_amount, 0) < 0 THEN '}' ELSE '0' END,
			SUBSTRING('00000', 1, 5),
			CASE WHEN isnull(#tresultfringes.transaction_amount, 0) < 0 THEN '}' ELSE '0' END,
			-- SUBSTRING(CONVERT(VARCHAR(20), ISNULL(#tresultfringes.rate, 0)) + '/HR' + SPACE(15), 1, 8),
			SUBSTRING(CONCAT(CONVERT(VARCHAR(20), ISNULL(#tresultfringes.rate, 0)), '/HR', SPACE(15)), 1, 8),
			'000000000',
			CASE WHEN isnull(#tresultfringes.transaction_amount, 0) < 0 THEN '}' ELSE '0' END,
--			SUBSTRING(FORMAT(isnull(#tresultfringes.transaction_amount, 0), '000000000'), 1, 9),
			LEFT(RIGHT(CONCAT('0000000000', REPLACE(FORMAT(ISNULL(#tresultfringes.transaction_amount, 0), '000000000000.00'), '.', '')), 9), 8),
			transaction_amount_flag,
		    -- CASE WHEN isnull(#tresultfringes.transaction_amount, 0) < 0 THEN '}' ELSE '' END,
			RIGHT('0000000000' + isnull(CONVERT(VARCHAR, #tresultfringes.check_number), ''), 10), 
			 (CASE                                                                                                                                                                                            
				WHEN
					#tresultfringes.check_date IS NULL THEN SPACE(8)
				ELSE format(#tresultfringes.check_date, 'MM/dd/yy')
             END), 
			 SUBSTRING(isnull((#tresultfringes.employee_address1), SPACE(50)) + SPACE(60), 1, 50), 
			 SUBSTRING(isnull((#tresultfringes.employee_address2), SPACE(50)) + SPACE(60), 1, 50), 
			 SUBSTRING(isnull((#tresultfringes.employee_city), SPACE(50)) + SPACE(60), 1, 50), 
			 SUBSTRING(isnull((#tresultfringes.employee_state), SPACE(2)) + SPACE(10), 1, 2), 
             SUBSTRING(LEFT(isnull((#tresultfringes.employee_zip), SPACE(15)), 5) + SPACE(20), 1, 15), 
			 SPACE(31),
			 SUBSTRING(isnull((#tresultfringes.employee_phone), SPACE(16)) + SPACE(16), 1, 16), 
			 SUBSTRING(CONVERT(CHAR(4), isnull((YEAR(#tresultfringes.employee_birthdate)), SPACE(4))) + SPACE(4), 1, 4), 
			 SPACE(160),
			 '"')
      FROM   #tresultfringes
      ORDER  BY
        #tResultfringes.invoice_number,
        #tResultfringes.fringe_section_category,
        #tResultfringes.social_security,
        #tResultfringes.tk1,
        #tResultfringes.work_date

      INSERT #texport
             (record_order,
              data_record)
      SELECT 3 AS record_order, '"<<<<<EOF>>>>>"'


      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

--	SELECT * FROM #tresult;
-- SELECT * FROM #tresultearnings;
-- SELECT * FROM #tresultfringes;

		
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultClone') IS NOT NULL
        DROP TABLE #tresultclone

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tresultearnings

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tresultfringes

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking
  END

