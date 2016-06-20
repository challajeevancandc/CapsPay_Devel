SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_lajit4] @P_Invoice_Number_From VARCHAR(50),
                                                        @P_Invoice_Number_To   VARCHAR(50),
                                                        @P_Rpt_Format          VARCHAR(50),
                                                        @P_User_Id             BIGINT,
                                                        @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      /*
      
          EXEC [CapsPay].[rp_cost_code_export_lajit4]
            @P_Invoice_Number_From = '1000573276',
            @P_Invoice_Number_To = '1000573276',
            @P_Rpt_Format = 'CSV',
            @P_User_Id = 707,
            @P_Eor_Id = 1
      
      
      EXEC [CapsPay].[rp_cost_code_export_lajit4] @P_Invoice_Number_From = '1000480862',
      		@P_Invoice_Number_To = '1000480862',
      		@P_Rpt_Format = 'TXT',
      		@P_User_Id = 707,
      		@P_Eor_Id = 1;
      
      EXEC  [CapsPay].[rp_cost_code_export_lajit4] @P_Invoice_Number_From = '1000572428',
      		@P_Invoice_Number_To = '1000572428',
      		@P_Rpt_Format = 'TXT',
      		@P_User_Id = 707,
      		@P_Eor_Id = 1;
      
      
        
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      -- DECLARE @SWGV_spacing VARBINARY(8000)
      -- DECLARE @SWGV_field_delimiter VARBINARY(8000)
      -- DECLARE @SWGV_username VARBINARY(8000)
      DECLARE @Swgv_Spacing INT;
      DECLARE @Swgv_Field_Delimiter VARCHAR(20);
      DECLARE @Swgv_Username VARCHAR(100);
      DECLARE @Swgv_Earnings_Record_Count BIGINT;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      SET @Swgv_Spacing = 68;

      CREATE TABLE #tresult
        (
           record_type               VARCHAR(50),
           invoice_number            VARCHAR(255),
           invoice_date              DATETIME,
           work_date                 DATETIME,
           pono                      VARCHAR(20),
           cattype                   VARCHAR(10),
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
           --	tk6_val_fringe VARCHAR(20),	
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
           check_date                DATETIME,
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
           week_ending_date          DATETIME
        )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(1000),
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
        SET @Swgv_Field_Delimiter = '|'
      ELSE
        SET @Swgv_Field_Delimiter = ''

      SELECT @Swgv_Username = isnull((first_name), '') + ' '
                              + isnull((last_name), '')
      FROM   [CapsPay].Sys_Security_User
      WHERE  is_deleted = 0
             AND security_user_id = @P_User_Id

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
                   --	tk6_val_fringe,	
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
                   week_ending_date)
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
             --	replace(tk1_val_fringe, '.', space(@spacing)) as tk1_val_fringe,
             --	fn_split_string(tk1_val_fringe, '.', 1) AS tk1_val_fringe,
             --	fn_split_string(tk1_val_fringe, '.', 2) as tk6_val_fringe,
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
             -- 	ifnull(earnings_units,0) as earnings_units,
             -- 	IFNULL(rate,0) AS rate, 	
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
             week_ending_date
      FROM   #tworking;

      SELECT record_type,
             invoice_number,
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
             social_security,
             formatted_social_security,
             masked_social_security,
             employee_name,
             SUM(earnings_units) AS earnings_units,
             rate,
             SUM(overtime_amount) AS overtime_amount,
             --	SUM(earnings_amount) AS earnings_amount,
             SUM(transaction_amount) AS earnings_amount,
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
             week_ending_date
      INTO   #tresultfinal
      FROM   #tresult
      GROUP  BY
        record_type,
        invoice_number,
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
        social_security,
        formatted_social_security,
        masked_social_security,
        employee_name,
        rate,
        check_number,
        check_date,
        employee_address1,
        employee_address2,
        employee_city,
        employee_state,
        employee_zip,
        week_ending_date

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             [CapsPay].rpad(isnull((#tresultfinal.invoice_number), ''), 10, ' ')
             + @Swgv_Field_Delimiter + (CASE
                                          WHEN #tresultfinal.work_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            REPLACE(CONVERT(VARCHAR, #tresultfinal.work_date, 101), '/', '')
                                        END) + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(CONVERT(VARCHAR, #tresultfinal.pono), ''), 10, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((
             #tresultfinal.cattype), ''), 10, ' ') + @Swgv_Field_Delimiter +
             --	RPAD(IFNULL(tResultFinal.tk1_val,''),20,' '),@field_delimiter,			
             [CapsPay].rpad(isnull((#tresultfinal.tk1_val), ''), 6, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull((#tresultfinal.formatted_social_security), ''), 11, ' ') +
             @Swgv_Field_Delimiter
             +
             [CapsPay].rpad(isnull((#tresultfinal.employee_name), ''), 25, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(0, 6, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(
             isnull(CONVERT(VARCHAR,
                    #tresultfinal.earnings_units), ''), 6, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(CONVERT(VARCHAR, CONVERT(NUMERIC(9, 2),
             #tresultfinal.rate)), ''), 9, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, CONVERT(DECIMAL(18, 2), #tresultfinal.overtime_amount)), ''), 9, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(CONVERT(VARCHAR,
                                   #tresultfinal.earnings_amount), ''), 9, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, #tresultfinal.check_number), ''), 10, ' ') + @Swgv_Field_Delimiter +
             (CASE
             WHEN #tresultfinal.check_date IS NULL THEN
               SPACE(8)
             ELSE
               REPLACE(CONVERT(VARCHAR, #tresultfinal.check_date, 101), '/', '')
             END) + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull((#tresultfinal.employee_address1), ''), 50, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresultfinal.employee_address2), ''), 50, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresultfinal.employee_city), ''), 50, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresultfinal.employee_state), ''), 2, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull((#tresultfinal.employee_zip), ''), 16, ' ') + @Swgv_Field_Delimiter +
             SPACE(20
             ) +
             @Swgv_Field_Delimiter + [CapsPay].rpad(CAST(isnull(#tresultfinal.fica, '0')
                                                         + isnull(#tresultfinal.medicare, 0) AS DECIMAL(18, 2)), 10, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(#tresultfinal.fui, '0'), 10, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(#tresultfinal.sui, '0'), 10, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(
             #tresultfinal.wc, '0'), 10, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(#tresultfinal.handling_fee, '0'), 10, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(#tresultfinal.phw, '0'), 10, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(#tresultfinal.phw, '0'), 10, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(
             #tresultfinal.phw, '0'), 10, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(NULL, '0'), 10, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(NULL, '0'), 10, ' ') + @Swgv_Field_Delimiter +
             SPACE(15) + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(('E'), ''), 1, ' ') + @Swgv_Field_Delimiter + (CASE
                                                                                                                        WHEN #tresultfinal.week_ending_date IS NULL THEN
                                                                                                                          SPACE(8)
                                                                                                                        ELSE
                                                                                                                          REPLACE(CONVERT(VARCHAR, #tresultfinal.week_ending_date, 101), '/', '')
                                                                                                                      END) + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresultfinal.tk1_val), ''), 15, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull((#tresultfinal.tk2_val), ''), 15, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresultfinal.tk3_val), ''), 15, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull((#tresultfinal.tk4_val), ''), 15, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad('', 15, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull((#tresultfinal.tk5_val), ''), 15, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresultfinal.tk6_val), ''), 6, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull((#tresultfinal.tk7_val), ''), 6, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresultfinal.tk8_val), ''), 6, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull((#tresultfinal.tk9_val), ''), 6, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresultfinal.tk10_val), ''), 10, ' ') + @Swgv_Field_Delimiter +
             --	'\n\r'
             --	'\r'
             ''
      FROM   #tresultfinal
      WHERE  record_type = 'earnings'
      -- ORDER BY tResultFinal.invoice_number, tResultFinal.cattype, tResultFinal.tk1_val, tResultFinal.employee_name, tResultFinal.work_date
      ORDER  BY
        #tresultfinal.invoice_number,
        #tresultfinal.social_security,
        #tresultfinal.work_date,
        #tresultfinal.cattype

      -- SELECT * FROM #tResult WHERE ltrim(rtrim(#tResult.record_type))  IN('Billing','Fringe','BatchBilling')	order by  #tResult.tk1_val_fringe ASC
      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, #tresult.invoice_number), ''), 10, ' ')
             + @Swgv_Field_Delimiter + (CASE
                                          WHEN #tresult.work_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            REPLACE(CONVERT(VARCHAR, #tresult.work_date, 101), '/', '')
                                        END) + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(CONVERT(VARCHAR, (#tresult.pono)), ''), 10, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresult.cattype), ''), 10, ' ') + @Swgv_Field_Delimiter +
             --	RPAD(IFNULL(tResult.tk1_val,''),20,' '),@field_delimiter,			
             --	RPAD(IFNULL(tResult.tk1_val,''),6,' '),@field_delimiter,			
             [CapsPay].rpad(isnull(RTRIM(LTRIM(#tresult.tk1_val_fringe)), ''), 6, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull((#tresult.formatted_social_security), ''), 11, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, (#tresult.fringe_code)), '')
                            + '(' + isnull((#tresult.employee_name), '')
                            + ')', 25, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(0, 6, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(0, 6, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(0, 9, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(0, 9, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(CONVERT(VARCHAR, SUM(CONVERT(DECIMAL(16, 2),
                                                                                                                                           #tresult.transaction_amount))), ''), 9, ' ') +
             @Swgv_Field_Delimiter +
             [CapsPay].rpad(0, 10, ' ') + @Swgv_Field_Delimiter + MAX(CASE
                                                                        WHEN #tresult.invoice_date IS NULL THEN
                                                                          SPACE(8)
                                                                        ELSE
                                                                          REPLACE(CONVERT(VARCHAR, #tresult.invoice_date, 101), '/', '')
                                                                      END) + @Swgv_Field_Delimiter + [CapsPay].rpad(0, 303, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(('F'), ''), 1, ' ') + @Swgv_Field_Delimiter + (CASE
                                                                                    WHEN MAX(#tresult.week_ending_date) IS NULL THEN
                                                                                      SPACE(8)
                                                                                    ELSE
                                                                                      REPLACE(CONVERT(VARCHAR, MAX(#tresult.week_ending_date), 101), '/', '')
                                                                                  END) + @Swgv_Field_Delimiter +
             --	RPAD(IFNULL(tResult.tk1_val_fringe,''),15,' '),@field_delimiter,			
             --	RPAD(IFNULL(tResult.tk1_val_fringe,''),109,' '),@field_delimiter,	
             [CapsPay].rpad(isnull(MAX(#tresult.tk1_val_fringe), ''), 15, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad('', 15, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad('', 15, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad('', 15, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad('', 15, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad(isnull(MAX(#tresult.tk5_val), ''), 15, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad('', 6, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad('', 6, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad('', 6, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad('', 6, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad('', 10, ' ') + @Swgv_Field_Delimiter + ''
      FROM   #tresult
      -- INNER JOIN tc_timecard_billing
      -- 	ON tc_timecard_billing.idtimecard_billing = tResult.idtimecard_billing
      WHERE  #tresult.record_type IN('Billing', 'Fringe', 'BatchBilling')
      -- GROUP BY tResult.invoice_number, tResult.work_date, tResult.pono, tResult.cattype, tResult.tk1_val, tResult.social_security, tc_timecard_billing.description, tResult.employee_name, tResult.invoice_date, tResult.week_ending_date
      GROUP  BY
        #tresult.invoice_number,
        #tresult.pono,
        #tresult.cattype,
        #tresult.tk1_val_fringe,
        #tresult.formatted_social_security,
        #tresult.fringe_code,
        #tresult.employee_name,
        #tresult.invoice_date,
        #tresult.work_date
      -- , (CASE WHEN #tResult.work_date IS NULL THEN SPACE(8) ELSE REPLACE(CONVERT(VARCHAR,#tResult.work_date,101), '/', '') END)
      ORDER  BY
        #tresult.invoice_number,
        #tresult.formatted_social_security,
        #tresult.fringe_code,
        #tresult.cattype,
        #tresult.work_date,
        #tresult.tk1_val_fringe;

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_cost_code_export_lajit4] TO [db_executor]

Go 
