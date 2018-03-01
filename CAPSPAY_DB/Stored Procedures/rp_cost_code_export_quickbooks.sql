SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_cost_code_export_quickbooks] @P_Invoice_Number_From BIGINT,
                                                        @P_Invoice_Number_To   BIGINT,
                                                        @P_Rpt_Format          VARCHAR(50),
                                                        @P_User_Id             INT,
                                                        @P_Eor_Id              TINYINT
AS
    SPROC:

  BEGIN
      
  /*
  
  
  EXEC [CapsPay].[rp_cost_code_export_quickbooks] @P_Invoice_Number_From = '1000480862',
  	@P_Invoice_Number_To = '1000480862',
  	@P_Rpt_Format = 'TXT',
  	@P_User_Id = '707',
  	@P_Eor_Id = 1;
  
  EXEC [CapsPay].[rp_cost_code_export_quickbooks] @P_Invoice_Number_From = '1000572428',
  	@P_Invoice_Number_To = '1000572428',
  	@P_Rpt_Format = 'TXT',
  	@P_User_Id = '707',
  	@P_Eor_Id = 1;
  
  
  */

      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @SWGV_field_delimiter VARCHAR(20)
      DECLARE @SWGV_username VARCHAR(100)
      DECLARE @SWGV_earnings_record_count BIGINT;

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tResultEarnings

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tResultFringes

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      CREATE TABLE #tResult
        (
           record_type               VARCHAR(50),
           idpay_card_gross_related  BIGINT,
           po_number                 VARCHAR(20),
           tk1_val                   VARCHAR(20),
           tk1_val_fringe            VARCHAR(20),
           cost_code                 VARCHAR(100),
           employee_name             VARCHAR(100),
           check_date                DATETIME,
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           transaction_amount        DECIMAL(18, 2) DEFAULT 0,
           check_number              INT,
           invoice_number            VARCHAR(255),
           invoice_date              DATETIME,
           idscheduleoccupation      BIGINT,
           occupation                VARCHAR(50),
           employee_address1         VARCHAR(40),
           employee_address2         VARCHAR(40),
           employee_city             VARCHAR(30),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           idcost_group              BIGINT,
           idcat_type                BIGINT,
           idfee_type                BIGINT,
           overhead_type_description VARCHAR(40)
        )

      CREATE TABLE #tExport
        (
           rec_id                    BIGINT IDENTITY NOT NULL,
           record_order              INT,
           data_record               VARCHAR(1000),
           social_security           VARCHAR(15),
           employee_name             VARCHAR(100),
           overhead_type_description VARCHAR(40),
           PRIMARY KEY(rec_id)
        )


            CREATE TABLE #tWorking
              (
                 recid                     BIGINT IDENTITY NOT NULL,
                 ideor                     BIGINT,
                 record_type               VARCHAR(50),
                 idpay_card_gross          BIGINT,
                 idpay_card_gross_related  BIGINT,
                 idpay_card                BIGINT,
                 idInvoice                 BIGINT,
                 idtimecard_billing        BIGINT,
                 idtimecard_header         BIGINT,
                 idtimecard_day            BIGINT,
                 idpay_sheet               BIGINT,
                 idtc_fringe               BIGINT,
                 idinvoice_group           BIGINT,
                 idBatch                   BIGINT,
                 idbatch_billing           BIGINT,
                 idEor_employee            BIGINT,
                 invoice_number            VARCHAR(255),
                 idClient                  BIGINT,
                 client_name               VARCHAR(100),
                 client_cost_code_label    VARCHAR(50),
                 project_name              VARCHAR(45),
                 idProject                 VARCHAR(255),
                 invoice_date              DATETIME,
                 work_date                 DATETIME,
                 original_work_date        DATETIME,
                 idcost_code               BIGINT,
                 idCost_group              BIGINT,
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

            CREATE INDEX idx_tWorking_idpay_sheet
              ON #tWorking (idpay_sheet)

            CREATE INDEX idx_tWorking_idpaycardgross
              ON #tWorking (idpay_card_gross)

            CREATE INDEX idx_tWorking_recordtype
              ON #tWorking (record_type, idpay_card_gross)

            CREATE INDEX idx_tWorking_idinvoicegroup
              ON #tWorking (idinvoice_group)


      -- We need this here because when running report, crystal does a database verify
      -- with all NULL parameters and it takes a long time if this code isn't here
      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT data_record
            FROM   #tExport
            ORDER  BY
              record_order,
              rec_id

            RETURN
        END

      IF UPPER(@P_Rpt_Format) = 'CSV'
        SET @SWGV_field_delimiter = '|'
      ELSE
        SET @SWGV_field_delimiter = '|'

      SET @SWGV_username = (SELECT concat(isnull((first_Name), ''), ' ', isnull((last_name), ''))
                            FROM   [CapsPay].sys_security_user
                            WHERE  Is_Deleted = 0
                                   AND Security_user_Id = @P_User_Id)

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

		-- SELECT * FROM #tWorking

      --SELECT * FROM #tResult where idpay_card_gross_related='64960505'
      INSERT INTO #tResult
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
      SELECT #tWorking.record_type,
             #tWorking.idpay_card_gross_related,
             #tWorking.po_number,
             #tWorking.tk1_val,
             #tWorking.tk1_val_fringe,
             #tWorking.cost_code,
             #tWorking.employee_name,
             #tWorking.check_date,
             #tWorking.social_security,
             #tWorking.formatted_social_security,
             #tWorking.transaction_amount,
             #tWorking.check_number,
             #tWorking.invoice_number,
             #tWorking.invoice_date,
             #tWorking.idscheduleoccupation,
             #tWorking.occupation,
             #tWorking.employee_address1,
             #tWorking.employee_address2,
             #tWorking.employee_city,
             #tWorking.employee_state,
             #tWorking.employee_zip,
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
      FROM   #tWorking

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
      INTO   #tResultEarnings
      FROM   #tResult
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
        employee_zip

      --select * from #tResult where tk1_val_fringe=841
      -- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
      --
      SET @SWGV_earnings_record_count = CAST((SELECT COUNT(*)
                                              FROM   #tResult
                                              WHERE  record_type = 'Earnings') AS VARCHAR(MAX))

      IF @SWGV_earnings_record_count < 1
        INSERT INTO #tResultEarnings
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
               '000000' AS check_number,
               invoice_number,
               'EARNINGS' AS occupation,
               '' AS employee_address1,
               '' AS employee_address2,
               '' AS employee_city,
               '' AS employee_state,
               '' AS employee_zip
        FROM   #tResult
        WHERE  isnull(CONVERT(VARCHAR, record_type), '') <> 'Earnings'
        GROUP  BY
          po_number,
          invoice_number

      -- 	overhead_type_description,
      SELECT po_number,
             (tk1_val_fringe) AS tk1_val_fringe,
             --	overhead_type_description,
             'FRINGES' AS overhead_type_description,
             (COALESCE(check_date, invoice_date)) AS check_date,
             '000000000' AS social_security,
             '000-00-0000' AS formatted_social_security,
             SUM(transaction_amount) AS transaction_amount,
             '000000' AS check_number,
             (invoice_number) AS invoice_number,
             '' AS employee_address1,
             '' AS employee_address2,
             '' AS employee_city,
             '' AS employee_state,
             '' AS employee_zip
      INTO   #tResultFringes
      FROM   #tResult
      WHERE  isnull(CONVERT(VARCHAR, record_type), '') <> 'Earnings'
             AND (#tResult.overhead_type_description NOT LIKE '%PER DIEM%')
      GROUP  BY
        po_number,
        tk1_val_fringe,
        COALESCE(check_date, invoice_date),
        invoice_number

	-- SELECT * INTO ##tResult  FROM #tResult

      --select * from 
      -- select record_type,idpay_card_gross_related,transaction_amount from #tWorking where tk1_val_fringe=841 AND transaction_amount='-15.20' order by idpay_card_gross_related desc
      --select * from #tResultFringes where tk1_val_fringe=841 order by transaction_amount desc
      INSERT #tExport
             (record_order,
              data_record,
              social_security,
              employee_name,
              overhead_type_description)
      SELECT 1 AS record_order,
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, po_number), '')+'-'+isnull(CONVERT(VARCHAR, tk1_val), ''), 16, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(isnull(CONVERT(VARCHAR, po_number), ''), 10, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 2, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 1, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(isnull((employee_name), ''), 45, ' ')
             + @SWGV_field_delimiter + (CASE
                                          WHEN check_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, check_date, 1)
                                        END) + @SWGV_field_delimiter + [CapsPay].rpad(isnull((formatted_social_security), ''), 11, ' ') + @SWGV_field_delimiter + RIGHT(
             REPLICATE(' ', 15)
             + LEFT(isnull(CONVERT(VARCHAR, transaction_amount), ''), 15), 15) + @SWGV_field_delimiter + [CapsPay].rpad(isnull(LTRIM(RTRIM(check_number)), '000000'), 10, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((invoice_number), ''), 10, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((UPPER(occupation)), ''), 30, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_address1), ''), 25, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((employee_address2), ''), 25, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_city), ''), 20, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((employee_state), ''), 2, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_zip), ''), 5, ' '),
             social_security,
             employee_name,
             [CapsPay].rpad(isnull((UPPER(occupation)), ''), 30, ' ') AS overhead_type_description
      FROM   #tResultEarnings tResult
      ORDER  BY
        invoice_number,
        social_security

      /* 2014-12-04: add per diem deductions to output */
      INSERT #tExport
             (record_order,
              data_record,
              social_security,
              employee_name,
              overhead_type_description)
      SELECT 1 AS record_order,
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, po_number), '')+'-'+isnull((tk1_val), ''), 16, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(isnull(CONVERT(VARCHAR, po_number), ''), 10, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 2, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 1, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(employee_name, 45, ' ')
             + @SWGV_field_delimiter + (CASE
                                          WHEN check_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, check_date, 1)
                                        END) + @SWGV_field_delimiter + [CapsPay].rpad(isnull((formatted_social_security), ''), 11, ' ') + @SWGV_field_delimiter + RIGHT(
             REPLICATE(' ', 15)
             + LEFT(isnull(CONVERT(VARCHAR, transaction_amount), ''), 15), 15) + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, LTRIM(RTRIM(check_number))), '000000'), 10, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, invoice_number), ''), 10, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((overhead_type_description), ''), 30, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_address1), ''), 25, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((employee_address2), ''), 25, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_city), ''), 20, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((employee_state), ''), 2, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_zip), ''), 5, ' '),
             social_security,
             employee_name,
             overhead_type_description
      FROM   #tResult
      WHERE  isnull(CONVERT(VARCHAR, record_type), '') <> 'Earnings'
             AND (#tResult.overhead_type_description LIKE '%PER DIEM%')
      ORDER  BY
        invoice_number,
        tk1_val_fringe

      INSERT #tExport
             (record_order,
              data_record,
              overhead_type_description)
      SELECT 2 AS record_order,
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, po_number), '')+'-'+isnull((tk1_val_fringe), ''), 16, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad(isnull(CONVERT(VARCHAR, po_number), ''), 10, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 3, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 2, ' ')
             + @SWGV_field_delimiter + [CapsPay].rpad('', 1, ' ')
             + @SWGV_field_delimiter
             + [CapsPay].rpad('FRINGES', 45, ' ')
             + @SWGV_field_delimiter + (CASE
                                          WHEN check_date IS NULL THEN
                                            SPACE(8)
                                          ELSE
                                            CONVERT(VARCHAR, check_date, 1)
                                        END) + @SWGV_field_delimiter + [CapsPay].rpad(isnull((formatted_social_security), ''), 11, ' ') + @SWGV_field_delimiter + RIGHT(
             REPLICATE(' ', 15)
             + LEFT(isnull(CONVERT(VARCHAR, transaction_amount), ''), 15), 15) + @SWGV_field_delimiter + [CapsPay].rpad(isnull(LTRIM(RTRIM(check_number)), '000000'), 10, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((invoice_number), ''), 10, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((overhead_type_description), ''), 30, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_address1), ''), 25, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((employee_address2), ''), 25, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_city), ''), 20, ' ') + @SWGV_field_delimiter + [CapsPay].rpad(isnull((employee_state), ''), 2, ' ') + @SWGV_field_delimiter +
             [CapsPay].rpad(isnull((employee_zip), ''), 5, ' '),
             overhead_type_description
      FROM   #tResultFringes tResult
      ORDER  BY
        invoice_number,
        tk1_val_fringe

      SELECT data_record
      FROM   #tExport
      ORDER  BY
        record_order,
        social_security,
        employee_name,
        overhead_type_description,
        rec_id

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tResultEarnings') IS NOT NULL
        DROP TABLE #tResultEarnings

      IF OBJECT_ID('tempdb..#tResultFringes') IS NOT NULL
        DROP TABLE #tResultFringes

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking
  END 

GO
GRANT EXECUTE ON  [CapsPay].[rp_cost_code_export_quickbooks] TO [db_executor]
GO
