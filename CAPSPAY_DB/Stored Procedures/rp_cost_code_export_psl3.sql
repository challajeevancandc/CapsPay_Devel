SET Quoted_identifier OFF

Go

SET Ansi_nulls ON

Go

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_psl3] @P_Invoice_Number_From VARCHAR(50),
                                                      @P_Invoice_Number_To   VARCHAR(50),
                                                      @P_Rpt_Format          VARCHAR(50),
                                                      @P_User_Id             BIGINT,
                                                      @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      /*      
      EXEC [CapsPay].[rp_cost_code_export_psl3]
        @P_Invoice_Number_From = '1000573276',
        @P_Invoice_Number_To = '1000573276',
        @P_Rpt_Format = 'CSV',
        @P_User_Id = 707,
        @P_Eor_Id = 1
      
      EXEC [CapsPay].[rp_cost_code_export_psl3]
        @P_Invoice_Number_From = '1000570356',
        @P_Invoice_Number_To = '1000570356',
        @P_Rpt_Format = 'CSV',
        @P_User_Id = 707,
        @P_Eor_Id = 1
      
      EXEC [CapsPay].[rp_cost_code_export_psl3]
        @P_Invoice_Number_From = '1000509650',
        @P_Invoice_Number_To = '1000509650',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = '707',
        @P_Eor_Id = 1;
      
      EXEC [CapsPay].[rp_cost_code_export_psl3]
        @P_Invoice_Number_From = '1000482199',
        @P_Invoice_Number_To = '1000482199',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = 707,
        @P_Eor_Id = 1;
      
      EXEC [CapsPay].[rp_cost_code_export_psl3]
        @P_Invoice_Number_From = '1000572428',
        @P_Invoice_Number_To = '1000572428',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = 707,
        @P_Eor_Id= 1; 
      */
      DECLARE @Swgv_Field_Delimiter VARCHAR(8000)
      DECLARE @Swgv_Rcount VARCHAR(8000)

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
           lclocation                  VARCHAR(10),
           lcdigits                    VARCHAR(10),
           segment1                    VARCHAR(10),
           batch_description           VARCHAR(255),
           lcseries                    VARCHAR(10),
           setcode                     VARCHAR(10),
           pcaccount                   VARCHAR(10),
           lcff2column                 VARCHAR(10)
        )

      CREATE TABLE #tresultfinal
        (
           invoice_number       VARCHAR(255),
           pcaccount            VARCHAR(10),
           employee_name        VARCHAR(100),
           transaction_amount   DECIMAL(18, 2),
           trans_amt_last_digit VARCHAR(1),
           psl_amount           VARCHAR(20),
           max_work_date        DATE,
           week_ending_date     DATE,
           lclocation           VARCHAR(10),
           lcseries             VARCHAR(10),
           setcode              VARCHAR(10),
           lcff2column          VARCHAR(10)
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
        SET @Swgv_Field_Delimiter = '';
      ELSE
        SET @Swgv_Field_Delimiter = '';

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
           employee_address1         VARCHAR(100),
           employee_address2         VARCHAR(100),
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

      CREATE INDEX Idx_tworking_idpay_sheet
        ON #tworking (idpay_sheet)

      CREATE INDEX Idx_tworking_idpaycardgross
        ON #tworking (idpay_card_gross)

      CREATE INDEX Idx_tworking_recordtype
        ON #tworking (record_type, idpay_card_gross)

      CREATE INDEX Idx_tworking_idinvoicegroup
        ON #tworking (idinvoice_group)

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
                   lclocation,
                   lcdigits,
                   segment1,
                   batch_description,
                   lcseries,
                   setcode,
                   pcaccount,
                   lcff2column)
      SELECT     record_type,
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
                 employee_first_name + ' ' + employee_last_name AS employee_name,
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
                 (CASE
                    WHEN isnull(Cl_Client.external_client_id, '') = '' THEN
                      '37'
                    ELSE
                      isnull(Cl_Client.external_client_id, '')
                  END) AS cvouchno,
                 '    ' AS lcLocation,
                 NULL AS lcdigits,
                 (CASE
                    WHEN Eo_Eor_Employee_Master.ssn = '609686762' THEN
                      'MIG'
                    ELSE
                      '000'
                  END) AS segment1,
                 Pa_Batch.batch_description,
                 [CapsPay].fn_get_psl_episode(Pa_Batch.batch_description) AS lcSeries,
                 SUBSTRING((CASE
                              WHEN record_type = 'earnings' THEN
                                tk1_val
                              ELSE
                                tk1_val_fringe
                            END), 15, 3) AS setcode,
                 LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk1_val
                         ELSE
                           tk1_val_fringe
                       END), 14) AS pcaccount,
                 '    ' AS lcFF2Column
      FROM       #tworking tWorking
      INNER JOIN Pa_Batch ON Pa_Batch.batch_id = tWorking.idbatch
                             AND Pa_Batch.is_deleted = 0
      LEFT JOIN  Cl_Client ON Cl_Client.client_id = tWorking.idclient
                              AND Cl_Client.is_deleted = 0
      LEFT JOIN  Eo_Eor_Employee ON Eo_Eor_Employee.eor_employee_id = tWorking.ideor_employee
                                    AND Eo_Eor_Employee.is_deleted = 0
      LEFT JOIN  Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
                                           AND Eo_Eor_Employee_Master.is_deleted = 0;

      UPDATE #tresult
      SET    pcaccount = [CapsPay].fn_split_string(tk1, ' ', 1)
      WHERE  CHARINDEX(RTRIM(LTRIM(tk1)), ' ') > 0

      UPDATE #tresult
      SET    setcode = [CapsPay].fn_split_string(tk1, ' ', 2)
      WHERE  CHARINDEX(RTRIM(LTRIM(tk1)), ' ') > 0

      UPDATE #tresult
      SET    lcff2column = [CapsPay].fn_split_string(tk1, ' ', 3)
      WHERE  CHARINDEX(RTRIM(LTRIM(tk1)), ' ') > 0

      INSERT INTO #tresultfinal
                  (invoice_number,
                   pcaccount,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
                   lclocation,
                   lcseries,
                   setcode,
                   lcff2column)
      SELECT invoice_number,
             pcaccount,
             employee_name,
             SUM(transaction_amount) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             week_ending_date,
             lclocation,
             lcseries,
             setcode,
             lcff2column
      FROM   #tresult
      WHERE  isnull(record_type, '') = 'earnings'
      GROUP  BY
        invoice_number,
        pcaccount,
        employee_name,
        week_ending_date,
        lclocation,
        lcseries,
        setcode,
        lcff2column

      INSERT INTO #tresultfinal
                  (invoice_number,
                   pcaccount,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
                   lclocation,
                   lcseries,
                   setcode,
                   lcff2column)
      SELECT invoice_number,
             pcaccount,
             employee_name,
             SUM(transaction_amount) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             week_ending_date,
             lclocation,
             lcseries,
             setcode,
             lcff2column
      FROM   #tresult
      WHERE  isnull(record_type, '') <> 'earnings'
      GROUP  BY
        invoice_number,
        pcaccount,
        employee_name,
        week_ending_date,
        lclocation,
        lcseries,
        setcode,
        lcff2column

      UPDATE #tresultfinal
      SET    trans_amt_last_digit = RIGHT(transaction_amount, 1)

      UPDATE #tresultfinal
      SET    trans_amt_last_digit = (CASE trans_amt_last_digit
                                       WHEN '0' THEN
                                         '@'
                                       WHEN '1' THEN
                                         'A'
                                       WHEN '2' THEN
                                         'B'
                                       WHEN '3' THEN
                                         'C'
                                       WHEN '4' THEN
                                         'D'
                                       WHEN '5' THEN
                                         'E'
                                       WHEN '6' THEN
                                         'F'
                                       WHEN '7' THEN
                                         'G'
                                       WHEN '8' THEN
                                         'H'
                                       WHEN '9' THEN
                                         'I'
                                       ELSE
                                         trans_amt_last_digit
                                     END)
      WHERE  transaction_amount < 0

      UPDATE #tresultfinal
      SET    psl_amount = (REPLACE(ABS(ROUND(transaction_amount, 2)), '.', ''))

      UPDATE #tresultfinal
      SET    psl_amount = CASE
                            WHEN LEN(psl_amount) > 2 THEN
                              LEFT(psl_amount, LEN(psl_amount) -1)
                              + trans_amt_last_digit
                            ELSE
                              psl_amount
                          END;

      SET @Swgv_Rcount = CAST((SELECT COUNT(1) + 2
                               FROM   #tresultfinal) AS VARCHAR(8000))

      INSERT #texport
             (record_order,
              data_record)
      SELECT TOP(1) 1 AS record_order,
                    'JE' + @Swgv_Field_Delimiter
                    + [CapsPay].lpad(@Swgv_Rcount, 5, '0')
                    + @Swgv_Field_Delimiter
                    + [CapsPay].rpad('', 5, ' ')
                    + @Swgv_Field_Delimiter +
                    --CAST(CAST((CASE  WHEN  max_work_date  IS  NULL  THEN  ''  ELSE  FORMAT(max_work_date,'MMddyy')  END)  AS  VARCHAR(8000))+ @SWGV_field_delimiter+
                    (CASE
                       WHEN max_work_date IS NULL THEN
                         ''
                       ELSE
                         format(max_work_date, 'MMddyy')
                     END) + @Swgv_Field_Delimiter + [CapsPay].rpad('', 54, ' ') + @Swgv_Field_Delimiter
      FROM   #tresultfinal;

      INSERT #texport
             (record_order,
              data_record)
      SELECT TOP(1) 2 AS record_order,
                    'G' + @Swgv_Field_Delimiter
                    + [CapsPay].rpad('', 9, ' ')
                    + @Swgv_Field_Delimiter + (CASE
                                                 WHEN max_work_date IS NULL THEN
                                                   ''
                                                 ELSE
                                                   format(max_work_date, 'MMddyy')
                                               END) + @Swgv_Field_Delimiter + 'Payroll Invoice' + @Swgv_Field_Delimiter + [CapsPay].rpad(isnull(invoice_number, ''), 10, ' ') + @Swgv_Field_Delimiter +
                    ' ' +
                    @Swgv_Field_Delimiter + '00010000' + @Swgv_Field_Delimiter + [CapsPay].rpad('', 22, ' ') + @Swgv_Field_Delimiter
      FROM   #tresultfinal;

      INSERT #texport
             (record_order,
              data_record)
      SELECT 3 AS record_order,
             'E' + @Swgv_Field_Delimiter
             + [CapsPay].rpad(isnull(lclocation, ''), 4, ' ')
             + @Swgv_Field_Delimiter
             + [CapsPay].rpad(pcaccount, 14, ' ')
             + @Swgv_Field_Delimiter +
             --	RPAD(lcSeries,4,' '), @field_delimiter,
             ''
             + @Swgv_Field_Delimiter + (CASE
                                          WHEN RTRIM(LTRIM(setcode)) = '' THEN
                                            ' '
                                          ELSE
                                            '-'
                                        END) + @Swgv_Field_Delimiter + [CapsPay].rpad(setcode, 4, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(employee_name, 25, ' ') + @Swgv_Field_Delimiter +
             --RIGHT(REPLICATE('0', 10) + LEFT(psl_amount, 10), 10)+ @SWGV_field_delimiter+
             [CapsPay].lpad(psl_amount, 10, '0') + @Swgv_Field_Delimiter + [CapsPay].rpad('', 4, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad(lcff2column, 4, ' ') + @Swgv_Field_Delimiter +
             [CapsPay].rpad('', 4, ' ') + @Swgv_Field_Delimiter + [CapsPay].rpad('', 3, ' ') + @Swgv_Field_Delimiter + ''
      FROM   #tresultfinal
      ORDER  BY
        employee_name,
        pcaccount;

      SELECT data_record
      FROM   #texport
      ORDER  BY
        record_order,
        rec_id

      --Clearing temp table---
      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking
  --Clearing end---
  END

Go

GRANT EXECUTE ON [CapsPay].[rp_cost_code_export_psl3] TO [db_executor]

Go 
