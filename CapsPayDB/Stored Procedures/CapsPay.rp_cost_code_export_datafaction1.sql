SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_cost_code_export_datafaction1] @P_Invoice_From BIGINT,
                                                             @P_Invoice_To   BIGINT,
                                                             @P_Rptfmt       VARCHAR(50),
                                                             @P_User_Id      INT,
                                                             @P_Eor_Id       TINYINT
AS
    SPROC:

  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @V_Field_Delimiter VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(8000)

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      CREATE TABLE #tresult
        (
           po_number          VARCHAR(20),
           cost_code          VARCHAR(100),
           employee_name      VARCHAR(100),
           week_ending_date   DATE,
           check_date         DATE,
           social_security    VARCHAR(15),
           transaction_amount DECIMAL(18, 2) DEFAULT 0,
           check_number       INT,
           invoice_number     VARCHAR(255),
           occupation         VARCHAR(50),
           employee_address1  VARCHAR(40),
           employee_address2  VARCHAR(40),
           employee_city      VARCHAR(30),
           employee_state     VARCHAR(2),
           employee_zip       VARCHAR(10)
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

      IF UPPER(@P_Rptfmt) = 'CSV'
        SET @V_Field_Delimiter = '|'
      ELSE
        SET @V_Field_Delimiter = ''

      SET @V_User_Name = (SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                          FROM   Capspay.Sys_Security_User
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

      EXECUTE Capspay.rp_stt_cost_code_export
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Invoice_From,
        @P_Invoice_To,
        NULL,
        NULL,
        NULL,
        NULL,
        @P_Eor_Id

      INSERT INTO #tresult
                  (po_number,
                   cost_code,
                   employee_name,
                   week_ending_date,
                   check_date,
                   social_security,
                   transaction_amount,
                   check_number,
                   invoice_number,
                   occupation,
                   employee_address1,
                   employee_address2,
                   employee_city,
                   employee_state,
                   employee_zip)
      SELECT po_number,
             cost_code,
             employee_name,
             week_ending_date,
             check_date,
             social_security,
             SUM(transaction_amount) AS transaction_amount,
             check_number,
             invoice_number,
             occupation,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip
      FROM   #tworking
      GROUP  BY
        po_number,
        cost_code,
        employee_name,
        week_ending_date,
        check_date,
        social_security,
        check_number,
        invoice_number,
        occupation,
        employee_address1,
        employee_address2,
        employee_city,
        employee_state,
        employee_zip,
        (CASE
           WHEN record_type = 'Earnings' THEN
             'E'
           ELSE
             'F'
         END)

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat(Capspay.rpad(isnull(CONVERT(VARCHAR, cost_code), ''), 16, ' '), @V_Field_Delimiter, Capspay.rpad(isnull(CONVERT(VARCHAR, po_number), ''), 10, ' '), @V_Field_Delimiter,
             Capspay.rpad('', 3, ' '),
             @V_Field_Delimiter, Capspay.rpad('', 3, ' '), @V_Field_Delimiter, Capspay.rpad('', 3, ' '), @V_Field_Delimiter, Capspay.rpad('', 2, ' '), @V_Field_Delimiter, Capspay.rpad('', 1, ' '),
             @V_Field_Delimiter, Capspay.rpad(concat(isnull(employee_name, ''), ' ', 'W/E ', format(week_ending_date, 'MM/dd/yy')), 45, ' '), @V_Field_Delimiter, (CASE
             WHEN check_date IS NULL THEN
               SPACE(8)
             ELSE
               format(check_date, 'MM/dd/yy')
             END), @V_Field_Delimiter, Capspay.rpad(isnull(social_security, ''), 11, ' '), @V_Field_Delimiter, RIGHT(REPLICATE(' ', 15)
                                                                                                                     + LEFT(isnull(CONVERT(VARCHAR, transaction_amount), ''), 15), 15),
             @V_Field_Delimiter
             ,
             Capspay.rpad(isnull(CONVERT(VARCHAR, check_number), ''), 10, ' '), @V_Field_Delimiter, Capspay.rpad(isnull(CONVERT(VARCHAR, invoice_number), ''), 10, ' '), @V_Field_Delimiter,
             Capspay.rpad(isnull(occupation, ''), 30, ' '), @V_Field_Delimiter, Capspay.rpad(isnull(employee_address1, ''), 25, ' '), @V_Field_Delimiter,
             Capspay.rpad(isnull(employee_address2, ''), 25, ' ')
             ,
             @V_Field_Delimiter,
             Capspay.rpad(isnull(employee_city, ''), 20, ' '), @V_Field_Delimiter, Capspay.rpad(isnull(employee_state, ''), 2, ' '), @V_Field_Delimiter, Capspay.rpad(isnull(employee_zip, ''), 5, ' '))
      FROM   #tresult
      ORDER  BY
        invoice_number,
        social_security

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking
  END 
GO
