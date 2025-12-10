SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO

CREATE  PROCEDURE [CapsPay].[rp_cost_code_export_ep_csv_2] 
@P_Invoice_Number_From VARCHAR(50),
@P_Invoice_Number_To   VARCHAR(50),
@P_Rpt_Format       VARCHAR(50),
@P_User_Id       BIGINT,
@P_Eor_Id          BIGINT
AS 
  BEGIN
SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

/*
	DECLARE
		@P_Invoice_Number_From VARCHAR(50)= '1001284071',   --'1001277316', 
        @P_Invoice_Number_To   VARCHAR(50)= '1001284071',  --'1001277316',
        @P_Rpt_Format       VARCHAR(50)='CSV',
        @P_User_Id       BIGINT=707,
        @P_Eor_Id          BIGINT=1

	EXEC [CapsPay].[rp_cost_code_export_ep1] @P_Invoice_Number_From = 1001284071, --1001274492 ,
	@P_Invoice_Number_To = 1001284071, --1001274492,
	@P_Rpt_Format = 'CSV',
	@P_User_Id = '47069',
	@P_Eor_Id = 1;

	EXEC [CapsPay].[rp_cost_code_export_ep1] @P_Invoice_Number_From = '1001277218',
	@P_Invoice_Number_To  = '1001277218',
	@P_Rpt_Format = 'TXT',
	@P_User_Id = 707,
	@P_Eor_Id = 1; 

	EXEC [CapsPay].[rp_cost_code_export_ep] @P_Invoice_Number_From = '1001277218',
	@P_Invoice_Number_To  = '1001277218',
	@P_Rpt_Format = 'CSV',
	@P_User_Id = 707,
	@P_Eor_Id= 1; 

*/


      DECLARE @SWGV_field_delimiter VARCHAR(8000)
      DECLARE @SWGV_lcCompanyCode VARCHAR(8000)
      DECLARE @SWGV_username VARCHAR(8000)

	  IF @P_Rpt_Format = 'CSV'
        SET @SWGV_field_delimiter = ',';
	  ELSE
		SET @SWGV_field_delimiter = ''
      SET @SWGV_lcCompanyCode = '01'

      IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tResultFinal

	  IF OBJECT_ID('tempdb..#tResultFinal2') IS NOT NULL
        DROP TABLE #tResultFinal2

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking

      CREATE TABLE #tResult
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
           tk1                       VARCHAR(20),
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
           employee_address1         VARCHAR(100),
           employee_address2         VARCHAR(100),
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
           week_ending_date          DATE,
           lcMemoField               VARCHAR(50),
           lcEpisode                 VARCHAR(50)
        )

      CREATE TABLE #tExport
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
            FROM   #tExport
            ORDER  BY record_order,
                      rec_id

            RETURN
        END

      SET @SWGV_username = (SELECT CONCAT(Isnull(first_Name, '')
                                        , ' ' , Isnull(last_name, ''))
                                 FROM   capspay.sys_security_user
                                 WHERE  Is_Deleted = 0
                                        AND Security_User_Id = @P_User_Id) 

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
           idPay_type                BIGINT,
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

      CREATE INDEX idx_tWorking_idpay_sheet ON #tWorking (idpay_sheet)

      CREATE INDEX idx_tWorking_idpaycardgross ON #tWorking (idpay_card_gross)

      CREATE INDEX idx_tWorking_recordtype ON #tWorking (record_type, idpay_card_gross)

      CREATE INDEX idx_tWorking_idinvoicegroup ON #tWorking (idinvoice_group)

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
	  
	  --testing
	 --select '#tWorking', * from #tWorking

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
                   tk1,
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
                   lcMemoField,
                   lcEpisode)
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
             ( CASE
                 WHEN record_type = 'earnings' THEN( CASE
                                                       WHEN RIGHT(tk4_val, 2) IN( 'IL', 'NQ' ) THEN LEFT(tk4_val, LEN(tk4_val) - 2)
                                                       ELSE tk4_val
                                                     END )
                 ELSE( CASE
                         WHEN RIGHT(tk1_val_fringe, 2) IN( 'IL', 'NQ' ) THEN LEFT(tk1_val_fringe, LEN(tk1_val_fringe) - 2)
                         ELSE tk1_val_fringe
                       END )
               END ) AS tk1,
             fringe_code,
             social_security,
             formatted_social_security,
             masked_social_security,
             employee_name,
             ( CASE
                 WHEN is_standard_earnings_flag = 1 THEN Isnull(earnings_units, 0)
                 ELSE 0
               END ) AS earnings_units,
             ( CASE
                 WHEN is_standard_earnings_flag = 1 THEN rate
                 ELSE 0
               END ) AS rate,
             -- 	ifnull(earnings_units,0) as earnings_units,
             -- 	IFNULL(rate,0) AS rate, 	
             Isnull(transaction_amount, 0) AS transaction_amount,
             Isnull(overtime_amount, 0) AS overtime_amount,
             Isnull(earnings_amount, 0) AS earnings_amount,
             check_number,
             check_date,
             employee_address1,
             employee_address2,
             employee_city,
             employee_state,
             employee_zip,
             Isnull(fica, 0) AS fica,
             Isnull(medicare, 0) AS medicare,
             Isnull(fui, 0) AS fui,
             Isnull(sui, 0) AS sui,
             Isnull(wc, 0) AS wc,
             Isnull(handling_fee, 0) AS phw,
             Isnull(phw, 0) AS phw,
             week_ending_date,
             ( CASE
                 WHEN record_type = 'earnings'
                      AND RIGHT(tk1_val, 2) IN( 'IL', 'NQ' ) THEN RIGHT(tk1_val, 2)
                 WHEN record_type != 'earnings'
                      AND RIGHT(tk1_val_fringe, 2) IN( 'IL', 'NQ' ) THEN RIGHT(tk1_val_fringe, 2)
                 ELSE ''
               END ) AS lcMemoField,
             [CapsPay].Fn_get_ep_episode(pa_batch.Batch_Description) AS lcEpisode
      FROM   #tWorking
             INNER JOIN Capspay.pa_batch ON pa_batch.Batch_Id = #tWorking.idBatch and pa_batch.Is_Deleted = 0


	  IF @P_Rpt_Format = 'CSV'
	  BEGIN
		  SELECT record_type,
             invoice_number,
             invoice_date,
             --pono,
			 social_security,
			 employee_name,
			 tk1_val,
			 tk2_val,
			 tk3_val,
			 tk5_val,
             tk1,
             fringe_code,
			 work_date,
             --lcMemoField,
             --lcEpisode,
             SUM(transaction_amount) AS transaction_amount
		INTO   #tResultFinal
		FROM   #tResult
		GROUP  BY record_type,
                invoice_number,
                invoice_date,
				social_security,
				employee_name,
                --pono,
				tk1_val,
				tk2_val,
				tk3_val,
				tk5_val,
                tk1,
                fringe_code,
				work_date
                --lcMemoField,
                --lcEpisode

		--hardcode these values per client
		--update #tResultFinal set tk1 = '4901' WHERE fringe_code IS NOT NULL

        UPDATE #tResultFinal set tk5_val = 'NQ' WHERE fringe_code in ('FICA','MED','FUI','POS')
		update #tResultFinal set tk5_val = 'QE' WHERE fringe_code in ('CASTEVER',  'HFGEX')	
		update #tResultFinal set tk5_val = 'QW' WHERE fringe_code NOT  in ('FICA','MED','FUI','POS','CASTEVER',  'HFGEX') 	

		update #tResultFinal set tk1='4399' WHERE fringe_code in ('DVFEVERY', 'CFEVERY','PH-P')
		update #tResultFinal set tk1='6811',tk1_val=150340 WHERE fringe_code in ('POS')


		update #tResultFinal set tk1_val=150340 WHERE fringe_code in ('CASTEVER',  'HFGEX')	 
		

		
		/*		update #tResultFinal set tk5_val = 'NQ' WHERE fringe_code in ('FICA', 'FUI', 'MED')
		update #tResultFinal set tk5_val = 'QE' WHERE fringe_code in ('CASTEVER', 'DVF', 'POS', 'HFGEX')	
		update #tResultFinal set tk5_val = 'QW' WHERE fringe_code in ('SUI', 'WC', 'PW')  */
		--testing	  
		--select '#tResult', * from #tResult
		--select '#tResultFinal', * from #tResultFinal

		  --headers
		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT 1 AS record_order,
					CONCAT(
						'Line #', @SWGV_field_delimiter,
						'Company',@SWGV_field_delimiter,
						'PURCHASE ORDER', @SWGV_field_delimiter,
						'LO',@SWGV_field_delimiter,
						'GLPROD',@SWGV_field_delimiter,
						'Account',@SWGV_field_delimiter,
						'Set', @SWGV_field_delimiter,
						'A', @SWGV_field_delimiter,
						'TI', @SWGV_field_delimiter,
						'F5', @SWGV_field_delimiter,
						'Description', @SWGV_field_delimiter,
						'Amount'--, @SWGV_field_delimiter,
						--'Vendor Name'						--, @SWGV_field_delimiter,
						--@SWGV_field_delimiter,
						--@SWGV_field_delimiter,
						--@SWGV_field_delimiter,
						--@SWGV_field_delimiter,
						--''
					)
		  --FROM   #tResult tResultFinal
		  
		  --earnings
		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT 2 AS record_order,
				 CONCAT(
				 --'GLH',@SWGV_field_delimiter
				 --,'US',@SWGV_field_delimiter
				 '',@SWGV_field_delimiter,
				 @SWGV_lcCompanyCode,@SWGV_field_delimiter,
				 '',@SWGV_field_delimiter,
				 @SWGV_lcCompanyCode,@SWGV_field_delimiter,
				 tResultFinal.tk1_val,@SWGV_field_delimiter,
				 tResultFinal.tk2_val,@SWGV_field_delimiter,
				 '',@SWGV_field_delimiter,
				 '',@SWGV_field_delimiter,


				 tResultFinal.tk3_val,@SWGV_field_delimiter,
				 --UPPER(RIGHT(lcMemoField,2)),@SWGV_field_delimiter,
				 '',@SWGV_field_delimiter,
				 --ISNULL(#tResultFinal.invoice_number,''),@SWGV_field_delimiter,
				 --ISNULL(UPPER(tResultFinal.pono),''),@SWGV_field_delimiter,
				 --ISNULL(UPPER(tResultFinal.masked_social_security),''),@SWGV_field_delimiter,
				 --CASE WHEN tResultFinal.work_date IS NULL THEN '' ELSE FORMAT(tResultFinal.work_date, 'yyyyMMdd') END,@SWGV_field_delimiter,
				 --'PR',@SWGV_field_delimiter,
				 --'',@SWGV_field_delimiter,
				 CONCAT('"',CASE WHEN tResultFinal.work_date IS NULL THEN '' ELSE FORMAT(tResultFinal.work_date, 'MM/dd/yyyy') END, ':', employee_name, '"'),@SWGV_field_delimiter,
				 --'',@SWGV_field_delimiter, 
				 --'"' + ISNULL(tResultFinal.employee_name,'') + '"',@SWGV_field_delimiter,
				 --ROUND(ISNULL(CONVERT(VARCHAR, tResultFinal.transaction_amount),'0'),2),@SWGV_field_delimiter,
				 ROUND(Isnull(tResultFinal.transaction_amount,'0'),2),--@SWGV_field_delimiter,
				 --'1533',
				 '')
		  FROM   #tResult tResultFinal
		  WHERE  record_type = 'earnings'

		  --SELECT * FROM #tExport
		  --fringes
		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT 3 AS record_order,
				 CONCAT(
				 --'GLH',@SWGV_field_delimiter
				 --,'US',@SWGV_field_delimiter
				 '',@SWGV_field_delimiter,
				 @SWGV_lcCompanyCode,@SWGV_field_delimiter,
				 '',@SWGV_field_delimiter,
				 @SWGV_lcCompanyCode,@SWGV_field_delimiter,
				 tk1_val,@SWGV_field_delimiter,
				 ISNULL(tk1,tk2_val),@SWGV_field_delimiter,
				 '',@SWGV_field_delimiter,
				 '',@SWGV_field_delimiter,


				 tk5_val,@SWGV_field_delimiter,
				 --UPPER(RIGHT(lcMemoField,2)),@SWGV_field_delimiter,
				 '',@SWGV_field_delimiter,

				 --ISNULL(UPPER(tResultFinal.pono),''),@SWGV_field_delimiter,
				 --ISNULL(UPPER(tResultFinal.masked_social_security),''),@SWGV_field_delimiter,
				 --CASE WHEN tResultFinal.work_date IS NULL THEN '' ELSE FORMAT(tResultFinal.work_date, 'yyyyMMdd') END,@SWGV_field_delimiter,
				 --'PR',@SWGV_field_delimiter,
				 --'',@SWGV_field_delimiter,
				 CONCAT('"',CASE WHEN #tResultFinal.work_date IS NULL THEN '' ELSE FORMAT(#tResultFinal.work_date, 'MM/dd/yyyy') END, ':', employee_name, ':', fringe_code, '"'),@SWGV_field_delimiter,
				 --'',@SWGV_field_delimiter, 
				 --'"' + ISNULL(tResultFinal.employee_name,'') + '"',@SWGV_field_delimiter,
				 --ROUND(ISNULL(CONVERT(VARCHAR, tResultFinal.transaction_amount),'0'),2),@SWGV_field_delimiter,
				 ROUND(Isnull(#tResultFinal.transaction_amount,'0'),2),--@SWGV_field_delimiter,
				 --'1533',
				 '')
		  FROM   #tResultFinal 
		  WHERE  record_type != 'earnings'
		  ORDER BY employee_name, fringe_code

		  /* --#no clearing accounts records needed
		  --clearing accounts
		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT 4 AS record_order,
				CONCAT(
				--'GLH',@SWGV_field_delimiter,	
				--'US',@SWGV_field_delimiter,
				'',@SWGV_field_delimiter,
				 @SWGV_lcCompanyCode,@SWGV_field_delimiter,
				 tResultFinal.tk2_val,@SWGV_field_delimiter,
				 '000',@SWGV_field_delimiter,
				 '0601',@SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				--'PR',@SWGV_field_delimiter,	
				--'',@SWGV_field_delimiter,
				--( CASE WHEN MAX(tResultFinal.invoice_date) IS NULL THEN '' ELSE FORMAT(MAX(tResultFinal.invoice_date), 'MMddyy') END ),@SWGV_field_delimiter,
				--'',@SWGV_field_delimiter,
				CONCAT('INV-', ISNULL((RIGHT(MAX(tResultFinal.invoice_number), 4)), ''), ':LABOR CLEARING'),@SWGV_field_delimiter,
				ROUND(Isnull(SUM(tResultFinal.transaction_amount) * -1, '0'), 2), @SWGV_field_delimiter,
				'1533',
				''
				)
		  FROM   #tResult tResultFinal
		  WHERE  record_type = 'earnings'
		  GROUP BY
				 tResultFinal.tk2_val
				 --tResultFinal.tk3_val,
				 --tResultFinal.tk1
	  
	 	  
		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT 5 AS record_order,
		  		CONCAT(
				--'GLH' + @SWGV_field_delimiter
				-- + 'US'+ @SWGV_field_delimiter
				-- + CONCAT(@SWGV_lcCompanyCode,'999','L408') + @SWGV_field_delimiter
				'',@SWGV_field_delimiter,
				 @SWGV_lcCompanyCode,@SWGV_field_delimiter,
				 tResultFinal.tk2_val,@SWGV_field_delimiter,
				 '000',@SWGV_field_delimiter,
				 '0602',@SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 @SWGV_field_delimiter,
				 --+ 'PR' + @SWGV_field_delimiter 
				 --+ '' + @SWGV_field_delimiter 
				 --+ ( CASE
					--						   WHEN MAX(tResultFinal.invoice_date) IS NULL THEN SPACE(8)
					--						   ELSE FORMAT(MAX(tResultFinal.invoice_date), 'MMddyy')
					--						 END ) + @SWGV_field_delimiter 
				 --+ '' + @SWGV_field_delimiter 
				 CONCAT('INV-', ISNULL(RIGHT(MAX(tResultFinal.invoice_number),4),''), ':FRINGE CLEARING'), @SWGV_field_delimiter,
				 ROUND(Isnull(SUM(tResultFinal.transaction_amount)*-1,'0'),2), @SWGV_field_delimiter,
				 '1533',
				'' )
		  FROM   #tResult tResultFinal
		  WHERE  record_type != 'earnings'
		  GROUP BY
				 tResultFinal.tk2_val
				 --tResultFinal.tk3_val,
				 --tResultFinal.tk1
		*/
	  END
	  ELSE  --'DND'
	  BEGIN
		 SELECT record_type,
				invoice_number,
				invoice_date,
				pono,
				tk1,
				fringe_code,
				lcMemoField,
				lcEpisode,
				SUM(transaction_amount) AS transaction_amount
		 INTO   #tResultFinal2
		 FROM   #tResult
		 GROUP  BY record_type,
				   invoice_number,
				   invoice_date,
				   pono,
				   tk1,
				   fringe_code,
				   lcMemoField,
				   lcEpisode
		
		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT TOP(1) 1 AS record_order,
						CONCAT(
						[CapsPay].RPAD('H',3,' '), @SWGV_field_delimiter,
						[CapsPay].LPAD(ISNULL(RIGHT((tResultFinal.invoice_number),8),''),8,' '),@SWGV_field_delimiter,
						[CapsPay].RPAD('',241,' '),@SWGV_field_delimiter,''
						)
		  FROM   #tResult tResultFinal


		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT 2 AS record_order,
				 CONCAT(
				 [CapsPay].RPAD('GLH',3,' '),@SWGV_field_delimiter
				 ,[CapsPay].RPAD('US',2,' '),@SWGV_field_delimiter
				 ,[CapsPay].RPAD(UPPER(REPLACE(CONCAT(@SWGV_lcCompanyCode,tk1),'-','')),30,' '),@SWGV_field_delimiter
				 ,[CapsPay].RPAD(UPPER(RIGHT(lcMemoField,2)),20,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',12,' '),@SWGV_field_delimiter,
				 [CapsPay].LPAD(ISNULL((tResultFinal.invoice_number),''),10,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',10,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD(ISNULL(UPPER(tResultFinal.pono),''),20,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD(ISNULL(UPPER(tResultFinal.masked_social_security),''),20,' '),@SWGV_field_delimiter,
				 (CASE WHEN tResultFinal.work_date IS NULL THEN SPACE(8) ELSE FORMAT(tResultFinal.work_date, 'yyyyMMdd')END ),@SWGV_field_delimiter,
				 [CapsPay].RPAD('PR',2,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',2,' '),@SWGV_field_delimiter,
				 ( CASE WHEN tResultFinal.work_date IS NULL THEN SPACE(8) ELSE FORMAT(tResultFinal.work_date, 'MMddyy') END ),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',2,' '),@SWGV_field_delimiter, 
				 [CapsPay].RPAD(ISNULL(tResultFinal.employee_name,''),40,' '),@SWGV_field_delimiter,
				 --[CapsPay].RPAD(ROUND(ISNULL(CONVERT(VARCHAR, tResultFinal.transaction_amount),'0'),2),16,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD(ROUND(Isnull(tResultFinal.transaction_amount,'0'),2),16,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',49,' '),@SWGV_field_delimiter,'')
		  FROM   #tResult tResultFinal
		  WHERE  record_type = 'earnings'

	
		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT 3 AS record_order,
				 CONCAT(
				 [CapsPay].RPAD('GLH',3,' '),@SWGV_field_delimiter,
				  [CapsPay].RPAD('US',2,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD(UPPER(REPLACE(CONCAT(@SWGV_lcCompanyCode,(CASE WHEN LEN(tk1)<=4 THEN lcEpisode ELSE '' END),tk1),'-','')),30,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD(UPPER(RIGHT(lcMemoField,2)),20,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',12,' '),@SWGV_field_delimiter,
				 [CapsPay].LPAD(Isnull(#tResultFinal2.invoice_number,''),10,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',10,' '),@SWGV_field_delimiter,
				  [CapsPay].RPAD(ISNULL(UPPER(#tResultFinal2.pono),''),20,' '),@SWGV_field_delimiter,
				  [CapsPay].RPAD('XXX-XX-XXXX',20,' '),@SWGV_field_delimiter,
				 ( CASE WHEN #tResultFinal2.invoice_date IS NULL THEN SPACE(8) ELSE FORMAT(#tResultFinal2.invoice_date, 'yyyyMMdd')END ), 
				 @SWGV_field_delimiter,
				 [CapsPay].RPAD('PR',2,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',2,' '),@SWGV_field_delimiter,
				 ( CASE WHEN #tResultFinal2.invoice_date IS NULL THEN SPACE(8) ELSE FORMAT(#tResultFinal2.invoice_date, 'MMddyy') END ),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',2,' '),@SWGV_field_delimiter,
				  [CapsPay].RPAD(Isnull(#tResultFinal2.fringe_code,''),40,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD(ROUND(Isnull(#tResultFinal2.transaction_amount,'0'),2),16,' '),@SWGV_field_delimiter,
				 [CapsPay].RPAD('',49,' '),@SWGV_field_delimiter,
			 
				 '')

		  FROM   #tResultFinal2
		  WHERE  record_type != 'earnings'

		
		  INSERT #tExport
				 (record_order,
				  data_record)
		Select
			 4 AS record_order,
		CONCAT(
		[CapsPay].RPAD('GLH',3,' '),@SWGV_field_delimiter,	
		[CapsPay].RPAD('US',2,' '),@SWGV_field_delimiter,
		[CapsPay].RPAD(CONCAT(@SWGV_lcCompanyCode,'999','L401'),30,' '),@SWGV_field_delimiter,		
		[CapsPay].RPAD('',100,' '),@SWGV_field_delimiter,		
		[CapsPay].RPAD('PR',2,' '),@SWGV_field_delimiter,	
		[CapsPay].RPAD('',2,' '),@SWGV_field_delimiter,
		( CASE WHEN MAX(tResultFinal.invoice_date) IS NULL THEN SPACE(8)
											   ELSE FORMAT(MAX(tResultFinal.invoice_date), 'MMddyy')
											 END ),
		@SWGV_field_delimiter,
		[CapsPay].RPAD('',2,' '),@SWGV_field_delimiter,
	
		 [CapsPay].RPAD('INV-'+ Isnull((RIGHT(MAX(tResultFinal.invoice_number), 4)), '')+ ':LABOR CLEARING', 40,' ')  +
		 @SWGV_field_delimiter +  
		 [CapsPay].RPAD(ROUND(Isnull(SUM(tResultFinal.transaction_amount) * -1, '0'), 2), 16,' ')
		 + @SWGV_field_delimiter + 
		 [CapsPay].RPAD('',49,' ') +
		  @SWGV_field_delimiter + 
		  ''
		)
		 FROM   #tResult tResultFinal
		  WHERE  record_type = 'earnings'
	  
	 	  
		  INSERT #tExport
				 (record_order,
				  data_record)
		  SELECT 5 AS record_order,
		  CONCAT(
				[CapsPay].RPAD('GLH',3,' ')
            
				 + @SWGV_field_delimiter
				 + [CapsPay].RPAD('US',2,' ')
			
				 + @SWGV_field_delimiter
				 +[CapsPay].RPAD(CONCAT(@SWGV_lcCompanyCode,'999','L408'),30,' ')
				 + @SWGV_field_delimiter
				 + [CapsPay].RPAD('',100,' ')
			 
				 + @SWGV_field_delimiter
				 + [CapsPay].RPAD('PR',2,' ')
			 
				 + @SWGV_field_delimiter + [CapsPay].RPAD('',2,' ')
			 
				 + @SWGV_field_delimiter + ( CASE
											   WHEN MAX(tResultFinal.invoice_date) IS NULL THEN SPACE(8)
											   ELSE FORMAT(MAX(tResultFinal.invoice_date), 'MMddyy')
											 END ) + @SWGV_field_delimiter + 
											 [CapsPay].RPAD('',2,' ') + @SWGV_field_delimiter + 
											 [CapsPay].RPAD(CONCAT('INV-',ISNULL(RIGHT(MAX(tResultFinal.invoice_number),4),''),':FRINGE CLEARING'),40,' ')+
									 + @SWGV_field_delimiter + 

									 [CapsPay].RPAD(ROUND(Isnull(SUM(tResultFinal.transaction_amount)*-1,'0'),2),16,' ')+@SWGV_field_delimiter+	
									 [CapsPay].RPAD('',49,' ')+@SWGV_field_delimiter,
								
									'' )
		  FROM   #tResult tResultFinal
		  WHERE  record_type != 'earnings'

	  END

	  --SELECT * FROM #tResult
	  --WHERE  record_type != 'earnings'
	  --ORDER  BY  1

      SELECT data_record
      FROM   #tExport
      ORDER  BY record_order, rec_id;
	
  	 ---Clearing temp table usage

        IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult

      IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tResultFinal
		
	  IF OBJECT_ID('tempdb..#tResultFinal2') IS NOT NULL
        DROP TABLE #tResultFinal2

      IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking
	
  END 

GO