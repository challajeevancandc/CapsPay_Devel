SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_need_job_sum_oh] @P_Invoice_Number_From BIGINT,
                                                        @P_Invoice_Number_To   BIGINT,
                                                        @P_Rpt_Format          VARCHAR(50),
                                                        @P_User_Id             INT,
                                                        @P_Eor_Id              TINYINT
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      DECLARE @SWGV_field_delimiter VARCHAR(10)

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tResultFinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

	  IF OBJECT_ID('tempdb..#tcat_e_i') IS NOT NULL
		DROP TABLE #tcat_e_i


      CREATE TABLE #tResult
        (
           record_type                 VARCHAR(50),
           po_number                   VARCHAR(20),
           invoice_number              VARCHAR(255),
           work_date                   DATE,
           tk1_val                     VARCHAR(20),
           tk1_val_fringe              VARCHAR(20),
           tk1                         VARCHAR(20),
           employee_name               VARCHAR(100),
           employee_number             VARCHAR(15),
           rate                        DECIMAL(20, 6),
           transaction_amount          DECIMAL(18, 2),
           check_date                  DATE,
           week_ending_date            DATE,
           check_date_thursday_of_week DATE,
           cvouchno                    VARCHAR(10),
           lcdigits                    VARCHAR(30),
           segment1                    VARCHAR(10),
           cattype                     VARCHAR(10),
           gl_code                     VARCHAR(50),
		   client_id				   BIGINT,
		   am_customer_num			   VARCHAR(20),
		   gl_code_debit               VARCHAR(50),
		   gl_code_credit			   VARCHAR(50),
		   overhead_type			   VARCHAR(10)
        )

      CREATE TABLE #tExport
        (
           rec_id       BIGINT IDENTITY NOT NULL,
           record_order INT,
           data_record  VARCHAR(1000),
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
           invoice_date              DATE,
           work_date                 DATE,
           original_work_date        DATE,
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
        SET @SWGV_field_delimiter = ','
      ELSE
        SET @SWGV_field_delimiter = ','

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

	  UPDATE #tworking SET overhead_type = 'EARNINGS' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(earnings_amount,0) != 0) OR (ISNULL(vacation_paid,0) != 0) OR (ISNULL(holiday_paid,0) != 0) OR record_type = 'EARNINGS')
	  UPDATE #tworking SET overhead_type = 'TAX' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ( (ISNULL(fica,0) + ISNULL(medicare,0) + ISNULL(fui,0) + ISNULL(sui,0) + ISNULL(other_tax,0) != 0) OR fringe_code in ('FICA', 'FUI', 'SUI', 'MED'))
	  UPDATE #tworking SET overhead_type = 'WC' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(wc,0) != 0) OR fringe_code in ('WC'))
	  UPDATE #tworking SET overhead_type = 'HAND' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(handling_fee,0) != 0) OR fringe_code like '%hf%')
	  UPDATE #tworking SET overhead_type = 'PHW' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(phw,0) != 0) OR fringe_code in ('WC'))
	  UPDATE #tworking SET overhead_type = 'REIMB' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ((ISNULL(reimbursable_amount,0) != 0))
	  UPDATE #tworking SET overhead_type = '401' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND ISNULL(overhead_type_description, '') LIKE '%401%' AND fringe_code in ('DEDUCTION')
	  UPDATE #tworking SET overhead_type = 'TRANSIT' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND (ISNULL(overhead_type_description, '') LIKE '%TRANSIT%' OR ISNULL(overhead_type_description, '') LIKE '%COMMUT%') AND fringe_code in ('DEDUCTION')
	  UPDATE #tworking SET overhead_type = 'MEDICAL' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = '' AND (ISNULL(overhead_type_description, '') LIKE '%MEDICAL%' OR ISNULL(overhead_type_description, '') LIKE '%VISI%' OR ISNULL(overhead_type_description, '') LIKE '%DENT%' OR ISNULL(overhead_type_description, '') LIKE '%PRE%' OR ISNULL(overhead_type_description, '') LIKE '%POS%') AND fringe_code in ('DEDUCTION')
	  UPDATE #tworking SET overhead_type = 'DEDUCTION' WHERE LTRIM(RTRIM(ISNULL(overhead_type, ''))) = ''  AND fringe_code in ('DEDUCTION')

      INSERT INTO #tResult
                  (record_type,
                   po_number,
                   invoice_number,
                   work_date,
                   tk1_val,
                   tk1_val_fringe,
                   tk1,
                   employee_name,
                   employee_number,
                   rate,
                   transaction_amount,
                   check_date,
                   week_ending_date,
                   check_date_thursday_of_week,
                   cvouchno,
                   lcdigits,
                   segment1,
                   cattype,
				   client_id,
				   am_customer_num,
				   gl_code_debit,
				   gl_code_credit,
				   overhead_type)
      SELECT record_type,
             po_number,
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
             employee_last_name + ', '
             + employee_first_name AS employee_name,
             eo_eor_employee_master.ssn,
             rate,
             isnull(transaction_amount, 0) AS transaction_amount,
             check_date,
             week_ending_date,
             /*	(CASE WHEN dbo.WEEKDAY(check_date) IN(0,1,2) THEN DATEADD(DAY,(3 -dbo.WEEKDAY(check_date)),check_date)
                WHEN dbo.WEEKDAY(check_date) IN(4,5,6) THEN DATEADD(DAY,(10 -dbo.WEEKDAY(check_date)),check_date)
                ELSE check_date
                END) AS check_date_thursday_of_week,
                */
             /* DATEADD(dd, 7-(DATEPART(dw, check_date)), check_date);  */
             (CASE
                WHEN DATEPART(dw, check_date) IN(1, 2, 3, 4) THEN
                  DATEADD(dd, (5 - DATEPART(dw, check_date)), check_date)
                WHEN DATEPART(dw, check_date) IN(6, 7) THEN
                  DATEADD(dd, (12 - DATEPART(dw, check_date)), check_date)
                ELSE
                  check_date
              END) AS check_date_thursday_of_week,
             (CASE
                WHEN isnull(CONVERT(VARCHAR, cl_client.external_client_id), '') = '' THEN
                  '37'
                ELSE
                  isnull(CONVERT(VARCHAR, cl_client.external_client_id), '')
              END) AS cvouchno,
			 /* ticket #5008 */
             CASE WHEN ISNULL(cl_client.Am_Customer_Num, '') = 'WDSH01' AND ISNULL(eo_eor_employee_master.ssn, '') = '560634210' THEN '17' ELSE '11' END AS lcdigits,
             (CASE
                WHEN Eo_Eor_Employee_Master.ssn = '609686762' THEN
                  'MIG'
                ELSE
                  '000'
              END) AS segment1,
             cattype,
			 #tWorking.idClient,
			 ISNULL(cl_client.Am_Customer_Num, SPACE(20)),
             CONCAT(CASE WHEN ISNULL(cl_client.Am_Customer_Num, '') = 'WDSH01' AND ISNULL(eo_eor_employee_master.ssn, '') = '560634210' THEN '17' ELSE '11' END, '-000-120.'),
             CONCAT(CASE WHEN ISNULL(cl_client.Am_Customer_Num, '') = 'WDSH01' AND ISNULL(eo_eor_employee_master.ssn, '') = '560634210' THEN '17' ELSE '11' END,  '-000-401.'),
			 overhead_type
      FROM   #tWorking
             LEFT JOIN [CapsPay].cl_client
                    ON cl_client.Client_Id = #tWorking.idClient
             LEFT JOIN [CapsPay].eo_eor_employee
                    ON eo_eor_employee.eor_employee_id = #tWorking.idEor_employee
             LEFT JOIN [CapsPay].Eo_Eor_Employee_Master
                    ON eo_eor_employee_master.Eor_Employee_Master_Id = eo_eor_employee.Eor_Employee_Master_Id
					
	  /* ticket #5009 #5010 #5011  */
	  SELECT tk1, 
		  cattype,
		  employee_number,
		  client_id
	  INTO #tcat_e_i
	  FROM #tresult 
	  WHERE am_customer_num  IN ('DUMM01', 'SOME01', 'IMPE05')
		AND cattype IN ('E', 'I') 
		AND record_type = 'EARNINGS';

	  UPDATE #tresult
	  SET #tresult.tk1 = t2.tk1
	  FROM #tresult t1
	  JOIN #tcat_e_i t2 
		ON t1.client_id = t2.client_id 
		AND t1.employee_number = t2.employee_number 
		AND t1.cattype = t2.cattype 
		AND t1.record_type != 'EARNINGS';


	  /* ticket #5010 */
      UPDATE #tresult SET po_number = CONCAT(RTRIM(LTRIM(RTRIM(po_number))), '-X') WHERE am_customer_num = 'SOME01' AND RIGHT(LTRIM(RTRIM(po_number)), 2) != '-X'


	  UPDATE #tresult SET overhead_type = '' WHERE am_customer_num NOT IN ('ARTS01', 'SOME01', 'DUMM01', 'RCKT01', 'VARI01', 'WDSH01');




	  /* ticket #5006 */
	  UPDATE #tresult SET gl_code_debit = '11-000-405.' WHERE record_type = 'EARNINGS' AND am_customer_num = 'ARTS01';
	  UPDATE #tresult SET gl_code_debit = '11-000-455.' WHERE record_type != 'EARNINGS' AND am_customer_num = 'ARTS01';
	  UPDATE #tresult SET gl_code_debit = '11-000-457.' WHERE overhead_type = 'WC' AND am_customer_num = 'ARTS01';
	  UPDATE #tresult SET gl_code_debit = '11-000-456.' WHERE overhead_type = 'HAND' AND am_customer_num = 'ARTS01';
	  UPDATE #tresult SET gl_code_debit = '11-000-407.' WHERE overhead_type = 'REIMB' AND am_customer_num = 'ARTS01';

	  /* ticket #5008:  SELECT * FROM ##tresult */
	  UPDATE #tresult SET gl_code_debit = '11-000-405.' WHERE record_type = 'EARNINGS' AND am_customer_num = 'WDSH01';
	  UPDATE #tresult SET gl_code_debit = '11-000-455.' WHERE record_type != 'EARNINGS' AND am_customer_num = 'WDSH01';
	  UPDATE #tresult SET gl_code_debit = '11-000-457.' WHERE overhead_type = 'WC' AND am_customer_num = 'WDSH01';
	  UPDATE #tresult SET gl_code_debit = '11-000-456.' WHERE overhead_type = 'HAND' AND am_customer_num = 'WDSH01';
	  UPDATE #tresult SET gl_code_debit = '11-000-407.' WHERE overhead_type = 'REIMB' AND am_customer_num = 'WDSH01';

	  UPDATE #tResult SET gl_code_debit = '11-000-400.' WHERE record_type = 'EARNINGS' AND employee_number IN ('625724011', '617823547', '608448463') AND am_customer_num = 'WDSH01'
	  UPDATE #tResult SET gl_code_debit = '11-000-123.' WHERE record_type = 'EARNINGS' AND employee_number IN ('266873176') AND am_customer_num = 'WDSH01'

	  UPDATE #tResult SET gl_code_debit = '17-000-123.' WHERE record_type = 'EARNINGS' AND employee_number IN ('560634210') AND am_customer_num = 'WDSH01'
	  UPDATE #tresult SET gl_code_debit = '17-000-455.' WHERE record_type != 'EARNINGS' AND employee_number IN ('560634210') AND am_customer_num = 'WDSH01';
	  UPDATE #tresult SET gl_code_debit = '17-000-457.' WHERE overhead_type = 'WC' AND employee_number IN ('560634210') AND am_customer_num = 'WDSH01';
	  UPDATE #tresult SET gl_code_debit = '17-000-456.' WHERE overhead_type = 'HAND' AND employee_number IN ('560634210') AND am_customer_num = 'WDSH01';
	  UPDATE #tresult SET gl_code_debit = '17-000-407.' WHERE overhead_type = 'REIMB' AND employee_number IN ('560634210') AND am_customer_num = 'WDSH01';

	  /* ticket #5010 */
	  UPDATE #tresult SET gl_code_debit = '11-000-405.' WHERE record_type = 'EARNINGS' AND am_customer_num = 'SOME01';
	  UPDATE #tresult SET gl_code_debit = '11-000-455.' WHERE record_type != 'EARNINGS' AND am_customer_num = 'SOME01';
	  UPDATE #tresult SET gl_code_debit = '11-000-457.' WHERE overhead_type = 'WC' AND am_customer_num = 'SOME01';
	  UPDATE #tresult SET gl_code_debit = '11-000-456.' WHERE overhead_type = 'HAND' AND am_customer_num = 'SOME01';
	  UPDATE #tresult SET gl_code_debit = '11-000-407.' WHERE overhead_type = 'REIMB' AND am_customer_num = 'SOME01';

	  /* ticket #5011 */
	  UPDATE #tresult SET gl_code_debit = '11-000-405.' WHERE record_type = 'EARNINGS' AND am_customer_num = 'DUMM01';
	  UPDATE #tresult SET gl_code_debit = '11-000-455.' WHERE record_type != 'EARNINGS' AND am_customer_num = 'DUMM01';
	  UPDATE #tresult SET gl_code_debit = '11-000-457.' WHERE overhead_type = 'WC' AND am_customer_num = 'DUMM01';
	  UPDATE #tresult SET gl_code_debit = '11-000-456.' WHERE overhead_type = 'HAND' AND am_customer_num = 'DUMM01';
	  UPDATE #tresult SET gl_code_debit = '11-000-407.' WHERE overhead_type = 'REIMB' AND am_customer_num = 'DUMM01';

	  /* ticket #5012 */
	  UPDATE #tresult SET gl_code_debit = '11-000-400.' WHERE record_type = 'EARNINGS' AND am_customer_num = 'RCKT01';
	  UPDATE #tresult SET gl_code_debit = '11-000-455.' WHERE record_type != 'EARNINGS' AND am_customer_num = 'RCKT01';
	  UPDATE #tresult SET gl_code_debit = '11-000-457.' WHERE overhead_type = 'WC' AND am_customer_num = 'RCKT01';
	  UPDATE #tresult SET gl_code_debit = '11-000-456.' WHERE overhead_type = 'HAND' AND am_customer_num = 'RCKT01';
	  
	  /* ticket #5014 */
	  UPDATE #tresult SET gl_code_debit = '11-000-400.' WHERE record_type = 'EARNINGS' AND am_customer_num = 'VARI01';
	  UPDATE #tresult SET gl_code_debit = '11-000-455.' WHERE record_type != 'EARNINGS' AND am_customer_num = 'VARI01';
	  UPDATE #tresult SET gl_code_debit = '11-000-457.' WHERE overhead_type = 'WC' AND am_customer_num = 'VARI01';
	  UPDATE #tresult SET gl_code_debit = '11-000-456.' WHERE overhead_type = 'HAND' AND am_customer_num = 'VARI01';
	  UPDATE #tresult SET gl_code_debit = '11-000-441.' WHERE overhead_type = 'REIMB' AND am_customer_num = 'VARI01';
	  UPDATE #tresult SET gl_code_debit = '11-000-401.' WHERE overhead_type = '401' AND am_customer_num = 'VARI01';
	  UPDATE #tresult SET gl_code_debit = '11-000-401.' WHERE overhead_type = 'TRANSIT' AND am_customer_num = 'VARI01';
	  UPDATE #tresult SET gl_code_debit = '11-000-441.' WHERE overhead_type = 'MEDICAL' AND am_customer_num = 'VARI01';
	  UPDATE #tresult SET gl_code_debit = '11-000-401.' WHERE overhead_type = 'DEDUCTION' AND am_customer_num = 'VARI01';


      UPDATE #tResult
      SET    gl_code = (CASE
                          WHEN cattype = 'C'
                               AND tk1 = '843' THEN
                            'G-843'
                          WHEN cattype = 'C'
                               AND tk1 = '863' THEN
                            'G-863'
                          ELSE
                            cattype + '-' + tk1
                        END)

      SELECT po_number,
             invoice_number,
             --	tk1,
             employee_name,
             CAST(COUNT(DISTINCT work_date) AS DECIMAL(10, 3)) AS days_worked,
             rate,
             SUM(transaction_amount) AS transaction_amount,
             week_ending_date,
             check_date_thursday_of_week,
             cvouchno,
             lcdigits,
             segment1,
             gl_code,
			 client_id,
			 am_customer_num,
			 gl_code_debit,
			 gl_code_credit,
			 overhead_type
      INTO   #tResultFinal
      FROM   #tResult
      WHERE  isnull(CONVERT(VARCHAR, record_type), '') = 'earnings'
      GROUP  BY
        po_number,
        invoice_number,
        employee_name,
        rate,
        week_ending_date,
        check_date_thursday_of_week,
        cvouchno,
        lcdigits,
        gl_code,
        segment1,
		client_id,
		am_customer_num,
		gl_code_debit,
		gl_code_credit,
		overhead_type
		

      --	tk1,
      INSERT INTO #tResultFinal
      SELECT isnull(po_number, '') AS po_number,
             isnull(invoice_number, '') AS invoice_number,
             --	tk1,
             employee_name,
             0 AS days_worked,
             rate,
             SUM(transaction_amount) AS transaction_amount,
             week_ending_date,
             check_date_thursday_of_week,
             cvouchno,
             lcdigits,
             segment1,
             gl_code,
			 client_id,
			 am_customer_num,
			 gl_code_debit,
			 gl_code_credit,
			 overhead_type
      FROM   #tResult
      WHERE  isnull(CONVERT(VARCHAR, record_type), '') <> 'earnings'
      GROUP  BY
        po_number,
        invoice_number,
        employee_name,
        rate,
        week_ending_date,
        check_date_thursday_of_week,
        cvouchno,
        lcdigits,
        gl_code,
        segment1,
		client_id,
		am_customer_num,
		gl_code_debit,
		gl_code_credit,
		overhead_type
		

      INSERT #tExport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
             'DC' + @SWGV_field_delimiter
             + isnull(po_number, '')
             + @SWGV_field_delimiter
             + @SWGV_field_delimiter + isnull(gl_code, '')
             + @SWGV_field_delimiter
             + @SWGV_field_delimiter + '3'
             + @SWGV_field_delimiter + CASE WHEN week_ending_date IS NULL THEN '' ELSE CONVERT(VARCHAR, week_ending_date, 1) END
             + @SWGV_field_delimiter + CASE WHEN check_date_thursday_of_week IS NULL THEN '' ELSE CONVERT(VARCHAR, check_date_thursday_of_week, 1) END
             + @SWGV_field_delimiter + '"'
             + [CapsPay].rpad(isnull(employee_name, ''), 30, ' ')
             + '"' + @SWGV_field_delimiter + CASE WHEN isnull(days_worked, 0) = 0 THEN '0.001' ELSE CONVERT(VARCHAR, isnull(days_worked, 0)) END
             + @SWGV_field_delimiter
             + CONVERT(VARCHAR, ROUND(isnull(rate, 0), 2))
             + @SWGV_field_delimiter
             + CONVERT(VARCHAR, isnull(transaction_amount, 0))
             + @SWGV_field_delimiter + '"'
             + isnull(cvouchno, '') + '-'
             + isnull(gl_code_debit, '')
             + isnull(segment1, '') + '"'
             + @SWGV_field_delimiter + '"'
             + isnull(cvouchno, '') + '-'
             + isnull(gl_code_credit, '')
             + isnull(segment1, '') + '"'
             + @SWGV_field_delimiter
             + isnull(invoice_number, '')
             + @SWGV_field_delimiter + '"CAPS"'
      FROM   #tResultFinal
      ORDER  BY
        invoice_number,
        employee_name,
        gl_code

      INSERT #tExport
             (record_order,
              data_record)
      SELECT 2 AS record_order,
             'INVOICE TOTAL: '
             + CONVERT(VARCHAR, SUM(transaction_amount))
      FROM   #tResult;

      SELECT data_record
      FROM   #tExport
      ORDER  BY
        record_order,
        rec_id


      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tResultFinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

	  IF OBJECT_ID('tempdb..#tcat_e_i') IS NOT NULL
		DROP TABLE #tcat_e_i
  END

GO
GRANT EXECUTE ON  [CapsPay].[rp_cost_code_export_need_job_sum_oh] TO [db_executor]
GO
