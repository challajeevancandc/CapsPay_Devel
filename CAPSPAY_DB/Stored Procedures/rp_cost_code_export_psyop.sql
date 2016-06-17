SET Quoted_identifier ON

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_psyop] @P_Invoice_Number_From VARCHAR(50),
                                                       @P_Invoice_Number_To   VARCHAR(50),
                                                       @P_Rpt_Format          VARCHAR(50),
                                                       @P_User_Id             BIGINT,
                                                       @P_Eor_Id              BIGINT
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      /*
      	EXEC [CapsPay].[rp_cost_code_export_psyop] @P_Invoice_Number_From = '1000509650' ,
      	@P_Invoice_Number_To = '1000509650' ,
      	@P_Rpt_Format = 'TXT',
      	@P_User_Id = '707',
      	@P_Eor_Id = 1;
      
      	EXEC [CapsPay].[rp_cost_code_export_psyop] @P_Invoice_Number_From = '1000482199',
      	@P_Invoice_Number_To  = '1000482199',
      	@P_Rpt_Format = 'TXT',
      	@P_User_Id = 707,
      	@P_Eor_Id = 1; 
      
      	EXEC [CapsPay].[rp_cost_code_export_psyop] @P_Invoice_Number_From = '1000572428',
      	@P_Invoice_Number_To  = '1000572428',
      	@P_Rpt_Format = 'TXT',
      	@P_User_Id = 707,
      	@P_Eor_Id= 1; 
      
      
      */
      DECLARE @Swgv_Field_Delimiter VARCHAR(10)

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      CREATE TABLE #texport
        (
           id           INT IDENTITY,
           record_order INT,
           data_record  VARCHAR(8000)
        )

      CREATE TABLE #tresult
        (
           eor                VARCHAR(50),
           invoice_number     VARCHAR(255),
           invoice_date       DATE,
           po_number          VARCHAR(20),
           tk1                VARCHAR(20),
           work_date          DATE,
           employee_name      VARCHAR(100),
           transaction_amount DECIMAL(18, 2)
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
           check_week_ending_date    DATE,
           employee_address1         VARCHAR(50),
           employee_address2         VARCHAR(50),
           employee_city             VARCHAR(50),
           employee_state            VARCHAR(2),
           employee_zip              VARCHAR(10),
           week_ending_date          DATE,
           tax_rebate                DECIMAL(18, 2),
           fringe_code               VARCHAR(100),
           is_standard_earnings_flag SMALLINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(50),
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

      IF @P_Eor_Id IS NULL
        BEGIN
            SELECT data_record
            FROM   #texport
            ORDER  BY
              record_order

            RETURN
        END

      IF UPPER(@P_Rpt_Format) = 'CSV'
        SET @Swgv_Field_Delimiter = ','
      ELSE
        SET @Swgv_Field_Delimiter = ','

      PRINT 'EXECUTE rp_stt_cost_code_export...';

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
                  (eor,
                   invoice_number,
                   invoice_date,
                   po_number,
                   tk1,
                   work_date,
                   employee_name,
                   transaction_amount)
      SELECT     eor.corp_code,
                 invoice_number,
                 CONVERT(DATE, finalized_date),
                 po_number,
                 iif(record_type = 'earnings', tk1_val, tk1_val_fringe),
                 work_date,
                 concat(employee_last_name, ', ', employee_first_name),
                 SUM(transaction_amount) AS transaction_amount
      FROM       #tworking
      INNER JOIN Eo_Eor_Employee ON Eo_Eor_Employee.Eor_Employee_Id = #tworking.ideor_employee
      INNER JOIN Aa_Eor eor ON eor.Eor_Id = Eo_Eor_Employee.Eor_id
      INNER JOIN Pr_Invoice inv ON #tworking.invoice_number = inv.invoice_num
      INNER JOIN Pr_Invoice_Group inv_gp ON inv_gp.invoice_group_id = inv.invoice_group_id
      WHERE      record_type = 'earnings'
      GROUP      BY
        eor.corp_code,
        invoice_number,
        CONVERT(DATE, finalized_date),
        po_number,
        iif(record_type = 'earnings', tk1_val, tk1_val_fringe),
        work_date,
        concat(employee_last_name, ', ', employee_first_name)

      --Inserting billings and fringes seperately, group by line_number(tk1_val_fringe) and max(work_date)
      INSERT INTO #tresult
                  (eor,
                   invoice_number,
                   invoice_date,
                   po_number,
                   tk1,
                   work_date,
                   employee_name,
                   transaction_amount)
      SELECT     eor.corp_code,
                 invoice_number,
                 CONVERT(DATE, finalized_date),
                 po_number,
                 tk1_val_fringe,
                 MAX(work_date),
                 concat(employee_last_name, ', ', employee_first_name),
                 SUM(transaction_amount) AS transaction_amount
      FROM       #tworking
      INNER JOIN Eo_Eor_Employee ON Eo_Eor_Employee.Eor_Employee_Id = #tworking.ideor_employee
      INNER JOIN Aa_Eor eor ON eor.Eor_Id = Eo_Eor_Employee.eor_id
      INNER JOIN Pr_Invoice inv ON #tworking.invoice_number = inv.invoice_num
      INNER JOIN Pr_Invoice_Group inv_gp ON inv_gp.Invoice_Group_Id = inv.Invoice_Group_Id
      WHERE      record_type <> 'earnings'
      GROUP      BY
        eor.corp_code,
        invoice_number,
        CONVERT(DATE, finalized_date),
        po_number,
        tk1_val_fringe,
        concat(employee_last_name, ', ', employee_first_name)

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat(eor, @Swgv_Field_Delimiter, invoice_number, @Swgv_Field_Delimiter, invoice_date, @Swgv_Field_Delimiter, po_number, @Swgv_Field_Delimiter, tk1, @Swgv_Field_Delimiter, work_date,
             @Swgv_Field_Delimiter, employee_name, @Swgv_Field_Delimiter, transaction_amount)
      FROM   #tresult
      ORDER  BY
        invoice_number,
        employee_name

      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             concat('INVOICE TOTAL: ', SUM(transaction_amount))
      FROM   #tresult

      SELECT data_record
      FROM   #texport
      ORDER  BY
        id

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_cost_code_export_psyop] TO [db_executor]

Go 
