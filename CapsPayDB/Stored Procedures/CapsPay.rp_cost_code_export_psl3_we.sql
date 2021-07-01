SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_psl3_we] @P_Invoice_Number_From VARCHAR(50),
                                                      @P_Invoice_Number_To   VARCHAR(50),
                                                      @P_Rpt_Format          VARCHAR(50),
                                                      @P_User_Id             BIGINT,
                                                      @P_Eor_Id              BIGINT
AS
    SPROC:

  BEGIN
      DECLARE @Swgv_Field_Delimiter VARCHAR(8000)
      DECLARE @Swgv_Rcount VARCHAR(8000)
	  DECLARE @P_Field_Delimiter VARCHAR(8000);

	  DECLARE
		@Field_Delimiter               VARCHAR(256),
		@Str_Field_Delimiter_Fbeginend VARCHAR(256),
		@Str_Field_Delimiter_Fterm     VARCHAR(256),
		@Str_Field_Delimiter_Rterm     VARCHAR(256);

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
           tk1_val                     VARCHAR(20),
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
           segment1                    VARCHAR(10),
           batch_description           VARCHAR(255),
           pcaccount                   VARCHAR(20),
           series                    VARCHAR(20),
           location                  VARCHAR(20),
           setcode                   VARCHAR(20),
		   Insurance                 VARCHAR(20),
		   ff1column                 VARCHAR(20),
           ff2column                 VARCHAR(20),
		   ff3column                 VARCHAR(20),
		   ff4column                 VARCHAR(20),
		   f1099					 VARCHAR(20)
        )

      CREATE TABLE #tresultfinal
        (
           invoice_number       VARCHAR(255),
           employee_name        VARCHAR(100),
           transaction_amount   DECIMAL(18, 2),
           trans_amt_last_digit VARCHAR(1),
           psl_amount           VARCHAR(20),
           max_work_date        DATE,
           week_ending_date     DATE,
		   pcaccount            VARCHAR(20),
		   series               VARCHAR(20),
           location             VARCHAR(20),
           setcode              VARCHAR(20),
		   Insurance          VARCHAR(20),
		   ff1column          VARCHAR(20),
           ff2column          VARCHAR(20),
		   ff3column          VARCHAR(20),
		   ff4column          VARCHAR(20),
		   f1099              VARCHAR(20),
		   record_type		   VARCHAR(50)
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

		/* output will be either CSV or tab delimited text */

   IF UPPER(@P_Rpt_Format) IN ('ABC', 'CSV', 'ABD')
	   BEGIN
		  SET @P_Field_Delimiter = ',';
		  SET @Str_Field_Delimiter_Fbeginend = '"';
		  SET @Str_Field_Delimiter_Fterm = '",';
		  SET @Str_Field_Delimiter_Rterm = '"';
	   END
   ELSE
	   BEGIN
		  SET @P_Field_Delimiter = CHAR(9)
		  SET @Field_Delimiter = 'CHAR(9)';
		  SET @Str_Field_Delimiter_Fbeginend = '';
		  SET @Str_Field_Delimiter_Fterm = '';
		  SET @Str_Field_Delimiter_Rterm = '';
	   END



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


	  UPDATE #tworking SET overhead_type = LEFT(ISNULL(overhead_type_description, SPACE(10)), 10) WHERE LEN(RTRIM(ISNULL(overhead_type, ''))) = 0
	  UPDATE #tworking SET overhead_type = 'EARNINGS' WHERE record_type = 'Earnings' AND  LEN(RTRIM(ISNULL(overhead_type, ''))) = 0
	  UPDATE #tworking SET overhead_type = LEFT(ISNULL(fringe_code, SPACE(4)), 10) WHERE record_type = 'Fringe' AND LEN(RTRIM(ISNULL(overhead_type, ''))) = 0;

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
                   segment1,
                   batch_description,
                   pcaccount,
				   series,
				   location,
				   setcode,
				   insurance,
                   ff1column,
				   ff2column,
				   ff3column,
				   ff4column,
				   f1099)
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
                 CONCAT(format(week_ending_date, 'yyMMdd'), ' ', employee_last_name, ', ', employee_first_name) AS employee_name,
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
                 NULL AS lcdigits,
                 (CASE
                    WHEN Eo_Eor_Employee_Master.ssn = '609686762' THEN
                      'MIG'
                    ELSE
                      '000'
                  END) AS segment1,
                 Pa_Batch.batch_description,
                 LEFT((CASE
                         WHEN record_type = 'earnings' THEN
                           tk1_val
                         ELSE
                           tk1_val_fringe
                       END), 14) AS pcaccount,
                 tk2_val as series,
                 tk3_val AS lcLocation,
                 tk4_val AS setcode,
				 tk5_val as insurance,
				 tk6_val as ff1column,
				 tk7_val as ff2column,
				 tk8_val as ff3column,
				 tk9_val as ff4column,
				 tk10_val as f1099
      FROM       #tworking tWorking
      INNER JOIN Pa_Batch ON Pa_Batch.batch_id = tWorking.idbatch
                             AND Pa_Batch.is_deleted = 0
      LEFT JOIN  Cl_Client ON Cl_Client.client_id = tWorking.idclient
                              AND Cl_Client.is_deleted = 0
      LEFT JOIN  Eo_Eor_Employee ON Eo_Eor_Employee.eor_employee_id = tWorking.ideor_employee
                                    AND Eo_Eor_Employee.is_deleted = 0
      LEFT JOIN  Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
                                           AND Eo_Eor_Employee_Master.is_deleted = 0;

      INSERT INTO #tresultfinal
                  (invoice_number,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
				   pcaccount,
				   series,
                   location,
                   setcode,
				   Insurance,
				   ff1column,
                   ff2column,
				   ff3column,
				   ff4column,
				   f1099,
				   record_type)
      SELECT invoice_number,
             employee_name,
             SUM(transaction_amount) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             week_ending_date,
             pcaccount,
             location,
             series,
             setcode,
			 Insurance,
			 ff1column,
             ff2column,
			 ff3column,
			 ff4column,
			 f1099,
			 record_type
      FROM   #tresult
      WHERE  isnull(record_type, '') = 'earnings'
      GROUP  BY
	  record_type,
        invoice_number,
        employee_name,
        week_ending_date,
		pcaccount,
		series,
        location,
		setcode,
        insurance,
        ff1column,
        ff2column,
		ff3column,
		ff4column,
		f1099

      INSERT INTO #tresultfinal
                  (invoice_number,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
				   pcaccount,
				   series,
                   location,
                   setcode,
				   insurance,
				   ff1column,
                   ff2column,
				   ff3column,
				   ff4column,
				   record_type)
      SELECT invoice_number,
             employee_name,
             SUM(transaction_amount) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             week_ending_date,
			 pcaccount,
			 series,
             location,
             setcode,
			 insurance,
             ff1column,
			 ff2column,
			 ff3column,
			 ff4column,
			 record_type
      FROM   #tresult
      WHERE  isnull(record_type, '') <> 'earnings'
      GROUP  BY
		record_type,
        invoice_number,
        employee_name,
        week_ending_date,
		pcaccount,
		series,
        location,
		setcode,
        insurance,
        ff1column,
        ff2column,
		ff3column,
		ff4column,
		f1099




/* clearing accounts */

      INSERT INTO #tresultfinal
                  (invoice_number,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
				   pcaccount,
				   series,
                   location,
                   setcode,
				   Insurance,
				   ff1column,
                   ff2column,
				   ff3column,
				   ff4column,
				   f1099,
				   record_type)
      SELECT invoice_number,
             CONCAT('Clr', ' ', invoice_number, ' ', 'LABOR') as employee_name,
             -SUM(ISNULL(transaction_amount, 0)) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             MAX(week_ending_date) AS week_ending_date,
             'L407-0000' AS pcaccount,
             '0000' AS location,
             '0000' AS series,
             '0000' AS setcode,
			 '' AS Insurance,
			 '' AS ff1column,
             'BS' AS ff2column,
			 ''  AS ff3column,
			 '' AS ff4column,
			 '' AS f1099,
			 'CLR_LABOR' AS record_type
      FROM   #tresult
      WHERE  isnull(record_type, '') = 'earnings'
      GROUP  BY
        invoice_number
		
      INSERT INTO #tresultfinal
                  (invoice_number,
                   employee_name,
                   transaction_amount,
                   trans_amt_last_digit,
                   psl_amount,
                   max_work_date,
                   week_ending_date,
				   pcaccount,
				   series,
                   location,
                   setcode,
				   Insurance,
				   ff1column,
                   ff2column,
				   ff3column,
				   ff4column,
				   f1099,
				   record_type)
      SELECT invoice_number,
             CONCAT('Clr', ' ', invoice_number, ' ', 'FRINGE') as employee_name,
             -SUM(ISNULL(transaction_amount, 0)) AS transaction_amount,
             NULL AS trans_amt_last_digit,
             NULL AS psl_amount,
             MAX(work_date) AS max_work_date,
             MAX(week_ending_date) AS week_ending_date,
             'L408-0000' AS pcaccount,
             '0000' AS location,
             '0000' AS series,
             '0000' AS setcode,
			 '' AS Insurance,
			 '' AS ff1column,
             'BS' AS ff2column,
			 ''  AS ff3column,
			 '' AS ff4column,
			 '' AS f1099,
			 'CLR_FRINGE' AS record_type
      FROM   #tresult
      WHERE  isnull(record_type, '') != 'earnings'
      GROUP  BY
        invoice_number

      INSERT #texport
             (record_order,
              data_record)
      SELECT TOP(1) 1 AS record_order,
					CONCAT(@Str_Field_Delimiter_Fbeginend, 'ACCOUNT NUMBER', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'SERIES CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'LOCATION CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'SET CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, '1099 CODE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'INSURANCE', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'FF1', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'FF2', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'FF3', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'FF4', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					-- @Str_Field_Delimiter_Fbeginend, 'MERCHANT', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'DESCRIPTION', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, 'AMOUNT', @Str_Field_Delimiter_Fbeginend);


      INSERT #texport
             (record_order,
              data_record)
	  SELECT 2,
					CONCAT(@Str_Field_Delimiter_Fbeginend, left(isnull(pcaccount, ''), 20), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(series, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(location, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(setcode, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(f1099, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(Insurance, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff1column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff2column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff3column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff4column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					-- @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(employee_name, ''), 30), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, isnull(transaction_amount, 0), @Str_Field_Delimiter_Fbeginend)
		FROM #tresultfinal
		WHERE record_type NOT IN ('CLR_LABOR', 'CLR_FRINGE')

      INSERT #texport
             (record_order,
              data_record)
	  SELECT 3,
					CONCAT(@Str_Field_Delimiter_Fbeginend, left(isnull(pcaccount, ''), 20), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(series, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(location, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(setcode, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(f1099, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(Insurance, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff1column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff2column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff3column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff4column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					-- @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(employee_name, ''), 30), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, isnull(transaction_amount, 0), @Str_Field_Delimiter_Fbeginend)
		FROM #tresultfinal
		WHERE record_type IN ('CLR_LABOR')

      INSERT #texport
             (record_order,
              data_record)
	  SELECT 4,
					CONCAT(@Str_Field_Delimiter_Fbeginend, left(isnull(pcaccount, ''), 20), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(series, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(location, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(setcode, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(f1099, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(Insurance, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff1column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff2column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff3column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(ff4column, ''), 4), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					-- @Str_Field_Delimiter_Fbeginend, '', @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, left(isnull(employee_name, ''), 30), @Str_Field_Delimiter_Fbeginend, @P_Field_Delimiter, 
					@Str_Field_Delimiter_Fbeginend, isnull(transaction_amount, 0), @Str_Field_Delimiter_Fbeginend)
		FROM #tresultfinal
		WHERE record_type IN ('CLR_FRINGE')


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

GO
