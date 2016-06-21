SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_crossroads] @P_Invoice_Number_From VARCHAR(50),
                                                            @P_Invoice_Number_To   VARCHAR(50),
                                                            @P_Rpt_Format          VARCHAR(50),
                                                            @P_User_Id             BIGINT,
                                                            @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      /*
      	EXEC [CapsPay].[rp_cost_code_export_crossroads] @P_Invoice_Number_From = '1000509650' ,
      	@P_Invoice_Number_To = '1000509650' ,
      	@P_Rpt_Format = 'TXT',
      	@P_User_Id = '707',
      	@P_Eor_Id = 1;
      
      	EXEC [CapsPay].[rp_cost_code_export_crossroads] @P_Invoice_Number_From = '1000482199',
      	@P_Invoice_Number_To  = '1000482199',
      	@P_Rpt_Format = 'TXT',
      	@P_User_Id = 707,
      	@P_Eor_Id = 1; 
      
      	EXEC [CapsPay].[rp_cost_code_export_crossroads] @P_Invoice_Number_From = '1000572428',
      	@P_Invoice_Number_To  = '1000572428',
      	@P_Rpt_Format = 'TXT',
      	@P_User_Id = 707,
      	@P_Eor_Id= 1; 
      
      
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Field_Delimiter VARCHAR(8000)
      DECLARE @Swgv_Username VARCHAR(8000)
      DECLARE @Swgv_Earnings_Record_Count VARCHAR(8000)

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultClone') IS NOT NULL
        DROP TABLE #tresultclone

      IF OBJECT_ID('tempdb..tResultFinal') IS NOT NULL
        DROP TABLE Tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      -- CREATE TEMPORARY TABLE tResult
      -- (
      -- 	po_number VARCHAR(20),
      -- 	cost_code VARCHAR(100),	
      -- 	employee_name VARCHAR(100),
      -- 	check_date DATE,	
      -- 	social_security VARCHAR(15),
      -- 	transaction_amount DECIMAL(18,2) DEFAULT 0,	
      -- 	check_number INT,
      -- 	invoice_number VARCHAR(255),
      -- 	invoice_date date,
      -- 	occupation VARCHAR(50),
      -- 	employee_address1 VARCHAR(40),
      -- 	employee_address2 VARCHAR(40),
      -- 	employee_city VARCHAR(30),
      -- 	employee_state VARCHAR(2),
      -- 	employee_zip VARCHAR(10)
      -- )
      -- ;
      CREATE TABLE #tresult
        (
           record_type               VARCHAR(50),
           idpay_card_gross_related  BIGINT,
           invoice_number            VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           pono                      VARCHAR(20),
           cattype                   VARCHAR(10),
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
           fringe_code               VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           employee_name             VARCHAR(100),
           occupation                VARCHAR(50),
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
           check_week_ending_date    DATE
        )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(1000),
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
        SET @Swgv_Field_Delimiter = '|'
      ELSE
        SET @Swgv_Field_Delimiter = '|'

      SET @Swgv_Username = (SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                            FROM   Sys_Security_User
                            WHERE  is_deleted = 0
                                   AND security_user_id = @P_User_Id)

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
           is_standard_earnings_flag SMALLINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(40),
           PRIMARY KEY(recid)
        )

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
        @P_Eor_Id

      INSERT INTO #tresult
                  (record_type,
                   idpay_card_gross_related,
                   invoice_number,
                   invoice_date,
                   work_date,
                   pono,
                   cattype,
                   cost_code,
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
                   employee_name,
                   occupation,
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
                   check_week_ending_date)
      SELECT record_type,
             idpay_card_gross_related,
             invoice_number,
             invoice_date,
             work_date,
             po_number,
             cattype,
             cost_code,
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
             employee_name,
             occupation,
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
             week_ending_date,
             check_week_ending_date
      FROM   #tworking

      -- CREATE TEMPORARY TABLE tResultFinal
      -- AS
      -- SELECT
      -- 	invoice_number,
      -- 	work_date,
      -- 	pono,
      -- 	cattype,
      -- 	cost_code,
      -- 	tk1_val,
      -- 	tk2_val,
      -- 	tk3_val,
      -- 	tk4_val,
      -- 	tk5_val,
      -- 	tk6_val,
      -- 	tk7_val,
      -- 	tk8_val,
      -- 	tk9_val,
      -- 	tk10_val,
      -- 	social_security,
      -- 	employee_name,
      -- 	occupation,
      -- 	SUM(earnings_units) AS earnings_units,
      -- 	rate,
      -- 	sum(transaction_amount) as transaction_amount,
      -- 	SUM(overtime_amount) AS overtime_amount,
      -- 	SUM(earnings_amount) AS earnings_amount,
      -- 	check_number,
      -- 	check_date,
      -- 	employee_address1,
      -- 	employee_address2,
      -- 	employee_city,
      -- 	employee_state,
      -- 	employee_zip,
      -- 	SUM(fica) AS fica,
      -- 	SUM(medicare) AS medicare,
      -- 	SUM(fui) AS fui,
      -- 	SUM(sui) AS sui,
      -- 	SUM(wc) AS wc,
      -- 	SUM(handling_fee) AS handling_fee,
      -- 	SUM(phw) AS phw,
      -- 	week_ending_date,
      -- 	check_week_ending_date
      -- FROM tResult
      -- GROUP BY 
      -- 	invoice_number,
      -- 	work_date,
      -- 	pono,
      -- 	cattype,
      -- 	cost_code,
      -- 	tk1_val,
      -- 	tk2_val,
      -- 	tk3_val,
      -- 	tk4_val,
      -- 	tk5_val,
      -- 	tk6_val,
      -- 	tk7_val,
      -- 	tk8_val,
      -- 	tk9_val,
      -- 	tk10_val,
      -- 	social_security,
      -- 	employee_name,
      -- 	occupation,
      -- 	rate,
      -- 	check_number,
      -- 	check_date,
      -- 	employee_address1,
      -- 	employee_address2,
      -- 	employee_city,
      -- 	employee_state,
      -- 	employee_zip,
      -- 	week_ending_date,
      -- 	check_week_ending_date
      -- ;
      -- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
      --
      SET @Swgv_Earnings_Record_Count = (SELECT COUNT(*)
                                         FROM   #tresult
                                         WHERE  record_type = 'Earnings')

      IF @Swgv_Earnings_Record_Count < 1
        BEGIN
            SELECT *
            INTO   #tresultclone
            FROM   #tresult

            INSERT INTO #tresult
                        (record_type,
                         pono,
                         tk1_val,
                         employee_name,
                         work_date,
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
                   pono,
                   '001' AS tk1_val,
                   'EMPLOYEE, TEST' AS employee_name,
                   COALESCE(MAX(work_date), MAX(check_date), MAX(invoice_date)) AS work_date,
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
            FROM   #tresultclone
            WHERE  isnull(CONVERT(VARCHAR, record_type), '') <> 'Earnings'
            GROUP  BY
              pono,
              invoice_number
        END

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat(LEFT(concat(isnull(CONVERT(VARCHAR, pono), ''), '-', isnull(CONVERT(VARCHAR, (CASE WHEN record_type = 'Earnings' THEN cost_code ELSE tk1_val_fringe END)), '')) + REPLICATE(' ', 16)
                    ,
                    16),
             @Swgv_Field_Delimiter, --dbo.RPAD(,16,' '),@SWGV_field_delimiter,
             LEFT(isnull(CONVERT(VARCHAR, pono), '')
                  + REPLICATE(' ', 10), 10), @Swgv_Field_Delimiter, --dbo.RPAD(ISNULL(CONVERT(VARCHAR,pono),''),10,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 3), 3), @Swgv_Field_Delimiter, --dbo.RPAD('',3,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 3), 3), @Swgv_Field_Delimiter, --dbo.RPAD('',3,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 3), 3), @Swgv_Field_Delimiter, --dbo.RPAD('',3,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 2), 2), @Swgv_Field_Delimiter, --dbo.RPAD('',2,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 1), 1), @Swgv_Field_Delimiter, --dbo.RPAD('',1,' '),@SWGV_field_delimiter,
             LEFT(isnull(employee_name, '')
                  + REPLICATE(' ', 45), 45), @Swgv_Field_Delimiter, --dbo.RPAD(ISNULL(employee_name,''),45,' '),@SWGV_field_delimiter,
             (CASE
                WHEN check_date IS NULL THEN
                  SPACE(8)
                ELSE
                  format(check_date, 'MM/dd/yy')
              END), @Swgv_Field_Delimiter, LEFT(isnull(formatted_social_security, '')
                                                + REPLICATE(' ', 11), 11), @Swgv_Field_Delimiter, --dbo.RPAD(ISNULL(formatted_social_security,''),11,' '),@SWGV_field_delimiter,				
             RIGHT(REPLICATE(' ', 15)
                   + LEFT(isnull(CONVERT(VARCHAR, transaction_amount), ''), 15), 15), @Swgv_Field_Delimiter, LEFT(isnull(check_number, '') + REPLICATE(' ', 10), 10), @Swgv_Field_Delimiter, LEFT(
             isnull(invoice_number, '')
             + REPLICATE(' ', 10), 10), @Swgv_Field_Delimiter, LEFT(isnull(occupation, '') + REPLICATE(' ', 30), 30), @Swgv_Field_Delimiter, LEFT(isnull(employee_address1, '')
                                                                                                                                                  + REPLICATE(' ', 25), 25), @Swgv_Field_Delimiter, LEFT
             (
             isnull(employee_address2, '')
             + REPLICATE(' ', 20), 20), @Swgv_Field_Delimiter, LEFT(isnull(employee_city, '')
                                                                    + REPLICATE(' ', 20), 20), @Swgv_Field_Delimiter, LEFT(isnull(employee_state, '')
                                                                                                                           + REPLICATE(' ', 2), 2), @Swgv_Field_Delimiter,
             --dbo.RPAD(ISNULL(employee_zip,''),5,' ')
             LEFT(isnull(employee_zip, '') + REPLICATE(' ', 5), 5))
      FROM   #tresult
      ORDER  BY
        invoice_number,
        social_security,
        work_date,
        idpay_card_gross_related

      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             concat(LEFT('FINAL_TOTALS' + REPLICATE(' ', 16), 16), @Swgv_Field_Delimiter, -- dbo.RPAD('FINAL_TOTALS',16,' '),@SWGV_field_delimiter,dbo.RPAD('',10,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 10), 10), @Swgv_Field_Delimiter, --RPAD('',10,' '),@field_delimiter,
             LEFT('' + REPLICATE(' ', 3), 3), @Swgv_Field_Delimiter, -- dbo.RPAD('',3,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 3), 3), @Swgv_Field_Delimiter, -- dbo.RPAD('',3,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 3), 3), @Swgv_Field_Delimiter, -- dbo.RPAD('',3,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 2), 2), @Swgv_Field_Delimiter, -- dbo.RPAD('',2,' '),@SWGV_field_delimiter,
             LEFT('' + REPLICATE(' ', 1), 1), @Swgv_Field_Delimiter, -- dbo.RPAD('',1,' '),@SWGV_field_delimiter,
             LEFT('PAYROLL OFFSET' + REPLICATE(' ', 30), 30), @Swgv_Field_Delimiter, -- dbo.RPAD('PAYROLL OFFSET',30,' '),@SWGV_field_delimiter,
             (CASE
                WHEN check_date IS NULL THEN
                  SPACE(8)
                ELSE
                  format(MAX(check_date), 'MM/dd/yyyy')
              END), @Swgv_Field_Delimiter, (CASE
                                              WHEN invoice_date IS NULL THEN
                                                SPACE(11)
                                              ELSE
                                                format(MAX(invoice_date), 'MM/dd/yyyy')
                                            END), @Swgv_Field_Delimiter, RIGHT(REPLICATE(' ', 15) + isnull(CONVERT(VARCHAR, SUM((CASE WHEN record_type = 'Earnings' THEN earnings_amount ELSE
                                                                               transaction_amount END)
                                                                               )*-1), ''), 15), @Swgv_Field_Delimiter, LEFT('OLY' + REPLICATE(' ', 6), 6), @Swgv_Field_Delimiter, @Swgv_Field_Delimiter,
             (
             CASE
             WHEN check_date IS NULL THEN
               SPACE(8)
             ELSE
               format(MAX(check_date), 'MM/dd/yyy')
             END))
      FROM   #tresult
      GROUP  BY
        check_date,
        invoice_date

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultClone') IS NOT NULL
        DROP TABLE #tresultclone

      IF OBJECT_ID('tempdb..tResultFinal') IS NOT NULL
        DROP TABLE Tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_cost_code_export_crossroads] TO [db_executor]

Go 
