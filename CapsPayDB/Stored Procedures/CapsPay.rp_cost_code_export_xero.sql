SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_cost_code_export_xero] 
                                                        @P_Invoice_Number_From BIGINT,
                                                        @P_Invoice_Number_To   BIGINT,
                                                        @P_Rpt_Format          VARCHAR(50),
                                                        @P_User_Id             INT,
                                                        @P_Eor_Id              TINYINT
AS
BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;
      /*      
	  TEST01 b#1100888
      EXEC [CapsPay].[rp_cost_code_export_xero]
        @P_Invoice_Number_From = 1001047724, -- 1000934470,
        @P_Invoice_Number_To = 1001047724, -- 1000934470,
        @P_Rpt_Format = 'CSV',
        @P_User_Id = 707,
        @P_Eor_Id = 1
      
      EXEC [CapsPay].[rp_cost_code_export_xero]
        @P_Invoice_Number_From = '1001016149',
        @P_Invoice_Number_To = '1001016149',
        @P_Rpt_Format = 'CSV',
        @P_User_Id = 707,
        @P_Eor_Id = 1
      
      EXEC [CapsPay].[rp_cost_code_export_lajit]
        @P_Invoice_Number_From = '1000509650',
        @P_Invoice_Number_To = '1000509650',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = '707',
        @P_Eor_Id = 1;
      
      EXEC [CapsPay].[rp_cost_code_export_lajit]
        @P_Invoice_Number_From = '1000482199',
        @P_Invoice_Number_To = '1000482199',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = 707,
        @P_Eor_Id = 1;
      
      EXEC [CapsPay].[rp_cost_code_export_lajit]
        @P_Invoice_Number_From = '1000572428',
        @P_Invoice_Number_To = '1000572428',
        @P_Rpt_Format = 'TXT',
        @P_User_Id = 707,
        @P_Eor_Id= 1; 
      */
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

      DECLARE @Field_Delimiter VARCHAR(10)
      DECLARE @Swgv_Username VARCHAR(200)

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tresult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tresultfinal

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#billing_office') IS NOT NULL
        DROP TABLE #billing_office

      CREATE TABLE #tresult
        (
           record_type               VARCHAR(50),
           invoice_number            VARCHAR(255),
           invoice_date              DATE,
           work_date                 DATE,
           pono                      VARCHAR(20),
           cattype                   VARCHAR(10),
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
           check_date                DATE,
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
           week_ending_date          DATE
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
        SET @Field_Delimiter =','
      ELSE
        SET @Field_Delimiter =CHAR(9)

      SET @Swgv_Username =(SELECT concat(isnull(first_name, ''), ' ', isnull(last_name, ''))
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

      CREATE INDEX Idx_tworking_idpay_sheet
        ON #tworking (idpay_sheet)

      CREATE INDEX Idx_tworking_idpaycardgross
        ON #tworking (idpay_card_gross)

      CREATE INDEX Idx_tworking_recordtype
        ON #tworking (record_type, idpay_card_gross)

      CREATE INDEX Idx_tworking_idinvoicegroup
        ON #tworking (idinvoice_group)

      CREATE INDEX Idx_tworking_idpaycardgross_related
        ON #tworking (idpay_card_gross_related)

      EXEC [CapsPay].rp_stt_cost_code_export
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

--		declare @P_Invoice_Number_From int = 1001016149
		SELECT eor.Corp_Code,
				o.process_center_name,
			  o.addr_line_1,
			  o.addr_line_2,
			  o.addr_city,
			  o.addr_state,
			  o.addr_zip,
			  o.addr_country
	    INTO #billing_office
	    FROM capspay.pr_invoice inv (nolock)
		JOIN capspay.pr_invoice_group ig (nolock)
		on inv.Invoice_Group_Id = ig.Invoice_Group_Id
		and inv.is_deleted = 0
		and ig.is_deleted = 0
		and inv.Invoice_Num = @P_Invoice_Number_From
		join [CapsPay].[Ax_Office] o (nolock)
		on o.office_id = COALESCE(ig.invoice_office_id, ig.office_id)
		join capspay.aa_eor eor (nolock)
		on ig.Eor_Id = eor.Eor_Id



	  update #tworking set fringe_code = 'EARNINGS' where record_type = 'EARNINGS' and fringe_code IS NULL;
      INSERT INTO #tresult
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
                   week_ending_date)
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
             isnull(earnings_amount, 0) AS earnings_amount,
             check_number,
             check_date,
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
             week_ending_date
      FROM   #tworking




      SELECT MIN(record_type) AS record_type,
             invoice_number,
			 invoice_date,
             MAX(work_date) as work_date,
             MAX(ISNULL(pono, '')) AS pono,
             MAX(cattype) AS cattype,
             tk1_val,
             MAX(ISNULL(tk2_val, '')) AS tk2_val,
             MAX(ISNULL(tk3_val, '')) AS tk3_val,
             MAX(ISNULL(tk4_val, '')) AS tk4_val,
             MAX(ISNULL(tk5_val, '')) AS tk5_val,
             MAX(ISNULL(tk6_val, '')) AS tk6_val,
             MAX(ISNULL(tk7_val, '')) AS tk7_val,
             MAX(ISNULL(tk8_val, '')) AS tk8_val,
             MAX(ISNULL(tk9_val, '')) AS tk9_val,
             MAX(ISNULL(tk10_val, '')) AS tk10_val,
			 MAX(ISNULL(tk1_val_fringe, 0)) AS tk1_val_fringe,
             social_security,
             formatted_social_security,
             masked_social_security,
             employee_name,
             SUM(earnings_units) AS earnings_units,
             MAX(ISNULL(rate, 0)) AS rate,
             SUM(overtime_amount) AS overtime_amount,
             --	SUM(earnings_amount) AS earnings_amount,
             SUM(transaction_amount) AS transaction_amount,
             MAX(check_number) as check_number,
             MAX(check_date) as check_date,
             MAX(employee_address1) as employee_address1,
             MAX(employee_address2) as employee_address2,
             MAX(employee_city) as employee_city,
             MAX(employee_state) as employee_state,
             MAX(employee_zip) as employee_zip,
             SUM(fica) AS fica,
             SUM(medicare) AS medicare,
             SUM(fui) AS fui,
             SUM(sui) AS sui,
             SUM(wc) AS wc,
             SUM(handling_fee) AS handling_fee,
             SUM(phw) AS phw,
             MAX(week_ending_date) as week_ending_date,
			 MAX(fringe_code) AS fringe_code
      INTO   #tresultfinal
      FROM   #tresult
      GROUP  BY
        -- record_type,
        invoice_number,
        -- work_date,
		invoice_date,
--        pono,
  --      cattype,
          tk1_val,
  --      tk2_val,
  --      tk3_val,
  --      tk4_val,
  --      tk5_val,
  --      tk6_val,
  --      tk7_val,
  --      tk8_val,
  --      tk9_val,
  --      tk10_val,
		--tk1_val_fringe,
        social_security,
        formatted_social_security,
        masked_social_security,
        employee_name
        -- rate,
        --check_number,
        --check_date,
        --employee_address1,
        --employee_address2,
        --employee_city,
        --employee_state,
        --employee_zip,
        --week_ending_date,
		--fringe_code


      INSERT #texport
             (record_order,
              data_record)
      SELECT 0 AS record_order,
			CONCAT(
			 '',
             'ContactName',
             @Field_Delimiter, 'EmailAddress',
             @Field_Delimiter , 'POAddressLine1',
			 @Field_Delimiter , 'POAddressLine2',
			 @Field_Delimiter , 'POAddressLine3',
			 @Field_Delimiter , 'POAddressLine4',
			 @Field_Delimiter, 'POCity',
			 @Field_Delimiter, 'PORegion',
			 @Field_Delimiter, 'POPostalCode',
             @Field_Delimiter, 'POCountry', 
             @Field_Delimiter, 'InvoiceNumber', 
             @Field_Delimiter, 'InvoiceDate', 
			 @Field_Delimiter, 'DueDate', 
			 @Field_Delimiter, 'InventoryItemCode',  
			 @Field_Delimiter, 'Description',  
			 @Field_Delimiter, 'Quantity',  
			 @Field_Delimiter, 'UnitAmount',  
			 @Field_Delimiter, 'AccountCode',  
			 @Field_Delimiter, 'TaxType',  
			 @Field_Delimiter, 'TrackingName1',  
			 @Field_Delimiter, 'TrackingOption1',  
			 @Field_Delimiter, 'TrackingName2',  
			 @Field_Delimiter, 'TrackingOption2',  
			 @Field_Delimiter, 'Currency',  
             --	'\n\r'
             --	'\r'
             '')

      INSERT #texport
             (record_order,
              data_record)
      SELECT 1 AS record_order,
			CONCAT(
             o.Corp_Code,
			 @Field_Delimiter, '', 
			 @Field_Delimiter, CONCAT('"', ISNULL(o.addr_line_1, ''), '"'),
			 @Field_Delimiter, CONCAT('"', ISNULL(o.addr_line_2, ''), '"'),
			 @Field_Delimiter, '',
			 @Field_Delimiter, '',
			 @Field_Delimiter, CONCAT('"', ISNULL(o.addr_city, ''), '"'),
			 @Field_Delimiter, '',
			 @Field_Delimiter, CONCAT('"', ISNULL(o.addr_zip, ''), '"'),
			 @Field_Delimiter, CONCAT('"', ISNULL(o.addr_country,''), '"'),
			 @Field_Delimiter , isnull(CONVERT(varchar(10), tResult.invoice_number), '') ,
			 @Field_Delimiter , isnull(format(tResult.invoice_date, 'MM/dd/yyyy'), ''),
			 @Field_Delimiter , isnull(format(tResult.invoice_date, 'MM/dd/yyyy'), ''),
			 @Field_Delimiter, '',
			 --@Field_Delimiter, CONCAT('"', 
				--			isnull(tResult.employee_name, ''), 
				--			case when len(isnull(tResult.employee_name, '')) > 0 then ' ' else '' end , 
				--			case when len(isnull(tResult.fringe_code, '')) > 0 then '(' else '' end ,
				--			isnull(tResult.fringe_code, ''), case when len(isnull(tResult.fringe_code, '')) > 0 then ')' else '' end, '"') ,
			 @Field_Delimiter, CONCAT('"', isnull(tResult.employee_name, ''), '"'),
			 @Field_Delimiter, '1',
			 @Field_Delimiter, isnull(CONVERT(varchar(10), tResult.transaction_amount), '') ,
			 @Field_Delimiter, tk1_val, -- CASE WHEN tresult.record_type = 'EARNINGS' THEN ISNULL(tResult.tk1_val, '628') ELSE ISNULL(tResult.tk1_val_fringe, '628') end,
			 @Field_Delimiter, CONCAT('"', 'Tax Exempt (0%)', '"'),
			 @Field_Delimiter, '',
			 @Field_Delimiter, '',
			 @Field_Delimiter, '',
			 @Field_Delimiter, '',
			 @Field_Delimiter, ''
			 --	'\n\r'
             --	'\r'
             )
      FROM   #tresultfinal tResult, #billing_office o
   --   WHERE  ((isnull(tresult.vacation, 0))
			--+ (isnull(tresult.holiday, 0))
			--+ (isnull(tresult.overtime_amount, 0))
			--  + (isnull(tresult.earnings_amount, 0)
   --            + isnull(tResult.rate, 0)
			--   + isnull(tResult.nontaxable_amount, 0)
			--   + isnull(tResult.taxable_amount, 0)
   --            + isnull(tResult.earnings_units, 0)) <> 0)
      ORDER  BY
        tResult.invoice_number;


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

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #texport

      IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
        DROP TABLE #stt_earnings

      IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
        DROP TABLE #stt_fringes

      IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
        DROP TABLE #stt_billings

      IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
        DROP TABLE #stt_batch_billings

      IF OBJECT_ID('tempdb..#billing_office') IS NOT NULL
        DROP TABLE #billing_office

END

GO
