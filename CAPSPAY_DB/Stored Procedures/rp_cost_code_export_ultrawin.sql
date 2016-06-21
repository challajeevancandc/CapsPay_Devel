SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_ultrawin] @P_Invoice_Number_From VARCHAR(50),
                                                          @P_Invoice_Number_To   VARCHAR(50),
                                                          @P_Rpt_Format          VARCHAR(50),
                                                          @P_User_Id             BIGINT,
                                                          @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      /*
+
      
      	EXEC [CapsPay].[rp_cost_code_export_ultrawin] @P_Invoice_Number_From = '1000482199',
      	@P_Invoice_Number_To  = '1000482199',
      	@P_Rpt_Format = 'TXT',
      	@P_User_Id = 707,
      	@P_Eor_Id = 1; 
      
      	EXEC [CapsPay].[rp_cost_code_export_ultrawin] @P_Invoice_Number_From = '1000572428',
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

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      CREATE TABLE #tresult
        (
           record_type                  VARCHAR(50),
           invoice_number               VARCHAR(255),
           invoice_date                 DATE,
           work_date                    DATE,
           original_work_date           DATE,
           pono                         VARCHAR(20),
           cattype                      VARCHAR(10),
           tk1_val                      VARCHAR(15),
           tk2_val                      VARCHAR(15),
           tk3_val                      VARCHAR(15),
           tk4_val                      VARCHAR(15),
           tk5_val                      VARCHAR(15),
           tk6_val                      VARCHAR(15),
           tk7_val                      VARCHAR(15),
           tk8_val                      VARCHAR(15),
           tk9_val                      VARCHAR(15),
           tk10_val                     VARCHAR(15),
           tk1_val_fringe               VARCHAR(20),
           fringe_code                  VARCHAR(100),
           social_security              VARCHAR(15),
           formatted_social_security    VARCHAR(15),
           masked_social_security       VARCHAR(15),
           ideor_employee               BIGINT,
           employee_name                VARCHAR(100),
           idpay_type                   BIGINT,
           earnings_units               DECIMAL(18, 2) DEFAULT 0,
           rate                         DECIMAL(20, 6),
           transaction_amount           DECIMAL(18, 2),
           overtime_amount              DECIMAL(18, 2) DEFAULT 0,
           earnings_amount              DECIMAL(18, 2) DEFAULT 0,
           vacation                     DECIMAL(18, 2) DEFAULT 0,
           holiday                      DECIMAL(18, 2) DEFAULT 0,
           check_number                 INT,
           check_date                   DATE,
           check_week_ending_date       DATE,
           employee_address1            VARCHAR(40),
           employee_address2            VARCHAR(40),
           employee_city                VARCHAR(30),
           employee_state               VARCHAR(2),
           employee_zip                 VARCHAR(10),
           fica                         DECIMAL(18, 2) DEFAULT 0,
           medicare                     DECIMAL(18, 2) DEFAULT 0,
           fui                          DECIMAL(18, 2) DEFAULT 0,
           sui                          DECIMAL(18, 2) DEFAULT 0,
           wc                           DECIMAL(18, 2) DEFAULT 0,
           handling_fee                 DECIMAL(18, 2) DEFAULT 0,
           phw                          DECIMAL(18, 2) DEFAULT 0,
           week_ending_date             DATE,
           original_week_ending_date    DATE,
           fringe_section_category      VARCHAR(50),
           costdesc                     VARCHAR(50),
           idcost_group                 BIGINT,
           idcat_type                   BIGINT,
           idfee_type                   BIGINT,
           cc_overhead_type_description VARCHAR(40)
        )

      CREATE TABLE #texport
        (
           rec_id       BIGINT IDENTITY NOT NULL PRIMARY KEY,
           record_order INT,
           data_record  VARCHAR(1000)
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

      SET @Swgv_Field_Delimiter = ''
      SET @Swgv_Username = (SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
                            FROM   [CapsPay].Sys_Security_User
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
           is_corp                   TINYINT,
           employee_first_name       VARCHAR(45),
           employee_last_name        VARCHAR(45),
           employee_middle_initial   VARCHAR(2),
           employee_name             VARCHAR(100),
           social_security           VARCHAR(15),
           formatted_social_security VARCHAR(15),
           masked_social_security    VARCHAR(15),
           idpay_type                BIGINT,
           pay_type                  VARCHAR(20),
           is_regular_pay            TINYINT,
           is_ot_pay                 TINYINT,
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
           is_standard_earnings_flag TINYINT,
           idoverhead_type           BIGINT,
           overhead_type             VARCHAR(10),
           overhead_type_description VARCHAR(40),
           PRIMARY KEY (recid)
        )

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
                   original_work_date,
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
                   ideor_employee,
                   employee_name,
                   idpay_type,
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
                   costdesc,
                   idcost_group,
                   idcat_type,
                   idfee_type,
                   cc_overhead_type_description)
      SELECT record_type,
             invoice_number,
             invoice_date,
             work_date,
             work_date AS original_work_date,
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
             ideor_employee,
             employee_name,
             idpay_type,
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
             --	IFNULL((CASE WHEN record_type = 'Earnings' THEN transaction_amount ELSE 0 END),0) AS earnings_amount,
             isnull((CASE
                       WHEN record_type = 'Earnings'
                            AND isnull(vacation, 0) = 0
                            AND isnull(holiday, 0) = 0 THEN
                         transaction_amount
                       ELSE
                         0
                     END), 0) AS earnings_amount,
             isnull(vacation, 0) AS vacation_amount,
             isnull(holiday, 0) AS holiday_amount,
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
             (isnull(sui, 0) + isnull(other_tax, 0)) AS sui,
             isnull(wc, 0) AS wc,
             isnull(handling_fee, 0) AS phw,
             isnull(phw, 0) AS phw,
             week_ending_date,
             week_ending_date AS original_week_ending_date,
             (CASE
                WHEN isnull(record_type, '') = 'Earnings' THEN
                  ''
                WHEN fringe_code LIKE '%WC%' THEN
                  'FRINGE WC'
                WHEN fringe_code LIKE 'deduction' THEN
                  'DEDUCTIONS'
                ELSE
                  'FRINGE'
              END) AS fringe_section_category,
             UPPER(costdesc) AS costdesc,
             idcost_group,
             idcat_type,
             idfee_type,
             overhead_type_description
      FROM   #tworking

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

      -- Override work date for Billing and Fringe
      UPDATE #tresult
      SET    work_date = clone.work_date,
             week_ending_date = (CASE
                                   WHEN DATEPART(Weekday, clone.work_date) IN(0, 1, 2, 3, 4) THEN
                                     DATEADD(Day, (5 - DATEPART(Weekday, clone.work_date)), clone.work_date)
                                   WHEN DATEPART(Weekday, clone.work_date) = 6 THEN
                                     DATEADD(Day, 6, clone.work_date)
                                   ELSE
                                     clone.work_date
                                 END)
      FROM   #tresult
             INNER JOIN(SELECT ideor_employee,
                               MAX(work_date) AS work_date
                        FROM   #tresultclone
                        WHERE  record_type = 'Earnings'
                        GROUP  BY
                         ideor_employee) clone ON clone.ideor_employee = #tresult.ideor_employee
      WHERE  record_type IN('Billing', 'Fringe', 'BatchBilling')

      -- Override work date for Handling Fee
      UPDATE #tresult
      SET    work_date = clone.work_date,
             week_ending_date = (CASE
                                   WHEN DATEPART(Weekday, clone.work_date) IN(0, 1, 2, 3, 4) THEN
                                     DATEADD(Day, (5 - DATEPART(Weekday, clone.work_date)), clone.work_date)
                                   WHEN DATEPART(Weekday, clone.work_date) = 6 THEN
                                     DATEADD(Day, 6, clone.work_date)
                                   ELSE
                                     clone.work_date
                                 END)
      FROM   #tresult
             INNER JOIN(SELECT ideor_employee,
                               MIN(work_date) AS work_date
                        FROM   #tresultclone
                        WHERE  record_type = 'Earnings'
                        GROUP  BY
                         ideor_employee) clone ON clone.ideor_employee = #tresult.ideor_employee
      WHERE  #tresult.fringe_code = 'POS'

      --	idpay_type,
      SELECT invoice_number,
             original_work_date,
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
             SUM(transaction_amount) AS transaction_amount,
             SUM(overtime_amount) AS overtime_amount,
             SUM(earnings_amount) AS earnings_amount,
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
             SUM(holiday) AS holiday,
             SUM(vacation) AS vacation,
             check_week_ending_date
      INTO   #tresultfinal
      FROM   #tresult
      GROUP  BY
        invoice_number,
        original_work_date,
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
        check_week_ending_date

      -- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
      --
      SET @Swgv_Earnings_Record_Count = (SELECT COUNT(*)
                                         FROM   #tresult
                                         WHERE  record_type = 'Earnings')

      IF @Swgv_Earnings_Record_Count < 1
        -- update the BatchBilling record to create the "Dummy Employee"
        UPDATE #tresultfinal
        SET    employee_name = 'EMPLOYEE, TEST',
               social_security = '123456789',
               formatted_social_security = '123-45-6789',
               cattype = 'A',
               employee_address1 = '10600 VIRGINIA AVENUE',
               employee_city = 'CULVER CITY',
               employee_state = 'CA',
               employee_zip = '90232',
               check_date = original_work_date,
               check_number = '999999',
               tk1_val = '001'

      --	(CASE WHEN tResult.work_date IS NULL THEN SPACE(8) ELSE DATE_FORMAT(tResult.work_date,'--m--d--Y') END),@field_delimiter,
      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             concat([CapsPay].rpad(isnull(tResult.invoice_number, ''), 10, ' '), @Swgv_Field_Delimiter, (CASE
                                                                                                           WHEN tResult.original_work_date IS NULL THEN
                                                                                                             SPACE(8)
                                                                                                           ELSE
                                                                                                             format(tResult.original_work_date, 'MMddyyyy')
                                                                                                         END), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(tResult.pono, ''), 10, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(tResult.cattype, ''), 10, ' '), @Swgv_Field_Delimiter,
             --	RPAD(IFNULL(tResult.tk1_val,''),20,' '),@field_delimiter,			
             [CapsPay].rpad(isnull(tResult.tk1_val, ''), 6, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(tResult.formatted_social_security, ''), 11, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(
             isnull(tResult.employee_name, ''), 25, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(0, 6, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, tResult.earnings_units), ''), 6, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(
             CONVERT(VARCHAR, CONVERT(DECIMAL(18, 2), tResult.rate)), ''), 9, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, tResult.overtime_amount), ''), 9, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, tResult.earnings_amount), ''), 9, ' '), @Swgv_Field_Delimiter,
             --	RPAD(IFNULL(tResult.transaction_amount,0),9,' '),@field_delimiter,			
             [CapsPay].rpad(isnull(CONVERT(VARCHAR, tResult.check_number), ''), 10, ' '), @Swgv_Field_Delimiter, (CASE
                                                                                                                    WHEN tResult.check_date IS NULL THEN
                                                                                                                      SPACE(8)
                                                                                                                    ELSE
                                                                                                                      format(tResult.check_date, 'MMddyyyy')
                                                                                                                  END) + @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(tResult.employee_address1, ''), 50, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(tResult.employee_address2, ''), 50, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(tResult.employee_city, ''), 50, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(tResult.employee_state, ''), 2, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(tResult.employee_zip, ''), 16, ' '), @Swgv_Field_Delimiter, SPACE(20),
             @Swgv_Field_Delimiter,
             [CapsPay].rpad(CAST(isnull(tResult.fica, '0.00')
                                 + isnull(tResult.medicare, 0) AS DECIMAL(18, 2)), 10, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(tResult.fui, '0'), 10, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(tResult.sui, '0'), 10, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(tResult.wc, '0.00'), 10, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(tResult.handling_fee, '0.00'), 10, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(tResult.phw, '0.00'), 10, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(
             isnull(tResult.phw, '0.00'), 10, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(
             isnull(tResult.phw, '0.00'), 10, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(tResult.holiday, '0.00'), 10, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(tResult.vacation, '0.00'), 10, ' '), @Swgv_Field_Delimiter,
             --	'\n\r'
             --	'\r'
             '')
      FROM   #tresultfinal tResult
      -- ORDER BY tResult.invoice_number, tResult.social_security, tResult.work_date, tResult.tk1_val
      ORDER  BY
        tResult.invoice_number,
        tResult.social_security,
        tResult.original_work_date,
        tResult.tk1_val

      --	(CASE WHEN tResult.work_date IS NULL THEN SPACE(8) ELSE DATE_FORMAT(tResult.work_date,'--m--d--Y') END),@field_delimiter,
      INSERT #texport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             concat([CapsPay].rpad(isnull(invoice_number, ''), 10, ' '), @Swgv_Field_Delimiter, (CASE
                                                                                                   WHEN MAX(#tresult.work_date) IS NULL THEN
                                                                                                     SPACE(8)
                                                                                                   ELSE
                                                                                                     format(MAX(#tresult.work_date), 'MMddyyyy')
                                                                                                 END), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(#tresult.pono, ''), 10, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull(#tresult.cattype, ''), 10, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(#tresult.tk1_val_fringe, ''), 6, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad(isnull('999-99-9999', ''), 11, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(fringe_section_category, ''), 25, ' '), @Swgv_Field_Delimiter,
             --	RPAD(IFNULL(costdesc,''),25,' '),@field_delimiter,	
             --	RPAD(IFNULL(cc_overhead_type_description,''),25,' '),@field_delimiter,	
             [CapsPay].rpad('0', 6, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad('0', 6, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad('0', 9, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad('0', 9, ' '), @Swgv_Field_Delimiter, [CapsPay].rpad(isnull(CONVERT(VARCHAR, SUM(#tresult.transaction_amount)), ''), 9, ' '), @Swgv_Field_Delimiter,
             [CapsPay].rpad('0000000000', 10, ' '), @Swgv_Field_Delimiter, (CASE
             WHEN #tresult.invoice_date IS NULL THEN
               SPACE(8)
             ELSE
               format(#tresult.invoice_date, 'MMddyyyy')
             END), @Swgv_Field_Delimiter,
             -- 	RPAD('',303,' '),@field_delimiter,	
             -- 	RPAD(IFNULL('F',''),1,' '),@field_delimiter,	
             -- 	(CASE WHEN tResult.check_week_ending_date IS NULL THEN SPACE(8) ELSE DATE_FORMAT(tResult.check_week_ending_date,'--m--d--Y') END),@field_delimiter,	
             -- 	RPAD(IFNULL(tResult.tk1_val_fringe,''),15,' '),@field_delimiter,			
             '')
      FROM   #tresult
      WHERE  #tresult.record_type IN('Billing', 'Fringe', 'BatchBilling')
      -- GROUP BY tResult.invoice_number, tResult.pono, tResult.cattype, tResult.tk1_val_fringe, tResult.invoice_date, tResult.cc_overhead_type_description, tResult.check_week_ending_date
      GROUP  BY
        #tresult.invoice_number,
        #tresult.pono,
        #tresult.cattype,
        #tresult.tk1_val_fringe,
        #tresult.invoice_date,
        #tresult.fringe_section_category
      --	(CASE WHEN tResult.work_date IS NULL THEN SPACE(8) ELSE DATE_FORMAT(tResult.work_date,'--m--d--Y') END)
      ORDER  BY
        #tresult.invoice_number,
        MAX(#tresult.fringe_code),
        #tresult.cattype,
        MAX(#tresult.tk1_val),
        MAX(#tresult.work_date)

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultClone') IS NOT NULL
        DROP TABLE #tresultclone

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_cost_code_export_ultrawin] TO [db_executor]

Go 
