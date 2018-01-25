SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[Rp_cost_code_export_cpas2] @P_Invoice_Number_From BIGINT,
                                                       @P_Invoice_Number_To   BIGINT,
                                                      @P_Rpt_Format          VARCHAR(50),
                                                      @P_User_Id             BIGINT,
                                                      @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @Field_Delimiter VARCHAR(2)
      DECLARE @Username VARCHAR(100)
      DECLARE @Earnings_Record_Count INT;

      IF Object_id('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking;

      IF Object_id('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult;

      IF Object_id('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport;
/*EXEC [CapsPay].[rp_cost_code_export_cpas2] @P_Invoice_Number_From = '1000572428',
  	@P_Invoice_Number_To = '1000572428',
  	@P_Rpt_Format = 'TXT',
  	@P_User_Id = 707,
  	@P_Eor_Id = 1; */
      CREATE TABLE #tResult
        (
           record_type               VARCHAR(50),
           invoice_number            VARCHAR(255),
           invoice_date              DATETIME,
           work_date                 DATETIME,
           pono                      VARCHAR(20),
           cattype                   VARCHAR(10),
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
           week_ending_date          DATETIME,
           check_week_ending_date    DATETIME
        );

      CREATE TABLE #tExport
        (
           rec_id        BIGINT IDENTITY NOT NULL,
           record_order  INT,
           data_record   VARCHAR(1000),
           left_record   VARCHAR(1000),
           middle_record VARCHAR(1000),
           right_record  VARCHAR(1000),
           line_amount   NUMERIC(16, 2)
           PRIMARY KEY(rec_id)
        );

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
            ORDER  BY record_order,
                      rec_id

            RETURN
        END

      IF Upper(@P_Rpt_Format) = 'CSV'
        SET @Field_Delimiter = '|';
      ELSE
        SET @Field_Delimiter = '';

      SELECT @Username = Isnull(first_Name, '') + ' '
                         + Isnull(last_name, '')
      FROM   CapsPay.Sys_Security_User
      WHERE  Is_Deleted = 0
             AND Security_User_Id = @P_User_Id;

      EXECUTE CapsPay.rp_stt_cost_code_export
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

      -- PRINT 'INSERT INTO #tResult';
      INSERT INTO #tResult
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
                   check_week_ending_date)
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
             ( CASE
                 WHEN is_standard_earnings_flag = 1 THEN Isnull(earnings_units, 0)
                 ELSE 0
               END )                       AS earnings_units,
             ( CASE
                 WHEN is_standard_earnings_flag = 1 THEN rate
                 ELSE 0
               END )                       AS rate,
             Isnull(transaction_amount, 0) AS transaction_amount,
             Isnull(overtime_amount, 0)    AS overtime_amount,
             Isnull(( CASE
                        WHEN record_type = 'Earnings' THEN transaction_amount
                        ELSE 0
                      END ), 0)            AS earnings_amount,
             check_number,
             check_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             Isnull(fica, 0)               AS fica,
             Isnull(medicare, 0)           AS medicare,
             Isnull(fui, 0)                AS fui,
             Isnull(sui, 0)                AS sui,
             Isnull(wc, 0)                 AS wc,
             Isnull(handling_fee, 0)       AS phw,
             Isnull(phw, 0)                AS phw,
             week_ending_date,
             check_week_ending_date
      FROM   #tWorking;

      -- PRINT 'INSERT INTO #tResultTemp FROM #tResult';
      SELECT invoice_number,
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
             Sum(earnings_units)  AS earnings_units,
             rate,
             Sum(overtime_amount) AS overtime_amount,
             Sum(earnings_amount) AS earnings_amount,
             check_number,
             check_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             Sum(fica)            AS fica,
             Sum(medicare)        AS medicare,
             Sum(fui)             AS fui,
             Sum(sui)             AS sui,
             Sum(wc)              AS wc,
             Sum(handling_fee)    AS handling_fee,
             Sum(phw)             AS phw,
             week_ending_date,
             check_week_ending_date
      INTO   #tResultTemp
      FROM   #tResult
      GROUP  BY invoice_number,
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
                week_ending_date,
                check_week_ending_date;

      SELECT tResultTemp.invoice_number,
             tResultTemp.week_ending_date,
             tResultTemp.pono,
             tResultTemp.cattype,
             tResultTemp.tk1_val,
             tResultTemp.formatted_social_security,
             tResultTemp.employee_name,
             Sum(tResultTemp.earnings_units)  AS earnings_units,
             Sum(tResultTemp.rate)            AS rate,
             Sum(tResultTemp.overtime_amount) AS overtime_amount,
             Sum(tResultTemp.earnings_amount) AS earnings_amount,
             tResultTemp.check_number,
             tResultTemp.check_date,
             tResultTemp.employee_address1,
             tResultTemp.employee_address2,
             tResultTemp.employee_city,
             tResultTemp.employee_state,
             tResultTemp.employee_zip,
             Sum(tResultTemp.fica)            AS fica,
             Sum(medicare)                    AS medicare,
             Sum(tResultTemp.fui)             AS fui,
             Sum(tResultTemp.sui)             AS sui,
             Sum(tResultTemp.wc)              AS wc,
             Sum(tResultTemp.handling_fee)    AS handling_fee,
             Sum(phw)                         AS phw,
             tResultTemp.tk2_val,
             tResultTemp.tk3_val,
             tResultTemp.tk4_val,
             tResultTemp.tk5_val,
             tResultTemp.tk6_val,
             tResultTemp.tk7_val,
             tResultTemp.tk8_val,
             tResultTemp.tk9_val,
             tResultTemp.tk10_val,
             Space(30)                        AS fringe_code,
             Sum(earnings_amount)             AS transaction_amount,
             check_date                       AS invoice_date,
             tk1_val                          AS tk1_val_fringe
      INTO   #tResultFinal
      FROM   #tResultTemp tResultTemp
      GROUP  BY tResultTemp.invoice_number,
                tResultTemp.week_ending_date,
                tResultTemp.pono,
                tResultTemp.cattype,
                tResultTemp.tk1_val,
                tResultTemp.social_security,
                tResultTemp.formatted_social_security,
                tResultTemp.employee_name,
                tResultTemp.check_number,
                tResultTemp.check_date,
                tResultTemp.employee_address1,
                tResultTemp.employee_address2,
                tResultTemp.employee_city,
                tResultTemp.employee_state,
                tResultTemp.employee_zip,
                tResultTemp.phw,
                tResultTemp.tk2_val,
                tResultTemp.tk3_val,
                tResultTemp.tk4_val,
                tResultTemp.tk5_val,
                tResultTemp.tk6_val,
                tResultTemp.tk7_val,
                tResultTemp.tk8_val,
                tResultTemp.tk9_val,
                tResultTemp.tk10_val
      ORDER  BY tResultTemp.invoice_number,
                tResultTemp.social_security,
                tResultTemp.check_date,
                tResultTemp.week_ending_date,
                tResultTemp.cattype;

      -- PRINT 'begin::INSERT #tExport ... 1 as record_order';
      -- SELECT * FROM #tResultFinal ORDER BY invoice_number, formatted_social_security, week_ending_date, .cattype;
      INSERT #tExport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             Concat(CapsPay.Rpad(Isnull(tResultFinal.invoice_number, ''), 10, ' '), @Field_Delimiter, ( CASE
                                                                                                          WHEN tResultFinal.week_ending_date IS NULL THEN Space(8)
                                                                                                          ELSE Format(tResultFinal.week_ending_date, 'MMddyyyy')
                                                                                                        END ), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.pono, ''), 10, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.cattype, ''), 10, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk1_val, ''), 6, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.formatted_social_security, ''), 11, ' '), @Field_Delimiter, CapsPay.Rpad(( CASE
                                                                                                                                                                                                                                                                                                                                                                                                                                                                            WHEN tResultFinal.week_ending_date IS NULL THEN 'WE0000-'
                                                                                                                                                                                                                                                                                                                                                                                                                                                                            ELSE Concat('WE', Format(tResultFinal.week_ending_date, 'MMdd'), '-')
                                                                                                                                                                                                                                                                                                                                                                                                                                                                          END ), 7, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.employee_name, ''), 18, ' '), @Field_Delimiter, CapsPay.Rpad(0, 6, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(CONVERT(DECIMAL(6, 2), tResultFinal.earnings_units), 0)), 6, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(CONVERT(DECIMAL(12, 6), tResultFinal.rate), 0)), 9, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(tResultFinal.overtime_amount, 0)), 9, ' '), @Field_Delimiter,
             CapsPay.Rpad(CONVERT(VARCHAR, Isnull(
                          tResultFinal.earnings_amount, 0)), 9, ' ')
             ,
             @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.check_number, ''), 10, ' '), @Field_Delimiter, ( CASE
             WHEN tResultFinal.check_date IS NULL THEN Space(8)
             ELSE Format(tResultFinal.check_date, 'MMddyyyy')
             END ), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.employee_address1, ''), 50, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.employee_address2, ''), 50, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.employee_city, ''), 50, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.employee_state, ''), 2, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.employee_zip, ''), 16, ' '), @Field_Delimiter, Space(20), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Cast(Isnull(tResultFinal.fica, 0.00)
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  + Isnull(tResultFinal.medicare, 0) AS DECIMAL(18, 2))), 10, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(tResultFinal.fui, 0.00)), 10, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(tResultFinal.sui, 0.00)), 10, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(tResultFinal.wc, 0.00)), 10, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(tResultFinal.handling_fee, 0.00)), 10, ' '), @Field_Delimiter,
             CapsPay.Rpad(CONVERT(VARCHAR, Isnull(
                          tResultFinal.phw, 0.00)), 10, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(tResultFinal.phw, 0.00)), 10, ' '), @Field_Delimiter, CapsPay.Rpad(CONVERT(VARCHAR, Isnull(tResultFinal.phw, 0.00)), 10, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(NULL, '0.00'), 10, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(NULL, '0.00'), 10, ' '), @Field_Delimiter, Space(15), @Field_Delimiter, CapsPay.Rpad(Isnull('E', ''), 1, ' '), @Field_Delimiter, ( CASE
             WHEN tResultFinal.week_ending_date IS NULL THEN Space(8)
             ELSE Format(tResultFinal.week_ending_date, 'MMddyyyy')
             END ), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk1_val, ''), 15, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk2_val, ''), 15, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk3_val, ''), 15, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk4_val, ''), 15, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk5_val, ''), 15, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk6_val, ''), 6, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk7_val, ''), 6, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk8_val, ''), 6, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk9_val, ''), 6, ' '), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk10_val, ''), 10, ' '), @Field_Delimiter, '')
      FROM   #tResultFinal tResultFinal
      WHERE  earnings_amount != 0
      ORDER  BY tResultFinal.invoice_number,
                tResultFinal.formatted_social_security,
                tResultFinal.week_ending_date,
                tResultFinal.cattype;

      
      TRUNCATE TABLE #tResultFinal;

      
      INSERT INTO #tResultFinal
                  (invoice_number,
                   week_ending_date,
                   pono,
                   cattype,
                   formatted_social_security,
                   fringe_code,
                   employee_name,
                   transaction_amount,
                   invoice_date,
                   tk1_val_fringe,
                   tk2_val,
                   tk3_val,
                   tk4_val,
                   tk5_val,
                   tk6_val,
                   tk7_val,
                   tk8_val,
                   tk9_val,
                   tk10_val)
      SELECT tResult.invoice_number,
             tResult.week_ending_date,
             tResult.pono,
             tResult.cattype,
             tResult.formatted_social_security,
             tResult.fringe_code,
             tResult.employee_name,
             Sum(tResult.transaction_amount) AS transaction_amount,
             tResult.invoice_date,
             tResult.tk1_val_fringe,
             tResult.tk2_val,
             tResult.tk3_val,
             tResult.tk4_val,
             tResult.tk5_val,
             tResult.tk6_val,
             tResult.tk7_val,
             tResult.tk8_val,
             tResult.tk9_val,
             tResult.tk10_val
      FROM   #tResult tResult
      WHERE  tResult.record_type IN ( 'Billing', 'Fringe', 'BatchBilling' )
      GROUP  BY tResult.invoice_number,
                tResult.pono,
                tResult.cattype,
                tResult.tk1_val_fringe,
                tResult.formatted_social_security,
                tResult.fringe_code,
                tResult.employee_name,
                tResult.invoice_date,
                tResult.week_ending_date,
                tResult.check_week_ending_date,
                tResult.tk2_val,
                tResult.tk3_val,
                tResult.tk4_val,
                tResult.tk5_val,
                tResult.tk6_val,
                tResult.tk7_val,
                tResult.tk8_val,
                tResult.tk9_val,
                tResult.tk10_val,
                tResult.social_security,
                tResult.work_date
      HAVING Sum(tResult.transaction_amount) != 0
      ORDER  BY tResult.invoice_number,
                tResult.social_security,
                tResult.fringe_code,
                tResult.cattype,
                tResult.tk1_val_fringe,
                tResult.work_date;


      INSERT #tExport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             Concat(CapsPay.Rpad(Isnull(tResultFinal.invoice_number, ''), 10, ' '), 
			 @Field_Delimiter, ( CASE
										WHEN tResultFinal.week_ending_date IS NULL THEN Space(8)
                                        ELSE Format(tResultFinal.week_ending_date, 'MMddyyyy')
                                        END ), @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.pono, ''), 10, ' '), 
			 @Field_Delimiter, 
			 CapsPay.Rpad(Isnull(tResultFinal.cattype, ''), 10, ' '), 
			 @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk1_val_fringe, ''), 6, ' '), 
			 @Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.formatted_social_security, ''), 11, ' '), 
			 @Field_Delimiter, CapsPay.Rpad(( CASE
                                                   WHEN tResultFinal.week_ending_date IS NULL THEN 'WE0000-'
                                                   ELSE Concat('WE', Format(tResultFinal.week_ending_date, 'MMdd'), '-')
                                                   END ), 7, ' '), @Field_Delimiter, 
			 CapsPay.Rpad(Concat(Isnull(tResultFinal.fringe_code, ''), ' (', Isnull(tResultFinal.employee_name, ''), ')'), 18, ' '), 
			 @Field_Delimiter, 
			 CapsPay.Rpad(0, 6, ' '), 
			 @Field_Delimiter, 
			 CapsPay.Rpad(0, 6, ' '), 
			 @Field_Delimiter, 
			 CapsPay.Rpad(0, 9, ' '), 
			 @Field_Delimiter, 
			 CapsPay.Rpad(0, 9, ' '), 
			 @Field_Delimiter, 
			 CapsPay.Rpad(CONVERT(VARCHAR, Isnull(Sum(tResultFinal.transaction_amount), 0.00)), 9, ' '), 
			 @Field_Delimiter, 
			 CapsPay.Rpad('0000000000', 10, ' '), 
			 @Field_Delimiter, ( CASE
                                      WHEN
											tResultFinal.invoice_date IS NULL THEN Space(8)
                                      ELSE
											Format(
                                            tResultFinal.invoice_date,
												'MMddyyyy')
                                                END ), @Field_Delimiter,
			CapsPay.Rpad(' ', 303, ' '), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull('F', ''), 1, ' '), 
			@Field_Delimiter, ( CASE
									WHEN tResultFinal.week_ending_date IS NULL THEN Space(8)
									ELSE Format(tResultFinal.week_ending_date, 'MMddyyyy')
									END ), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk1_val_fringe, ''), 15, ' '), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk2_val, ''), 15, ' '), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk3_val, ''), 15, ' '), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk4_val, ''), 15, ' '), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk5_val, ''), 15, ' '),
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk6_val, ''), 6, ' '), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk7_val, ''), 6, ' '), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk8_val, ''), 6, ' '), 
			@Field_Delimiter, 
			CapsPay.Rpad(Isnull(tResultFinal.tk9_val, ''), 6, ' '), 
			@Field_Delimiter, CapsPay.Rpad(Isnull(tResultFinal.tk10_val, ''), 10, ' '), 
			@Field_Delimiter, '')
  FROM   #tResultFinal tResultFinal
  GROUP  BY tResultFinal.invoice_number,
     tResultFinal.pono,
     tResultFinal.cattype,
     tResultFinal.tk1_val_fringe,
     tResultFinal.formatted_social_security,
     tResultFinal.fringe_code,
     tResultFinal.employee_name,
     tResultFinal.invoice_date,
     tResultFinal.week_ending_date,
     tResultFinal.tk2_val,
     tResultFinal.tk3_val,
     tResultFinal.tk4_val,
     tResultFinal.tk5_val,
     tResultFinal.tk6_val,
     tResultFinal.tk7_val,
     tResultFinal.tk8_val,
     tResultFinal.tk9_val,
     tResultFinal.tk10_val
  HAVING Sum(tResultFinal.transaction_amount) != 0
  ORDER  BY tResultFinal.invoice_number,
     tResultFinal.formatted_social_security,
     tResultFinal.fringe_code,
     tResultFinal.cattype,
     tResultFinal.week_ending_date;

      SELECT data_record
      FROM   #tExport
      ORDER  BY record_order,
                rec_id;

      IF Object_id('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking;

      IF Object_id('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult;

      IF Object_id('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport;
  END 




GO
