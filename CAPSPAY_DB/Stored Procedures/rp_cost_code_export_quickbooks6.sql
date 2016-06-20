SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_quickbooks6] @P_Invoice_Number_From VARCHAR(50),
                                                             @P_Invoice_Number_To   VARCHAR(50),
                                                             @P_Rpt_Format          VARCHAR(50),
                                                             @P_User_Id             BIGINT,
                                                             @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      /*
       
           EXEC [CapsPay].[rp_cost_code_export_quickbooks6]
             @P_Invoice_Number_From = '1000573276',
             @P_Invoice_Number_To = '1000573276',
             @P_Rpt_Format = 'CSV',
             @P_User_Id = 707,
             @P_Eor_Id = 1
       
       
       EXEC [CapsPay].[rp_cost_code_export_quickbooks6] @P_Invoice_Number_From = '1000480862',
       		@P_Invoice_Number_To = '1000480862',
       		@P_Rpt_Format = 'TXT',
       		@P_User_Id = 707,
       		@P_Eor_Id = 1;
       
       EXEC  [CapsPay].[rp_cost_code_export_quickbooks6] @P_Invoice_Number_From = '1000572428',
       		@P_Invoice_Number_To = '1000572428',
       		@P_Rpt_Format = 'TXT',
       		@P_User_Id = 707,
       		@P_Eor_Id = 1;
       */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Field_Delimiter VARCHAR(20);
      DECLARE @Swgv_Username VARCHAR(100);
      DECLARE @Swgv_Earnings_Record_Count BIGINT;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult;

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tresultearnings;

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tresultfringes;

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      CREATE TABLE #tresult
        (
           record_type               VARCHAR(50),
           idpay_card_gross_related  BIGINT,
           po_number                 VARCHAR(20),
           tk1_val                   VARCHAR(20),
           tk1_val_fringe            VARCHAR(20),
           cost_code                 VARCHAR(100),
           employee_name             VARCHAR(100),
           work_date                 DATE,
           check_date                DATE,
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           transaction_amount        DECIMAL(18, 2) DEFAULT 0,
           check_number              INT,
           invoice_number            VARCHAR(255),
           idscheduleoccupation      BIGINT,
           occupation                VARCHAR(50),
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           idcost_group              BIGINT,
           idcat_type                BIGINT,
           idfee_type                BIGINT,
           overhead_type_description VARCHAR(60),
           pay_type                  VARCHAR(20) DEFAULT '',
           week_ending_date          DATETIME,
           project_name              VARCHAR(100),
           employee_first_name       VARCHAR(45),
           employee_last_name        VARCHAR(45),
        );

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(1000),
           PRIMARY KEY( rec_id )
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
           project_name              VARCHAR(100),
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
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATETIME,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag SMALLINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(60),
           PRIMARY KEY( recid )
        );

      CREATE INDEX Idx_tworking_idpay_sheet
        ON #tworking( idpay_sheet );

      CREATE INDEX Idx_tworking_idpaycardgross
        ON #tworking( idpay_card_gross );

      CREATE INDEX Idx_tworking_recordtype
        ON #tworking( record_type, idpay_card_gross );

      CREATE INDEX Idx_tworking_idinvoicegroup
        ON #tworking( idinvoice_group );

      CREATE NONCLUSTERED INDEX Ix_tworking_week_ending_date_work_date
        ON #tworking( week_ending_date, work_date )
        Include( Recid );

      CREATE NONCLUSTERED INDEX Ix_tworking_work_date_idpay_card_gross_related
        ON #tworking( work_date, idpay_card_gross_related )
        Include( Recid );

      CREATE NONCLUSTERED INDEX Ix_tworking_original_work_date_idpay_card_gross_related
        ON #tworking( original_work_date, idpay_card_gross_related )
        Include( Recid );

      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT data_record
            FROM   #texport
            ORDER  BY
              record_order,
              rec_id;

            RETURN;
        END;

      IF UPPER(@P_Rpt_Format) = 'CSV'
        SET @Swgv_Field_Delimiter = '|';
      ELSE
        SET @Swgv_Field_Delimiter = '|';

      SET @Swgv_Username = (SELECT concat(first_name, ' ', last_name)
                            FROM   [CapsPay].Sys_Security_User
                            WHERE  Is_deleted = 0
                                   AND Security_User_Id = @P_User_Id);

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
        @P_Eor_Id;

      UPDATE #tworking
      SET    invoice_number = concat(SUBSTRING(invoice_number, 2, 6), '-', SUBSTRING(invoice_number, 8, 3))

      INSERT INTO #tresult
                  (record_type,
                   idpay_card_gross_related,
                   po_number,
                   tk1_val,
                   tk1_val_fringe,
                   cost_code,
                   employee_name,
                   work_date,
                   check_date,
                   social_security,
                   formatted_social_security,
                   transaction_amount,
                   check_number,
                   invoice_number,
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
                   overhead_type_description,
                   pay_type,
                   week_ending_date,
                   employee_first_name,
                   employee_last_name,
                   project_name)
      SELECT #tworking.record_type,
             #tworking.idpay_card_gross_related,
             #tworking.po_number,
             #tworking.tk1_val,
             CASE
               WHEN pay_type IS NULL THEN
                 tk1_val
               ELSE
                 tk1_val_fringe
             END tk1_val_fringe,
             #tworking.cost_code,
             #tworking.employee_name,
             #tworking.work_date,
             #tworking.check_date,
             #tworking.social_security,
             #tworking.formatted_social_security,
             #tworking.transaction_amount,
             #tworking.check_number,
             #tworking.invoice_number,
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
             UPPER(overhead_type_description) AS overhead_type_description,
             pay_type,
             week_ending_date,
             employee_first_name,
             employee_last_name,
             project_name
      FROM   #tworking;

      SELECT record_type,
             po_number,
             tk1_val,
             employee_name,
             MAX(work_date) AS work_end_date,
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
             employee_zip,
             MAX(week_ending_date) week_ending_date,
             employee_first_name,
             employee_last_name,
             project_name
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
        employee_zip,
        employee_first_name,
        employee_last_name,
        project_name;

      SELECT po_number,
             tk1_val_fringe,
             overhead_type_description,
             check_date,
             -- (CASE WHEN pay_type IS NULL THEN social_security ELSE '000000000' END)  AS social_security,
             '000000000' AS social_security,
             (CASE
                WHEN pay_type IS NULL THEN
                  MIN(formatted_social_security)
                ELSE
                  '000-00-0000'
              END) AS formatted_social_security,
             --'000-00-0000' AS formatted_social_security,
             SUM(transaction_amount) AS transaction_amount,
             '000000' AS check_number,
             invoice_number,
             '' AS employee_address1,
             '' AS employee_address2,
             '' AS employee_city,
             '' AS employee_state,
             '' AS employee_zip,
             pay_type AS pay_type,
             MIN(employee_name) AS employee_name,
             MAX(week_ending_date) week_ending_date,
             MAX(employee_first_name) employee_first_name,
             MAX(employee_last_name) employee_last_name,
             project_name
      INTO   #tresultfringes
      FROM   #tresult
      WHERE  isnull((record_type), '') <> 'Earnings'
      GROUP  BY
        po_number,
        tk1_val_fringe,
        overhead_type_description,
        check_date,
        invoice_number,
        pay_type,
        project_name;

      INSERT INTO #texport
                  (record_order,
                   data_record)
      SELECT 1 AS record_order,
             concat(isnull(tk1_val, ''), @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, format(check_date, 'MM/dd/yyyy'), @Swgv_Field_Delimiter, 'WE ', format(week_ending_date, 'MM/dd/yy'),
             @Swgv_Field_Delimiter, project_name, @Swgv_Field_Delimiter, isnull(po_number, ''), @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, invoice_number), ''), @Swgv_Field_Delimiter, isnull(
             CONVERT(VARCHAR, transaction_amount), '0.00'), @Swgv_Field_Delimiter, 'ImportWages', @Swgv_Field_Delimiter, SUBSTRING(invoice_number, 1, 5), @Swgv_Field_Delimiter, 'False',
             @Swgv_Field_Delimiter, '',
             @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, transaction_amount), '0.00'), @Swgv_Field_Delimiter, '1', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, employee_last_name, ' ',
             employee_first_name,
             @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, '',
             @Swgv_Field_Delimiter,
             '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, format(week_ending_date, ' MM/dd/yy'), @Swgv_Field_Delimiter, '',
             @Swgv_Field_Delimiter
             , '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, employee_last_name, ' ', employee_first_name, @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '',
             @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '')
      FROM   #tresultearnings tResult
      ORDER  BY
        invoice_number,
        social_security,
        occupation,
        transaction_amount;

      INSERT INTO #texport
                  (record_order,
                   data_record)
      SELECT 2 AS record_order,
             concat(isnull(tk1_val_fringe, ''), @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, format(check_date, 'MM/dd/yyyy'), @Swgv_Field_Delimiter, 'WE ', format(week_ending_date, 'MM/dd/yy'),
             @Swgv_Field_Delimiter, project_name, @Swgv_Field_Delimiter, isnull(po_number, ''), @Swgv_Field_Delimiter, isnull(invoice_number, ''), @Swgv_Field_Delimiter,
             isnull(CONVERT(VARCHAR, transaction_amount), '0.00'), @Swgv_Field_Delimiter, 'ImportWages', @Swgv_Field_Delimiter, SUBSTRING(isnull(invoice_number, SPACE(10)), 1, 5),
             @Swgv_Field_Delimiter,
             'False',
             @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, transaction_amount), '0.00'), @Swgv_Field_Delimiter, '1', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter,
             employee_last_name
             , ' ', employee_first_name, @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, 'False',
             @Swgv_Field_Delimiter,
             '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, format(week_ending_date, ' MM/dd/yy'),
             @Swgv_Field_Delimiter
             , '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, 'False', @Swgv_Field_Delimiter, employee_last_name, ' ', employee_first_name, @Swgv_Field_Delimiter, '',
             @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '', @Swgv_Field_Delimiter, '')
      FROM   #tresultfringes tResult
      ORDER  BY
        invoice_number,
        tk1_val_fringe,
        overhead_type_description,
        transaction_amount;

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult;

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tresultearnings;

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tresultfringes;

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport;

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;
  END;

Go

GRANT EXECUTE ON [CapsPay].[rp_cost_code_export_quickbooks6] TO [db_executor]

Go 
