SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_NULLS ON;
GO


CREATE PROCEDURE [CapsPay].[rp_cost_code_export_ep]
    @P_Invoice_Number_From VARCHAR(50),
    @P_Invoice_Number_To VARCHAR(50),
    @P_Rpt_Format VARCHAR(50),
    @P_User_Id BIGINT,
    @P_Eor_Id BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    /*
	DECLARE
		@P_Invoice_Number_From VARCHAR(50)= '1001277218',   --'1001277316', 
        @P_Invoice_Number_To   VARCHAR(50)= '1001277218',  --'1001277316',
        @P_Rpt_Format       VARCHAR(50)='CSV',
        @P_User_Id       BIGINT=707,
        @P_Eor_Id          BIGINT=1

	EXEC [CapsPay].[rp_cost_code_export_ep] @P_Invoice_Number_From = '1001267591, --1001274492' ,
	@P_Invoice_Number_To = '1001267591, --1001274492' ,
	@P_Rpt_Format = 'CSV',
	@P_User_Id = '47069',
	@P_Eor_Id = 1;

	EXEC [CapsPay].[rp_cost_code_export_ep] @P_Invoice_Number_From = '1001277218',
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


    DECLARE @SWGV_field_delimiter VARCHAR(8000);
    DECLARE @SWGV_lcCompanyCode VARCHAR(8000);
    DECLARE @SWGV_username VARCHAR(8000);

    IF @P_Rpt_Format = 'CSV'
        SET @SWGV_field_delimiter = ',';
    ELSE
        SET @SWGV_field_delimiter = '';
    SET @SWGV_lcCompanyCode = '01';

    IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult;

    IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tResultFinal;

    IF OBJECT_ID('tempdb..#tResultFinal2') IS NOT NULL
        DROP TABLE #tResultFinal2;

    IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport;

    IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking;

    CREATE TABLE #tResult
    (
        record_type VARCHAR(50),
        invoice_number VARCHAR(255),
        invoice_date DATE,
        work_date DATE,
        pono VARCHAR(20),
        cattype VARCHAR(10),
        tk1_val VARCHAR(20),
        tk2_val VARCHAR(20),
        tk3_val VARCHAR(20),
        tk4_val VARCHAR(20),
        tk5_val VARCHAR(20),
        tk6_val VARCHAR(20),
        tk7_val VARCHAR(20),
        tk8_val VARCHAR(20),
        tk9_val VARCHAR(20),
        tk10_val VARCHAR(20),
        tk1_val_fringe VARCHAR(20),
        tk1 VARCHAR(20),
        fringe_code VARCHAR(100),
        social_security VARCHAR(15),
        formatted_social_security VARCHAR(15),
        masked_social_security VARCHAR(15),
        employee_name VARCHAR(100),
        earnings_units DECIMAL(18, 2)
            DEFAULT 0,
        rate DECIMAL(20, 6),
        transaction_amount DECIMAL(18, 2),
        overtime_amount DECIMAL(18, 2)
            DEFAULT 0,
        earnings_amount DECIMAL(18, 2)
            DEFAULT 0,
        check_number INT,
        check_date DATE,
        employee_address1 VARCHAR(100),
        employee_address2 VARCHAR(100),
        employee_city VARCHAR(30),
        employee_state VARCHAR(2),
        employee_zip VARCHAR(10),
        fica DECIMAL(18, 2)
            DEFAULT 0,
        medicare DECIMAL(18, 2)
            DEFAULT 0,
        fui DECIMAL(18, 2)
            DEFAULT 0,
        sui DECIMAL(18, 2)
            DEFAULT 0,
        wc DECIMAL(18, 2)
            DEFAULT 0,
        handling_fee DECIMAL(18, 2)
            DEFAULT 0,
        phw DECIMAL(18, 2)
            DEFAULT 0,
        week_ending_date DATE,
        lcMemoField VARCHAR(50),
        lcEpisode VARCHAR(50)
    );

    CREATE TABLE #tExport
    (
        rec_id BIGINT IDENTITY NOT NULL,
        record_order INT,
        data_record VARCHAR(1000),
        PRIMARY KEY (rec_id)
    );

    DROP TABLE IF EXISTS #tExportXLS;
    CREATE TABLE #tExportXLS
    (
        rec_id BIGINT IDENTITY NOT NULL,
        [line] VARCHAR(1),
        [record_order] INT,
        [company] VARCHAR(8000),
        [lo] VARCHAR(20),
        [episode] VARCHAR(20),
        [account] VARCHAR(20),
        [Set] VARCHAR(1),
        [F1] VARCHAR(1),
        [F2] VARCHAR(20),
        [F3] VARCHAR(1),
        [F4] VARCHAR(1),
        [Description] NVARCHAR(4000),
        [Amount] DECIMAL(18, 2),
        [VendorName] VARCHAR(4)
            PRIMARY KEY (rec_id)
    );

    -- We need this here because when running report, crystal does a database verify
    -- with all NULL parameters and it takes a long time if this code isn't here
    IF @P_Eor_Id IS NULL
    BEGIN
        SELECT data_record
        FROM #tExport
        ORDER BY record_order,
                 rec_id;

        RETURN;
    END;

    SET @SWGV_username =
    (
        SELECT CONCAT(ISNULL(First_Name, ''), ' ', ISNULL(Last_Name, ''))
        FROM CapsPay.Sys_Security_User
        WHERE Is_Deleted = 0
              AND Security_User_Id = @P_User_Id
    );

    CREATE TABLE #tWorking
    (
        recid BIGINT IDENTITY NOT NULL,
        ideor BIGINT,
        record_type VARCHAR(50),
        idpay_card_gross BIGINT,
        idpay_card_gross_related BIGINT,
        idpay_card BIGINT,
        idInvoice BIGINT,
        idtimecard_billing BIGINT,
        idtimecard_header BIGINT,
        idtimecard_day BIGINT,
        idpay_sheet BIGINT,
        idtc_fringe BIGINT,
        idinvoice_group BIGINT,
        idBatch BIGINT,
        idbatch_billing BIGINT,
        idEor_employee BIGINT,
        invoice_number VARCHAR(255),
        idClient BIGINT,
        client_name VARCHAR(100),
        client_cost_code_label VARCHAR(50),
        project_name VARCHAR(45),
        idProject VARCHAR(255),
        invoice_date DATE,
        work_date DATE,
        original_work_date DATE,
        idcost_code BIGINT,
        idCost_group BIGINT,
        idcat_type BIGINT,
        idfee_type BIGINT,
        cost_code VARCHAR(100),
        tk1_val VARCHAR(20),
        tk2_val VARCHAR(20),
        tk3_val VARCHAR(20),
        tk4_val VARCHAR(20),
        tk5_val VARCHAR(20),
        tk6_val VARCHAR(20),
        tk7_val VARCHAR(20),
        tk8_val VARCHAR(20),
        tk9_val VARCHAR(20),
        tk10_val VARCHAR(20),
        tk1_val_fringe VARCHAR(20),
        idscheduleoccupation VARCHAR(15),
        occupation VARCHAR(50),
        idunionlocal BIGINT,
        union_name VARCHAR(50),
        is_corp SMALLINT,
        employee_first_name VARCHAR(45),
        employee_last_name VARCHAR(45),
        employee_middle_initial VARCHAR(2),
        employee_name VARCHAR(100),
        social_security VARCHAR(15),
        formatted_social_security VARCHAR(15),
        masked_social_security VARCHAR(15),
        idPay_type BIGINT,
        pay_type VARCHAR(20),
        is_regular_pay SMALLINT,
        is_ot_pay SMALLINT,
        rate DECIMAL(20, 6),
        regular_unit DECIMAL(18, 2)
            DEFAULT 0,
        regular_amount DECIMAL(18, 2)
            DEFAULT 0,
        overtime_unit DECIMAL(18, 2)
            DEFAULT 0,
        overtime_amount DECIMAL(18, 2)
            DEFAULT 0,
        other_unit DECIMAL(18, 2)
            DEFAULT 0,
        other_amount DECIMAL(18, 2)
            DEFAULT 0,
        reimbursable_unit DECIMAL(18, 2)
            DEFAULT 0,
        reimbursable_amount DECIMAL(18, 2)
            DEFAULT 0,
        earnings_units DECIMAL(18, 2)
            DEFAULT 0,
        earnings_amount DECIMAL(18, 2)
            DEFAULT 0,
        billing_amount DECIMAL(18, 2)
            DEFAULT 0,
        fringe_amount DECIMAL(18, 2)
            DEFAULT 0,
        transaction_amount DECIMAL(18, 2)
            DEFAULT 0,
        fica DECIMAL(18, 2)
            DEFAULT 0,
        medicare DECIMAL(18, 2)
            DEFAULT 0,
        fui DECIMAL(18, 2)
            DEFAULT 0,
        sui DECIMAL(18, 2)
            DEFAULT 0,
        wc DECIMAL(18, 2)
            DEFAULT 0,
        other_tax DECIMAL(18, 2)
            DEFAULT 0,
        phw DECIMAL(18, 2)
            DEFAULT 0,
        vacation DECIMAL(18, 2)
            DEFAULT 0,
        vacation_paid DECIMAL(18, 2)
            DEFAULT 0,
        holiday DECIMAL(18, 2)
            DEFAULT 0,
        holiday_paid DECIMAL(18, 2)
            DEFAULT 0,
        other2 DECIMAL(18, 2)
            DEFAULT 0,
        handling_fee DECIMAL(18, 2)
            DEFAULT 0,
        cattype VARCHAR(10),
        catdesc VARCHAR(40),
        po_number VARCHAR(20),
        custprdno VARCHAR(20),
        prddesc VARCHAR(40),
        costdesc VARCHAR(40),
        empyco VARCHAR(40),
        fedid VARCHAR(11),
        process_center_name VARCHAR(50),
        pc_addr_line_1 VARCHAR(50),
        pc_addr_line_2 VARCHAR(50),
        pc_addr_city VARCHAR(50),
        pc_addr_state VARCHAR(50),
        pc_addr_zip VARCHAR(50),
        pc_country VARCHAR(50),
        pc_phone VARCHAR(50),
        amount_paid DECIMAL(18, 2),
        check_number INT,
        check_date DATE,
        check_week_ending_date DATE,
        employee_address1 VARCHAR(100),
        employee_address2 VARCHAR(100),
        employee_city VARCHAR(30),
        employee_state VARCHAR(2),
        employee_zip VARCHAR(10),
        week_ending_date DATE,
        tax_rebate DECIMAL(18, 2),
        fringe_code VARCHAR(100),
        is_standard_earnings_flag SMALLINT,
        idoverhead_type BIGINT,
        overhead_type VARCHAR(10),
        overhead_type_description VARCHAR(40),
        PRIMARY KEY (recid)
    );

    CREATE INDEX idx_tWorking_idpay_sheet ON #tWorking (idpay_sheet);

    CREATE INDEX idx_tWorking_idpaycardgross ON #tWorking (idpay_card_gross);

    CREATE INDEX idx_tWorking_recordtype
    ON #tWorking (
                     record_type,
                     idpay_card_gross
                 );

    CREATE INDEX idx_tWorking_idinvoicegroup ON #tWorking (idinvoice_group);

    EXECUTE [CapsPay].rp_stt_cost_code_export NULL,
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

    --testing
    --select '#tWorking', * from #tWorking

    INSERT INTO #tResult
    (
        record_type,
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
        lcEpisode
    )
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
           (CASE
                WHEN record_type = 'earnings' THEN
           (CASE
                WHEN RIGHT(tk4_val, 2) IN ( 'IL', 'NQ' ) THEN
                    LEFT(tk4_val, LEN(tk4_val) - 2)
                ELSE
                    tk4_val
            END
           )
                ELSE
           (CASE
                WHEN RIGHT(tk1_val_fringe, 2) IN ( 'IL', 'NQ' ) THEN
                    LEFT(tk1_val_fringe, LEN(tk1_val_fringe) - 2)
                ELSE
                    tk1_val_fringe
            END
           )
            END
           ) AS tk1,
           fringe_code,
           social_security,
           formatted_social_security,
           masked_social_security,
           employee_name,
           (CASE
                WHEN is_standard_earnings_flag = 1 THEN
                    ISNULL(earnings_units, 0)
                ELSE
                    0
            END
           ) AS earnings_units,
           (CASE
                WHEN is_standard_earnings_flag = 1 THEN
                    rate
                ELSE
                    0
            END
           ) AS rate,
           -- 	ifnull(earnings_units,0) as earnings_units,
           -- 	IFNULL(rate,0) AS rate, 	
           ISNULL(transaction_amount, 0) AS transaction_amount,
           ISNULL(overtime_amount, 0) AS overtime_amount,
           ISNULL(earnings_amount, 0) AS earnings_amount,
           check_number,
           check_date,
           employee_address1,
           employee_address2,
           employee_city,
           employee_state,
           employee_zip,
           ISNULL(fica, 0) AS fica,
           ISNULL(medicare, 0) AS medicare,
           ISNULL(fui, 0) AS fui,
           ISNULL(sui, 0) AS sui,
           ISNULL(wc, 0) AS wc,
           ISNULL(handling_fee, 0) AS phw,
           ISNULL(phw, 0) AS phw,
           week_ending_date,
           (CASE
                WHEN record_type = 'earnings'
                     AND RIGHT(tk1_val, 2) IN ( 'IL', 'NQ' ) THEN
                    RIGHT(tk1_val, 2)
                WHEN record_type != 'earnings'
                     AND RIGHT(tk1_val_fringe, 2) IN ( 'IL', 'NQ' ) THEN
                    RIGHT(tk1_val_fringe, 2)
                ELSE
                    ''
            END
           ) AS lcMemoField,
           [CapsPay].fn_get_ep_episode(Pa_Batch.Batch_Description) AS lcEpisode
    FROM #tWorking
        INNER JOIN CapsPay.Pa_Batch
            ON Pa_Batch.Batch_Id = #tWorking.idBatch
               AND Pa_Batch.Is_Deleted = 0;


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
        INTO #tResultFinal
        FROM #tResult
        GROUP BY record_type,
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
                 work_date;
        --lcMemoField,
        --lcEpisode

        --hardcode these values per client
        UPDATE #tResultFinal
        SET tk5_val = 'NQ'
        WHERE fringe_code IN ( 'FICA', 'FUI', 'MED' );
        UPDATE #tResultFinal
        SET tk3_val = '999',
            tk1 = '6457',
            tk5_val = 'NQ'
        WHERE fringe_code IN ( 'POS' );
        UPDATE #tResultFinal
        SET tk5_val = 'QE'
        WHERE fringe_code IN ( 'CASTEVER', 'DVF' );

        --testing
        --select '#tResult', * from #tResult
        --select '#tResultFinal', * from #tResultFinal

        --headers
        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 1 AS record_order,
               CONCAT(
                         'Line #',
                         @SWGV_field_delimiter,
                         'Company',
                         @SWGV_field_delimiter,
                         'LO',
                         @SWGV_field_delimiter,
                         'Episode',
                         @SWGV_field_delimiter,
                         'Account',
                         @SWGV_field_delimiter,
                         'Set',
                         @SWGV_field_delimiter,
                         'F1',
                         @SWGV_field_delimiter,
                         'F2',
                         @SWGV_field_delimiter,
                         'F3',
                         @SWGV_field_delimiter,
                         'F4',
                         @SWGV_field_delimiter,
                         'Description',
                         @SWGV_field_delimiter,
                         'Amount',
                         @SWGV_field_delimiter,
                         'Vendor Name' --, @SWGV_field_delimiter,
                     --@SWGV_field_delimiter,
                     --@SWGV_field_delimiter,
                     --@SWGV_field_delimiter,
                     --@SWGV_field_delimiter,
                     --''
                     );
        --FROM   #tResult tResultFinal

        --earnings
        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 2 AS record_order,
               CONCAT(
                         --'GLH',@SWGV_field_delimiter
                         --,'US',@SWGV_field_delimiter
                         '',
                         @SWGV_field_delimiter,
                         @SWGV_lcCompanyCode,
                         @SWGV_field_delimiter,
                         tResultFinal.tk2_val,
                         @SWGV_field_delimiter,
                         tResultFinal.tk3_val,
                         @SWGV_field_delimiter,
                         tResultFinal.tk1,
                         @SWGV_field_delimiter,
                         --UPPER(RIGHT(lcMemoField,2)),@SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         tResultFinal.tk5_val,
                         @SWGV_field_delimiter,
                         --ISNULL(#tResultFinal.invoice_number,''),@SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         --ISNULL(UPPER(tResultFinal.pono),''),@SWGV_field_delimiter,
                         --ISNULL(UPPER(tResultFinal.masked_social_security),''),@SWGV_field_delimiter,
                         --CASE WHEN tResultFinal.work_date IS NULL THEN '' ELSE FORMAT(tResultFinal.work_date, 'yyyyMMdd') END,@SWGV_field_delimiter,
                         --'PR',@SWGV_field_delimiter,
                         --'',@SWGV_field_delimiter,
                         CONCAT(   '"',
                                   CASE
                                       WHEN tResultFinal.work_date IS NULL THEN
                                           ''
                                       ELSE
                                           FORMAT(tResultFinal.work_date, 'MM/dd/yyyy')
                                   END,
                                   ':',
                                   employee_name,
                                   '"'
                               ),
                         @SWGV_field_delimiter,
                         --'',@SWGV_field_delimiter, 
                         --'"' + ISNULL(tResultFinal.employee_name,'') + '"',@SWGV_field_delimiter,
                         --ROUND(ISNULL(CONVERT(VARCHAR, tResultFinal.transaction_amount),'0'),2),@SWGV_field_delimiter,
                         ROUND(ISNULL(tResultFinal.transaction_amount, '0'), 2),
                         @SWGV_field_delimiter,
                         '1533',
                         ''
                     )
        FROM #tResult tResultFinal
        WHERE record_type = 'earnings';

        --fringes
        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 3 AS record_order,
               CONCAT(
                         --'GLH',@SWGV_field_delimiter
                         --,'US',@SWGV_field_delimiter
                         '',
                         @SWGV_field_delimiter,
                         @SWGV_lcCompanyCode,
                         @SWGV_field_delimiter,
                         tk2_val,
                         @SWGV_field_delimiter,
                         tk3_val,
                         @SWGV_field_delimiter,
                         tk1,
                         @SWGV_field_delimiter,
                         --UPPER(RIGHT(lcMemoField,2)),@SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         tk5_val,
                         @SWGV_field_delimiter,
                         --ISNULL(#tResultFinal.invoice_number,''),@SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         --ISNULL(UPPER(tResultFinal.pono),''),@SWGV_field_delimiter,
                         --ISNULL(UPPER(tResultFinal.masked_social_security),''),@SWGV_field_delimiter,
                         --CASE WHEN tResultFinal.work_date IS NULL THEN '' ELSE FORMAT(tResultFinal.work_date, 'yyyyMMdd') END,@SWGV_field_delimiter,
                         --'PR',@SWGV_field_delimiter,
                         --'',@SWGV_field_delimiter,
                         CONCAT(   '"',
                                   CASE
                                       WHEN #tResultFinal.work_date IS NULL THEN
                                           ''
                                       ELSE
                                           FORMAT(#tResultFinal.work_date, 'MM/dd/yyyy')
                                   END,
                                   ':',
                                   employee_name,
                                   ':',
                                   fringe_code,
                                   '"'
                               ),
                         @SWGV_field_delimiter,
                         --'',@SWGV_field_delimiter, 
                         --'"' + ISNULL(tResultFinal.employee_name,'') + '"',@SWGV_field_delimiter,
                         --ROUND(ISNULL(CONVERT(VARCHAR, tResultFinal.transaction_amount),'0'),2),@SWGV_field_delimiter,
                         ROUND(ISNULL(#tResultFinal.transaction_amount, '0'), 2),
                         @SWGV_field_delimiter,
                         '1533',
                         ''
                     )
        FROM #tResultFinal
        WHERE record_type != 'earnings'
        ORDER BY employee_name,
                 fringe_code;

        --clearing accounts
        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 4 AS record_order,
               CONCAT(
                         --'GLH',@SWGV_field_delimiter,	
                         --'US',@SWGV_field_delimiter,
                         '',
                         @SWGV_field_delimiter,
                         @SWGV_lcCompanyCode,
                         @SWGV_field_delimiter,
                         tResultFinal.tk2_val,
                         @SWGV_field_delimiter,
                         '000',
                         @SWGV_field_delimiter,
                         '0601',
                         @SWGV_field_delimiter,
                         @SWGV_field_delimiter,
                         @SWGV_field_delimiter,
                         @SWGV_field_delimiter,
                         @SWGV_field_delimiter,
                         @SWGV_field_delimiter,
                         --'PR',@SWGV_field_delimiter,	
                         --'',@SWGV_field_delimiter,
                         --( CASE WHEN MAX(tResultFinal.invoice_date) IS NULL THEN '' ELSE FORMAT(MAX(tResultFinal.invoice_date), 'MMddyy') END ),@SWGV_field_delimiter,
                         --'',@SWGV_field_delimiter,
                         CONCAT('INV-', ISNULL((RIGHT(MAX(tResultFinal.invoice_number), 4)), ''), ':LABOR CLEARING'),
                         @SWGV_field_delimiter,
                         ROUND(ISNULL(SUM(tResultFinal.transaction_amount) * -1, '0'), 2),
                         @SWGV_field_delimiter,
                         '1533',
                         ''
                     )
        FROM #tResult tResultFinal
        WHERE record_type = 'earnings'
        GROUP BY tResultFinal.tk2_val;
        --tResultFinal.tk3_val,
        --tResultFinal.tk1


        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 5 AS record_order,
               CONCAT(
                         --'GLH' + @SWGV_field_delimiter
                         -- + 'US'+ @SWGV_field_delimiter
                         -- + CONCAT(@SWGV_lcCompanyCode,'999','L408') + @SWGV_field_delimiter
                         '',
                         @SWGV_field_delimiter,
                         @SWGV_lcCompanyCode,
                         @SWGV_field_delimiter,
                         tResultFinal.tk2_val,
                         @SWGV_field_delimiter,
                         '000',
                         @SWGV_field_delimiter,
                         '0602',
                         @SWGV_field_delimiter,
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
                         CONCAT('INV-', ISNULL(RIGHT(MAX(tResultFinal.invoice_number), 4), ''), ':FRINGE CLEARING'),
                         @SWGV_field_delimiter,
                         ROUND(ISNULL(SUM(tResultFinal.transaction_amount) * -1, '0'), 2),
                         @SWGV_field_delimiter,
                         '1533',
                         ''
                     )
        FROM #tResult tResultFinal
        WHERE record_type != 'earnings'
        GROUP BY tResultFinal.tk2_val;
    --tResultFinal.tk3_val,
    --tResultFinal.tk1
    END;
    ELSE --'DND'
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
        INTO #tResultFinal2
        FROM #tResult
        GROUP BY record_type,
                 invoice_number,
                 invoice_date,
                 pono,
                 tk1,
                 fringe_code,
                 lcMemoField,
                 lcEpisode;

        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT TOP (1)
               1 AS record_order,
               CONCAT(
                         [CapsPay].rpad('H', 3, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].lpad(ISNULL(RIGHT((tResultFinal.invoice_number), 8), ''), 8, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 241, ' '),
                         @SWGV_field_delimiter,
                         ''
                     )
        FROM #tResult tResultFinal;


        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 2 AS record_order,
               CONCAT(
                         [CapsPay].rpad('GLH', 3, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('US', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(UPPER(REPLACE(CONCAT(@SWGV_lcCompanyCode, tk1), '-', '')), 30, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(UPPER(RIGHT(lcMemoField, 2)), 20, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 12, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].lpad(ISNULL((tResultFinal.invoice_number), ''), 10, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 10, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(ISNULL(UPPER(tResultFinal.pono), ''), 20, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(ISNULL(UPPER(tResultFinal.masked_social_security), ''), 20, ' '),
                         @SWGV_field_delimiter,
                         (CASE
                              WHEN tResultFinal.work_date IS NULL THEN
                                  SPACE(8)
                              ELSE
                                  FORMAT(tResultFinal.work_date, 'yyyyMMdd')
                          END
                         ),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('PR', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 2, ' '),
                         @SWGV_field_delimiter,
                         (CASE
                              WHEN tResultFinal.work_date IS NULL THEN
                                  SPACE(8)
                              ELSE
                                  FORMAT(tResultFinal.work_date, 'MMddyy')
                          END
                         ),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(ISNULL(tResultFinal.employee_name, ''), 40, ' '),
                         @SWGV_field_delimiter,
                         --[CapsPay].RPAD(ROUND(ISNULL(CONVERT(VARCHAR, tResultFinal.transaction_amount),'0'),2),16,' '),@SWGV_field_delimiter,
                         [CapsPay].rpad(ROUND(ISNULL(tResultFinal.transaction_amount, '0'), 2), 16, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 49, ' '),
                         @SWGV_field_delimiter,
                         ''
                     )
        FROM #tResult tResultFinal
        WHERE record_type = 'earnings';


        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 3 AS record_order,
               CONCAT(
                         [CapsPay].rpad('GLH', 3, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('US', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(UPPER(REPLACE(CONCAT(@SWGV_lcCompanyCode,
                                                             (CASE
                                                                  WHEN LEN(tk1) <= 4 THEN
                                                                      lcEpisode
                                                                  ELSE
                                                                      ''
                                                              END
                                                             ),
                                                             tk1
                                                            ),
                                                      '-',
                                                      ''
                                                     )
                                             ),
                                        30,
                                        ' '
                                       ),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(UPPER(RIGHT(lcMemoField, 2)), 20, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 12, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].lpad(ISNULL(#tResultFinal2.invoice_number, ''), 10, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 10, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(ISNULL(UPPER(#tResultFinal2.pono), ''), 20, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('XXX-XX-XXXX', 20, ' '),
                         @SWGV_field_delimiter,
                         (CASE
                              WHEN #tResultFinal2.invoice_date IS NULL THEN
                                  SPACE(8)
                              ELSE
                                  FORMAT(#tResultFinal2.invoice_date, 'yyyyMMdd')
                          END
                         ),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('PR', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 2, ' '),
                         @SWGV_field_delimiter,
                         (CASE
                              WHEN #tResultFinal2.invoice_date IS NULL THEN
                                  SPACE(8)
                              ELSE
                                  FORMAT(#tResultFinal2.invoice_date, 'MMddyy')
                          END
                         ),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(ISNULL(#tResultFinal2.fringe_code, ''), 40, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(ROUND(ISNULL(#tResultFinal2.transaction_amount, '0'), 2), 16, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 49, ' '),
                         @SWGV_field_delimiter,
                         ''
                     )
        FROM #tResultFinal2
        WHERE record_type != 'earnings';


        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 4 AS record_order,
               CONCAT(
                         [CapsPay].rpad('GLH', 3, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('US', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(CONCAT(@SWGV_lcCompanyCode, '999', 'L401'), 30, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 100, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('PR', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 2, ' '),
                         @SWGV_field_delimiter,
                         (CASE
                              WHEN MAX(tResultFinal.invoice_date) IS NULL THEN
                                  SPACE(8)
                              ELSE
                                  FORMAT(MAX(tResultFinal.invoice_date), 'MMddyy')
                          END
                         ),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad('', 2, ' '),
                         @SWGV_field_delimiter,
                         [CapsPay].rpad(
                                           'INV-' + ISNULL((RIGHT(MAX(tResultFinal.invoice_number), 4)), '')
                                           + ':LABOR CLEARING',
                                           40,
                                           ' '
                                       ) + @SWGV_field_delimiter
                         + [CapsPay].rpad(ROUND(ISNULL(SUM(tResultFinal.transaction_amount) * -1, '0'), 2), 16, ' ')
                         + @SWGV_field_delimiter + [CapsPay].rpad('', 49, ' ') + @SWGV_field_delimiter + ''
                     )
        FROM #tResult tResultFinal
        WHERE record_type = 'earnings';


        INSERT #tExport
        (
            record_order,
            data_record
        )
        SELECT 5 AS record_order,
               CONCAT(
                         [CapsPay].rpad('GLH', 3, ' ') + @SWGV_field_delimiter + [CapsPay].rpad('US', 2, ' ')
                         + @SWGV_field_delimiter + [CapsPay].rpad(CONCAT(@SWGV_lcCompanyCode, '999', 'L408'), 30, ' ')
                         + @SWGV_field_delimiter + [CapsPay].rpad('', 100, ' ') + @SWGV_field_delimiter
                         + [CapsPay].rpad('PR', 2, ' ') + @SWGV_field_delimiter + [CapsPay].rpad('', 2, ' ')
                         + @SWGV_field_delimiter + (CASE
                                                        WHEN MAX(tResultFinal.invoice_date) IS NULL THEN
                                                            SPACE(8)
                                                        ELSE
                                                            FORMAT(MAX(tResultFinal.invoice_date), 'MMddyy')
                                                    END
                                                   ) + @SWGV_field_delimiter + [CapsPay].rpad('', 2, ' ')
                         + @SWGV_field_delimiter
                         + [CapsPay].rpad(
                                             CONCAT(
                                                       'INV-',
                                                       ISNULL(RIGHT(MAX(tResultFinal.invoice_number), 4), ''),
                                                       ':FRINGE CLEARING'
                                                   ),
                                             40,
                                             ' '
                                         ) + +@SWGV_field_delimiter
                         + [CapsPay].rpad(ROUND(ISNULL(SUM(tResultFinal.transaction_amount) * -1, '0'), 2), 16, ' ')
                         + @SWGV_field_delimiter + [CapsPay].rpad('', 49, ' ') + @SWGV_field_delimiter,
                         ''
                     )
        FROM #tResult tResultFinal
        WHERE record_type != 'earnings';

    END;

    IF @P_Rpt_Format = 'XLS'
    BEGIN
        DROP TABLE IF EXISTS #tResultFinalXLS;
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
        INTO #tResultFinalXLS
        FROM #tResult
        GROUP BY record_type,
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
                 work_date;
        --lcMemoField,
        --lcEpisode

        --hardcode these values per client
        UPDATE #tResultFinalXLS
        SET tk5_val = 'NQ'
        WHERE fringe_code IN ( 'FICA', 'FUI', 'MED' );
        UPDATE #tResultFinalXLS
        SET tk3_val = '999',
            tk1 = '6457',
            tk5_val = 'NQ'
        WHERE fringe_code IN ( 'POS' );
        UPDATE #tResultFinalXLS
        SET tk5_val = 'QE'
        WHERE fringe_code IN ( 'CASTEVER', 'DVF' );

        --earnings
        INSERT INTO #tExportXLS
        (
            line,
            record_order,
            company,
            lo,
            episode,
            account,
            [Set],
            F1,
            F2,
            F3,
            F4,
            Description,
            Amount,
            VendorName
        )
        SELECT '' AS line,
               2 AS record_order,
               @SWGV_lcCompanyCode AS company,
               tResultFinal.tk2_val AS lo,
               tResultFinal.tk3_val AS episode,
               tResultFinal.tk1 AS account,
               '' AS [Set],
               '' AS F1,
               tResultFinal.tk5_val AS F2,
               '' AS F3,
               '' AS F4,
               CONCAT(   '"',
                         CASE
                             WHEN tResultFinal.work_date IS NULL THEN
                                 ''
                             ELSE
                                 FORMAT(tResultFinal.work_date, 'MM/dd/yyyy')
                         END,
                         ':',
                         employee_name,
                         '"'
                     ) AS Description,
               ROUND(ISNULL(tResultFinal.transaction_amount, '0'), 2) AS Amount,
               '1533' AS VendorName
        FROM #tResult tResultFinal
        WHERE record_type = 'earnings';

        --fringes
        INSERT INTO #tExportXLS
        (
            line,
            record_order,
            company,
            lo,
            episode,
            account,
            [Set],
            F1,
            F2,
            F3,
            F4,
            Description,
            Amount,
            VendorName
        )
        SELECT '' AS line,
               3 AS record_order,
               @SWGV_lcCompanyCode AS company,
               tk2_val AS lo,
               tk3_val AS episode,
               tk1 AS account,
               '' AS [Set],
               '' AS F1,
               tk5_val AS F2,
               '' AS F3,
               '' AS F4,
               CONCAT(   '"',
                         CASE
                             WHEN #tResultFinalXLS.work_date IS NULL THEN
                                 ''
                             ELSE
                                 FORMAT(#tResultFinalXLS.work_date, 'MM/dd/yyyy')
                         END,
                         ':',
                         employee_name,
                         ':',
                         fringe_code,
                         '"'
                     ) AS Description,
               ROUND(ISNULL(#tResultFinalXLS.transaction_amount, 0), 2) AS Amount,
               '1533' AS VendorName
        FROM #tResultFinalXLS
        WHERE record_type != 'earnings'
        ORDER BY employee_name,
                 fringe_code;

        --clearing accounts
        INSERT INTO #tExportXLS
        (
            line,
            record_order,
            company,
            lo,
            episode,
            account,
            [Set],
            F1,
            F2,
            F3,
            F4,
            Description,
            Amount,
            VendorName
        )
        SELECT '' AS line,
               4 AS record_order,
               @SWGV_lcCompanyCode AS company,
               tResultFinal.tk2_val AS lo,
               '000' AS episode,
               '0601' AS account,
               '' AS [Set],
               '' AS F1,
               '' AS F2,
               '' AS F3,
               '' AS F4,
               CONCAT('INV-', ISNULL(RIGHT(MAX(tResultFinal.invoice_number), 4), ''), ':LABOR CLEARING') AS Description,
               ROUND(ISNULL(SUM(tResultFinal.transaction_amount) * -1, 0), 2) AS Amount,
               '1533' AS VendorName
        FROM #tResult tResultFinal
        WHERE record_type = 'earnings'
        GROUP BY tResultFinal.tk2_val;

        INSERT INTO #tExportXLS
        (
            line,
            record_order,
            company,
            lo,
            episode,
            account,
            [Set],
            F1,
            F2,
            F3,
            F4,
            Description,
            Amount,
            VendorName
        )
        SELECT '' AS line,
               5 AS record_order,
               @SWGV_lcCompanyCode AS company,
               tResultFinal.tk2_val AS lo,
               '000' AS episode,
               '0602' AS account,
               '' AS [Set],
               '' AS F1,
               '' AS F2,
               '' AS F3,
               '' AS F4,
               CONCAT('INV-', ISNULL(RIGHT(MAX(tResultFinal.invoice_number), 4), ''), ':FRINGE CLEARING') AS Description,
               ROUND(ISNULL(SUM(tResultFinal.transaction_amount) * -1, 0), 2) AS Amount,
               '1533' AS VendorName
        FROM #tResult tResultFinal
        WHERE record_type != 'earnings'
        GROUP BY tResultFinal.tk2_val;


    END;
    IF @P_Rpt_Format = 'XLS'
    BEGIN
        SELECT DISTINCT
               line,
               record_order AS recordOrder,
               company,
               lo,
               episode,
               account,
               [Set],
               F1,
               F2,
               F3,
               F4,
               Description,
               Amount,
               VendorName
        FROM #tExportXLS
        ORDER BY record_order;
    END;
    ELSE
    BEGIN
        SELECT data_record
        FROM #tExport
        ORDER BY record_order,
                 rec_id;
    END;


    ---Clearing temp table usage

    IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult;

    IF OBJECT_ID('tempdb..#tResultFinal') IS NOT NULL
        DROP TABLE #tResultFinal;

    IF OBJECT_ID('tempdb..#tResultFinal2') IS NOT NULL
        DROP TABLE #tResultFinal2;

    IF OBJECT_ID('tempdb..#tExport') IS NOT NULL
        DROP TABLE #tExport;

    IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tWorking;
---Cleaning end
END;

GO