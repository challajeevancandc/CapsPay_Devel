SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE [CapsPay].[rp_cost_code_export_lajit3] @P_Invoice_Number_From BIGINT,
                                                         @P_Invoice_Number_To   BIGINT,
                                                         @P_Rpt_Format          VARCHAR(50),
                                                         @P_User_Id             INT,
                                                         @P_Eor_Id              TINYINT
AS sproc:
BEGIN

/*

-- @RADICAL
EXEC [CapsPay].[rp_cost_code_export_lajit3] @P_Invoice_Number_From = '1000499076',
	@P_Invoice_Number_To  = '1000499076',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id = 1; 


EXEC [CapsPay].[rp_cost_code_export_lajit3] @P_Invoice_Number_From = '1000482199',
	@P_Invoice_Number_To  = '1000482199',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id = 1; 

	

EXEC [CapsPay].[rp_cost_code_export_lajit3] @P_Invoice_Number_From = '1000495992',
	@P_Invoice_Number_To  = '1000495992',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_id = 1; 
	
	

EXEC [CapsPay].[rp_cost_code_export_lajit3] @P_Invoice_Number_From = '1000521194',
	@P_Invoice_Number_To  = '1000521194',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id= 1; 

EXEC [CapsPay].[rp_cost_code_export_lajit3] @P_Invoice_Number_From = '1000572428',
	@P_Invoice_Number_To  = '1000572428',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id= 1; 

*/
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


   DECLARE @SWGV_field_delimiter VARCHAR(20)
   DECLARE @SWGV_username VARCHAR(100)
   DECLARE @SWGV_earnings_record_count BIGINT;

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultClone') IS NOT NULL
      DROP TABLE   #tResultClone
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
	  
   CREATE TABLE #tResult
   (
      record_type  VARCHAR(50),
      invoice_number  VARCHAR(255),
      invoice_date  DATETIME,
      work_date  DATETIME,
      original_work_date  DATETIME,
      pono  VARCHAR(20),
      cattype  VARCHAR(10),
      tk1_val  VARCHAR(20),
      tk2_val  VARCHAR(20),
      tk3_val  VARCHAR(20),
      tk4_val  VARCHAR(20),
      tk5_val  VARCHAR(20),
      tk6_val  VARCHAR(20),
      tk7_val  VARCHAR(20),
      tk8_val  VARCHAR(20),
      tk9_val  VARCHAR(20),
      tk10_val  VARCHAR(20),
      tk1_val_fringe  VARCHAR(20),
      fringe_code  VARCHAR(100),
      social_security  VARCHAR(15),
      formatted_social_security  VARCHAR(15),
      masked_social_security  VARCHAR(15),
      ideor_employee  BIGINT,
      employee_name  VARCHAR(100),
      idpay_type  BIGINT,
      earnings_units  DECIMAL(18,2) DEFAULT 0,
      rate  DECIMAL(20,6),
      transaction_amount  DECIMAL(18,2),
      overtime_amount  DECIMAL(18,2) DEFAULT 0,
      earnings_amount  DECIMAL(18,2) DEFAULT 0,
      vacation_amount  DECIMAL(18,2) DEFAULT 0,
      holiday_amount  DECIMAL(18,2) DEFAULT 0,
      check_number  INT,
      check_date  DATETIME,
      check_week_ending_date  DATETIME,
      employee_address1  VARCHAR(50),
      employee_address2  VARCHAR(50),
      employee_city  VARCHAR(50),
      employee_state  VARCHAR(2),
      employee_zip  VARCHAR(10),
      fica  DECIMAL(18,2) DEFAULT 0,
      medicare  DECIMAL(18,2) DEFAULT 0,
      fui  DECIMAL(18,2) DEFAULT 0,
      sui  DECIMAL(18,2) DEFAULT 0,
      wc  DECIMAL(18,2) DEFAULT 0,
      handling_fee  DECIMAL(18,2) DEFAULT 0,
      phw  DECIMAL(18,2) DEFAULT 0,
      week_ending_date  DATETIME,
      original_week_ending_date  DATETIME
   );


   CREATE INDEX tResult_ideor_employee ON #tResult (ideor_employee);
   CREATE INDEX tResult_work_date ON #tResult (work_date);
   CREATE INDEX tResult_tk1_val ON #tResult(tk1_val);

   CREATE TABLE #tExport
   (
      rec_id  BIGINT IDENTITY NOT NULL,
      record_order  INT,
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
      SELECT   data_record FROM #tExport ORDER BY record_order,rec_id
      RETURN
   END


   IF UPPER(@P_Rpt_Format) = 'CSV'
      SET @SWGV_field_delimiter = '|'
ELSE
   SET @SWGV_field_delimiter = ''


   SET @SWGV_username = (SELECT	ISNULL(CONVERT(VARCHAR,first_Name),'')+' '+ISNULL(CONVERT(VARCHAR,last_name),'')
   FROM sys_security_user WHERE Is_Deleted = 0 AND Security_user_id = @P_User_Id)
					
   EXECUTE [CapsPay].rp_stt_cost_code_export NULL,NULL,NULL,NULL,@P_Invoice_Number_From,@P_Invoice_Number_To,NULL,NULL,NULL,NULL,@P_Eor_Id



   	-- UPDATE #tResult SET check_week_ending_date = DATEADD(dd, 7-(DATEPART(dw, check_date)), check_date); 
	UPDATE #tWorking SET check_week_ending_date = DATEADD(dd, 7-(DATEPART(dw, check_date)), check_date); 

	
   INSERT INTO #tResult(record_type,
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
	original_week_ending_date)
   SELECT
   record_type,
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
	(CASE WHEN is_standard_earnings_flag = 1 THEN ISNULL(earnings_units,0) ELSE 0 END) AS earnings_units,
 	(CASE WHEN is_standard_earnings_flag = 1 THEN rate ELSE 0 END) AS rate,
-- 	ifnull(earnings_units,0) as earnings_units,
-- 	IFNULL(rate,0) AS rate, 	
	ISNULL(transaction_amount,0) AS transaction_amount,
	ISNULL(overtime_amount,0) AS overtime_amount,
	ISNULL((CASE WHEN record_type = 'Earnings' THEN transaction_amount ELSE 0 END),0) AS earnings_amount,
	check_number,
	check_date,
	check_week_ending_date,
	employee_address1,
	employee_address2,
	employee_city,
	employee_state,
	employee_zip,
	ISNULL(fica,0) AS fica,
	ISNULL(medicare,0) AS medicare,
	ISNULL(fui,0) AS fui,
	ISNULL(sui,0) AS sui,
	ISNULL(wc,0) AS wc,
	ISNULL(handling_fee,0) AS phw,
	ISNULL(phw,0) AS phw,
	week_ending_date,
	week_ending_date AS original_week_ending_date
   FROM #tWorking
	
   SELECT * INTO #tResultClone FROM #tResult
   CREATE INDEX tResultClone_ideor_employee ON #tResultClone (ideor_employee);
   CREATE INDEX tResultClone_work_date ON #tResultClone (work_date);
   CREATE INDEX tResultClone_tk1_val ON #tResultClone(tk1_val);




-- Assign Rate for Billing records
   UPDATE #tResult SET rate = clone.rate FROM #tResult
   INNER JOIN(SELECT ideor_employee, work_date, tk1_val, MAX(rate) AS rate
   FROM #tResultClone
   WHERE record_type = 'Earnings'
   GROUP BY ideor_employee,work_date,tk1_val) clone
   ON clone.ideor_employee = #tResult.ideor_employee
   AND clone.work_date = #tResult.work_date
   AND clone.tk1_val = #tResult.tk1_val WHERE record_type = 'Billing'
-- Override work date for Billing and Fringe
   UPDATE #tResult SET work_date =  clone.work_date,week_ending_date =(CASE WHEN DATEPART(WEEKDAY, clone.work_date) IN(0,1,2,3,4) THEN DATEADD(DAY,(5 -DATEPART(WEEKDAY, clone.work_date)),clone.work_date)
   WHEN DATEPART(WEEKDAY, clone.work_date) = 6 THEN DATEADD(DAY,6,clone.work_date)
   ELSE clone.work_date
   END) FROM #tResult
   INNER JOIN(SELECT ideor_employee, MAX(work_date) AS work_date
   FROM #tResultClone
   WHERE record_type = 'Earnings'
   GROUP BY ideor_employee) clone
   ON clone.ideor_employee = #tResult.ideor_employee WHERE record_type IN('Billing','Fringe','BatchBilling')
-- Override work date for Handling Fee

   UPDATE #tResult SET work_date =  clone.work_date,week_ending_date =(CASE WHEN DATEPART(WEEKDAY, clone.work_date) IN(0,1,2,3,4) THEN DATEADD(DAY,(5 -DATEPART(WEEKDAY, clone.work_date)),clone.work_date)
   WHEN DATEPART(WEEKDAY, clone.work_date) = 6 THEN DATEADD(DAY,6,clone.work_date)
   ELSE clone.work_date
   END) FROM #tResult
   INNER JOIN(SELECT ideor_employee, MIN(work_date) AS work_date
   FROM #tResultClone
   WHERE record_type = 'Earnings'
   GROUP BY ideor_employee) clone
   ON clone.ideor_employee = #tResult.ideor_employee WHERE #tResult.fringe_code = 'POS'
   SELECT
   invoice_number,
	original_work_date AS work_date,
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
	check_week_ending_date
   INTO #tResultFinal FROM #tResult
   GROUP BY
   invoice_number,original_work_date,pono,cattype,tk1_val,tk2_val,tk3_val,
   tk4_val,tk5_val,tk6_val,tk7_val,tk8_val,tk9_val,tk10_val,social_security,
   formatted_social_security,masked_social_security,employee_name,idpay_type,
   rate,check_number,check_date,employee_address1,employee_address2,
   employee_city,employee_state,employee_zip,check_week_ending_date

-- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
-- If there are no earnings records, then it is a batch fee only billing and we must create a "dummy employee" earnings record using fringe record info
--
   SET @SWGV_earnings_record_count = CAST((SELECT COUNT(*) FROM #tResult WHERE record_type = 'Earnings') AS VARCHAR(30))
   IF @SWGV_earnings_record_count < 1
	
	-- update the BatchBilling record to create the "Dummy Employee"
      UPDATE #tResultFinal
      SET
      employee_name = 'EMPLOYEE, TEST',social_security = '123456789',formatted_social_security = '123-45-6789',
      masked_social_security = 'xxx-xx-6789'
	

	
   INSERT #tExport(record_order, data_record)
   SELECT
   1 AS record_order,
	CapsPay.RPAD(ISNULL(CONVERT(VARCHAR,tResult.invoice_number),''),10,' ')+@SWGV_field_delimiter+
	(CASE  WHEN  tResult.work_date  IS  NULL  THEN  SPACE(8)  ELSE  REPLACE(CONVERT(VARCHAR, tResult.work_date,101), '/', '')  END)+@SWGV_field_delimiter+
--	(CASE WHEN tResult.original_work_date IS NULL THEN SPACE(8) ELSE DATE_FORMAT(tResult.original_work_date,'--m--d--Y') END),@field_delimiter,
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.pono),''),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.cattype),''),10,' ')+@SWGV_field_delimiter+		
	
--	RPAD(IFNULL(tResult.tk1_val,''),20,' '),@field_delimiter,			
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk1_val),''),6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.masked_social_security),''),11,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.employee_name),''),25,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(0,6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.earnings_units),''),6,' ')+@SWGV_field_delimiter+
--	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,ROUND(tResult.rate,2)),''),9,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,CONVERT(NUMERIC(9, 2), tResult.rate)),''),9,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.overtime_amount),''),9,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.earnings_amount),''),9,' ')+@SWGV_field_delimiter+			
--	RPAD((IFNULL(tResult.transaction_amount,0)-ifnull(tResult.overtime_amount,0)),9,' '),@field_delimiter,			
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.check_number),''),10,' ')+@SWGV_field_delimiter+
	(CASE  WHEN  tResult.check_date  IS  NULL  THEN  SPACE(8)  ELSE  REPLACE(CONVERT(VARCHAR, tResult.check_date,101), '/', '')  END)+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.employee_address1),''),50,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.employee_address2),''),50,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.employee_city),''),50,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.employee_state),''),2,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.employee_zip),''),16,' ')+@SWGV_field_delimiter+
	SPACE(20)+@SWGV_field_delimiter+
	[CapsPay].RPAD(CAST(ISNULL(tResult.fica,'0.00')+ISNULL(tResult.medicare,0)  AS  DECIMAL(18,2)),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(tResult.fui,'0'),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(tResult.sui,'0'),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(tResult.wc,'0.00'),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(tResult.handling_fee,'0.00'),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(tResult.phw,'0.00'),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(tResult.phw,'0.00'),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(tResult.phw,'0.00'),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(NULL,'0.00'),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(NULL,'0.00'),10,' ')+@SWGV_field_delimiter+
	SPACE(15)+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,'E'),''),1,' ')+@SWGV_field_delimiter+
	(CASE  WHEN  tResult.check_week_ending_date  IS  NULL  THEN  SPACE(8)  ELSE  REPLACE(CONVERT(VARCHAR, tResult.check_week_ending_date,101), '/', '')  END)+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk1_val),''),15,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk2_val),''),15,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk3_val),''),15,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk4_val),''),15,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk5_val),''),15,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk6_val),''),6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk7_val),''),6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk8_val),''),6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk9_val),''),6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,tResult.tk10_val),''),10,' ')+@SWGV_field_delimiter+
--	'\n\r'
--	'\r'
	''
   FROM #tResultFinal tResult
   ORDER BY tResult.invoice_number,tResult.social_security,tResult.work_date,tResult.tk1_val


   INSERT #tExport(record_order, data_record)
   SELECT
   2 AS record_order,
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,#tResult.invoice_number),''),10,' ')+@SWGV_field_delimiter+
	(CASE  WHEN  MAX(#tResult.work_date)  IS  NULL  THEN  SPACE(8)  ELSE  REPLACE(CONVERT(VARCHAR, MAX(#tResult.work_date),101), '/', '')  END)+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,#tResult.pono),''),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,#tResult.cattype),''),10,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,#tResult.tk1_val_fringe),''),6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,'999-99-9999'),''),11,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,#tResult.fringe_code),''),25,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(0,6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(0,6,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(0,9,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(0,9,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,SUM(CONVERT(DECIMAL(18, 2), #tResult.transaction_amount))),
   ''),9,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD('0000000000',10,' ')+@SWGV_field_delimiter+
	(CASE  WHEN  #tResult.invoice_date  IS  NULL  THEN  SPACE(8)  ELSE  REPLACE(CONVERT(VARCHAR, #tResult.invoice_date,101), '/', '')  END)+@SWGV_field_delimiter+
	[CapsPay].RPAD('',303,' ')+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,'F'),''),1,' ')+@SWGV_field_delimiter+
	(CASE  WHEN  #tResult.check_week_ending_date  IS  NULL  THEN  SPACE(8)  ELSE  REPLACE(CONVERT(VARCHAR, #tResult.check_week_ending_date,101), '/', '')  END)+@SWGV_field_delimiter+
	[CapsPay].RPAD(ISNULL(CONVERT(VARCHAR,#tResult.tk1_val_fringe),''),15,' ')+@SWGV_field_delimiter+
	''
   FROM #tResult
   WHERE #tResult.record_type  IN('Billing','Fringe','BatchBilling')
   GROUP BY #tResult.invoice_number, #tResult.pono, #tResult.cattype, #tResult.tk1_val_fringe, #tResult.fringe_code, #tResult.invoice_date, #tResult.check_week_ending_date
   ORDER BY #tResult.invoice_number,#tResult.fringe_code,#tResult.cattype,#tResult.tk1_val_fringe, 
   MAX(#tResult.work_date)

   SELECT   data_record FROM #tExport ORDER BY record_order,rec_id

   IF object_id('tempdb..#tResult') IS NOT NULL
      DROP TABLE   #tResult
   IF object_id('tempdb..#tResultClone') IS NOT NULL
      DROP TABLE   #tResultClone
   IF object_id('tempdb..#tResultFinal') IS NOT NULL
      DROP TABLE   #tResultFinal
   IF object_id('tempdb..#tExport') IS NOT NULL
      DROP TABLE   #tExport
   IF object_id('tempdb..#tWorking') IS NOT NULL
      DROP TABLE   #tWorking
END

GO
GRANT EXECUTE ON  [CapsPay].[rp_cost_code_export_lajit3] TO [db_executor]
GO
