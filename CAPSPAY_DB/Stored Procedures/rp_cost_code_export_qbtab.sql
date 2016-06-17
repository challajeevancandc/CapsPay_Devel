SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_qbtab] @P_Invoice_Number_From VARCHAR(50),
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


	EXEC [CapsPay].[rp_cost_code_export_qbtab] @P_Invoice_Number_From = '1000482199',
	@P_Invoice_Number_To  = '1000482199',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id = 1; 

	EXEC [CapsPay].[rp_cost_code_export_qbtab] @P_Invoice_Number_From = '1000482199',
	@P_Invoice_Number_To  = '1000482199',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id = 1; 

	EXEC [CapsPay].[rp_cost_code_export_qbtab] @P_Invoice_Number_From = '1000572428',
	@P_Invoice_Number_To  = '1000572428',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id= 1; 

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
           cattype                   VARCHAR(10)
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
                   cattype)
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
                formatted_social_security,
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
                isnull(cattype, ' ')
      FROM      #tworking
      LEFT JOIN Cl_Client ON Cl_Client.Client_Id = #tworking.idclient;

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
             cattype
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
        cattype

      SELECT invoice_number,
             invoice_date,
             pono,
             idclient,
             am_customer_num,
             tk1,
             '000000000' AS social_security,
             '000-00-0000' AS formatted_social_security,
             '000-00-0000' AS masked_social_security,
             fringe_section_category AS employee_name,
             SUM(transaction_amount) AS transaction_amount,
             '000000' AS check_number,
             check_date,
             fringe_section_category,
             cattype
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
        fringe_section_category,
        check_date,
        cattype

      SET @Swgv_Detline = '\t'; -- CAST(0 AS VARCHAR(8000))
      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat(isnull(#tresultearnings.invoice_number, ''), @Swgv_Field_Delimiter, @Swgv_Detline, @Swgv_Field_Delimiter, '1', @Swgv_Field_Delimiter, '3', @Swgv_Field_Delimiter, ' ',
             @Swgv_Field_Delimiter, ' '
             , @Swgv_Field_Delimiter, [CapsPay].rpad(UPPER(isnull((#tresultearnings.occupation), '')), 30, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(
             concat(isnull(RTRIM(LTRIM(#tresultearnings.cattype)), ''), isnull((#tresultearnings.tk1), '')), 20, ' '), @Swgv_Field_Delimiter, '1', @Swgv_Field_Delimiter, 'each', @Swgv_Field_Delimiter,
             CONVERT(
             VARCHAR, ROUND(isnull(#tresultearnings.transaction_amount, 0), 2)), @Swgv_Field_Delimiter, 'Forbidden', @Swgv_Field_Delimiter, 'Required', @Swgv_Field_Delimiter, isnull(
             CONVERT(VARCHAR, #tresultearnings.pono), ''), @Swgv_Field_Delimiter, ' ', @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(CONVERT(VARCHAR, #tresultearnings.am_customer_num), ''), 10, ' '),
             @Swgv_Field_Delimiter, (CASE
             WHEN #tresultearnings.invoice_date IS NULL THEN
               ''
             ELSE
               CONVERT(VARCHAR, #tresultearnings.invoice_date, 1)
             END), @Swgv_Field_Delimiter, 'EST', @Swgv_Field_Delimiter, ' ', @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, #tresultearnings.employee_name), ''), @Swgv_Field_Delimiter, (CASE
                                                                                                                                                                                            WHEN
             #tresultearnings.check_date IS NULL THEN
                                                                                                                                                                                              SPACE(8)
                                                                                                                                                                                            ELSE
             format(#tresultearnings.check_date, 'MM/dd/yyyy')
             END), @Swgv_Field_Delimiter, isnull((#tresultearnings.masked_social_security), ''), @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, #tresultearnings.check_number), ''),
             @Swgv_Field_Delimiter
             ,
             isnull((
             #tresultearnings.occupation), ''), @Swgv_Field_Delimiter, isnull((#tresultearnings.employee_address1), ''), @Swgv_Field_Delimiter, isnull((#tresultearnings.employee_address2), ''),
             @Swgv_Field_Delimiter, isnull((#tresultearnings.employee_city), ''), @Swgv_Field_Delimiter, isnull((#tresultearnings.employee_state), ''), @Swgv_Field_Delimiter,
             isnull((#tresultearnings.employee_zip), ''), @Swgv_Field_Delimiter, @Swgv_Field_Delimiter, @Swgv_Field_Delimiter, @Swgv_Field_Delimiter)
      FROM   #tresultearnings
      ORDER  BY
        #tresultearnings.invoice_number,
        #tresultearnings.fringe_section_category,
        #tresultearnings.social_security,
        #tresultearnings.tk1

      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             concat(isnull(CONVERT(VARCHAR, tResult.invoice_number), ''), @Swgv_Field_Delimiter, @Swgv_Detline, @Swgv_Field_Delimiter, '1', @Swgv_Field_Delimiter, '3', @Swgv_Field_Delimiter, ' ',
             @Swgv_Field_Delimiter, ' ', @Swgv_Field_Delimiter, [CapsPay].rpad(UPPER(isnull(CONVERT(VARCHAR, tResult.fringe_section_category), '')), 30, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(concat(isnull(
             LTRIM(RTRIM(tResult.cattype)), ''),
             isnull((tResult.tk1), '')), 20, ' '),
             @Swgv_Field_Delimiter, '1', @Swgv_Field_Delimiter, 'each', @Swgv_Field_Delimiter, CONVERT(VARCHAR, ROUND(isnull(tResult.transaction_amount, 0), 2)), @Swgv_Field_Delimiter, 'Forbidden',
             @Swgv_Field_Delimiter, 'Required', @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, tResult.pono), ''), @Swgv_Field_Delimiter, ' ', @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(
             CONVERT(VARCHAR, tResult.am_customer_num), ''), 10, ' '), @Swgv_Field_Delimiter, (
             CASE
             WHEN tResult.invoice_date IS NULL THEN
               ''
             ELSE
               CONVERT(VARCHAR, tResult.invoice_date, 1)
             END), @Swgv_Field_Delimiter, 'EST', @Swgv_Field_Delimiter, ' ', @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, tResult.employee_name), ''), @Swgv_Field_Delimiter, (
             CASE
               WHEN tResult.check_date IS NULL THEN
                 SPACE(8)
               ELSE
                 CONVERT(VARCHAR, tResult.check_date, 101)
             END), @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, tResult.masked_social_security), ''), @Swgv_Field_Delimiter, isnull(CONVERT(VARCHAR, tResult.check_number), ''), @Swgv_Field_Delimiter
             ,
             isnull(
             CONVERT(VARCHAR, tResult.fringe_section_category), ''), @Swgv_Field_Delimiter)
      FROM   #tresultfringes tResult
      ORDER  BY
        tResult.invoice_number,
        tResult.fringe_section_category,
        tResult.social_security,
        tResult.tk1

      UPDATE #texport
      SET    data_record = REPLACE(data_record, @Swgv_Detline, CONVERT(VARCHAR, rec_id));

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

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

Go

GRANT EXECUTE ON [CapsPay].[rp_cost_code_export_qbtab] TO [db_executor]

Go 
