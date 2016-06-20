SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_need_staff1_sum] @P_Invoice_Number_From VARCHAR(50),
                                                                 @P_Invoice_Number_To   VARCHAR(50),
                                                                 @P_Rpt_Format          VARCHAR(50),
                                                                 @P_User_Id             BIGINT,
                                                                 @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      /*
      
          EXEC [CapsPay].[rp_cost_code_export_need_staff1_sum]
            @P_Invoice_Number_From = '1000573276',
            @P_Invoice_Number_To = '1000573276',
            @P_Rpt_Format = 'CSV',
            @P_User_Id = 707,
            @P_Eor_Id = 1
      
      
      EXEC [CapsPay].[rp_cost_code_export_need_staff1_sum] @P_Invoice_Number_From = '1000480862',
      		@P_Invoice_Number_To = '1000480862',
      		@P_Rpt_Format = 'TXT',
      		@P_User_Id = 707,
      		@P_Eor_Id = 1;
      
      EXEC  [CapsPay].[rp_cost_code_export_need_staff1_sum] @P_Invoice_Number_From = '1000572428',
      		@P_Invoice_Number_To = '1000572428',
      		@P_Rpt_Format = 'TXT',
      		@P_User_Id = 707,
      		@P_Eor_Id = 1;
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Swgv_Field_Delimiter VARCHAR(8000)

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      CREATE TABLE #tresult
        (
           record_type                 VARCHAR(50),
           invoice_number              VARCHAR(255),
           work_date                   DATE,
           tk1_val                     VARCHAR(15),
           tk1_val_fringe              VARCHAR(20),
           tk1                         VARCHAR(20),
           employee_name               VARCHAR(100),
           employee_number             VARCHAR(15),
           transaction_amount          DECIMAL(18, 2),
           check_date                  DATE,
           week_ending_date            DATE,
           check_date_thursday_of_week DATE,
           cvouchno                    VARCHAR(10),
           lcdigits                    VARCHAR(10),
           segment1                    VARCHAR(10)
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
        SET @Swgv_Field_Delimiter = ','
      ELSE
        SET @Swgv_Field_Delimiter = ','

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
                   work_date,
                   tk1_val,
                   tk1_val_fringe,
                   tk1,
                   employee_name,
                   employee_number,
                   transaction_amount,
                   check_date,
                   week_ending_date,
                   check_date_thursday_of_week,
                   cvouchno,
                   lcdigits,
                   segment1)
      SELECT    record_type,
                invoice_number,
                work_date,
                tk1_val,
                tk1_val_fringe,
                (CASE
                   WHEN record_type = 'earnings' THEN
                     tk1_val
                   ELSE
                     tk1_val_fringe
                 END) AS tk1,
                concat(employee_last_name, ', ', employee_first_name) AS employee_name,
                Eo_Eor_Employee_Master.ssn,
                isnull(transaction_amount, 0) AS transaction_amount,
                check_date,
                week_ending_date,
                (CASE
                   WHEN [CapsPay].weekday(check_date) IN(0, 1, 2) THEN
                     DATEADD(Day, (3 - [CapsPay].weekday(check_date)), check_date)
                   WHEN [CapsPay].weekday(check_date) IN(4, 5, 6) THEN
                     DATEADD(Day, (10 - [CapsPay].weekday(check_date)), check_date)
                   ELSE
                     check_date
                 END) AS check_date_thursday_of_week,
                isnull(CONVERT(VARCHAR, Cl_Client.external_client_id), '') AS cvouchno,
                (CASE
                   WHEN LEFT(Cl_Client.am_customer_num, 6) = 'DUMM01' THEN
                     '11'
                   ELSE
                     '13'
                 END) AS lcdigits,
                --	'13' AS lcdigits,
                (CASE
                   WHEN Eo_Eor_Employee_Master.ssn = '609686762' THEN
                     'MIG'
                   ELSE
                     '000'
                 END) AS segment1
      FROM      #tworking
      LEFT JOIN Cl_Client ON Cl_Client.client_id = #tworking.idclient
      LEFT JOIN Eo_Eor_Employee ON Eo_Eor_Employee.Eor_Employee_Id = #tworking.ideor_employee
		AND eo_eor_Employee.Is_Deleted = 0
		AND Cl_Client.Is_Deleted  = 0
	  LEFT JOIN Eo_Eor_Employee_Master ON Eo_Eor_Employee.Eor_Employee_Master_Id = Eo_Eor_Employee_Master.Eor_Employee_Master_Id
		and eo_eor_employee_master.Is_Deleted = 0;

      SELECT invoice_number,
             tk1,
             employee_name,
             SUM(transaction_amount) AS transaction_amount,
             --	IFNULL(transaction_amount,0) AS transaction_amount,
             week_ending_date,
             check_date_thursday_of_week,
             cvouchno,
             lcdigits,
             segment1
      INTO   #tresultfinal
      FROM   #tresult
      WHERE  isnull(record_type, '') = 'earnings'
      GROUP  BY
        invoice_number,
        tk1,
        employee_name,
        week_ending_date,
        check_date_thursday_of_week,
        cvouchno,
        lcdigits,
        segment1

      INSERT INTO #tresultfinal
      SELECT invoice_number,
             tk1,
             employee_name,
             SUM(transaction_amount) AS transaction_amount,
             --	IFNULL(transaction_amount,0) AS transaction_amount,
             week_ending_date,
             check_date_thursday_of_week,
             cvouchno,
             lcdigits,
             segment1
      FROM   #tresult
      WHERE  isnull(record_type, '') <> 'earnings'
      GROUP  BY
        invoice_number,
        tk1,
        employee_name,
        week_ending_date,
        check_date_thursday_of_week,
        cvouchno,
        lcdigits,
        segment1

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat('GL', @Swgv_Field_Delimiter, (CASE
                                                    WHEN week_ending_date IS NULL THEN
                                                      ''
                                                    ELSE
                                                      format(week_ending_date, 'MM/dd/yy')
                                                  END), @Swgv_Field_Delimiter, (CASE
                                                                                  WHEN check_date_thursday_of_week IS NULL THEN
                                                                                    ''
                                                                                  ELSE
                                                                                    format(check_date_thursday_of_week, 'MM/dd/yy')
                                                                                END), @Swgv_Field_Delimiter, '"', [CapsPay].rpad(isnull(employee_name, ''), 30, ' '), '"', @Swgv_Field_Delimiter,
             CONVERT(VARCHAR, transaction_amount), @Swgv_Field_Delimiter, '"', cvouchno, '-', lcdigits, '-000-', tk1, '.000"', @Swgv_Field_Delimiter, '"', cvouchno, '-', lcdigits, '-000-401.', isnull(
             segment1, '')
             , '"', @Swgv_Field_Delimiter, isnull(invoice_number, ''), @Swgv_Field_Delimiter, '"CAPS"')
      FROM   #tresultfinal
      ORDER  BY
        invoice_number,
        employee_name

      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             concat('INVOICE TOTAL: ', CONVERT(VARCHAR, SUM(transaction_amount)))
      FROM   #tresult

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

GRANT EXECUTE ON [CapsPay].[rp_cost_code_export_need_staff1_sum] TO [db_executor]

Go 
