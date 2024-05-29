SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_quickbooks5](@P_Invoice_Number_From VARCHAR(50),
                                                             @P_Invoice_Number_To   VARCHAR(50),
                                                             @P_Rpt_Format          VARCHAR(50),
                                                             @P_User_Id             BIGINT,
                                                             @P_Eor_Id              BIGINT)
AS
  BEGIN
      /*      
	  SELECT * FROM capspay.rp_report where is_deleted = 0 and report_name like '%quick%'
	  UPDATE capspay.rp_report 
	  set report_formats = 'CSV,TXT'
	  WHERE is_deleted = 0 and report_code = 'TJ_COST_CODE_EXPORT_QUICKBOOKS5'
	  AND report_formats NOT LIKE '%CSV%'

      EXEC [CapsPay].[rp_cost_code_export_quickbooks5]
        @P_Invoice_Number_From = '1000573276',
        @P_Invoice_Number_To = '1000573276',
        @P_Rpt_Format = 'CSV',
        @P_User_Id = 707,
        @P_Eor_Id = 1
      
      EXEC [CapsPay].[rp_cost_code_export_quickbooks5]
        @P_Invoice_Number_From = '1000570356',
        @P_Invoice_Number_To = '1000570356',
        @P_Rpt_Format = 'CSV',
        @P_User_Id = 707,
        @P_Eor_Id = 1
      
      EXEC [CapsPay].[rp_cost_code_export_quickbooks5]
        @P_Invoice_Number_From = '1000509650',
        @P_Invoice_Number_To = '1000509650',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = '707',
        @P_Eor_Id = 1;
      
      EXEC [CapsPay].[rp_cost_code_export_quickbooks5]
        @P_Invoice_Number_From = '1000482199',
        @P_Invoice_Number_To = '1000482199',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = 707,
        @P_Eor_Id = 1;
      
      EXEC [CapsPay].[rp_cost_code_export_quickbooks5]
        @P_Invoice_Number_From = '1000572428',
        @P_Invoice_Number_To = '1000572428',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = 707,
        @P_Eor_Id= 1; 
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Field_Delimiter VARCHAR(50), @Swgv_Column_Delimiter VARCHAR(50), @Swgv_Include_Column_Headers BIT;
      DECLARE @Swgv_Username VARCHAR(8000)
      DECLARE @Earnings_Record_Count BIGINT;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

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
           idpay_card_gross_related  BIGINT,
           po_number                 VARCHAR(20),
           tk1_val                   VARCHAR(20),
           tk1_val_fringe            VARCHAR(20),
           cost_code                 VARCHAR(100),
           employee_name             VARCHAR(100),
           work_date                 DATETIME,
           check_date                DATETIME,
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           transaction_amount        DECIMAL(18, 2) DEFAULT 0,
           check_number              INT,
           invoice_date              DATETIME,
           invoice_number            VARCHAR(255),
           idscheduleoccupation      BIGINT,
           occupation                VARCHAR(50),
           employee_address1         VARCHAR(100),
           employee_address2         VARCHAR(100),
           employee_city             VARCHAR(30),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           idcost_group              BIGINT,
           idcat_type                BIGINT,
           idfee_type                BIGINT,
           overhead_type_description VARCHAR(40)
        )

      CREATE TABLE #texport
        (
           rec_id                    BIGINT IDENTITY NOT NULL,
           record_order              INT,
           data_record               VARCHAR(2000),
           social_security           VARCHAR(15),
           employee_name             VARCHAR(100),
           overhead_type_description VARCHAR(40),
           PRIMARY KEY(rec_id)
        )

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
	  BEGIN
	    SET @Swgv_Include_Column_Headers = 1;
		SET @Swgv_Column_Delimiter ='"';
        SET @Swgv_Field_Delimiter =',';
	  END
      ELSE
	  BEGIN
		SET @Swgv_Include_Column_Headers = 0;
	    SET @Swgv_Column_Delimiter ='';
        SET @Swgv_Field_Delimiter ='|';
	  END;

      SET @Swgv_Username = (SELECT isnull(first_name, '') + ' '
                                   + isnull(last_name, '')
                            FROM   [CapsPay].Sys_Security_User
                            WHERE  is_deleted = 0
                                   AND security_user_id = @P_User_Id)

      ----kamal added this before that it was not here ------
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
           employee_address1         VARCHAR(100),
           employee_address2         VARCHAR(100),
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

      EXEC [CapsPay].rp_stt_cost_code_export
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
        @P_Eor_Id;

      INSERT INTO #tresult
                  (record_type,
                   idpay_card_gross_related,
                   po_number,
                   tk1_val,
                   tk1_val_fringe,
                   cost_code,
                   employee_name,
                   check_date,
                   social_security,
                   formatted_social_security,
                   transaction_amount,
                   check_number,
                   invoice_number,
                   invoice_date,
                   idscheduleoccupation,
                   occupation,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip,
                   idcost_group,
                   idcat_type,
                   idfee_type,
                   overhead_type_description)
      SELECT #tworking.record_type,
             #tworking.idpay_card_gross_related,
             #tworking.po_number,
             #tworking.tk1_val,
             #tworking.tk1_val_fringe,
             #tworking.cost_code,
             #tworking.employee_name,
             #tworking.check_date,
             #tworking.social_security,
             #tworking.formatted_social_security,
             #tworking.transaction_amount,
             #tworking.check_number,
             #tworking.invoice_number,
             #tworking.invoice_date,
             #tworking.idscheduleoccupation,
             #tworking.occupation,
             #tworking.employee_address1,
             #tworking.employee_address2,
             #tworking.employee_city,
             #tworking.employee_state,
             #tworking.employee_zip,
             idcost_group,
             idcat_type,
             idfee_type,
             UPPER(CASE
                     WHEN record_type = 'fringe' THEN
                       fringe_code
                     WHEN record_type = 'billing' THEN
                       overhead_type_description
                     ELSE
                       ''
                   END) AS overhead_type_description
      FROM   #tworking;


      SELECT record_type,
             po_number,
             tk1_val,
             employee_name,
             check_date,
             social_security,
             formatted_social_security,
             SUM(transaction_amount) AS transaction_amount,
             check_number,
             invoice_number,
             occupation,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip
      INTO   #tresultearnings
      FROM   #tresult
      WHERE  record_type = 'Earnings'
      GROUP  BY
        record_type,
        po_number,
        tk1_val,
        employee_name,
        check_date,
        social_security,
        formatted_social_security,
        check_number,
        invoice_number,
        occupation,
        employee_address1,
        employee_address2,
        employee_city,
        employee_state,
        employee_zip;

      -- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
      --
      SET @Earnings_Record_Count = (SELECT COUNT(*)
                                    FROM   #tresult
                                    WHERE  record_type = 'Earnings');

      BEGIN Try
          IF (@Earnings_Record_Count < 1)
            INSERT INTO #tresultearnings
                        (record_type,
                         po_number,
                         tk1_val,
                         employee_name,
                         check_date,
                         social_security,
                         formatted_social_security,
                         transaction_amount,
                         check_number,
                         invoice_number,
                         occupation,
                         employee_address1,
                         employee_address2,
                         employee_city,
                         employee_state,
                         employee_zip)
            SELECT 'Earnings' AS record_type,
                   po_number,
                   '001' AS tk1_val,
                   'EMPLOYEE, TEST' AS employee_name,
                   COALESCE(MAX(check_date), MAX(invoice_date)) AS check_date,
                   '123456789' AS social_security,
                   '123-45-6789' AS formatted_social_security,
                   0 AS transaction_amount,
                   NULL AS check_number,
                   invoice_number,
                   'EARNINGS' AS occupation,
                   '' AS employee_address1,
                   '' AS employee_address2,
                   '' AS employee_city,
                   '' AS employee_state,
                   '' AS employee_zip
            FROM   #tresult
            WHERE  isnull(record_type, '') <> 'Earnings'
            GROUP  BY
              po_number,
              invoice_number;

          SELECT po_number,
                 tk1_val_fringe,
                 --	overhead_type_description,
                 'FRINGES' AS overhead_type_description,
                 COALESCE(check_date, invoice_date) AS check_date,
                 '000000000' AS social_security,
                 '000-00-0000' AS formatted_social_security,
                 CONVERT(DECIMAL(18, 2), SUM(transaction_amount)) AS transaction_amount,
                 '000000' AS check_number,
                 invoice_number,
                 '' AS employee_address1,
                 '' AS employee_address2,
                 '' AS employee_city,
                 '' AS employee_state,
                 '' AS employee_zip
          INTO   #tresultfringes
          FROM   #tresult
          WHERE  isnull(record_type, '') <> 'Earnings'
                 AND (#tresult.overhead_type_description NOT LIKE '%PER DIEM%')
          GROUP  BY
            po_number,
            tk1_val_fringe,
            -- 	overhead_type_description,
            COALESCE(check_date, invoice_date),
            invoice_number;
      END Try

      BEGIN Catch
          SELECT 'Error in IF (@earnings_record_count < 1 )';
      END Catch;


      BEGIN Try
		  IF @Swgv_Include_Column_Headers = 1
		  BEGIN
          INSERT #texport
                 (record_order,
                  data_record,
                  social_security,
                  employee_name,
                  overhead_type_description)
          SELECT 0 AS record_order,
                 concat(
				 @Swgv_Column_Delimiter, 'Job Number-Cost Code', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'Job Number', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'Cost Code', ' ', 'Occupation', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'C4', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'C5', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'C6', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'C7', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'Employee Name', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'Check Date', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
				 @Swgv_Column_Delimiter, 'Formatted Social Security', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'Transaction Amount', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'Check Number', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'Invoice Number', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'Occupation', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'Employee Address 1', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'Employee Address 2', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, 'Employee City', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'Employee State', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'Employee Zip', @Swgv_Column_Delimiter
				 ),
                 '000000000' as social_security,
                 SPACE(1) AS employee_name,
                 SPACE(1) AS overhead_type_description
		  END;

	  	  IF @Swgv_Include_Column_Headers = 1
		  BEGIN
              INSERT #texport
                 (record_order,
                  data_record,
                  social_security,
                  employee_name,
                  overhead_type_description)
          SELECT 1 AS record_order,
                 concat(
				 @Swgv_Column_Delimiter, concat(isnull(po_number, ''), '-', isnull(tk1_val, '')), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(po_number, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, concat(isnull(tk1_val, ''), ' ', isnull(UPPER(occupation), '')), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, '3', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, '3', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, '2', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, '1', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_name, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, (CASE WHEN check_date IS NULL THEN SPACE(8) ELSE format(check_date, 'MM/dd/yy') END), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(formatted_social_security, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(CONVERT(VARCHAR, isnull(transaction_amount, 0)), '0'), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(check_number, '000000'), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(invoice_number, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(UPPER(occupation), ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(employee_address1, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_address2, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(employee_city, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_state, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_zip, ''), @Swgv_Column_Delimiter
				 ),
                 social_security,
                 employee_name,
                 [CapsPay].rpad(isnull(UPPER(occupation), ''), 30, ' ') AS overhead_type_description
          FROM   #tresultearnings
          ORDER  BY
            invoice_number,
            social_security,
            occupation,
            concat(isnull(po_number, ''), '-', isnull(tk1_val, '')),
            transaction_amount;
		END
		ELSE
		BEGIN
              INSERT #texport
                 (record_order,
                  data_record,
                  social_security,
                  employee_name,
                  overhead_type_description)
          SELECT 1 AS record_order,
                 concat(
				 @Swgv_Column_Delimiter, [CapsPay].rpad(concat(isnull(po_number, ''), '-', isnull(tk1_val, '')), 16, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(po_number, ''), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(concat(isnull(tk1_val, ''), ' ', isnull(UPPER(occupation), '')), 60, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad('', 3, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad('', 3, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad('', 2, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad('', 1, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_name, ''), 45, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, (CASE WHEN check_date IS NULL THEN SPACE(8) ELSE format(check_date, 'MM/dd/yy') END), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(formatted_social_security, ''), 11, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].lpad(isnull(CONVERT(VARCHAR, isnull(transaction_amount, 0)), ''), 15, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(check_number, '000000'), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(invoice_number, ''), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(UPPER(occupation), ''), 30, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_address1, ''), 25, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_address2, ''), 25, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_city, ''), 20, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_state, ''), 2, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_zip, ''), 5, ' '), @Swgv_Column_Delimiter
				 ),
                 social_security,
                 employee_name,
                 [CapsPay].rpad(isnull(UPPER(occupation), ''), 30, ' ') AS overhead_type_description
          FROM   #tresultearnings
          ORDER  BY
            invoice_number,
            social_security,
            occupation,
            concat(isnull(po_number, ''), '-', isnull(tk1_val, '')),
            transaction_amount;
		END
      END Try

      BEGIN Catch
          PRINT 'Error in adding EARNINGS : INSERT #tExport 1 AS record_order FROM #tResultEarnings ';
      END Catch;

      BEGIN Try
          /* 2014-12-04: add per diem deductions to output */

	  	  IF @Swgv_Include_Column_Headers = 1
		  BEGIN
          INSERT #texport
                 (record_order,
                  data_record,
                  social_security,
                  employee_name,
                  overhead_type_description)
          SELECT 1 AS record_order,
                 concat(
				 @Swgv_Column_Delimiter, concat(isnull(po_number, ''), '-', isnull(tk1_val, '')), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(po_number, ''), 10, @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, concat(isnull(tk1_val, ''), ' ', isnull(UPPER(overhead_type_description), '')), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, '3', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, '3', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, '2', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, '1', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, ISNULL(employee_name, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, (CASE WHEN check_date IS NULL THEN SPACE(8) ELSE format(check_date, 'MM/dd/yy') END), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(formatted_social_security, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, CONVERT(VARCHAR, isnull(transaction_amount, 0)),@Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, CONVERT(VARCHAR, isnull(check_number, '')), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(invoice_number, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(overhead_type_description, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(employee_address1, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_address2, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(employee_city, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_state, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_zip, ''),@Swgv_Column_Delimiter
				 ),
                 social_security,
                 employee_name,
                 overhead_type_description
          FROM   #tresult
          WHERE  isnull(record_type, '') <> 'Earnings'
                 AND (#tresult.overhead_type_description LIKE '%PER DIEM%')
          ORDER  BY
            invoice_number,-- tk1_val_fringe, 
            concat(isnull(po_number, ''), '-', isnull(tk1_val, '')),
            transaction_amount;
			END
			ELSE
			BEGIN
          INSERT #texport
                 (record_order,
                  data_record,
                  social_security,
                  employee_name,
                  overhead_type_description)
          SELECT 1 AS record_order,
                 concat(
				 @Swgv_Column_Delimiter, [CapsPay].rpad(concat(isnull(po_number, ''), '-', isnull(tk1_val, '')), 16, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(po_number, ''), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(concat(isnull(tk1_val, ''), ' ', isnull(UPPER(overhead_type_description), '')), 60, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad('', 3, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad('', 3, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad('', 2, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad('', 1, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(employee_name, 45, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, (CASE WHEN check_date IS NULL THEN SPACE(8) ELSE format(check_date, 'MM/dd/yy') END), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(formatted_social_security, ''), 11, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].lpad(CONVERT(VARCHAR, isnull(transaction_amount, 0)), 15, ' '),@Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(CONVERT(VARCHAR, isnull(check_number, '')), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(invoice_number, ''), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(overhead_type_description, ''), 30, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_address1, ''), 25, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_address2, ''), 25, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_city, ''), 20, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_state, ''), 2, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_zip, ''), 5, ' '),@Swgv_Column_Delimiter
				 ),
                 social_security,
                 employee_name,
                 overhead_type_description
          FROM   #tresult
          WHERE  isnull(record_type, '') <> 'Earnings'
                 AND (#tresult.overhead_type_description LIKE '%PER DIEM%')
          ORDER  BY
            invoice_number,-- tk1_val_fringe, 
            concat(isnull(po_number, ''), '-', isnull(tk1_val, '')),
            transaction_amount;
			END;
      END Try

      BEGIN Catch
          PRINT 'Error in add PER DIEMS: INSERT #tExport 1 AS record_order FROM #tResultEarnings ';
      END Catch;

      BEGIN Try
	  	  	  IF @Swgv_Include_Column_Headers = 1
		  BEGIN
          INSERT #texport
                 (record_order,
                  data_record,
                  overhead_type_description)
          SELECT 2 AS record_order,
                 concat(
				 @Swgv_Column_Delimiter, concat(isnull(po_number, ''), '-', isnull(tk1_val_fringe, '')), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(po_number, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, concat(isnull(tk1_val_fringe, ''), ' ', LTRIM(RTRIM(isnull(UPPER(overhead_type_description), '')))), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, '3', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, '3', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, '2', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, '1', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, 'FRINGES', @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, (CASE WHEN check_date IS NULL THEN SPACE(8) ELSE format(check_date, 'MM/dd/yy') END), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(formatted_social_security, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, CONVERT(VARCHAR, isnull(transaction_amount, 0)), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(check_number, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(invoice_number, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, LTRIM(RTRIM(isnull(overhead_type_description, ''))), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(employee_address1, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_address2, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, isnull(employee_city, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_state, ''), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, isnull(employee_zip, ''), @Swgv_Column_Delimiter 
				 ),
                 overhead_type_description
          FROM   #tresultfringes
          ORDER  BY
            invoice_number,
            concat(isnull(po_number, ''), '-', isnull(tk1_val_fringe, '')),
            transaction_amount;
		END
		ELSE
		BEGIN
          INSERT #texport
                 (record_order,
                  data_record,
                  overhead_type_description)
          SELECT 2 AS record_order,
                 concat(
				 @Swgv_Column_Delimiter, [CapsPay].rpad(concat(isnull(po_number, ''), '-', isnull(tk1_val_fringe, '')), 16, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(po_number, ''), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(concat(isnull(tk1_val_fringe, ''), ' ', isnull(UPPER(overhead_type_description), '')), 60, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad('', 3, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad('', 3, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad('', 2, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad('', 1, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad('FRINGES', 45, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, (CASE WHEN check_date IS NULL THEN SPACE(8) ELSE format(check_date, 'MM/dd/yy') END), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(formatted_social_security, ''), 11, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].lpad(CONVERT(VARCHAR, isnull(transaction_amount, 0)), 15, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(check_number, ' '), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(invoice_number, ''), 10, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(overhead_type_description, ''), 30, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_address1, ''), 25, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_address2, ''), 25, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter, 
				 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_city, ''), 20, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_state, ''), 2, ' '), @Swgv_Column_Delimiter, @Swgv_Field_Delimiter,
                 @Swgv_Column_Delimiter, [CapsPay].rpad(isnull(employee_zip, ''), 5, ' '), @Swgv_Column_Delimiter 
				 ),
                 overhead_type_description
          FROM   #tresultfringes
          ORDER  BY
            invoice_number,
            concat(isnull(po_number, ''), '-', isnull(tk1_val_fringe, '')),
            transaction_amount;
		END
      END Try

      BEGIN Catch
          PRINT 'Error in adding FRINGES : INSERT #tExport 2 AS record_order FROM #tResultFringes ';
      END Catch;

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        social_security,
        employee_name,
        overhead_type_description,
        rec_id;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tresultearnings

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tresultfringes

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking
  END

GO