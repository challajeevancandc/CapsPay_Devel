SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE  PROCEDURE [CapsPay].[rp_cost_code_fringe_1_new]
    @pOffice VARCHAR(50),
    @pClient_from VARCHAR(50),
    @pClient_to VARCHAR(50),
    @pProject_from VARCHAR(50),
    @pProject_to VARCHAR(50),
    @pInvoiceGroup_from VARCHAR(50),
    @pInvoiceGroup_to VARCHAR(50),
    @pInvoice_from VARCHAR(50),
    @pInvoice_to VARCHAR(50),
    @pBatch_from VARCHAR(50),
    @pBatch_to VARCHAR(50),
    @pWorkState VARCHAR(50),
    @pResState VARCHAR(50),
    @pInvoiceDate_from VARCHAR(50),
    @pInvoiceDate_to VARCHAR(50),
    @pWorkDate_from VARCHAR(50),
    @pWorkDate_to VARCHAR(50),
    @pAggregateBy VARCHAR(50),
    @pPrintParams VARCHAR(1),
    @peor VARCHAR(50),
    @pUserId VARCHAR(50),
    @pReportType VARCHAR(1)
AS

    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

        DECLARE @SWGV_paramStr VARCHAR(8000);
        DECLARE @SWGV_username VARCHAR(8000);
        DECLARE @SWGV_logopath VARCHAR(8000);
        DECLARE @SWGV_eor_name VARCHAR(8000);
        IF ISNULL(@peor, '') = ''
            SET @peor = '57';

        IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
            DROP TABLE   #tWorking;
        IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
            DROP TABLE   #tWorkingClone;
        IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
            DROP TABLE   #tWorkingEarnings;
        IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
            DROP TABLE   #tWorkingEarningsClone;
        IF OBJECT_ID('tempdb..#tFringeValueLookup') IS NOT NULL
            DROP TABLE   #tFringeValueLookup;
        IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
            DROP TABLE #stt_earnings;   
        IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
            DROP TABLE #stt_billings;     
        IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
            DROP TABLE #stt_fringes;	
        IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
            DROP TABLE   #stt_batch_billings;

        SET @SWGV_paramStr = ''; 
        IF @pOffice IS NOT NULL
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Office: ', (SELECT ofc.Process_Center_Name FROM CapsPay.Ax_Office ofc WHERE ofc.Office_Id = @pOffice),
                                        ';    '); 
        IF @pClient_from IS NOT NULL
            BEGIN
                SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Client: ',(SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.am_customer_num)
                                                                                    FROM   Capspay.Cl_Client icl
                                                                                    JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                    ORDER  BY
                                                                                     CONCAT(';', icl.am_customer_num)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Client_name), ';   '); 
            END; 
        IF @pProject_from IS NOT NULL
            BEGIN
                SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Project: ',
                                            (SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.Proj_Name)
                                                                                    FROM   Capspay.Cl_Project icl
                                                                                    JOIN   #tmp_project_id tc ON tc.project_id = icl.Project_Id
                                                                                    ORDER  BY CONCAT(';', icl.Proj_Name)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Project_name), ';    ');
                IF @pProject_to IS NOT NULL
                    AND @pProject_to != @pProject_from
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr,  (SELECT STUFF((SELECT DISTINCT
                                                                                           CONCAT(';', icl.Proj_Name)
                                                                                    FROM   Capspay.Cl_Project icl
                                                                                    JOIN   #tmp_project_id tc ON tc.project_id = icl.Project_Id
                                                                                    ORDER  BY CONCAT(';', icl.Proj_Name)
                                                                                    FOR XML PATH ('')), 1, 1, '') AS Project_name), ';    ');  
            END; 
        IF @pInvoiceGroup_from IS NOT NULL
            BEGIN
                SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Invoice Group: ',
                                            @pInvoiceGroup_from); 
                IF @pInvoiceGroup_to IS NOT NULL
                    AND @pInvoiceGroup_to != @pInvoiceGroup_from
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ',
                                                @pInvoiceGroup_to, ';    ');  
                ELSE
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ');
            END; 
        IF @pInvoice_from IS NOT NULL
            BEGIN
                SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Invoice Number: ',
                                            @pInvoice_from); 
                IF @pInvoice_to IS NOT NULL
                    AND @pInvoice_to != @pInvoice_from
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ',
                                                @pInvoice_to, ';    '); 
                ELSE
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ');  
            END; 
        IF @pBatch_from IS NOT NULL
            BEGIN
                SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Batch: ',
                                            @pBatch_from); 
                IF @pBatch_to IS NOT NULL
                    AND @pBatch_to != @pBatch_from
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ',
                                                @pBatch_to, ';    ');
                ELSE
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    ');
            END; 
        IF @pWorkState IS NOT NULL
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Work State: ',
                                        @pWorkState, ';    ');  
        IF @pResState IS NOT NULL
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Resident State: ',
                                        @pResState, ';    ');  
        IF @pInvoiceDate_from IS NOT NULL
            BEGIN
                SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Invoice Date: ',
                                            FORMAT(CONVERT(DATE, @pInvoiceDate_from),
                                                   'MM/dd/yyyy'));  
                IF @pInvoiceDate_to IS NOT NULL
                    AND @pInvoiceDate_to != @pInvoiceDate_from
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ',
                                                FORMAT(CONVERT(DATE, @pInvoiceDate_to),
                                                       'MM/dd/yyyy'), ';    ');  
                ELSE
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    '); 
            END; 
        IF @pWorkDate_from IS NOT NULL
            BEGIN
                SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Work Date: ',
                                            FORMAT(CONVERT(DATE, @pWorkDate_from),
                                                   'MM/dd/yyyy')); 
                IF @pWorkDate_to IS NOT NULL
                    AND @pWorkDate_to != @pWorkDate_from
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ' to ',
                                                FORMAT(CONVERT(DATE, @pWorkDate_to),
                                                       'MM/dd/yyyy'), ';    '); 
                ELSE
                    SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, ';    '); 
            END; 
        IF @pAggregateBy IS NOT NULL
            SET @SWGV_paramStr = CONCAT(@SWGV_paramStr, 'Aggregate By: ',
                                        @pAggregateBy, ';    ');  
        SET @SWGV_username = ( SELECT   CONCAT(COALESCE(First_Name, ''), ' ',
                                               COALESCE(Last_Name, ''))
                               FROM     CapsPay.Sys_Security_User
                               WHERE    is_deleted = 0
                                        AND Security_User_Id = @pUserId
                             ); 
					
        SET @SWGV_logopath = ( SELECT   COALESCE(LTRIM(RTRIM(logo_path)), '')
                               FROM     CapsPay.Aa_Eor
                               WHERE    is_deleted = 0
                                        AND Eor_Id = @peor
                             ); 		
        SET @SWGV_eor_name = ( SELECT   COALESCE(Corp_Name, '')
                               FROM     CapsPay.Aa_Eor
                               WHERE    is_deleted = 0
                                        AND Eor_Id = @peor
                             ); 	
   
        CREATE TABLE #tWorking
            (
              record_type VARCHAR(50),
              aggregateby VARCHAR(100),
              idpay_card_gross BIGINT,
              idpay_card BIGINT,
              is_negative_adjustment SMALLINT,
              idInvoice BIGINT,
              idtimecard_billing BIGINT,
              idtimecard_header BIGINT,
              idtimecard_day BIGINT,
              idpay_sheet BIGINT,
              idtc_fringe BIGINT,
              idinvoice_group BIGINT,
              idBatch VARCHAR(255),
              idbatch_group VARCHAR(255),
              invoice_number VARCHAR(255),
              idClient BIGINT,
              client_name VARCHAR(100),
              TK1_name VARCHAR(15),
              TK2_name VARCHAR(15),
              TK3_name VARCHAR(15),
              TK4_name VARCHAR(15),
              TK5_name VARCHAR(15),
              TK6_name VARCHAR(15),
              TK7_name VARCHAR(15),
              TK8_name VARCHAR(15),
              TK9_name VARCHAR(15),
              TK10_name VARCHAR(15),
              project_name VARCHAR(50),
              idProject VARCHAR(255),
              invoice_date DATE,
              work_date DATE,
              work_state VARCHAR(20),
              min_aggregateby_work_date DATE,
              max_aggregateby_work_date DATE,
              work_date_first DATE,
              work_date_last DATE,
              cost_code VARCHAR(100),
              tk1_val VARCHAR(15),
              tk2_val VARCHAR(15),
              tk3_val VARCHAR(15),
              tk4_val VARCHAR(15),
              tk5_val VARCHAR(15),
              tk6_val VARCHAR(15),
              tk7_val VARCHAR(15),
              tk8_val VARCHAR(15),
              tk9_val VARCHAR(15),
              tk10_val VARCHAR(15),
              tk1_val_fringe VARCHAR(20),
              idscheduleoccupation VARCHAR(15),
              occupation VARCHAR(128),
              idunionlocal BIGINT,
              union_name VARCHAR(50),
              is_corp SMALLINT,
              idEor_employee BIGINT,
              employee_name VARCHAR(100),
              social_security VARCHAR(15),
              regular_unit DECIMAL(18, 2) DEFAULT 0,
              regular_amount DECIMAL(18, 2) DEFAULT 0,
              overtime_unit DECIMAL(18, 2) DEFAULT 0,
              overtime_amount DECIMAL(18, 2) DEFAULT 0,
              other_unit DECIMAL(18, 2) DEFAULT 0,
              other_amount DECIMAL(18, 2) DEFAULT 0,
              reimbursable_unit DECIMAL(18, 2) DEFAULT 0,
              reimbursable_amount DECIMAL(18, 2) DEFAULT 0,
              fica DECIMAL(18, 2) DEFAULT 0,
              medicare DECIMAL(18, 2) DEFAULT 0,
              fui DECIMAL(18, 2) DEFAULT 0,
              sui DECIMAL(18, 2) DEFAULT 0,
              wc DECIMAL(18, 2) DEFAULT 0,
              other_tax DECIMAL(18, 2) DEFAULT 0,
              phw DECIMAL(18, 2) DEFAULT 0,
              vacation DECIMAL(18, 2) DEFAULT 0,
              vacation_paid DECIMAL(18, 2) DEFAULT 0,
              holiday DECIMAL(18, 2) DEFAULT 0,
              holiday_paid DECIMAL(18, 2) DEFAULT 0,
              other2 DECIMAL(18, 2) DEFAULT 0,
              handling_fee DECIMAL(18, 2) DEFAULT 0,
              ccattype VARCHAR(50),
              ccatdesc VARCHAR(50),
              cpono VARCHAR(20),
              ccustprdno VARCHAR(20),
              cprddesc VARCHAR(50),
              ccostdesc VARCHAR(50),
              cempyco VARCHAR(75),
              cfedid VARCHAR(20),
              process_center_name VARCHAR(50),
              pc_addr_line_1 VARCHAR(50),
              pc_addr_line_2 VARCHAR(50),
              pc_addr_city VARCHAR(50),
              pc_addr_state VARCHAR(50),
              pc_addr_zip VARCHAR(50),
              pc_country VARCHAR(50),
              pc_phone VARCHAR(50)
            );


        CREATE TABLE #tFringeValueLookup
            (
              idtimecard_header BIGINT,
              tk1_val_fringe VARCHAR(20)
            );

        CREATE TABLE #stt_earnings
            (
              idpay_card_gross BIGINT,
              idpay_card BIGINT,
              is_negative_adjustment SMALLINT,
              idbatch BIGINT,
              idinvoice BIGINT,
              Batch_Type VARCHAR(15),
              invoice_num VARCHAR(10),
              invoice_date DATE,
              idinvoice_group BIGINT,
              idtimecard_header BIGINT,
              idtimecard_day BIGINT,
              idpay_sheet BIGINT,
              pay_sheet_pay_date DATE,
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
              pay_multiplier INT,
              calc_rate DECIMAL(20, 6),
              hourly_scale_rate DECIMAL(20, 6),
              pay_units DECIMAL(9, 2),
              pay_amount DECIMAL(9, 2),
              regular_hours DECIMAL(16, 2),
              regular_earnings DECIMAL(16, 2),
              overtime_hours DECIMAL(16, 2),
              overtime_earnings DECIMAL(16, 2),
              vacation_hours DECIMAL(16, 2),
              vacation_earnings DECIMAL(16, 2),
              holiday_hours DECIMAL(16, 2),
              holiday_earnings DECIMAL(16, 2),
              pension_hours DECIMAL(9, 2),
              invoice_group_pay_date DATE,
              work_start_date DATE,
              work_end_date DATE,
              work_state VARCHAR(20),
              idscheduleoccupation BIGINT,
              occ_code VARCHAR(20),
              occ_description VARCHAR(128),
              idpay_type BIGINT,
              pay_type VARCHAR(20),
              pay_type_description VARCHAR(40),
              pay_type_scale DECIMAL(16, 4),
              pay_type_is_taxable SMALLINT,
              pay_type_is_fringeable SMALLINT,
              pay_type_is_regular_pay SMALLINT,
              pay_type_is_overtime_pay SMALLINT,
              pay_type_is_vacation SMALLINT,
              pay_type_is_holiday SMALLINT,
              pay_type_is_expense SMALLINT,
              pay_type_is_session SMALLINT,
              idunionlocal BIGINT,
              union_id VARCHAR(20),
              union_description VARCHAR(255),
              idcontract BIGINT,
              contract_name VARCHAR(128),
              contract_description VARCHAR(255),
              contract_type VARCHAR(20),
              idproject_employee BIGINT,
              ideor_employee BIGINT,
              eor_employee_last_name VARCHAR(45),
              eor_employee_first_name VARCHAR(45),
              eor_employee_middle_initial VARCHAR(2),
              eor_employee_ssn VARCHAR(10),
              eor_loan_out_corp_name VARCHAR(45),
              eor_loan_out_corp_fed_id VARCHAR(11),
              am_employee_num VARCHAR(15),
              pay_card_is_corp SMALLINT,
              ideor BIGINT,
              eor_corp_code VARCHAR(8),
              eor_corp_name VARCHAR(45),
              idoffice BIGINT,
              idoffice_invoice BIGINT,
              office_process_center_name VARCHAR(45),
              office_addr_line_1 VARCHAR(45),
              office_addr_line_2 VARCHAR(45),
              office_addr_city VARCHAR(45),
              office_addr_state VARCHAR(15),
              office_addr_zip VARCHAR(10),
              office_addr_country VARCHAR(25),
              office_phone VARCHAR(20),
              idclient BIGINT,
              client_name VARCHAR(100),
              idcost_group BIGINT,
              idproject BIGINT,
              proj_name VARCHAR(45),
              job_number VARCHAR(20),
              idclient_prod_job_num BIGINT,
              client_prod_job_num VARCHAR(15),
              client_prod_job_description VARCHAR(60),
              idsignatory BIGINT,
              signatory_number VARCHAR(10),
              signatory_name VARCHAR(50),
              is_fringeable SMALLINT,
              is_checks_printed SMALLINT,
              is_sent_to_accounting SMALLINT,
              invoice_group_finalized_date DATE
            );

        CREATE TABLE #stt_billings
            (
              idtimecard_billing BIGINT,
              idtimecard_header BIGINT,
              idpay_sheet BIGINT,
              pay_sheet_pay_date DATE,
              idinvoice_group BIGINT,
              idpay_card BIGINT,
              idbatch BIGINT,
              idinvoice BIGINT,
              invoice_num VARCHAR(10),
              invoice_date DATE,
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
              occ_code VARCHAR(20),
              occ_description VARCHAR(128),
              idfee_type BIGINT,
              fee_type VARCHAR(50),
              fee_description VARCHAR(40),
              idoverhead_type BIGINT,
              idtax_type BIGINT,
              tax_type VARCHAR(50),
              tax_type_overhead_type VARCHAR(10),
              tax_type_mastertax_code VARCHAR(30),
              tax_type_description VARCHAR(255),
              tax_type_state VARCHAR(2),
              tax_type_is_employer SMALLINT,
              tax_type_is_fed SMALLINT,
              tax_type_is_state SMALLINT,
              tax_type_is_local SMALLINT,
              idwc_code BIGINT,
              iddeduction_type BIGINT,
              deduction_type VARCHAR(20),
              deduction_type_description VARCHAR(50),
              work_date DATE,
              work_state VARCHAR(20),
              line_type CHAR(1),
              billing_description VARCHAR(50),
              amount DECIMAL(18, 2),
              fee_amount DECIMAL(18, 2),
              tax_amount DECIMAL(18, 2),
              wc_amount DECIMAL(18, 2),
              deduction_amount DECIMAL(18, 2),
              er_fica DECIMAL(18, 2),
              er_medicare DECIMAL(18, 2),
              ee_fica DECIMAL(18, 2),
              ee_medicare DECIMAL(18, 2),
              er_futa DECIMAL(18, 2),
              er_suta DECIMAL(18, 2),
              ee_futa DECIMAL(18, 2),
              ee_suta DECIMAL(18, 2),
              idunionlocal BIGINT,
              union_id VARCHAR(20),
              union_description VARCHAR(255),
              idcontract BIGINT,
              contract_name VARCHAR(128),
              contract_description VARCHAR(255),
              contract_type VARCHAR(20),
              idproject_employee BIGINT,
              ideor_employee BIGINT,
              pay_card_is_corp SMALLINT,
              eor_employee_last_name VARCHAR(45),
              eor_employee_first_name VARCHAR(45),
              eor_employee_middle_initial VARCHAR(2),
              eor_employee_ssn VARCHAR(10),
              eor_loan_out_corp_name VARCHAR(45),
              eor_loan_out_corp_fed_id VARCHAR(11),
              am_employee_num VARCHAR(15),
              ideor BIGINT,
              eor_corp_code VARCHAR(8),
              eor_corp_name VARCHAR(45),
              idoffice BIGINT,
              process_center_name VARCHAR(45),
              office_process_center_name VARCHAR(45),
              office_addr_line_1 VARCHAR(45),
              office_addr_line_2 VARCHAR(45),
              office_addr_city VARCHAR(45),
              office_addr_state VARCHAR(15),
              office_addr_zip VARCHAR(10),
              office_addr_country VARCHAR(25),
              office_phone VARCHAR(20),
              idclient BIGINT,
              client_name VARCHAR(100),
              idproject BIGINT,
              proj_name VARCHAR(45),
              job_number VARCHAR(20),
              idclient_prod_job_num BIGINT,
              is_checks_printed SMALLINT,
              is_sent_to_accounting SMALLINT
            );

        CREATE TABLE #stt_fringes
            (
              idtc_fringe BIGINT,
              idfr_fringe_line BIGINT,
              idfr_fringe_type BIGINT,
              idtimecard_header BIGINT,
              idtimecard_day BIGINT,
              idpay_sheet BIGINT,
              idinvoice_group BIGINT,
              idpay_card BIGINT,
              idbatch BIGINT,
              idinvoice BIGINT,
              batch_type VARCHAR(15),
              invoice_num VARCHAR(10),
              invoice_date DATE,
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
              idscheduleoccupation BIGINT,
              occ_code VARCHAR(20),
              occ_description VARCHAR(128),
              fringe_type VARCHAR(50),
              fringe_sub_type VARCHAR(50),
              fringe_type_is_vacation SMALLINT,
              fringe_type_is_holiday SMALLINT,
              fringe_type_is_pension SMALLINT,
              fringe_type_is_welfare SMALLINT,
              fringe_type_is_annuity SMALLINT,
              fringe_type_is_401k SMALLINT,
              fringe_type_description VARCHAR(200),
              fringe_quantity DECIMAL(13, 4),
              fringe_rate DECIMAL(13, 6),
              fringe_multiplier_code VARCHAR(20),
              fringe_amount DECIMAL(13, 2),
              idunionlocal BIGINT,
              union_id VARCHAR(20),
              union_description VARCHAR(255),
              idcontract BIGINT,
              contract_name VARCHAR(128),
              contract_description VARCHAR(255),
              contract_type VARCHAR(20),
              idproject_employee BIGINT,
              ideor_employee BIGINT,
              pay_card_is_corp SMALLINT,
              eor_employee_last_name VARCHAR(45),
              eor_employee_first_name VARCHAR(45),
              eor_employee_middle_initial VARCHAR(2),
              eor_employee_ssn VARCHAR(10),
              eor_loan_out_corp_name VARCHAR(45),
              eor_loan_out_corp_fed_id VARCHAR(11),
              am_employee_num VARCHAR(15),
              ideor BIGINT,
              eor_corp_code VARCHAR(8),
              eor_corp_name VARCHAR(45),
              idoffice BIGINT,
              process_center_name VARCHAR(45),
              office_process_center_name VARCHAR(45),
              office_addr_line_1 VARCHAR(45),
              office_addr_line_2 VARCHAR(45),
              office_addr_city VARCHAR(45),
              office_addr_state VARCHAR(15),
              office_addr_zip VARCHAR(10),
              office_addr_country VARCHAR(25),
              office_phone VARCHAR(20),
              idclient BIGINT,
              client_name VARCHAR(100),
              idproject BIGINT,
              proj_name VARCHAR(45),
              job_number VARCHAR(20),
              idclient_prod_job_num BIGINT,
              is_checks_printed SMALLINT,
              is_sent_to_accounting SMALLINT,
              fringe_line_pay_to_employee SMALLINT,
              idfr_fringe_rule BIGINT,
              pay_type_code VARCHAR(15),
              effective_date DATE,
              rate_group VARCHAR(25),
              idcost_group BIGINT,
              idcat_type2 BIGINT
            );
		
        CREATE TABLE #stt_batch_billings
            (
              idbatch_billing BIGINT,
              idinvoice_group BIGINT,
              idbatch BIGINT,
              idinvoice BIGINT,
              invoice_num VARCHAR(10),
              invoice_date DATE,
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
              idfee_type BIGINT,
              fee_type VARCHAR(50),
              fee_description VARCHAR(40),
              idoverhead_type BIGINT,
              work_date DATE,
              billing_description VARCHAR(50),
              amount DECIMAL(18, 2),
              ideor BIGINT,
              eor_corp_code VARCHAR(8),
              eor_corp_name VARCHAR(45),
              idoffice BIGINT,
              process_center_name VARCHAR(45),
              office_process_center_name VARCHAR(45),
              office_addr_line_1 VARCHAR(45),
              office_addr_line_2 VARCHAR(45),
              office_addr_city VARCHAR(45),
              office_addr_state VARCHAR(15),
              office_addr_zip VARCHAR(10),
              office_addr_country VARCHAR(25),
              office_phone VARCHAR(20),
              idclient BIGINT,
              client_name VARCHAR(100),
              idproject BIGINT,
              proj_name VARCHAR(45),
              job_number VARCHAR(20),
              idclient_prod_job_num BIGINT,
              is_checks_printed SMALLINT,
              is_sent_to_accounting SMALLINT
            );


--------------------rp_stt_earnings_v2 start-------------------------------------------------------------------

		DECLARE 
		 @P_Invoice_Id_From          INT=NULL,
		 @P_Invoice_Id_To            INT=NULL,
		 @P_Process_Center_Name_From VARCHAR(45)=null,
		 @P_Process_Center_Name_To   VARCHAR(45)=null,
		 @P_Union_Local_Id_From      VARCHAR(MAX)=null,
		 @P_Union_Local_Id_To        VARCHAR(MAX)=null,
		 @P_Union_Id_From            VARCHAR(MAX)=null,
		 @P_Union_Id_To              VARCHAR(MAX)=null,
		 @P_Contract_Id_From         VARCHAR(MAX)=null,
		 @P_Contract_Id_To           VARCHAR(MAX)=null,
		 @P_Contract_Name_From       VARCHAR(MAX)=null,
		 @P_Contract_Name_To         VARCHAR(MAX)=null,
		 @P_Check_Date_From          DATE=null,
		 @P_Check_Date_To            DATE=NULL,
		 @P_Is_Gtn_Process           BIT=0

          IF @P_Is_Gtn_Process IS NULL
            SET @P_Is_Gtn_Process = 0

          DECLARE @Sql NVARCHAR(MAX);

		  IF OBJECT_ID('tempdb..#tmp_Client_Id') IS NOT NULL
            DROP TABLE #tmp_client_id

          IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
            DROP TABLE #tmp_project_id

          CREATE TABLE #tmp_client_id
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id Select '
                   + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          CREATE TABLE #tmp_project_id
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id Select '
                   + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          IF OBJECT_ID('tempdb..#tmp_work_state_id') IS NULL
            BEGIN
                IF @pWorkState IS NOT NULL
                  SET @pWorkState = ''''
                                           + REPLACE(@pWorkState, ',', ''',''')
                                           + ''''

                CREATE TABLE #tmp_work_state_id
                  (
                     work_state_id VARCHAR(5)
                  )

                SET @Sql='INSERT INTO #tmp_work_state_id Select '
                         + REPLACE(@pWorkState, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NULL
            BEGIN
                CREATE TABLE #tmp_union_local_id
                  (
                     union_local_id INT
                  )

                SET @Sql='INSERT INTO #tmp_union_local_id Select '
                         + REPLACE(@P_Union_Id_From, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF OBJECT_ID('tempdb..#tmp_contract_id') IS NULL
            BEGIN
                CREATE TABLE #tmp_contract_id
                  (
                     contract_id INT
                  )

                SET @Sql='INSERT INTO #tmp_contract_id Select '
                         + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END

          IF @pInvoiceGroup_to IS NULL
            SET @pInvoiceGroup_to = @pInvoiceGroup_from;

          IF @pInvoice_to IS NULL
            SET @pInvoice_to = @pInvoice_from;

          IF @pBatch_to IS NULL
            SET @pBatch_to = @pBatch_from;

          ----------------
          --Gross Amounts
          ----------------
          IF @P_Is_Gtn_Process = 0
            INSERT INTO #stt_earnings
                        (idpay_card_gross,
                         idpay_card,
                         is_negative_adjustment,
                         idbatch,
                         idinvoice,
                         batch_type,
                         invoice_num,
                         invoice_date,
                         idinvoice_group,
                         idtimecard_header,
                         idtimecard_day,
                         idpay_sheet,
                         pay_sheet_pay_date,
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
                         pay_multiplier,
                         calc_rate,
                         hourly_scale_rate,
                         pay_units,
                         pay_amount,
                         regular_hours,
                         regular_earnings,
                         overtime_hours,
                         overtime_earnings,
                         vacation_hours,
                         vacation_earnings,
                         holiday_hours,
                         holiday_earnings,
                         pension_hours,
                         invoice_group_pay_date,
                         work_start_date,
                         work_end_date,
                         work_state,
                         idscheduleoccupation,
                         occ_code,
                         occ_description,
                         idpay_type,
                         pay_type,
                         pay_type_description,
                         pay_type_scale,
                         pay_type_is_taxable,
                         pay_type_is_fringeable,
                         pay_type_is_regular_pay,
                         pay_type_is_overtime_pay,
                         pay_type_is_vacation,
                         pay_type_is_holiday,
                         pay_type_is_expense,
                         pay_type_is_session,
                         idunionlocal,
                         union_id,
                         union_description,
                         idcontract,
                         contract_name,
                         contract_description,
                         contract_type,
                         idproject_employee,
                         ideor_employee,
                         eor_employee_last_name,
                         eor_employee_first_name,
                         eor_employee_middle_initial,
                         eor_employee_ssn,
                         eor_loan_out_corp_name,
                         eor_loan_out_corp_fed_id,
                         am_employee_num,
                         pay_card_is_corp,
                         ideor,
                         eor_corp_code,
                         eor_corp_name,
                         idoffice,
                         idoffice_invoice,
                         office_process_center_name,
                         office_addr_line_1,
                         office_addr_line_2,
                         office_addr_city,
                         office_addr_state,
                         office_addr_zip,
                         office_addr_country,
                         office_phone,
                         idclient,
                         client_name,
                         idcost_group,
                         idproject,
                         proj_name,
                         job_number,
                         idclient_prod_job_num,
                         client_prod_job_num,
                         client_prod_job_description,
                         idsignatory,
                         signatory_number,
                         signatory_name,
                         is_fringeable,
                         is_checks_printed,
                         is_sent_to_accounting,
                         invoice_group_finalized_date)
            SELECT     gross.timecard_gross_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       gross.timecard_day_id AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       gross.tk1_val,
                       gross.tk2_val,
                       gross.tk3_val,
                       gross.tk4_val,
                       gross.tk5_val,
                       gross.tk6_val,
                       gross.tk7_val,
                       gross.tk8_val,
                       gross.tk9_val,
                       gross.tk10_val,
                       gross.g_mult AS multiplier,
                       gross.g_calc_pay_rate AS calc_rate,
                       gross.hourly_scale_rate,
                       gross.g_hours AS pay_units,
                       gross.g_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       gross.work_start_date,
                       gross.work_end_date,
                       gross.work_state,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       gross.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       gross.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@pInvoiceDate_from IS NULL
                                                                 OR (inv_grp.pay_date >= @pInvoiceDate_from
                                                                     AND inv_grp.pay_date <= @pInvoiceDate_to))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Gross gross ON tcHed.timecard_header_id = gross.timecard_header_id
                                                          AND gross.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON gross.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON ISNULL(gross.contract_id, tcHed.contract_id) = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON ISNULL(gross.occupation_id, tcHed.occupation_id) = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
			COALESCE(gross.client_prod_job_num_id, batch.client_prod_job_num_id,Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @peor)
                       AND (@pInvoiceGroup_from IS NULL
                             OR (inv_grp.invoice_group_id >= @pInvoiceGroup_from
                                 AND inv_grp.invoice_group_id <= @pInvoiceGroup_to))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@pInvoice_from IS NULL
                             OR (Inv.invoice_num >= @pInvoice_from
                                 AND Inv.invoice_num <= @pInvoice_to))
                       AND (@pBatch_from IS NULL
                             OR (batch.batch_id >= @pBatch_from
                                 AND batch.batch_id <= @pBatch_to))
                       AND (@pInvoiceDate_from IS NULL
                             OR (inv_grp.pay_date >= @pInvoiceDate_from
                                 AND inv_grp.pay_date <= @pInvoiceDate_to))
                       AND (@pOffice IS NULL
                             OR (inv_grp.invoice_office_id >= @pOffice
                                 AND inv_grp.invoice_office_id <= @pOffice))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@pClient_from IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id)))
                       AND (@pProject_from IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@pWorkDate_from IS NULL
                             OR (gross.work_start_date >= @pWorkDate_from
                                 AND gross.work_start_date <= @pWorkDate_to))
                       AND (@pWorkState IS NULL
                             OR (gross.work_state IN (SELECT work_state_id
                                                      FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@pInvoiceGroup_from IS NOT NULL
                                  AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                                  OR (@pInvoice_from IS NOT NULL
                                      AND @pInvoice_from = @pInvoice_to)
                                  OR (@pBatch_from IS NOT NULL
                                      AND @pBatch_from = @pBatch_to)))
            UNION ALL
            SELECT     expense.timecard_expense_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       expense.tk1_val,
                       expense.tk2_val,
                       expense.tk3_val,
                       expense.tk4_val,
                       expense.tk5_val,
                       expense.tk6_val,
                       expense.tk7_val,
                       expense.tk8_val,
                       expense.tk9_val,
                       expense.tk10_val,
                       '100' AS multiplier,
                       expense.expense_rate AS calc_rate,
                       expense.expense_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       Expense.expense_amount AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       expense.expense_date AS Work_Start_Date,
                       expense.expense_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       expense.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@pInvoiceDate_from IS NULL
                                                                 OR (inv_grp.pay_date >= @pInvoiceDate_from
                                                                     AND inv_grp.pay_date <= @pInvoiceDate_to))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                     AND expense.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON 
            COALESCE(expense.client_prod_job_num_id, batch.client_prod_job_num_id,Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = ISNULL(expense.location_id, tcHed.location_id)
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @peor)
                       AND (@pInvoiceGroup_from IS NULL
                             OR (inv_grp.invoice_group_id >= @pInvoiceGroup_from
                                 AND inv_grp.invoice_group_id <= @pInvoiceGroup_to))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@pInvoice_from IS NULL
                             OR (Inv.invoice_num >= @pInvoice_from
                                 AND Inv.invoice_num <= @pInvoice_to))
                       AND (@pBatch_from IS NULL
                             OR (batch.batch_id >= @pBatch_from
                                 AND batch.batch_id <= @pBatch_to))
                       AND (@pInvoiceDate_from IS NULL
                             OR (inv_grp.pay_date >= @pInvoiceDate_from
                                 AND inv_grp.pay_date <= @pInvoiceDate_to))
                       AND (@pOffice IS NULL
                             OR (inv_grp.invoice_office_id >= @pOffice
                                 AND inv_grp.invoice_office_id <= @pOffice))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@pClient_from IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id)))
                       AND (@pProject_from IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (tched.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@pWorkDate_from IS NULL
                             OR (expense.expense_date >= @pWorkDate_from
                                 AND expense.expense_date <= @pWorkDate_to))
                       AND (@pWorkState IS NULL
                             OR (loc.loc_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@pInvoiceGroup_from IS NOT NULL
                                  AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                                  OR (@pInvoice_from IS NOT NULL
                                      AND @pInvoice_from = @pInvoice_to)
                                  OR (@pBatch_from IS NOT NULL
                                      AND @pBatch_from = @pBatch_to)))
            UNION ALL
            SELECT     other.timecard_other_pay_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       other.tk1_val,
                       other.tk2_val,
                       other.tk3_val,
                       other.tk4_val,
                       other.tk5_val,
                       other.tk6_val,
                       other.tk7_val,
                       other.tk8_val,
                       other.tk9_val,
                       other.tk10_val,
                       '100' AS multiplier,
                       other.other_pay_rate AS calc_rate,
                       other.other_pay_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       other.other_pay_total_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       other.other_pay_date AS Work_Start_Date,
                       other.other_pay_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       other.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@pInvoiceDate_from IS NULL
                                                                 OR (inv_grp.pay_date >= @pInvoiceDate_from
                                                                     AND inv_grp.pay_date <= @pInvoiceDate_to))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                     AND other.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
			COALESCE(tched.client_prod_job_num_id,batch.client_prod_job_num_id,Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = tcHed.location_id
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND (Eor.eor_id = @peor)
                       AND (@pInvoiceGroup_from IS NULL
                             OR (inv_grp.invoice_group_id >= @pInvoiceGroup_from
                                 AND inv_grp.invoice_group_id <= @pInvoiceGroup_to))
                       AND (@P_Invoice_Id_From IS NULL
                             OR (Inv.invoice_id >= @P_Invoice_Id_From
                                 AND Inv.invoice_id <= @P_Invoice_Id_To))
                       AND (@pInvoice_from IS NULL
                             OR (Inv.invoice_num >= @pInvoice_from
                                 AND Inv.invoice_num <= @pInvoice_to))
                       AND (@pBatch_from IS NULL
                             OR (batch.batch_id >= @pBatch_from
                                 AND batch.batch_id <= @pBatch_to))
                       AND (@pInvoiceDate_from IS NULL
                             OR (inv_grp.pay_date >= @pInvoiceDate_from
                                 AND inv_grp.pay_date <= @pInvoiceDate_to))
                       AND (@pOffice IS NULL
                             OR (inv_grp.invoice_office_id >= @pOffice
                                 AND inv_grp.invoice_office_id <= @pOffice))
                       AND (@P_Process_Center_Name_From IS NULL
                             OR (office.process_center_name >= @P_Process_Center_Name_From
                                 AND office.process_center_name <= @P_Process_Center_Name_To))
                       AND (@pClient_from IS NULL
                             OR (cli.client_id IN (SELECT *
                                                   FROM   #tmp_client_id)))
                       AND (@pProject_from IS NULL
                             OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id)))
                       AND (@P_Union_Local_Id_From IS NULL
                             OR (tched.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Union_Id_From IS NULL
                             OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id)))
                       AND (@P_Contract_Id_From IS NULL
                             OR (tcHed.contract_id IN (SELECT contract_id
                                                       FROM   #tmp_contract_id)))
                       AND (@P_Contract_Name_From IS NULL
                             OR (Cont.contract_name >= @P_Contract_Name_From
                                 AND Cont.contract_name <= @P_Contract_Name_To))
                       AND (@P_Check_Date_From IS NULL
                             OR (sheet.pay_date >= @P_Check_Date_From
                                 AND sheet.pay_date <= @P_Check_Date_To))
                       AND (@pWorkDate_from IS NULL
                             OR (other.Other_Pay_Date >= @pWorkDate_from
                                 AND other.Other_Pay_Date <= @pWorkDate_to))
                       AND (@pWorkState IS NULL
                             OR (loc.loc_state IN (SELECT work_state_id
                                                   FROM   #tmp_work_state_id)))
                       AND (inv_grp.is_sent_to_accounting = 1
                             OR ((@pInvoiceGroup_from IS NOT NULL
                                  AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                                  OR (@pInvoice_from IS NOT NULL
                                      AND @pInvoice_from = @pInvoice_to)
                                  OR (@pBatch_from IS NOT NULL
                                      AND @pBatch_from = @pBatch_to)))
          ELSE
            INSERT INTO #stt_earnings
                        (idpay_card_gross,
                         idpay_card,
                         is_negative_adjustment,
                         idbatch,
                         idinvoice,
                         batch_type,
                         invoice_num,
                         invoice_date,
                         idinvoice_group,
                         idtimecard_header,
                         idtimecard_day,
                         idpay_sheet,
                         pay_sheet_pay_date,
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
                         pay_multiplier,
                         calc_rate,
                         hourly_scale_rate,
                         pay_units,
                         pay_amount,
                         regular_hours,
                         regular_earnings,
                         overtime_hours,
                         overtime_earnings,
                         vacation_hours,
                         vacation_earnings,
                         holiday_hours,
                         holiday_earnings,
                         pension_hours,
                         invoice_group_pay_date,
                         work_start_date,
                         work_end_date,
                         work_state,
                         idscheduleoccupation,
                         occ_code,
                         occ_description,
                         idpay_type,
                         pay_type,
                         pay_type_description,
                         pay_type_scale,
                         pay_type_is_taxable,
                         pay_type_is_fringeable,
                         pay_type_is_regular_pay,
                         pay_type_is_overtime_pay,
                         pay_type_is_vacation,
                         pay_type_is_holiday,
                         pay_type_is_expense,
                         pay_type_is_session,
                         idunionlocal,
                         union_id,
                         union_description,
                         idcontract,
                         contract_name,
                         contract_description,
                         contract_type,
                         idproject_employee,
                         ideor_employee,
                         eor_employee_last_name,
                         eor_employee_first_name,
                         eor_employee_middle_initial,
                         eor_employee_ssn,
                         eor_loan_out_corp_name,
                         eor_loan_out_corp_fed_id,
                         am_employee_num,
                         pay_card_is_corp,
                         ideor,
                         eor_corp_code,
                         eor_corp_name,
                         idoffice,
                         idoffice_invoice,
                         office_process_center_name,
                         office_addr_line_1,
                         office_addr_line_2,
                         office_addr_city,
                         office_addr_state,
                         office_addr_zip,
                         office_addr_country,
                         office_phone,
                         idclient,
                         client_name,
                         idcost_group,
                         idproject,
                         proj_name,
                         job_number,
                         idclient_prod_job_num,
                         client_prod_job_num,
                         client_prod_job_description,
                         idsignatory,
                         signatory_number,
                         signatory_name,
                         is_fringeable,
                         is_checks_printed,
                         is_sent_to_accounting,
                         invoice_group_finalized_date)
            SELECT     gross.timecard_gross_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       gross.timecard_day_id AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       gross.tk1_val,
                       gross.tk2_val,
                       gross.tk3_val,
                       gross.tk4_val,
                       gross.tk5_val,
                       gross.tk6_val,
                       gross.tk7_val,
                       gross.tk8_val,
                       gross.tk9_val,
                       gross.tk10_val,
                       gross.g_mult AS multiplier,
                       gross.g_calc_pay_rate AS calc_rate,
                       gross.hourly_scale_rate,
                       gross.g_hours AS pay_units,
                       gross.g_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            gross.g_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            gross.g_hours
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       gross.work_start_date,
                       gross.work_end_date,
                       gross.work_state,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       gross.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       gross.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@pInvoiceDate_from IS NULL
                                                                 OR (inv_grp.pay_date >= @pInvoiceDate_from
                                                                     AND inv_grp.pay_date <= @pInvoiceDate_to))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Timecard_Gross gross ON tcHed.timecard_header_id = gross.timecard_header_id
                                                          AND gross.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON gross.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON ISNULL(gross.contract_id, tcHed.contract_id) = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON ISNULL(gross.occupation_id, tcHed.occupation_id) = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
			COALESCE(gross.client_prod_job_num_id,batch.client_prod_job_num_id,Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @peor
                       AND (@pInvoiceGroup_from IS NULL
                             OR inv_grp.invoice_group_id = @pInvoiceGroup_from)
                       AND (@pInvoice_from IS NULL
                             OR (inv.invoice_num >= @pInvoice_from AND inv.Invoice_Num <= @pInvoice_to))
            UNION ALL
            SELECT     expense.timecard_expense_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       expense.tk1_val,
                       expense.tk2_val,
                       expense.tk3_val,
                       expense.tk4_val,
                       expense.tk5_val,
                       expense.tk6_val,
                       expense.tk7_val,
                       expense.tk8_val,
                       expense.tk9_val,
                       expense.tk10_val,
                       '100' AS multiplier,
                       expense.expense_rate AS calc_rate,
                       expense.expense_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       Expense.expense_amount AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            expense.expense_amount
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       expense.expense_date AS Work_Start_Date,
                       expense.expense_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       expense.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@pInvoiceDate_from IS NULL
                                                                 OR (inv_grp.pay_date >= @pInvoiceDate_from
                                                                     AND inv_grp.pay_date <= @pInvoiceDate_to))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Expense expense ON tcHed.timecard_header_id = expense.timecard_header_id
                                                     AND expense.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON expense.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON 
			COALESCE(expense.client_prod_job_num_id,batch.client_prod_job_num_id,Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = ISNULL(expense.location_id, tcHed.location_id)
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @peor
                       AND (@pInvoiceGroup_from IS NULL
                             OR inv_grp.invoice_group_id = @pInvoiceGroup_from)
                       AND (@pInvoice_from IS NULL
                             OR (inv.invoice_num >= @pInvoice_from AND inv.Invoice_Num <= @pInvoice_to))
            UNION ALL
            SELECT     other.timecard_other_pay_id AS idpay_card_gross,
                       tcHed.timecard_header_id AS idpay_card,
                       ISNULL(tcAdj.is_negative_adjustment, 0) AS is_negative_adjustment,
                       batch.batch_id AS idbatch,
                       inv.invoice_id AS idinvoice,
                       batch.batch_type,
                       inv.invoice_num,
                       inv_grp.pay_date AS invoice_date,
                       inv_grp.invoice_group_id AS idinvoice_group,
                       tcHed.timecard_header_id AS idtimecard_header,
                       '' AS idtimecard_day,
                       tcHed.pay_sheet_id AS idpay_sheet,
                       sheet.pay_date AS pay_sheet_pay_date,
                       other.tk1_val,
                       other.tk2_val,
                       other.tk3_val,
                       other.tk4_val,
                       other.tk5_val,
                       other.tk6_val,
                       other.tk7_val,
                       other.tk8_val,
                       other.tk9_val,
                       other.tk10_val,
                       '100' AS multiplier,
                       other.other_pay_rate AS calc_rate,
                       other.other_pay_rate AS Hourly_Scale_Rate,
                       1.00 AS pay_units,
                       other.other_pay_total_gross AS pay_amount,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS regular_hours,
                       (CASE
                          WHEN payType.is_regular_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS regular_earnings,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            1
                          ELSE
                            0
                        END) AS overtime_hours,
                       (CASE
                          WHEN payType.is_overtime_pay = 1
                               AND ISNULL(payType.is_vacation, 0) <> 1
                               AND ISNULL(payType.is_holiday, 0) <> 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS overtime_earnings,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            1
                          ELSE
                            0
                        END) AS vacation_hours,
                       (CASE
                          WHEN payType.is_vacation = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS vacation_earnings,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            1
                          ELSE
                            0
                        END) AS holiday_hours,
                       (CASE
                          WHEN payType.is_holiday = 1 THEN
                            other.other_pay_total_gross
                          ELSE
                            0
                        END) AS holiday_earnings,
                       (CASE
                          WHEN payType.is_fringeable = 1 THEN
                            1
                          ELSE
                            0
                        END) AS pension_hours,
                       inv_grp.pay_date AS invoice_group_pay_date,
                       other.other_pay_date AS Work_Start_Date,
                       other.other_pay_date AS Work_End_Date,
                       Loc.loc_state AS Work_State,
                       em_occ.schedule_occupation_id AS idschedule_occupation,
                       occ.occ_code,
                       occ.description AS occ_description,
                       other.pay_type_id AS idpay_type,
                       payType.pay_type,
                       payType.description AS pay_type_description,
                       payType.scale AS pay_type_scale,
                       payType.is_taxable AS pay_type_is_taxable,
                       payType.is_fringeable AS pay_type_is_fringeable,
                       payType.is_regular_pay AS pay_type_is_regular_pay,
                       payType.is_overtime_pay AS pay_type_is_overtime_pay,
                       payType.is_vacation AS pay_type_is_vacation,
                       payType.is_holiday AS pay_type_is_holiday,
                       payType.is_expense AS pay_type_is_expense,
                       payType.is_other_pay AS pay_type_is_session,
                       tcHed.union_local_id AS idUnionlocal,
                       unLoc.union_id,
                       unLoc.description AS union_description,
                       tcHed.contract_id AS idContract,
                       cont.contract_name,
                       cont.description AS contract_description,
                       contType.contract_type,
                       tcHed.project_employee_id AS idProject_employee,
                       tcHed.eor_employee_id AS ideor_employee,
                       mast.last_name AS eor_employee_last_name,
                       mast.first_name AS eor_employee_first_name,
                       mast.middle_initial AS eor_employee_middle_initial,
                       mast.ssn AS eor_employee_ssn,
                       loan.corp_name AS eor_loan_out_corp_name,
                       loan.fed_id AS eor_loan_out_corp_fed_id,
                       mast.ssn AS am_employee_num,
                       (CASE
                          WHEN eor_emp.employee_type_id = 2 THEN
                            1
                          ELSE
                            0
                        END) AS pay_card_is_corp,
                       inv_grp.eor_id AS ideor,
                       eor.corp_code AS eor_corp_code,
                       eor.corp_name AS eor_corp_name,
                       inv_grp.office_id AS idOffice,
                       inv_grp.invoice_office_id idOffice_Invoice,
                       office.process_center_name AS office_process_center_name,
                       office.addr_line_1 AS office_addr_line_1,
                       office.addr_line_2 AS office_addr_line_2,
                       office.addr_city AS office_addr_city,
                       office.addr_state AS office_addr_state,
                       office.addr_zip AS office_addr_zip,
                       office.addr_country AS office_addr_country,
                       office.phone AS office_phone,
                       inv_grp.client_id AS idClient,
                       cli.client_name,
                       ISNULL(proj.cost_group_id, cli.cost_group_id) AS idcost_group,
                       inv_grp.project_id AS idProject,
                       proj.proj_name,
                       proj.job_number,
                       cliProd.client_prod_job_num_id AS idclient_prod_job_num,
                       cliProd.prod_job_num AS client_prod_job_num,
                       cliProd.description AS client_prod_job_description,
                       sig.signatory_id AS idsignatory,
                       sig.signatory_number,
                       sig.signatory_name,
                       payType.is_fringeable,
                       inv_grp.is_checks_printed,
                       inv_grp.is_sent_to_accounting,
                       inv_grp.finalized_date
            FROM       Capspay.Tc_Timecard_Header tcHed
            INNER JOIN Capspay.Pa_Batch batch ON tcHed.batch_id = batch.batch_id
                                                 AND tcHed.is_deleted = 0
                                                 AND batch.is_deleted = 0
            INNER JOIN Capspay.Cl_Project proj ON batch.project_id = proj.project_id
            INNER JOIN Capspay.Cl_Client cli ON proj.client_id = cli.client_id
            INNER JOIN Capspay.Pr_Invoice inv ON batch.invoice_id = inv.invoice_id
                                                 AND inv.is_deleted = 0
            INNER JOIN Capspay.Pr_Invoice_Group inv_grp ON inv.invoice_group_id = inv_grp.invoice_group_id
                                                           AND inv_grp.is_deleted = 0
                                                           AND (@pInvoiceDate_from IS NULL
                                                                 OR (inv_grp.pay_date >= @pInvoiceDate_from
                                                                     AND inv_grp.pay_date <= @pInvoiceDate_to))
            INNER JOIN Capspay.Ps_Pay_Sheet sheet ON tcHed.pay_sheet_id = sheet.pay_sheet_id
                                                     AND sheet.is_deleted = 0
            INNER JOIN Capspay.Tc_Other_Pay other ON tcHed.timecard_header_id = other.timecard_header_id
                                                     AND other.is_deleted = 0
            INNER JOIN Capspay.Pr_Pay_Type payType ON other.pay_type_id = payType.pay_type_id
            INNER JOIN Capspay.Aa_Eor eor ON inv_grp.eor_id = eor.eor_id
            LEFT JOIN  Capspay.Ax_Union_Local unLoc ON tcHed.union_local_id = unLoc.union_local_id
            LEFT JOIN  Capspay.Hg_Contract cont ON tcHed.contract_id = cont.contract_id
            LEFT JOIN  Capspay.Ax_Office office ON inv_grp.office_id = office.office_id
            LEFT JOIN  Capspay.Em_Occupation em_occ ON tcHed.occupation_id = em_occ.occupation_id
            LEFT JOIN  Capspay.Hg_Schedule_Occupation occ ON em_occ.schedule_occupation_id = occ.schedule_occupation_id
            LEFT JOIN  Capspay.Cl_Client_Prod_Job_Num cliprod ON
			COALESCE(tched.client_prod_job_num_id,batch.client_prod_job_num_id,Proj.client_prod_job_num_id)= cliprod.client_prod_job_num_id
            LEFT JOIN  Capspay.Aa_Signatory sig ON proj.signatory_number = sig.signatory_number
                                                   AND inv_grp.eor_id = sig.eor_id
                                                   AND sig.is_deleted = 0
            LEFT JOIN  Capspay.Em_Project_Employee proj_emp ON tcHed.project_employee_id = proj_emp.project_employee_id
            LEFT JOIN  Capspay.Eo_Eor_Employee eor_emp ON tched.eor_employee_id = eor_emp.eor_employee_id
            INNER JOIN Capspay.Eo_Eor_Employee_Master mast ON eor_emp.eor_employee_master_id = mast.eor_employee_master_id
            LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp loan ON eor_emp.eor_loan_out_corp_id = loan.eor_loan_out_corp_id
            LEFT JOIN  Capspay.Tc_Timecard_Header_Adjustment tcadj ON tcHed.timecard_header_id = tcadj.timecard_header_id
            LEFT JOIN  Capspay.Hg_Contract_Type contType ON cont.contract_type_id = contType.contract_type_id
            LEFT JOIN  Capspay.Su_Location loc ON Loc.location_id = tcHed.location_id
                                                  AND Loc.is_deleted = 0
            WHERE      tched.is_deleted = 0
                       AND Eor.eor_id = @peor
                       AND (@pInvoiceGroup_from IS NULL
                             OR inv_grp.invoice_group_id = @pInvoiceGroup_from)
                       AND (@pInvoice_from IS NULL
                             OR (inv.invoice_num >= @pInvoice_from AND inv.Invoice_Num <= @pInvoice_to))
		
		  IF OBJECT_ID('tempdb..#tmp_Client_Id') IS NOT NULL
            DROP TABLE #tmp_client_id

          IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
            DROP TABLE #tmp_project_id

------------------------rp_stt_earnings_v2 end---------------------------------------------------

-------------------------rp_stt_billings_v2 start--------------------------------------------------------------

		  IF OBJECT_ID('tempdb..#tmp_Client_Id1') IS NOT NULL
            DROP TABLE #tmp_client_id1

          IF OBJECT_ID('tempdb..#tmp_project_Id1') IS NOT NULL
            DROP TABLE #tmp_project_id1

      CREATE TABLE #tmp_client_id1
        (
           client_id INT
        )

      SET @Sql='INSERT INTO #tmp_client_id1 Select '
               + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql

      CREATE TABLE #tmp_project_id1
        (
           project_id INT
        )

      SET @Sql='INSERT INTO #tmp_project_id1 Select '
               + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql


	IF OBJECT_ID('tempdb..#tmp_union_local_id1') IS NULL
	 CREATE TABLE #tmp_union_local_id1 
	 (
		union_local_id INT
	 )
      SET @Sql='INSERT INTO #tmp_union_local_id1 Select '
               + REPLACE(@P_Union_Local_Id_From, ',', ' UNION ALL Select ')

      EXEC sp_executesql
        @Sql;


          IF OBJECT_ID('tempdb..#tmp_contract_id1') IS NULL
            BEGIN
                CREATE TABLE #tmp_contract_id1
                  (
                     contract_id INT
                  )

                SET @Sql='INSERT INTO #tmp_contract_id1 Select '
                         + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')

                EXEC sp_executesql
                  @Sql
            END
	  IF @pInvoiceGroup_to IS NULL SET @pInvoiceGroup_to = @pInvoiceGroup_from;
	  IF @pInvoice_to IS NULL SET @pInvoice_to = @pInvoice_from;
	  IF @pBatch_to IS NULL SET @pBatch_to = @pBatch_from;
      /* taxes  */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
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
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     btax.timecard_billing_tax_id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 btax.tk1_val AS TK1_val,
                 btax.tk2_val AS tk2_val,
                 btax.tk3_val AS tk3_val,
                 btax.tk4_val AS tk4_val,
                 btax.tk5_val AS tk5_val,
                 btax.tk6_val AS tk6_val,
                 btax.tk7_val AS tk7_val,
                 btax.tk8_val AS tk8_val,
                 btax.tk9_val AS tk9_val,
                 btax.tk10_val AS tk10_val,
                 btax.tk1_val_fringe AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 NULL AS idFeeType,
                 NULL AS fee_type,
                 NULL AS fee_description,
                 NULL AS idoverhead_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     NULL
                   ELSE
                     btax.tax_type_id
                 END AS idTax_type,
                 Pr_Tax_Type.tax_type,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'WC'
                   ELSE
                     Pr_Tax_Type.overhead_type
                 END AS tax_type_overhead_type,
                 Pr_Tax_Type.mastertax_code AS tax_type_mastertax_code,
                 Pr_Tax_Type.description AS tax_type_description,
                 Pr_Tax_Type.state AS tax_type_state,
                 Pr_Tax_Type.is_employer AS tax_type_is_employer,
                 Pr_Tax_Type.is_fed AS tax_type_is_fed,
                 Pr_Tax_Type.is_state AS tax_type_is_state,
                 Pr_Tax_Type.is_local AS tax_type_is_local,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     0
                   ELSE
                     0
                 END AS idwc_code,
                 0 AS deduction_type_id,
                 NULL AS deduction_type,
                 '' AS deduction_type_description,
                 btax.work_date AS work_date,
                 btax.work_state AS work_state,
                 CASE
                   WHEN Pr_Tax_Type.mastertax_code LIKE '%WA II%' THEN
                     'W'
                   ELSE
                     CASE
                       WHEN btax.timecard_billing_tax_id IS NOT NULL THEN
                         'T'
                       ELSE
                         ''
                     END
                 END AS line_type,
                 btax.description AS billing_description,
                 btax.amount AS amount,
                 0 AS fee_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.mastertax_code, '') NOT LIKE '%WA II%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_medicare,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FICA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%MEDI%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_fica,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND Pr_Tax_Type.is_employer = 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS er_suta,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%FUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_futa,
                 (CASE
                    WHEN btax.tax_type_id IS NOT NULL
                         AND isnull(Pr_Tax_Type.is_employer, 0) <> 1
                         AND Pr_Tax_Type.tax_type LIKE '%SUTA%' THEN
                      isnull(btax.amount, 0)
                    ELSE
                      0
                  END) AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 cl.client_name,
                 Pr_Invoice_Group.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@pProject_from IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id1))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@pClient_from IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id1))
      INNER JOIN CapsPay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
      INNER JOIN CapsPay.Tc_Timecard_Header ON pb.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN CapsPay.Tc_Timecard_Billing_Tax btax ON Tc_Timecard_Header.timecard_header_id = btax.timecard_header_id
                                                 AND btax.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = btax.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  CapsPay.Pr_Tax_Type ON Pr_Tax_Type.tax_type_id = btax.tax_type_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT LOOP JOIN  CapsPay.Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT LOOP JOIN  CapsPay.Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT LOOP JOIN  CapsPay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = btax.client_prod_job_num_id
      WHERE      (Aa_Eor.eor_id = @peor)
                 AND (@pInvoiceGroup_from IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @pInvoiceGroup_from
                           AND Pr_Invoice_Group.invoice_group_id <= @pInvoiceGroup_to))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@pInvoice_from IS NULL
                       OR (Pr_Invoice.invoice_num >= @pInvoice_from
                           AND Pr_Invoice.invoice_num <= @pInvoice_to))
                 AND (@pBatch_from IS NULL
                       OR (pb.batch_id >= @pBatch_from
                           AND pb.batch_id <= @pBatch_to))
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
                 AND (@pOffice IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @pOffice
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @pOffice))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@pClient_from IS NULL
                       OR (cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id1)))
                 AND (@pProject_from IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id1)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id1)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id1)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id1)))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@pInvoiceGroup_from IS NOT NULL
                            AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                            OR (@pInvoice_from IS NOT NULL
                                AND @pInvoice_from = @pInvoice_to)
                            OR (@pBatch_from IS NOT NULL
                                AND @pBatch_from = @pBatch_to)))

      /* fees  */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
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
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     bfee.timecard_billing_fee_id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 bfee.tk1_val AS TK1_val,
                 bfee.tk2_val AS tk2_val,
                 bfee.tk3_val AS tk3_val,
                 bfee.tk4_val AS tk4_val,
                 bfee.tk5_val AS tk5_val,
                 bfee.tk6_val AS tk6_val,
                 bfee.tk7_val AS tk7_val,
                 bfee.tk8_val AS tk8_val,
                 bfee.tk9_val AS tk9_val,
                 bfee.tk10_val AS tk10_val,
                 bfee.tk1_val_fringe AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 bfee.fee_type_id AS idFeeType,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS idoverhead_type,
                 0 AS idTax_type,
                 NULL AS tax_type,
                 NULL AS tax_type_overhead_type,
                 NULL AS tax_type_mastertax_code,
                 NULL AS tax_type_description,
                 NULL AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 NULL AS deduction_type_id,
                 NULL AS deduction_type,
                 NULL AS deduction_type_description,
                 bfee.work_date AS work_date,
                 bfee.work_state AS work_state,
                 bfee.line_type AS line_type,
                 bfee.description AS billing_description,
                 bfee.amount AS amount,
                 (CASE
                    WHEN bfee.fee_type_id IS NOT NULL THEN
                      isnull(bfee.amount, 0)
                    ELSE
                      0
                  END) AS fee_amount,
                 0 AS tax_amount,
                 0 AS wc_amount,
                 0 AS deduction_amount,
                 0 AS er_fica,
                 0 AS er_medicare,
                 0 AS ee_fica,
                 0 AS ee_fica,
                 0 AS er_futa,
                 0 er_suta,
                 0 AS ee_futa,
                 0 AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 cl.client_name,
                 Pr_Invoice_Group.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@pProject_from IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id1))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@pClient_from IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id1))
      INNER JOIN CapsPay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
      INNER JOIN CapsPay.Tc_Timecard_Header ON pb.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN Capspay.Tc_Timecard_Billing_Fee bfee ON Tc_Timecard_Header.timecard_header_id = bfee.timecard_header_id
                                                         AND bfee.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = bfee.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  CapsPay.Cf_Fee_Type ON Cf_Fee_Type.fee_type_id = bfee.fee_type_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT LOOP JOIN  CapsPay.Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT LOOP JOIN  CapsPay.Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT LOOP JOIN  CapsPay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT LOOP JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = bfee.client_prod_job_num_id
      WHERE      (Aa_Eor.eor_id = @peor)
                 AND (@pInvoiceGroup_from IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @pInvoiceGroup_from
                           AND Pr_Invoice_Group.invoice_group_id <= @pInvoiceGroup_to))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@pInvoice_from IS NULL
                       OR (Pr_Invoice.invoice_num >= @pInvoice_from
                           AND Pr_Invoice.invoice_num <= @pInvoice_to))
                 AND (@pBatch_from IS NULL
                       OR (pb.batch_id >= @pBatch_from
                           AND pb.batch_id <= @pBatch_to))
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
                 AND (@pOffice IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @pOffice
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @pOffice))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@pClient_from IS NULL
                       OR (cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id1)))
                 AND (@pProject_from IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id1)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id in (select union_local_id FROM #tmp_union_local_id1)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id in (select union_local_id FROM #tmp_union_local_id1)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id1)))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@pInvoiceGroup_from IS NOT NULL
                            AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                            OR (@pInvoice_from IS NOT NULL
                                AND @pInvoice_from = @pInvoice_to)
                            OR (@pBatch_from IS NOT NULL
                                AND @pBatch_from = @pBatch_to)))

      /* workers comp */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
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
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
			    
      SELECT     bwc.Timecard_Billing_Workers_Comp_Id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 bwc.tk1_val AS TK1_val,
                 bwc.tk2_val AS tk2_val,
                 bwc.tk3_val AS tk3_val,
                 bwc.tk4_val AS tk4_val,
                 bwc.tk5_val AS tk5_val,
                 bwc.tk6_val AS tk6_val,
                 bwc.tk7_val AS tk7_val,
                 bwc.tk8_val AS tk8_val,
                 bwc.tk9_val AS tk9_val,
                 bwc.tk10_val AS tk10_val,
                 bwc.tk1_val_fringe AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 NULL AS idFeeType,			  
                 '' AS fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
                 NULL AS idTax_type,
                 '' AS tax_type,
                 NULL AS tax_type_overhead_type,
                 '' AS tax_type_mastertax_code,
                 '' AS tax_type_description,
                 '' AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 bwc.wc_code_id AS idwc_code,
                 NULL AS deduction_type_id,
                 '' AS deduction_type,
                 '' AS deduction_type_description,
                 ISNULL(bwc.work_date, pb.work_start_date) AS work_date,
                 ISNULL(bwc.work_state, '') AS work_state,
                 'W' AS line_type,
                 iif(LEN(RTRIM(LTRIM(isnull(bwc.description, '')))) = 0, 'WC', bwc.description) AS billing_description,
                 ISNULL(bwc.amount, 0) AS amount,
                 0.00 AS fee_amount,
                 0.00 AS tax_amount,
                 ISNULL(bwc.amount, 0) AS wc_amount,
                 0.00 AS deduction_amount,
                 0.00 AS er_fica,
                 0.00 AS er_medicare,
                 0.00 AS ee_fica,
                 0.00 AS ee_fica,
                 0.00 AS er_futa,
                 0.00 AS er_suta,
                 0.00 AS ee_futa,
                 0.00 AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 --	tc_timecard_header.union_id,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 cl.client_name,
                 Pr_Invoice_Group.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@pProject_from IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id1))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@pClient_from IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id1))
      INNER JOIN CapsPay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
      INNER JOIN CapsPay.Tc_Timecard_Header ON pb.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id 
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN CapsPay.Tc_Timecard_Billing_Workers_Comp bwc ON Tc_Timecard_Header.timecard_header_id = bwc.timecard_header_id
                                                         AND bwc.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = bwc.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT LOOP JOIN  CapsPay.Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT LOOP JOIN  CapsPay.Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT LOOP JOIN  CapsPay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT LOOP JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = ISNULL(bwc.client_prod_job_num_id, NULL)
      WHERE      (Aa_Eor.eor_id = @peor)
                 AND (@pInvoiceGroup_from IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @pInvoiceGroup_from
                           AND Pr_Invoice_Group.invoice_group_id <= @pInvoiceGroup_to))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@pInvoice_from IS NULL
                       OR (Pr_Invoice.invoice_num >= @pInvoice_from
                           AND Pr_Invoice.invoice_num <= @pInvoice_to))
                 AND (@pBatch_from IS NULL
                       OR (pb.batch_id >= @pBatch_from
                           AND pb.batch_id <= @pBatch_to))
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
                 AND (@pOffice IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @pOffice
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @pOffice))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@pClient_from IS NULL
                       OR (cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id1)))
                 AND (@pProject_from IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id1)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (select union_local_id FROM #tmp_union_local_id1)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (select union_local_id FROM #tmp_union_local_id1)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id1)))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@pInvoiceGroup_from IS NOT NULL
                            AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                            OR (@pInvoice_from IS NOT NULL
                                AND @pInvoice_from = @pInvoice_to)
                            OR (@pBatch_from IS NOT NULL
                                AND @pBatch_from = @pBatch_to)))

      /* billing deductions */
      INSERT INTO #stt_billings
                  (idtimecard_billing,
                   idtimecard_header,
                   idpay_sheet,
                   pay_sheet_pay_date,
                   idinvoice_group,
                   idpay_card,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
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
                   occ_code,
                   occ_description,
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   idtax_type,
                   tax_type,
                   tax_type_overhead_type,
                   tax_type_mastertax_code,
                   tax_type_description,
                   tax_type_state,
                   tax_type_is_employer,
                   tax_type_is_fed,
                   tax_type_is_state,
                   tax_type_is_local,
                   idwc_code,
                   iddeduction_type,
                   deduction_type,
                   deduction_type_description,
                   work_date,
                   work_state,
                   line_type,
                   billing_description,
                   amount,
                   fee_amount,
                   tax_amount,
                   wc_amount,
                   deduction_amount,
                   er_fica,
                   er_medicare,
                   ee_fica,
                   ee_medicare,
                   er_futa,
                   er_suta,
                   ee_futa,
                   ee_suta,
                   idunionlocal,
                   union_id,
                   union_description,
                   idcontract,
                   contract_name,
                   contract_description,
                   contract_type,
                   idproject_employee,
                   ideor_employee,
                   pay_card_is_corp,
                   eor_employee_last_name,
                   eor_employee_first_name,
                   eor_employee_middle_initial,
                   eor_employee_ssn,
                   eor_loan_out_corp_name,
                   eor_loan_out_corp_fed_id,
                   am_employee_num,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     ded.timecard_billing_deduction_id AS timecard_billing_id,
                 Tc_Timecard_Header.timecard_header_id,
                 Ps_Pay_Sheet.pay_sheet_id,
                 Ps_Pay_Sheet.pay_date AS pay_sheet_pay_date,
                 Pr_Invoice_Group.invoice_group_id,
                 Tc_Timecard_Header.timecard_header_id AS pay_card_id,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 ded.tk1_val AS TK1_val,
                 ded.tk2_val AS tk2_val,
                 ded.tk3_val AS tk3_val,
                 ded.tk4_val AS tk4_val,
                 ded.tk5_val AS tk5_val,
                 ded.tk6_val AS tk6_val,
                 ded.tk7_val AS tk7_val,
                 ded.tk8_val AS tk8_val,
                 ded.tk9_val AS tk9_val,
                 ded.tk10_val AS tk10_val,
                 ISNULL(ded.tk1_val, ded.tk1_val_fringe) AS tk1_val_fringe,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 NULL AS idFeeType,
                 '' AS fee_type,
                 '' AS fee_description,
                 NULL AS idoverhead_type,
                 NULL AS idTax_type,
                 '' AS tax_type,
                 NULL AS tax_type_overhead_type,
                 '' AS tax_type_mastertax_code,
                 '' AS tax_type_description,
                 '' AS tax_type_state,
                 0 AS tax_type_is_employer,
                 0 AS tax_type_is_fed,
                 0 AS tax_type_is_state,
                 0 AS tax_type_is_local,
                 NULL AS idwc_code,
                 Pr_Deduction_Type.deduction_type_id AS deduction_type_id,
                 Pr_Deduction_Type.deduction_type AS deduction_type,
                 Pr_Deduction_Type.description AS deduction_type_description,
                 ISNULL(ded.work_date, pb.work_start_date) AS work_date,
                 ISNULL(ded.work_state, '') AS work_state,
                 'D' AS line_type,
                 iif(LEN(RTRIM(LTRIM(isnull(ded.description, '')))) = 0, 'DEDUCTION', ded.description) AS billing_description,
                 ISNULL(ded.amount, 0) AS amount,
                 0.00 AS fee_amount,
                 0.00 AS tax_amount,
                 0.00 AS wc_amount,
                 ISNULL(ded.amount, 0) AS deduction_amount,
                 0.00 AS er_fica,
                 0.00 AS er_medicare,
                 0.00 AS ee_fica,
                 0.00 AS ee_fica,
                 0.00 AS er_futa,
                 0.00 AS er_suta,
                 0.00 AS ee_futa,
                 0.00 AS ee_suta,
                 Ax_Union_Local.union_local_id AS idUnionLocal,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 Ps_Pay_Sheet.project_employee_id AS idproject_employee,
                 Ps_Pay_Sheet.eor_employee_id AS ideor_employee,
                 CASE isnull(Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id, 0)
                   WHEN 0 THEN
                     0
                   ELSE
                     1
                 END AS pay_card_is_corp,
                 Eo_Eor_Employee_Master.last_name AS eor_employee_last_name,
                 Eo_Eor_Employee_Master.first_name AS eor_employee_first_name,
                 Eo_Eor_Employee_Master.middle_initial AS eor_employee_middle_initial,
                 Eo_Eor_Employee_Master.ssn AS eor_employee_ssn,
                 Eo_Eor_Loan_Out_Corp.corp_name AS eor_loan_out_corp_name,
                 Eo_Eor_Loan_Out_Corp.fed_id AS eor_loan_out_corp_fed_id,
                 Em_Employee.am_employee_num AS am_employee_num,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 cl.client_name,
                 Pr_Invoice_Group.project_id,
                 proj.proj_name,
                 proj.job_number,
                 cpjn.Client_Prod_Job_Num_Id AS client_prod_job_num,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       CapsPay.Pa_Batch pb
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@pProject_from IS NULL OR proj.Project_Id IN (SELECT * FROM #tmp_project_id1))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@pClient_from IS NULL OR cl.Client_Id IN (SELECT * FROM #tmp_client_id1))
      INNER JOIN CapsPay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN CapsPay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
      INNER JOIN CapsPay.Tc_Timecard_Header ON pb.batch_id = Tc_Timecard_Header.batch_id
                                       AND Tc_Timecard_Header.is_deleted = 0
      INNER JOIN CapsPay.Ps_Pay_Sheet ON Tc_Timecard_Header.pay_sheet_id = Ps_Pay_Sheet.pay_sheet_id 
                                 AND Ps_Pay_Sheet.is_deleted = 0
      INNER JOIN CapsPay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      INNER JOIN CapsPay.Tc_Timecard_Billing_Deduction ded ON Tc_Timecard_Header.timecard_header_id = ded.timecard_header_id
                                                      AND ded.is_deleted = 0
      LEFT JOIN  CapsPay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = ded.schedule_occupation_id
      LEFT JOIN  CapsPay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  CapsPay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  CapsPay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  CapsPay.Pr_Deduction_Type ON Pr_Deduction_Type.deduction_type_id = ded.deduction_type_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT MERGE JOIN  CapsPay.Hg_Contract_Type ON Hg_Contract.contract_type_id = Hg_Contract_Type.contract_type_id
      LEFT JOIN  CapsPay.Ax_Office ON Pr_Invoice_Group.office_id = Ax_Office.office_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee ON Ps_Pay_Sheet.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  CapsPay.Eo_Eor_Employee_Master ON Eo_Eor_Employee.eor_employee_master_id = Eo_Eor_Employee_Master.eor_employee_master_id
      LEFT LOOP JOIN  CapsPay.Eo_Eor_Loan_Out_Corp ON Ps_Pay_Sheet.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT LOOP JOIN  CapsPay.Em_Project_Employee ON Ps_Pay_Sheet.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT LOOP JOIN  CapsPay.Em_Employee ON Em_Employee.employee_id = Em_Project_Employee.employee_id
      LEFT LOOP JOIN  CapsPay.Cl_Client_Prod_Job_Num cpjn ON cpjn.client_prod_job_num_id = ded.client_prod_job_num_id
      WHERE      (Aa_Eor.eor_id = @peor)
                 AND (@pInvoiceGroup_from IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @pInvoiceGroup_from
                           AND Pr_Invoice_Group.invoice_group_id <= @pInvoiceGroup_to))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@pInvoice_from IS NULL
                       OR (Pr_Invoice.invoice_num >= @pInvoice_from
                           AND Pr_Invoice.invoice_num <= @pInvoice_to))
                 AND (@pBatch_from IS NULL
                       OR (pb.batch_id >= @pBatch_from
                           AND pb.batch_id <= @pBatch_to))
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
                 AND (@pOffice IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @pOffice
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @pOffice))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                 AND (@pClient_from IS NULL
                       OR (cl.client_id IN (SELECT *
                                                   FROM   #tmp_client_id1)))
                 AND (@pProject_from IS NULL
                       OR (proj.project_id IN (SELECT *
                                                     FROM   #tmp_project_id1)))
                 AND (@P_Union_Local_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id1)))
                 AND (@P_Union_Id_From IS NULL
                       OR (Ax_Union_Local.union_local_id IN (SELECT union_local_id FROM #tmp_union_local_id1)))
                 AND (@P_Contract_Id_From IS NULL
                       OR (Hg_Contract.contract_id IN (SELECT * FROM #tmp_contract_id1)))
                 AND (@P_Contract_Name_From IS NULL
                       OR (Hg_Contract.contract_name >= @P_Contract_Name_From
                           AND Hg_Contract.contract_name <= @P_Contract_Name_To))
                 AND (@P_Check_Date_From IS NULL
                       OR (Ps_Pay_Sheet.pay_date >= @P_Check_Date_From
                           AND Ps_Pay_Sheet.pay_date <= @P_Check_Date_To))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@pInvoiceGroup_from IS NOT NULL
                            AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                            OR (@pInvoice_from IS NOT NULL
                                AND @pInvoice_from = @pInvoice_to)
                            OR (@pBatch_from IS NOT NULL
                                AND @pBatch_from = @pBatch_to)))

      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      SELECT DISTINCT
             idfee_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingfeescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingfeescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingfeescostcodes ON #stt_Billings.idbatch = #tmpbillingfeescostcodes.idbatch
                                              AND #stt_Billings.idfee_type = #tmpbillingfeescostcodes.idfee_type
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idfee_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingFeesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingfeescostcodes

      /* 2.)  fix tax lines */
      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      SELECT DISTINCT
             idtax_type,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingtaxescostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idtax_type
	   ON [dbo].[#stt_billings] ([idtax_type])
	   INCLUDE ([idbatch],[tk1_val_fringe]);

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingtaxescostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingtaxescostcodes ON #stt_Billings.idbatch = #tmpbillingtaxescostcodes.idbatch
                                               AND #stt_Billings.idtax_type = #tmpbillingtaxescostcodes.idtax_type
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idtax_type IS NOT NULL

      IF OBJECT_ID('tempdb..#tmpBillingTaxesCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingtaxescostcodes

      /* 3.)  fix workers compensation lines */
      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

      SELECT DISTINCT
             idwc_code,
             idbatch,
             tk1_val_fringe
      INTO   #tmpbillingwccostcodes
      FROM   #stt_billings
      WHERE  isnull(tk1_val_fringe, '') != ''

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idwc_code
	   ON [dbo].[#stt_billings] ([idwc_code])
	   INCLUDE ([idbatch],[tk1_val_fringe]);

      UPDATE #stt_billings
      SET    tk1_val_fringe = #tmpbillingwccostcodes.tk1_val_fringe
      FROM   #stt_billings
             JOIN #tmpbillingwccostcodes ON #stt_Billings.idbatch = #tmpbillingwccostcodes.idbatch
                                            AND #stt_Billings.idwc_code = #tmpbillingwccostcodes.idwc_code
      WHERE  isnull(#stt_Billings.tk1_val_fringe, '') = ''
             AND #stt_Billings.idwc_code IS NOT NULL

	  CREATE NONCLUSTERED INDEX IX_#stt_billings_idfee_type
	   ON [dbo].[#stt_billings] ([idfee_type])
	   INCLUDE ([idbatch],[tk1_val_fringe]);



	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idbatch_idfee_type
	   ON [dbo].[#stt_billings] ([idbatch],[idfee_type])
	   INCLUDE ([tk1_val_fringe]);

	   CREATE NONCLUSTERED INDEX IX_#stt_billings_idbatch_idtax_type
	   ON [dbo].[#stt_billings] ([idbatch],[idtax_type])
	   INCLUDE ([tk1_val_fringe]);



      IF OBJECT_ID('tempdb..#tmpBillingWCCostCodes') IS NOT NULL
        DROP TABLE #tmpbillingwccostcodes

	IF OBJECT_ID('tempdb..#tmp_Client_Id1') IS NOT NULL
		DROP TABLE #tmp_client_id1

	IF OBJECT_ID('tempdb..#tmp_project_Id1') IS NOT NULL
		DROP TABLE #tmp_project_id1

-----------------------rp_stt_billings_v2 end-----------------------------------------------------------------------------------------

-----------------------rp_stt_fringes_v2 start--------------------------------------------------------------------------------------

	DECLARE 
	@P_Union_Local_From        VARCHAR(MAX)=NULL,
	@P_Union_Local_To          VARCHAR(MAX)=null
	-- Temp tables	
	IF OBJECT_ID('tempdb..#tmpPCCostCodes') IS NOT NULL
	   DROP TABLE #tmpPCCostCodes
	
	IF OBJECT_ID('tempdb..#tmpNullFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpNullFringeCostCodes
	
	IF OBJECT_ID('tempdb..#tmpFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpFringeCostCodes  

	IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
	   DROP TABLE #tmpFringes

	IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
	   DROP TABLE #tmpMultiFringeCodes

	IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
	   DROP TABLE #tmpRateGroup

	IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
	   DROP TABLE #tmpRateGroupByPayCard

	IF OBJECT_ID('tempdb..#tmp_client_id2') IS NOT NULL
	   DROP TABLE #tmp_client_id2;

	IF OBJECT_ID('tempdb..#tmp_project_id2') IS NOT NULL
	   DROP TABLE #tmp_project_id2;
	----------------------------------------------------------------------------------------------------

		  IF OBJECT_ID('tempdb..#tmp_Client_Id2') IS NOT NULL
            DROP TABLE #tmp_client_id2

          IF OBJECT_ID('tempdb..#tmp_project_Id2') IS NOT NULL
            DROP TABLE #tmp_project_id2

          CREATE TABLE #tmp_client_id2
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id2 Select '
                   + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          CREATE TABLE #tmp_project_id2
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id2 Select '
                   + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql
	

		 IF OBJECT_ID('tempdb..#tmp_union_local_id2') IS NULL 
		 BEGIN

			  CREATE TABLE #tmp_union_local_id2
				(
				   union_local_id INT
				)

			  SET @Sql='INSERT INTO #tmp_union_local_id2 Select '
					   + REPLACE(@P_Union_Local_From, ',', ' UNION ALL Select ')
		  EXEC sp_executesql
			@Sql

		end

	 IF OBJECT_ID('tempdb..#tmp_contract_id2') IS NULL 
	 BEGIN

          CREATE TABLE #tmp_contract_id2
            (
               contract_id INT
            )

          SET @Sql='INSERT INTO #tmp_contract_id2 Select '
                   + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')
	  EXEC sp_executesql
	    @Sql

	end



	  IF @pInvoiceGroup_to IS NULL SET @pInvoiceGroup_to = @pInvoiceGroup_from;
	  IF @pInvoice_to IS NULL SET @pInvoice_to = @pInvoice_from;
	  IF @pBatch_to IS NULL SET @pBatch_to = @pBatch_from;
	CREATE TABLE #tmpPCCostCodes 
	(ideor VARCHAR(50),
	 idcost_group BIGINT,
	 idtimecard_header BIGINT,
	 tk1_val VARCHAR(20),
	 idcat_type BIGINT)    
	CREATE INDEX ix_tmpPCCostCodes ON #tmpPCCostCodes(idTimecard_header)


	CREATE TABLE #tmpNullFringeCostCodes
	(idTimecard_header BIGINT, 
	 idtc_fringe BIGINT,
	 tk1_val_pcg VARCHAR(20),
	 tk1_val_cgo VARCHAR(20),
	 tk1_val_tcf VARCHAR(20),
	 tk1_val_fringe_tcf VARCHAR(20),
	 overhead_type VARCHAR(10))
	CREATE INDEX IX_#tmpNullFringeCostCodes ON #tmpNullFringeCostCodes(idTimecard_header, idtc_fringe)

	
	CREATE TABLE #tmpFringeCostCodes
	(idfr_fringe_type BIGINT, 
	 idBatch BIGINT,
	 tk1_val_fringe VARCHAR(20))
	CREATE INDEX IX_tmpFringeCostCodes ON #tmpFringeCostCodes(idfr_fringe_type, idBatch)

	CREATE TABLE #tmpFringes
	(fringe_code VARCHAR(50), 
	 fringe_description VARCHAR(255),
	 idfr_fringe_line BIGINT,
	 idfr_fringe_rule BIGINT,
	 idfr_fringe_type BIGINT,
	 pay_type_code VARCHAR(15),
	 effective_date DATETIME,
	 expiry_date DATE,
	 amount DECIMAL(9,6))
	CREATE INDEX IX_tmpFringes ON #tmpFringes(idfr_fringe_line, idfr_fringe_rule, idfr_fringe_type)

	CREATE TABLE #tmpMultiFringeCodes
	(pay_type_code VARCHAR(15), 
	idfr_fringe_rule BIGINT,
	cnt INT)
	CREATE INDEX IX_tmpMultiFringeCodes ON #tmpMultiFringeCodes(idfr_fringe_rule)

	CREATE TABLE #tmpRateGroup
	(fringe_code VARCHAR(50), 
		 fringe_description VARCHAR(255),
		 idfr_fringe_line BIGINT,
		 idfr_fringe_rule BIGINT,
		 idfr_fringe_type BIGINT,
		 pay_type_code VARCHAR(15),
		 effective_date DATETIME,
		 expiry_date DATE,
		 amount DECIMAL(9,6))
	CREATE INDEX IX_tmpRateGroup ON #tmpRateGroup(idfr_fringe_line, idfr_fringe_rule, idfr_fringe_type)

	CREATE TABLE #tmpRateGroupByPayCard
	(idpay_card BIGINT, rate_group VARCHAR(25))

	CREATE INDEX IX_tmpRateGroupByPayCard ON #tmpRateGroupByPayCard(idpay_card, rate_group)


INSERT INTO #stt_fringes
(
	idtc_fringe,
	idfr_fringe_line,
	idfr_fringe_type,
	idtimecard_header,
	idtimecard_day,
	idpay_sheet,
	idinvoice_group,
	idpay_card,
	idbatch,
	idinvoice,	
	batch_type,
	invoice_num,
	invoice_date,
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
	idscheduleoccupation,	
	occ_code,
	occ_description,	
	fringe_type,
	fringe_sub_type,
	fringe_type_is_vacation,
	fringe_type_is_holiday,	
	fringe_type_is_pension,
	fringe_type_is_welfare,
	fringe_type_is_annuity,
	fringe_type_is_401k,
	fringe_type_description,
	fringe_quantity,
	fringe_rate,
	fringe_multiplier_code,
	fringe_amount,
	idunionlocal,
	union_id,
	union_description,
	idcontract,
	contract_name,
	contract_description,
	contract_type,
	idproject_employee,
	ideor_employee,
	pay_card_is_corp,
	eor_employee_last_name,
	eor_employee_first_name,
	eor_employee_middle_initial,
	eor_employee_ssn,
	eor_loan_out_corp_name,
	eor_loan_out_corp_fed_id,
	am_employee_num,	
	ideor,
	eor_corp_code,
	eor_corp_name,
	idoffice,
	process_center_name,
	office_process_center_name,
	office_addr_line_1,
	office_addr_line_2,	
	office_addr_city,
	office_addr_state,
	office_addr_zip,
	office_addr_country,
	office_phone,	
	idclient,
	client_name,
	idproject,
	proj_name,
	job_number,
	idclient_prod_job_num,
	is_checks_printed,
	is_sent_to_accounting,
	fringe_line_pay_to_employee,
	idfr_fringe_rule,
	pay_type_code, 
	effective_date,
	idcost_group
)
SELECT
	fringe.Tc_Fringe_Id AS idtc_fringe,
	frl.Fr_Fringe_Line_Id AS idFr_fringe_line,
	ftype.Fr_Fringe_Type_Id AS idFr_Fringe_type,
	tched.Timecard_Header_Id AS idtimecard_header,
	fringe.Timecard_Day_Id AS idTimecard_day,
--	tc_timecard_day.idTimecard_day,
	paysht.Pay_Sheet_Id AS idpay_sheet,
	prgroup.Invoice_Group_Id AS idinvoice_group,
	tched.Timecard_Header_Id AS idPay_Card,
	pb.Batch_Id AS idBatch,
	inv.Invoice_ID AS idInvoice,
	pb.batch_type,
	inv.invoice_num,
	prgroup.pay_date AS invoice_date,
	fringe.tk1_val,
	fringe.tk2_val,
	fringe.tk3_val,
	fringe.tk4_val,
	fringe.tk5_val,			
	fringe.tk6_val,
	fringe.tk7_val,
	fringe.tk8_val,
	fringe.tk9_val,
	fringe.tk10_val,		
	fringe.tk1_val_fringe,	
	hso.Schedule_Occupation_Id AS idScheduleOccupation,
	hso.occ_code,
	hso.description AS occ_description,
	ftype.fringe_type,
	ftype.fringe_sub_type,
	ISNULL(ftype.is_vacation,0) AS fringe_type_is_vacation,
	ISNULL(ftype.is_holiday,0) AS fringe_type_is_holiday,	
	ISNULL(ftype.is_pension,0) AS fringe_type_is_pension,
	ISNULL(ftype.is_welfare,0) AS fringe_type_is_welfare,
	ISNULL(ftype.is_annuity,0) AS fringe_type_is_annuity,
	ISNULL(ftype.is_401k,0) AS fringe_type_is_401k,	
	ftype.description AS fringe_type_description,
	fringe.fringe_quantity,
	fringe.fringe_rate,
	fringe.multiplier_code AS fringe_multiplier_code,
	fringe.fringe_amount AS fringe_amount,
	alocal.Union_Local_Id AS idUnionLocal,
	alocal.union_id,
	alocal.description AS union_description,
	hgc.Contract_Id AS contract,
	hgc.contract_name,
	hgc.description AS contract_description,
	conttype.contract_type,
	paysht.Project_Employee_Id AS idproject_employee,
	paysht.Eor_Employee_Id AS  ideor_employee,
	CASE when eor.Employee_Type_Id = 2 then 1 ELSE 0 END AS pay_card_is_corp,
	mast.last_name AS eor_employee_last_name,
	mast.first_name AS eor_employee_first_name,
	mast.middle_initial AS eor_employee_middle_initial,
	mast.ssn AS eor_employee_ssn,
	loan.corp_name AS eor_loan_out_corp_name,
	loan.fed_id AS eor_loan_out_corp_fed_id,
	em.am_employee_num AS am_employee_num,		
	prgroup.Eor_Id AS ideor,
	aa_eor.corp_code AS eor_corp_code,
	aa_eor.corp_name AS eor_corp_name,
	prgroup.Office_ID AS idOffice,
	ax.Process_Center_Name,
	ax.Process_Center_Name AS office_process_center_name,
	ax.addr_line_1 AS office_addr_line_1,
	ax.addr_line_2 AS office_addr_line_2,
	ax.addr_city AS office_addr_city,
	ax.addr_state AS office_addr_state,
	ax.addr_zip AS office_addr_zip,
	ax.addr_country AS office_addr_country,
	ax.phone AS office_phone,	
	prgroup.Client_Id AS idClient,	
	cl.Client_Name,
	prgroup.Project_Id as idProject,
	proj.Proj_Name,
	proj.job_number,
	fringe.Client_Prod_Job_Num_Id as idclient_prod_job_num,
	prgroup.is_checks_printed,
	prgroup.is_sent_to_accounting,
	frl.Is_Pay_To_Employee AS fringe_line_pay_to_employee,
	frl.Fr_Fringe_Rule_Id AS idfr_fringe_rule,
	frl.pay_type_code,
	fringe.fringe_effective_date,
	ISNULL(proj.Cost_Group_Id, cl.Cost_Group_Id) idcost_group
FROM CapsPay.Tc_Timecard_Header tched
	INNER JOIN CapsPay.Pa_Batch pb
		ON tched.Batch_Id = pb.Batch_Id
			AND tched.Is_Deleted = 0
			AND pb.Is_Deleted = 0
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@pProject_from IS NULL OR proj.Project_Id IN (@pProject_from))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@pClient_from IS NULL OR cl.Client_Id IN (@pClient_from))
	INNER JOIN CapsPay.Pr_Invoice inv
		ON pb.Invoice_Id = inv.Invoice_Id
			AND inv.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Invoice_Group prgroup
		ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
			AND prgroup.Is_Deleted = 0
			AND (@pInvoiceDate_from IS NULL OR (prgroup.pay_date >= @pInvoiceDate_from AND prgroup.pay_date <= @pInvoiceDate_to))
	INNER JOIN CapsPay.Ps_Pay_Sheet paysht
		ON tched.Pay_Sheet_Id = paysht.Pay_Sheet_Id
			AND paysht.Is_Deleted = 0
	INNER JOIN CapsPay.Tc_Fringe fringe
		ON tched.Timecard_Header_Id = fringe.Timecard_Header_Id
			AND fringe.Is_Deleted = 0
	INNER JOIN CapsPay.Fr_Fringe_Line frl
		ON frl.Fr_Fringe_Line_Id = Fringe.Fr_Fringe_Line_Id
	INNER JOIN CapsPay.Fr_Fringe_Type ftype
		ON ftype.Fr_Fringe_Type_Id = frl.Fr_Fringe_Type_Id
		AND ftype.Is_Deleted = 0		
	INNER JOIN CapsPay.Aa_Eor
		ON prgroup.Eor_Id = Aa_Eor.Eor_Id
	LEFT JOIN CapsPay.Hg_Schedule_Occupation hso
		ON hso.Schedule_Occupation_Id = fringe.Schedule_Occupation_Id
	LEFT JOIN CapsPay.Hg_Schedule hg
		ON hg.Schedule_Id = hso.Schedule_Id
	LEFT JOIN CapsPay.Hg_Union_Contract hgcont
		ON hgcont.Union_Contract_Id = hg.Union_Contract_Id
	LEFT JOIN CapsPay.Ax_Union_Local alocal
		ON alocal.Union_Local_Id = hgcont.Union_Local_Id
	LEFT JOIN CapsPay.Hg_Contract hgc
		ON hgc.Contract_Id = hgcont.Contract_Id
	LEFT JOIN CapsPay.Ax_Office ax
		ON prgroup.Office_Id = ax.Office_Id
	LEFT JOIN CapsPay.Eo_Eor_Employee eor 
		ON paysht.Eor_Employee_Id = eor.Eor_Employee_Id
	INNER JOIN CapsPay.Eo_Eor_Employee_Master mast
		on eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
	LEFT JOIN CapsPay.Eo_Eor_Loan_Out_Corp loan
		ON paysht.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
	LEFT JOIN CapsPay.Em_Project_Employee projemp
		ON paysht.Project_Employee_Id = projemp.Project_Employee_Id
	LEFT JOIN CapsPay.Em_Employee em
		ON em.Employee_Id = projemp.Employee_Id
	LEFT JOIN CapsPay.Hg_Contract_Type conttype
		on hgc.Contract_Type_Id = conttype.Contract_Type_Id
WHERE (aa_eor.Eor_Id = @peor)
	AND (@pInvoiceGroup_from IS NULL OR (prgroup.Invoice_Group_Id >= @pInvoiceGroup_from AND prgroup.Invoice_Group_Id <= @pInvoiceGroup_to))
 	AND (@P_Invoice_Id_From IS NULL OR (inv.Invoice_Id >= @P_Invoice_Id_From AND inv.Invoice_Id <= @P_Invoice_Id_To))
 	AND (@pInvoice_from IS NULL OR (inv.Invoice_Num >= @pInvoice_from AND inv.Invoice_Num <= @pInvoice_to))
	AND (@pBatch_from IS NULL OR (pb.Batch_Id >= @pBatch_from AND pb.Batch_Id <= @pBatch_to))
 	AND (@pClient_from IS NULL
                                  OR (cl.client_id IN (SELECT *
                                                       FROM   #tmp_client_id2)))
                            AND (@pProject_from IS NULL
                                  OR (proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id2)))
 	AND (@pInvoiceDate_from IS NULL OR (prgroup.pay_date >= @pInvoiceDate_from AND prgroup.pay_date <= @pInvoiceDate_to))
  	AND (@pOffice IS NULL OR (prgroup.Invoice_Office_Id >= @pOffice AND prgroup.Invoice_Office_Id <= @pOffice))
  	AND (@P_Process_Center_Name_From IS NULL OR (ax.process_center_name >= @P_Process_Center_Name_From AND ax.process_center_name <= @P_Process_Center_Name_To))
  	AND (@P_Union_Local_From IS NULL 
              OR (alocal.Union_Local_Id IN (SELECT *
                 FROM   #tmp_union_local_id2))
		)
  	AND (@P_Union_Id_From IS NULL 
        OR (alocal.Union_Local_Id IN (SELECT *
                 FROM   #tmp_union_local_id2))

		)
  	AND (@P_Contract_Id_From IS NULL 
              OR (hgc.Contract_Id IN (SELECT *
                 FROM   #tmp_contract_id2))

		)
  	AND (@P_Contract_Name_From IS NULL OR (hgc.contract_name >= @P_Contract_Name_From AND hgc.contract_name <= @P_Contract_Name_To))
 	AND (@P_Check_Date_From IS NULL OR (paysht.pay_date >= @P_Check_Date_From AND paysht.pay_date <= @P_Check_Date_To))
	AND (
		prgroup.is_sent_to_accounting = 1
		OR
				(
				(@pInvoiceGroup_from IS NOT NULL AND @pInvoiceGroup_from = @pInvoiceGroup_to)
				OR (@pInvoice_from IS NOT NULL AND @pInvoice_from = @pInvoice_to)
				OR (@pBatch_from IS NOT NULL AND @pBatch_from = @pBatch_to)
				)	
		);
		

	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, gross.Timecard_Header_Id AS idtimecard_header, gross.tk1_val 
	FROM CapsPay.Tc_Timecard_Gross gross JOIN #stt_fringes f ON gross.Timecard_Header_Id = f.idtimecard_header;
	
	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, expense.Timecard_Header_Id AS idtimecard_header, expense.tk1_val 
	FROM CapsPay.Tc_Expense expense JOIN #stt_fringes f ON expense.Timecard_Header_Id = f.idtimecard_header;

	INSERT INTO #tmpPCCostCodes(ideor,idcost_group,idtimecard_header,tk1_val)
	SELECT DISTINCT f.ideor, f.idcost_group, other.Timecard_Header_Id AS idtimecard_header, other.tk1_val 
	FROM CapsPay.Tc_Other_Pay other JOIN #stt_fringes f ON other.Timecard_Header_Id = f.idtimecard_header;


	UPDATE #tmpPCCostCodes SET idcat_type = CapsPay.fn_get_idcat_type(tk1_val, ideor, idcost_group);

	
	UPDATE #stt_fringes
	SET tk1_val = (Select Min(#tmpPCCostCodes.tk1_val) From #tmpPCCostCodes
	               Where #stt_fringes.idtimecard_header = #tmpPCCostCodes.idtimecard_header)
	From #stt_fringes 
	WHERE #stt_fringes.tk1_val_fringe IS NULL;


	INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		gross.tk1_val AS tk1_val_pcg,
		ISNULL(cgo.tk1_val,'') AS tk1_val_cgo, 
		tcb.tk1_val AS tk1_val_tcf, 
		tcb.tk1_val_fringe AS tk1_val_fringe_tcf, 
		coh.overhead_type
	FROM #stt_fringes zz
	INNER JOIN CapsPay.Tc_Fringe tcb 
	    ON tcb.Tc_Fringe_Id = zz.idtc_fringe 
	    AND tcb.Is_Deleted = 0
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line 
		--AND fl.Is_Deleted = 0
		/*removed is_deleted=0, because used fringe lines deleted */
	JOIN CapsPay.Tc_Timecard_Gross gross ON zz.idTimecard_header = gross.Timecard_Header_Id
		AND gross.Is_Deleted = 0
	JOIN CapsPay.cc_overhead_type coh ON coh.Eor_Id = zz.ideor
		AND coh.overhead_type = fl.overhead_type
		AND coh.Is_Deleted = 0
	JOIN CapsPay.cc_cost_group_overhead cgo 
		   ON cgo.Eor_Id = zz.ideor 
		   AND cgo.Cost_Group_Id = zz.idcost_group
		   AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
		   AND cgo.Is_Deleted = 0
	JOIN CapsPay.cc_cost_code cc ON zz.ideor = cc.Eor_Id AND cc.Is_Deleted = 0 
		   AND cc.tk1_val = ISNULL(zz.tk1_val,'')
	JOIN CapsPay.cc_cost_group_detail cgd ON cgd.Cost_Group_Id = cgo.Cost_Group_Id AND cgd.Is_Deleted = 0
		   AND cgo.Cat_Type_Id = cgd.Cat_Type_Id AND cgo.Is_Deleted = 0
		   AND cc.Cost_Code_Id = cgd.Cost_Code_Id 
	WHERE tcb.Is_Deleted = 0;
	
	INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		expense.tk1_val AS tk1_val_pcg,
		ISNULL(cgo.tk1_val,'') AS tk1_val_cgo, 
		tcb.tk1_val AS tk1_val_tcf, 
		tcb.tk1_val_fringe AS tk1_val_fringe_tcf, 
		coh.overhead_type
	FROM #stt_fringes zz
	INNER JOIN CapsPay.Tc_Fringe tcb 
	    ON tcb.Tc_Fringe_Id = zz.idtc_fringe 
	    AND tcb.Is_Deleted = 0
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line 
		--AND fl.Is_Deleted = 0
		/*removed is_deleted=0, because used fringe lines deleted */
	JOIN CapsPay.Tc_Expense expense ON zz.idTimecard_header = expense.Timecard_Header_Id
		AND expense.Is_Deleted = 0
	JOIN CapsPay.cc_overhead_type coh ON coh.Eor_Id = zz.ideor
		AND coh.overhead_type = fl.overhead_type
		AND coh.Is_Deleted = 0
	JOIN CapsPay.cc_cost_group_overhead cgo 
		   ON cgo.Eor_Id = zz.ideor 
		   AND cgo.Cost_Group_Id = zz.idcost_group
		   AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
		   AND cgo.Is_Deleted = 0
	JOIN CapsPay.cc_cost_code cc ON zz.ideor = cc.Eor_Id AND cc.Is_Deleted = 0 
		   AND cc.tk1_val = ISNULL(zz.tk1_val,'')
	JOIN CapsPay.cc_cost_group_detail cgd ON cgd.Cost_Group_Id = cgo.Cost_Group_Id AND cgd.Is_Deleted = 0
		   AND cgo.Cat_Type_Id = cgd.Cat_Type_Id AND cgo.Is_Deleted = 0
		   AND cc.Cost_Code_Id = cgd.Cost_Code_Id 
	WHERE tcb.Is_Deleted = 0;

		INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		other.tk1_val AS tk1_val_pcg,
		ISNULL(cgo.tk1_val,'') AS tk1_val_cgo, 
		tcb.tk1_val AS tk1_val_tcf, 
		tcb.tk1_val_fringe AS tk1_val_fringe_tcf, 
		coh.overhead_type
	FROM #stt_fringes zz
	INNER JOIN CapsPay.Tc_Fringe tcb 
	    ON tcb.Tc_Fringe_Id = zz.idtc_fringe 
	    AND tcb.Is_Deleted = 0
	JOIN CapsPay.fr_fringe_line fl ON fl.fr_Fringe_Line_Id  = zz.idfr_fringe_line 
		--AND fl.Is_Deleted = 0
		/*removed is_deleted=0, because used fringe lines deleted */
	JOIN CapsPay.Tc_Other_Pay other ON zz.idTimecard_header = other.Timecard_Header_Id
		AND other.Is_Deleted = 0
	JOIN CapsPay.cc_overhead_type coh ON coh.Eor_Id = zz.ideor
		AND coh.overhead_type = fl.overhead_type
		AND coh.Is_Deleted = 0
	JOIN CapsPay.cc_cost_group_overhead cgo 
		   ON cgo.Eor_Id = zz.ideor 
		   AND cgo.Cost_Group_Id = zz.idcost_group
		   AND coh.Overhead_Type_Id = cgo.Overhead_Type_Id
		   AND cgo.Is_Deleted = 0
	JOIN CapsPay.cc_cost_code cc ON zz.ideor = cc.Eor_Id AND cc.Is_Deleted = 0 
		   AND cc.tk1_val = ISNULL(zz.tk1_val,'')
	JOIN CapsPay.cc_cost_group_detail cgd ON cgd.Cost_Group_Id = cgo.Cost_Group_Id AND cgd.Is_Deleted = 0
		   AND cgo.Cat_Type_Id = cgd.Cat_Type_Id AND cgo.Is_Deleted = 0
		   AND cc.Cost_Code_Id = cgd.Cost_Code_Id 
	WHERE tcb.Is_Deleted = 0;
	
	UPDATE #stt_fringes	
	SET tk1_val_fringe = #tmpNullFringeCostCodes.tk1_val_cgo
	From #stt_fringes JOIN #tmpNullFringeCostCodes ON #stt_fringes.idtc_fringe = #tmpNullFringeCostCodes.idtc_fringe
	WHERE #stt_fringes.tk1_val_fringe IS NULL;

	ALTER TABLE #stt_fringes DROP COLUMN  idcat_type2;

	INSERT INTO #tmpFringeCostCodes
	SELECT DISTINCT idfr_fringe_type, idBatch, tk1_val_fringe
		FROM  #stt_fringes
	WHERE tk1_val_fringe IS NOT NULL;

	UPDATE #stt_fringes
	SET tk1_val_fringe = #tmpFringeCostCodes.tk1_val_fringe
	FROM #stt_fringes JOIN #tmpFringeCostCodes
	ON #stt_fringes.idBatch = #tmpFringeCostCodes.idBatch 
	AND #stt_fringes.idfr_fringe_type = #tmpFringeCostCodes.idfr_fringe_type
	WHERE ISNULL(#stt_fringes.tk1_val_fringe, '') = '';

INSERT INTO #tmpFringes
SELECT DISTINCT fr.fringe_code, 
	fr.fringe_description, 
	fl.Fr_Fringe_Line_Id AS idfr_fringe_line, 
	f.idfr_fringe_rule, 
	fl.Fr_Fringe_Type_Id AS idfr_fringe_type, 
	fl.pay_type_code, 
	f.effective_date, 
	fd.expiry_date, 
	fd.amount
 FROM #stt_fringes f
 JOIN CapsPay.fr_fringe_line fl 
	ON f.idfr_fringe_line = fl.Fr_Fringe_Line_Id
 JOIN CapsPay.fr_fringe_line_detail fd ON fl.Fr_Fringe_Line_Id  = fd.Fr_Fringe_Line_Id
	--AND fl.Is_Deleted = 0
	/*removed is_deleted=0, because used fringe lines deleted */
	AND fd.Is_Deleted = 0
	AND f.effective_date = fd.effective_date
 JOIN CapsPay.fr_fringe_rule fr ON fl.Fr_Fringe_Rule_Id = fr.Fr_Fringe_Rule_Id
	AND fr.Is_Deleted = 0
AND fl.Is_Deleted = 0 AND fd.Is_Deleted = 0 -- WHERE fr.idfr_fringe_rule = 339 -- 622

INSERT INTO #tmpMultiFringeCodes
SELECT pay_type_code, idfr_fringe_rule, COUNT(*) AS cnt
FROM #tmpFringes
GROUP BY pay_type_code, idfr_fringe_rule
HAVING COUNT(*) > 1;

INSERT INTO #tmpRateGroup
SELECT #tmpFringes.*
FROM #tmpFringes JOIN #tmpMultiFringeCodes ON #tmpFringes.pay_type_code = #tmpMultiFringeCodes.pay_type_code
	AND #tmpFringes.idfr_fringe_rule = #tmpMultiFringeCodes.idfr_fringe_rule;

UPDATE #stt_fringes
SET rate_group = f.fringe_rate
FROM #stt_fringes f
JOIN #tmpRateGroup rg ON f.idfr_fringe_rule = rg.idfr_fringe_rule
AND f.idfr_fringe_line = rg.idfr_fringe_line
AND f.effective_date = rg.effective_date

INSERT INTO #tmpRateGroupByPayCard
SELECT DISTINCT idpay_card, rate_group
FROM #stt_fringes 
WHERE rate_group IS NOT NULL;

UPDATE #stt_fringes
SET rate_group = pc.rate_group
FROM #stt_fringes f
	JOIN #tmpRateGroupByPayCard pc ON f.idpay_card = pc.idpay_card
WHERE f.rate_group IS NULL;

UPDATE #stt_fringes
SET rate_group = fringe_rate
WHERE rate_group IS NULL;


	IF OBJECT_ID('tempdb..#tmpPCCostCodes') IS NOT NULL
	   DROP TABLE #tmpPCCostCodes
	
	IF OBJECT_ID('tempdb..#tmpNullFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpNullFringeCostCodes
	
	IF OBJECT_ID('tempdb..#tmpFringeCostCodes') IS NOT NULL
	   DROP TABLE #tmpFringeCostCodes  

	IF OBJECT_ID('tempdb..#tmpFringes') IS NOT NULL
	   DROP TABLE #tmpFringes

	IF OBJECT_ID('tempdb..#tmpMultiFringeCodes') IS NOT NULL
	   DROP TABLE #tmpMultiFringeCodes

	IF OBJECT_ID('tempdb..#tmpRateGroup') IS NOT NULL
	   DROP TABLE #tmpRateGroup

	IF OBJECT_ID('tempdb..#tmpRateGroupByPayCard') IS NOT NULL
	   DROP TABLE #tmpRateGroupByPayCard

	IF OBJECT_ID('tempdb..#tmp_client_id2') IS NOT NULL
	   DROP TABLE #tmp_client_id2;

	IF OBJECT_ID('tempdb..#tmp_project_id2') IS NOT NULL
	   DROP TABLE #tmp_project_id2;

------------------------rp_stt_fringes_v2 end--------------------------------------------------------------------
-------------------------rp_stt_batch_billings start-------------------------------------------------------------      

		  IF OBJECT_ID('tempdb..#tmp_Client_Id4') IS NOT NULL
            DROP TABLE #tmp_client_id4

          IF OBJECT_ID('tempdb..#tmp_project_Id4') IS NOT NULL
            DROP TABLE #tmp_project_id4

          CREATE TABLE #tmp_client_id4
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id4 Select '
                   + REPLACE(@pClient_from, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          CREATE TABLE #tmp_project_id4
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id4 Select '
                   + REPLACE(@pProject_from, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql
	  IF @pInvoiceGroup_to IS NULL SET @pInvoiceGroup_to = @pInvoiceGroup_from;
	  IF @pInvoice_to IS NULL SET @pInvoice_to = @pInvoice_from;
	  IF @pBatch_to IS NULL SET @pBatch_to = @pBatch_from;
      INSERT INTO #stt_batch_billings
                  (idbatch_billing,
                   idinvoice_group,
                   idbatch,
                   idinvoice,
                   invoice_num,
                   invoice_date,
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
                   idfee_type,
                   fee_type,
                   fee_description,
                   idoverhead_type,
                   work_date,
                   billing_description,
                   amount,
                   ideor,
                   eor_corp_code,
                   eor_corp_name,
                   idoffice,
                   process_center_name,
                   office_process_center_name,
                   office_addr_line_1,
                   office_addr_line_2,
                   office_addr_city,
                   office_addr_state,
                   office_addr_zip,
                   office_addr_country,
                   office_phone,
                   idclient,
                   client_name,
                   idproject,
                   proj_name,
                   job_number,
                   idclient_prod_job_num,
                   is_checks_printed,
                   is_sent_to_accounting)
      SELECT     Pa_Batch_Billing.batch_billing_id,
                 Pr_Invoice_Group.invoice_group_id,
                 Pa_Batch.batch_id,
                 Pr_Invoice.invoice_id,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 Pa_Batch_Billing.tk1_val,
                 Pa_Batch_Billing.tk2_val,
                 Pa_Batch_Billing.tk3_val,
                 Pa_Batch_Billing.tk4_val,
                 Pa_Batch_Billing.tk5_val,
                 Pa_Batch_Billing.tk6_val,
                 Pa_Batch_Billing.tk7_val,
                 Pa_Batch_Billing.tk8_val,
                 Pa_Batch_Billing.tk9_val,
                 Pa_Batch_Billing.tk10_val,
                 Pa_Batch_Billing.fee_type_id,
                 Cf_Fee_Type.fee_type,
                 Cf_Fee_Type.description AS fee_description,
                 Cf_Fee_Type.overhead_type_id AS overhead_type_id,
                 Pa_Batch.work_start_date AS work_date,
                 Pa_Batch_Billing.description AS billing_description,
                 Pa_Batch_Billing.amount AS amount,
                 Pr_Invoice_Group.eor_id,
                 Aa_Eor.corp_code AS eor_corp_code,
                 Aa_Eor.corp_name AS eor_corp_name,
                 Pr_Invoice_Group.office_id,
                 Ax_Office.process_center_name,
                 Ax_Office.process_center_name AS office_process_center_name,
                 Ax_Office.addr_line_1 AS office_addr_line_1,
                 Ax_Office.addr_line_2 AS office_addr_line_2,
                 Ax_Office.addr_city AS office_addr_city,
                 Ax_Office.addr_state AS office_addr_state,
                 Ax_Office.addr_zip AS office_addr_zip,
                 Ax_Office.addr_country AS office_addr_country,
                 Ax_Office.phone AS office_phone,
                 Pr_Invoice_Group.client_id,
                 Cl_Client.client_name,
                 Pr_Invoice_Group.project_id,
                 Cl_Project.proj_name,
                 Cl_Project.job_number,
                 Pa_Batch.client_prod_job_num_id,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting
      FROM       Pa_Batch
      INNER JOIN Pa_Batch_Billing ON Pa_Batch.batch_id = Pa_Batch_Billing.batch_id
                                     AND Pa_Batch.is_deleted = 0
                                     AND Pa_Batch_Billing.is_deleted = 0
      INNER JOIN Pr_Invoice ON Pa_Batch.invoice_id = Pr_Invoice.invoice_id
                               AND Pr_Invoice.is_deleted = 0
      INNER JOIN Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                     AND Pr_Invoice_Group.is_deleted = 0
      INNER JOIN Cf_Fee_Type ON Pa_Batch_Billing.fee_type_id = Cf_Fee_Type.fee_type_id
      INNER JOIN Aa_Eor ON Aa_Eor.eor_id = Pr_Invoice_Group.eor_id
      LEFT JOIN  Ax_Office ON Ax_Office.Office_Id = Pr_Invoice_Group.Invoice_Office_Id
      INNER JOIN Cl_Project ON Pa_Batch.project_id = Cl_Project.project_id
      INNER JOIN Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
      WHERE      (Aa_Eor.eor_id = @peor)
                 AND (@pInvoiceGroup_from IS NULL
                       OR (Pr_Invoice_Group.invoice_group_id >= @pInvoiceGroup_from
                           AND Pr_Invoice_Group.invoice_group_id <= @pInvoiceGroup_to))
                 AND (@P_Invoice_Id_From IS NULL
                       OR (Pr_Invoice.invoice_id >= @P_Invoice_Id_From
                           AND Pr_Invoice.invoice_id <= @P_Invoice_Id_To))
                 AND (@pInvoice_from IS NULL
                       OR (Pr_Invoice.invoice_num >= @pInvoice_from
                           AND Pr_Invoice.invoice_num <= @pInvoice_to))
                 AND (@pBatch_from IS NULL
                       OR (Pa_Batch.batch_id >= @pBatch_from
                           AND Pa_Batch.batch_id <= @pBatch_to))
                 AND (@pInvoiceDate_from IS NULL
                       OR (Pr_Invoice_Group.pay_date >= @pInvoiceDate_from
                           AND Pr_Invoice_Group.pay_date <= @pInvoiceDate_to))
                 AND (@pOffice IS NULL
                       OR (Pr_Invoice_Group.Invoice_Office_Id >= @pOffice
                           AND Pr_Invoice_Group.Invoice_Office_Id <= @pOffice))
                 AND (@P_Process_Center_Name_From IS NULL
                       OR (Ax_Office.process_center_name >= @P_Process_Center_Name_From
                           AND Ax_Office.process_center_name <= @P_Process_Center_Name_To))
                            AND (@pClient_from IS NULL
                                  OR (Cl_Client.client_id IN (SELECT *
                                                       FROM   #tmp_client_id4)))
                            AND (@pProject_from IS NULL
                                  OR (Cl_Project.project_id IN (SELECT *
                                                          FROM   #tmp_project_id4)))
                 AND (Pr_Invoice_Group.is_sent_to_accounting = 1
                       OR ((@pInvoiceGroup_from IS NOT NULL
                            AND @pInvoiceGroup_from = @pInvoiceGroup_to)
                            OR (@pInvoice_from IS NOT NULL
                                AND @pInvoice_from = @pInvoice_to)
                            OR (@pBatch_from IS NOT NULL
                                AND @pBatch_from = @pBatch_to)))

  		  IF OBJECT_ID('tempdb..#tmp_Client_Id2') IS NOT NULL
            DROP TABLE #tmp_client_id2

          IF OBJECT_ID('tempdb..#tmp_project_Id2') IS NOT NULL
            DROP TABLE #tmp_project_id2
---------------------------rp_stt_batch_billings end-------------------------------------------------------------------------
      
	    IF OBJECT_ID('tempdb..#stt_earnings2') IS NOT NULL
            DROP TABLE   #stt_earnings2;

        CREATE TABLE #stt_earnings2
            (
              ideor BIGINT,
              idcost_group BIGINT,
              tk1_val VARCHAR(50)
            );
	
        INSERT  #stt_earnings2
                SELECT DISTINCT
                        #stt_earnings.ideor,
                        #stt_earnings.idcost_group,
                        ISNULL(tk1_val, '') AS tk1_val
                FROM    #stt_earnings;
   
        IF OBJECT_ID('tempdb..#stt_billings2') IS NOT NULL
            DROP TABLE   #stt_billings2;

        CREATE TABLE #stt_billings2
            (
              ideor BIGINT,
              idcost_group BIGINT,
              tk1_val VARCHAR(50)
            );
	
        INSERT  #stt_billings2
                SELECT DISTINCT
                        b.ideor,
                        cl.cost_group_id as idCost_group,
                        ISNULL(tk1_val, '') AS tk1_val
                FROM    #stt_billings b
                        INNER JOIN CapsPay.cl_client cl ON b.idclient = cl.Client_Id;
		
        IF OBJECT_ID('tempdb..#stt_fringes2') IS NOT NULL
            DROP TABLE   #stt_fringes2;

        CREATE TABLE #stt_fringes2
            (
              ideor BIGINT,
              idcost_group BIGINT,
              tk1_val VARCHAR(50)
            );
	
        INSERT  #stt_fringes2
                SELECT DISTINCT
                        b.ideor,
                        cl.cost_group_id as idcost_group,
                        ISNULL(tk1_val, '') AS tk1_val
                FROM    #stt_fringes b
                        INNER JOIN CapsPay.cl_client cl ON b.idclient = cl.Client_Id;
		
        IF OBJECT_ID('tempdb..#stt_batch_billings2') IS NOT NULL
            DROP TABLE   #stt_batch_billings2;

        CREATE TABLE #stt_batch_billings2
            (
              ideor BIGINT,
              idcost_group BIGINT,
              tk1_val VARCHAR(50)
            );
	
        INSERT  #stt_batch_billings2
                SELECT DISTINCT
                        b.ideor,
                        cl.cost_group_id as idcost_group,
                        ISNULL(tk1_val, '') AS tk1_val
                FROM    #stt_batch_billings b
                        INNER JOIN CapsPay.Cl_Client cl ON b.idclient = cl.Client_Id;

		 ;with cte as (
	select * from #stt_earnings2
	union 
	select * from #stt_billings2
	union 
	select * from #stt_fringes2
	union 
	select * from #stt_batch_billings2)
			SELECT  cc_cost_code.eor_id as ideor,
                                            cc_cost_code.cost_code_id as idcost_code,
                                            cc_cost_code.tk1_val,
                                            cc_cost_code.tk2_val,
                                            cc_cost_code.tk3_val,
                                            cc_cost_code.tk4_val,
                                            cc_cost_code.tk5_val,
                                            cc_cost_code.tk6_val,
                                            cc_cost_code.tk7_val,
                                            cc_cost_code.tk8_val,
                                            cc_cost_code.tk9_val,
                                            cc_cost_code.tk10_val,
                                            cc_cost_code.acct_type AS cost_code_acct_type,
                                            cc_cost_code.description AS cost_code_description,
                                            cc_cost_group_detail.description AS cost_group_detail_description,
                                            cc_cost_group.Cost_group_Id as idCost_group,
                                            cc_cost_group.cost_group,
                                            cc_cost_group.description AS cost_group_description,
                                            cc_cat_type.cat_type_id as idCat_type,
                                            cc_cat_type.cat_type,
                                            cc_cat_type.description AS cat_type_description INTO #t
                                    FROM    cte AS stt
                                            INNER JOIN [CapsPay].cc_cost_group ON stt.idcost_group = cc_cost_group.Cost_group_Id
                                                              AND stt.idEor = cc_cost_group.eor_id
                                            INNER JOIN [CapsPay].cc_cost_group_detail ON cc_cost_group_detail.cost_group_id = cc_cost_group.Cost_group_id
                                                              AND cc_cost_group_detail.is_deleted = 0
                                                              AND cc_cost_group.is_deleted = 0
                                            INNER JOIN [CapsPay].cc_cost_code ON cc_cost_code.cost_code_id = cc_cost_group_detail.cost_code_id
                                                              AND cc_cost_code.eor_id = cc_cost_group.eor_id
                                                              AND cc_cost_code.is_deleted = 0
                                                              AND ISNULL(cc_cost_code.tk1_val, '') = stt.tk1_val
                                                              AND cc_cost_code.acct_type = cc_cost_group.acct_type
                                            INNER JOIN [CapsPay].cc_cat_type ON cc_cat_type.cat_type_id = cc_cost_group_detail.cat_type_id
                                                              AND cc_cat_type.eor_id = cc_cost_group.eor_id
                                                              AND cc_cat_type.is_deleted = 0
                                    WHERE   ( ISNULL(@peor, '') = ''
                                              OR @peor = cc_cost_group.eor_id
                                            )
			
        INSERT  INTO #tWorking
                ( record_type,
                  aggregateby,
                  idpay_card_gross,
                  idpay_card,
                  is_negative_adjustment,
                  idInvoice,
                  idtimecard_billing,
                  idtimecard_header,
                  idtimecard_day,
                  idpay_sheet,
                  idtc_fringe,
                  idinvoice_group,
                  idBatch,
                  invoice_number,
                  idClient,
                  client_name,
                  TK1_name,
                  TK2_name,
                  TK3_name,
                  TK4_name,
                  TK5_name,
                  TK6_name,
                  TK7_name,
                  TK8_name,
                  TK9_name,
                  TK10_name,
                  project_name,
                  idProject,
                  invoice_date,
                  work_date,
                  work_state,
                  min_aggregateby_work_date,
                  max_aggregateby_work_date,
                  work_date_first,
                  work_date_last,
                  cost_code,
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
                  idscheduleoccupation,
                  occupation,

	-- idunionlocal,
                  union_name,
                  is_corp,
                  idEor_employee,
                  employee_name,
                  social_security,
                  regular_unit,
                  regular_amount,
                  overtime_unit,
                  overtime_amount,
                  other_unit,
                  other_amount,
                  reimbursable_unit,
                  reimbursable_amount,
                  fica,
                  medicare,
                  fui,
                  sui,
                  wc,
                  other_tax,
                  phw,
                  vacation,
                  vacation_paid,
                  holiday,
                  holiday_paid,
                  other2,
                  handling_fee,
                  ccattype,
                  ccatdesc,
                  cpono,
                  ccustprdno,
                  cprddesc,
                  ccostdesc,
                  cempyco,
                  cfedid,
                  process_center_name,
                  pc_addr_line_1,
                  pc_addr_line_2,
                  pc_addr_city,
                  pc_addr_state,
                  pc_addr_zip,
                  pc_country,
                  pc_phone
                )
                SELECT  'Earnings' AS record_type,
                        ( CASE WHEN @pAggregateBy = 'Invoice'
                               THEN CONVERT(VARCHAR, e.invoice_num)
                               WHEN @pAggregateBy = 'Job' THEN e.proj_name
                               WHEN @pAggregateBy = 'Employee'
                               THEN CONVERT(VARCHAR, e.ideor_employee)
                               ELSE CONVERT(VARCHAR, e.invoice_num)
                          END ) AS aggregateby,
                        e.idpay_card_gross,
                        e.idpay_card,
                        e.is_negative_adjustment,
                        e.idinvoice,
                        NULL AS idtimecard_billing,
                        e.idtimecard_header AS idtimecard_header,
                        e.idtimecard_day AS idtimecard_day,
                        e.idpay_sheet AS idpay_sheet,
                        NULL AS idtc_fringe,
                        e.idinvoice_group,
                        e.idbatch,
                        e.invoice_num AS invoice_number,
                        e.idclient,
                        e.client_name,
                        ( CASE WHEN su_tracking_key_set.TK1_name IS NULL
                                    OR su_tracking_key_set.TK1_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK1_name
                          END ) AS TK1_name,
                        ( CASE WHEN su_tracking_key_set.TK2_name IS NULL
                                    OR su_tracking_key_set.TK2_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK2_name
                          END ) AS TK2_name,
                        ( CASE WHEN su_tracking_key_set.TK3_name IS NULL
                                    OR su_tracking_key_set.TK3_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK3_name
                          END ) AS TK3_name,
                        ( CASE WHEN su_tracking_key_set.TK4_name IS NULL
                                    OR su_tracking_key_set.TK4_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK4_name
                          END ) AS TK4_name,
                        ( CASE WHEN su_tracking_key_set.TK5_name IS NULL
                                    OR su_tracking_key_set.TK5_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK5_name
                          END ) AS TK5_name,
                        ( CASE WHEN su_tracking_key_set.TK6_name IS NULL
                                    OR su_tracking_key_set.TK6_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK6_name
                          END ) AS TK6_name,
                        ( CASE WHEN su_tracking_key_set.TK7_name IS NULL
                                    OR su_tracking_key_set.TK7_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK7_name
                          END ) AS TK7_name,
                        ( CASE WHEN su_tracking_key_set.TK8_name IS NULL
                                    OR su_tracking_key_set.TK8_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK8_name
                          END ) AS TK8_name,
                        ( CASE WHEN su_tracking_key_set.TK9_name IS NULL
                                    OR su_tracking_key_set.TK9_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK9_name
                          END ) AS TK9_name,
                        ( CASE WHEN su_tracking_key_set.TK10_name IS NULL
                                    OR su_tracking_key_set.TK10_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK10_name
                          END ) AS TK10_name,
                        e.proj_name AS project_name,
                        e.idproject,
                        e.invoice_date,
                        e.work_start_date AS work_date,
                        e.work_state AS work_state,
                        NULL AS min_aggregateby_work_date,
                        NULL AS max_aggregateby_work_date,
                        NULL AS work_date_first,
                        NULL AS work_date_last,
                        ( CASE WHEN ISNULL(e.tk1_val, '') = '' THEN ''
                               ELSE ISNULL(e.tk1_val, '')
                          END )
                        + ( CASE WHEN ISNULL(e.tk2_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk2_val, '')
                            END )
                        + ( CASE WHEN ISNULL(e.tk3_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk3_val, '')
                            END )
                        + ( CASE WHEN ISNULL(e.tk4_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk4_val, '')
                            END )
                        + ( CASE WHEN ISNULL(e.tk5_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk5_val, '')
                            END )
                        + ( CASE WHEN ISNULL(e.tk6_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk6_val, '')
                            END )
                        + ( CASE WHEN ISNULL(e.tk7_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk7_val, '')
                            END )
                        + ( CASE WHEN ISNULL(e.tk8_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk8_val, '')
                            END )
                        + ( CASE WHEN ISNULL(e.tk9_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk9_val, '')
                            END )
                        + ( CASE WHEN ISNULL(e.tk10_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(e.tk10_val, '')
                            END ) AS cost_code,
                        ISNULL(e.tk1_val, '') AS tk1_val,
                        ISNULL(e.tk2_val, '') AS tk2_val,
                        ISNULL(e.tk3_val, '') AS tk3_val,
                        ISNULL(e.tk4_val, '') AS tk4_val,
                        ISNULL(e.tk5_val, '') AS tk5_val,
                        ISNULL(e.tk6_val, '') AS tk6_val,
                        ISNULL(e.tk7_val, '') AS tk7_val,
                        ISNULL(e.tk8_val, '') AS tk8_val,
                        ISNULL(e.tk9_val, '') AS tk9_val,
                        ISNULL(e.tk10_val, '') AS tk10_val,
                        '' AS tk1_val_fringe,
                        e.idscheduleoccupation,
                        cc.cost_group_detail_description AS occupation,
	--e.union_id  AS idunionlocal,
                        e.union_description AS union_name,
                        e.pay_card_is_corp AS is_corp,
                        e.ideor_employee AS ideor_employee,
                        CONCAT(e.eor_employee_last_name, ', ',
                               e.eor_employee_first_name, ' ',
                               e.eor_employee_middle_initial) AS employee_name,
                        ( CASE WHEN LEN(e.eor_employee_ssn) = 9
                               THEN CONCAT('xxx-xx-',
                                           RIGHT(e.eor_employee_ssn, 4))
                               ELSE e.eor_employee_ssn
                          END ) AS social_security,
                        ( CASE WHEN e.pay_type_is_regular_pay = 1
                                    AND ISNULL(e.pay_type_is_vacation, 0) <> 1
                                    AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                               THEN e.pay_units
                               ELSE 0
                          END ) AS regular_unit,
                        ( CASE WHEN e.pay_type_is_regular_pay = 1
                                    AND ISNULL(e.pay_type_is_vacation, 0) <> 1
                                    AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                               THEN e.pay_amount
                               ELSE 0
                          END ) AS regular_amount,
                        ( CASE WHEN e.pay_type_is_overtime_pay = 1
                                    AND ISNULL(e.pay_type_is_vacation, 0) <> 1
                                    AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                               THEN e.pay_units
                               ELSE 0
                          END ) AS overtime_unit,
                        ( CASE WHEN e.pay_type_is_overtime_pay = 1
                                    AND ISNULL(e.pay_type_is_vacation, 0) <> 1
                                    AND ISNULL(e.pay_type_is_holiday, 0) <> 1
                               THEN e.pay_amount
                               ELSE 0
                          END ) AS overtime_amount,
                        ( CASE WHEN 1 NOT IN ( e.pay_type_is_regular_pay,
                                               e.pay_type_is_overtime_pay,
                                               e.pay_type_is_vacation,
                                               e.pay_type_is_holiday,
                                               e.pay_type_is_expense )
                               THEN e.pay_units
                               ELSE 0
                          END ) AS other_unit,
                        ( CASE WHEN 1 NOT IN ( e.pay_type_is_regular_pay,
                                               e.pay_type_is_overtime_pay,
                                               e.pay_type_is_vacation,
                                               e.pay_type_is_holiday,
                                               e.pay_type_is_expense )
                               THEN e.pay_amount
                               ELSE 0
                          END ) AS other_unit,
                        ( CASE WHEN e.pay_type_is_expense = 1 THEN e.pay_units
                               ELSE 0
                          END ) AS reimbursable_unit,
                        ( CASE WHEN e.pay_type_is_expense = 1
                               THEN e.pay_amount
                               ELSE 0
                          END ) AS reimbursable_amount,
                        NULL AS fica,
                        NULL AS medicare,
                        NULL AS fui,
                        NULL AS sui,
                        NULL AS wc,
                        NULL AS other_tax,
                        NULL AS phw,
                        ( CASE WHEN e.pay_type_is_vacation = 1
                               THEN e.pay_amount
                               ELSE 0
                          END ) AS vacation,
                        NULL AS vacation_paid,
                        ( CASE WHEN e.pay_type_is_holiday = 1
                               THEN e.pay_amount
                               ELSE 0
                          END ) AS holiday,
                        NULL AS holiday_paid,
                        NULL AS other2,
                        NULL AS handling_fee,
                        ISNULL(cc.cat_type, '') AS ccattype,
                        cc.cat_type_description AS ccatdesc,
                        e.job_number AS cpono,
                        ISNULL(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
                        ISNULL(cl_client_prod_job_num.description, '') AS cprddesc,
                        cc.cost_group_detail_description AS ccostdesc,
                        e.eor_loan_out_corp_name AS cempyco,
                        e.eor_loan_out_corp_fed_id AS cfedid,
                        e.office_process_center_name AS process_center_name,
                        e.office_addr_line_1 AS pc_addr_line_1,
                        e.office_addr_line_2 AS pc_addr_line_2,
                        e.office_addr_city AS pc_addr_city,
                        e.office_addr_state AS pc_addr_state,
                        e.office_addr_zip AS pc_addr_zip,
                        e.office_addr_country AS pc_country,
                        e.office_phone AS pc_phone
                FROM    #stt_earnings e
                        LEFT JOIN [CapsPay].ps_pay_sheet ON ps_pay_sheet.pay_sheet_id = e.idpay_sheet
                                                  AND ps_pay_sheet.is_deleted = 0
                        LEFT JOIN [CapsPay].eo_eor_employee_address ON eo_eor_employee_address.eor_employee_address_id = ps_pay_sheet.eor_employee_address_res_id
                                                             AND eo_eor_employee_address.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_client ON cl_client.Client_Id = e.idclient
                                               AND cl_client.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_project ON cl_project.Project_Id = e.idproject
                                                AND cl_project.is_deleted = 0		
                        LEFT JOIN  #t cc ON cc.ideor = e.ideor
                                          AND cc.idcost_group = ISNULL(cl_client.cost_group_id, cl_project.cost_group_id)
                                          AND ISNULL(cc.tk1_val, '') = ISNULL(e.tk1_val,'')
                        LEFT JOIN [CapsPay].cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_id = cl_project.client_prod_job_num_id
                                                            AND cl_client_prod_job_num.Client_Id = cl_client.Client_Id
                                                            AND cl_client_prod_job_num.is_deleted = 0
                        LEFT JOIN [CapsPay].su_tracking_key_set ON su_tracking_key_set.Tracking_key_set_id = ISNULL(cl_project.Tracking_key_set_id, cl_client.Tracking_key_set_id)
                                                         AND su_tracking_key_set.is_deleted = 0
                WHERE   ( ISNULL(@peor, '') = ''
                          OR @peor = e.ideor
                        )
                        AND ( ISNULL(@pInvoiceDate_from, '') = ''
                              OR @pInvoiceDate_from <= e.invoice_date
                            )
                        AND ( ISNULL(@pInvoiceDate_to, '') = ''
                              OR @pInvoiceDate_to >= e.invoice_date
                            )
                        AND ( ISNULL(@pWorkState, '') = ''
                              OR @pWorkState = e.work_state
                            )
                        AND ( ISNULL(@pResState, '') = ''
                              OR @pResState = eo_eor_employee_address.state
                            )
                        AND ( ISNULL(@pWorkDate_from, '') = ''
                              OR @pWorkDate_from <= e.work_start_date
                            )
                        AND ( ISNULL(@pWorkDate_to, '') = ''
                              OR @pWorkDate_to >= e.work_start_date
                            );

        SELECT TOP 0
                *
        INTO    #tWorkingEarnings
        FROM    #tWorking;
        SELECT TOP 0
                *
        INTO    #tWorkingEarningsClone
        FROM    #tWorking;
        INSERT  INTO #tWorkingEarnings
                SELECT  *
                FROM    #tWorking;

        INSERT  INTO #tWorkingEarningsClone
                SELECT  *
                FROM    #tWorking;

        INSERT  INTO #tWorking
                ( record_type,
                  aggregateby,
                  idpay_card_gross,
                  idpay_card,
                  idInvoice,
                  idtimecard_billing,
                  idtimecard_header,
                  idtimecard_day,
                  idpay_sheet,
                  idtc_fringe,
                  idinvoice_group,
                  idBatch,
                  invoice_number,
                  idClient,
                  client_name,
                  TK1_name,
                  TK2_name,
                  TK3_name,
                  TK4_name,
                  TK5_name,
                  TK6_name,
                  TK7_name,
                  TK8_name,
                  TK9_name,
                  TK10_name,
                  project_name,
                  idProject,
                  invoice_date,
                  work_date,
                  work_state,
                  min_aggregateby_work_date,
                  max_aggregateby_work_date,
                  work_date_first,
                  work_date_last,
                  cost_code,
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
                  idscheduleoccupation,
                  occupation,
                  idunionlocal,
                  union_name,
                  is_corp,
                  idEor_employee,
                  employee_name,
                  social_security,
                  regular_unit,
                  regular_amount,
                  overtime_unit,
                  overtime_amount,
                  other_unit,
                  other_amount,
                  reimbursable_unit,
                  reimbursable_amount,
                  fica,
                  medicare,
                  fui,
                  sui,
                  wc,
                  other_tax,
                  phw,
                  vacation,
                  vacation_paid,
                  holiday,
                  holiday_paid,
                  other2,
                  handling_fee,
                  ccattype,
                  ccatdesc,
                  cpono,
                  ccustprdno,
                  cprddesc,
                  ccostdesc,
                  cempyco,
                  cfedid,
                  process_center_name,
                  pc_addr_line_1,
                  pc_addr_line_2,
                  pc_addr_city,
                  pc_addr_state,
                  pc_addr_zip,
                  pc_country,
                  pc_phone
                )
                SELECT  'Billing' AS record_type,
                        ( CASE WHEN @pAggregateBy = 'Invoice'
                               THEN CONVERT(VARCHAR, b.invoice_num)
                               WHEN @pAggregateBy = 'Job' THEN b.proj_name
                               WHEN @pAggregateBy = 'Employee'
                               THEN CONVERT(VARCHAR, b.ideor_employee)
                               ELSE CONVERT(VARCHAR, b.invoice_num)
                          END ) AS aggregateby,
                        NULL AS idpay_card_gross,
                        b.idpay_card AS idpay_card,
                        b.idinvoice,
                        b.idtimecard_billing,
                        b.idtimecard_header,
                        NULL AS idtimecard_day,
                        b.idpay_sheet,
                        NULL AS idtc_fringe,
                        b.idinvoice_group,
                        b.idbatch,
                        b.invoice_num AS invoice_number,
                        b.idclient,
                        b.client_name,
                        ( CASE WHEN su_tracking_key_set.TK1_name IS NULL
                                    OR su_tracking_key_set.TK1_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK1_name
                          END ) AS TK1_name,
                        ( CASE WHEN su_tracking_key_set.TK2_name IS NULL
                                    OR su_tracking_key_set.TK2_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK2_name
                          END ) AS TK2_name,
                        ( CASE WHEN su_tracking_key_set.TK3_name IS NULL
                                    OR su_tracking_key_set.TK3_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK3_name
                          END ) AS TK3_name,
                        ( CASE WHEN su_tracking_key_set.TK4_name IS NULL
                                    OR su_tracking_key_set.TK4_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK4_name
                          END ) AS TK4_name,
                        ( CASE WHEN su_tracking_key_set.TK5_name IS NULL
                                    OR su_tracking_key_set.TK5_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK5_name
                          END ) AS TK5_name,
                        ( CASE WHEN su_tracking_key_set.TK6_name IS NULL
                                    OR su_tracking_key_set.TK6_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK6_name
                          END ) AS TK6_name,
                        ( CASE WHEN su_tracking_key_set.TK7_name IS NULL
                                    OR su_tracking_key_set.TK7_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK7_name
                          END ) AS TK7_name,
                        ( CASE WHEN su_tracking_key_set.TK8_name IS NULL
                                    OR su_tracking_key_set.TK8_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK8_name
                          END ) AS TK8_name,
                        ( CASE WHEN su_tracking_key_set.TK9_name IS NULL
                                    OR su_tracking_key_set.TK9_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK9_name
                          END ) AS TK9_name,
                        ( CASE WHEN su_tracking_key_set.TK10_name IS NULL
                                    OR su_tracking_key_set.TK10_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK10_name
                          END ) AS TK10_name,
                        b.proj_name AS project_name,
                        b.idproject,
                        b.invoice_date,
                        b.work_date AS work_date,
                        b.work_state AS work_state,
                        NULL AS min_aggregateby_work_date,
                        NULL AS max_aggregateby_work_date,
                        NULL AS work_date_first,
                        NULL AS work_date_last,
                        ( CASE WHEN ISNULL(b.tk1_val, '') = '' THEN ''
                               ELSE b.tk1_val
                          END )
                        + ( CASE WHEN ISNULL(b.tk2_val, '') = '' THEN ''
                                 ELSE '|' + b.tk2_val
                            END )
                        + ( CASE WHEN ISNULL(b.tk3_val, '') = '' THEN ''
                                 ELSE '|' + b.tk3_val
                            END )
                        + ( CASE WHEN ISNULL(b.tk4_val, '') = '' THEN ''
                                 ELSE '|' + b.tk4_val
                            END )
                        + ( CASE WHEN ISNULL(b.tk5_val, '') = '' THEN ''
                                 ELSE '|' + b.tk5_val
                            END )
                        + ( CASE WHEN ISNULL(b.tk6_val, '') = '' THEN ''
                                 ELSE '|' + b.tk6_val
                            END )
                        + ( CASE WHEN ISNULL(b.tk7_val, '') = '' THEN ''
                                 ELSE '|' + b.tk7_val
                            END )
                        + ( CASE WHEN ISNULL(b.tk8_val, '') = '' THEN ''
                                 ELSE '|' + b.tk8_val
                            END )
                        + ( CASE WHEN ISNULL(b.tk9_val, '') = '' THEN ''
                                 ELSE '|' + b.tk9_val
                            END )
                        + ( CASE WHEN ISNULL(b.tk10_val, '') = '' THEN ''
                                 ELSE '|' + b.tk10_val
                            END ) AS cost_code,
                        ISNULL(b.tk1_val, '') AS tk1_val,
                        ISNULL(b.tk2_val, '') AS tk2_val,
                        ISNULL(b.tk3_val, '') AS tk3_val,
                        ISNULL(b.tk4_val, '') AS tk4_val,
                        ISNULL(b.tk5_val, '') AS tk5_val,
                        ISNULL(b.tk6_val, '') AS tk6_val,
                        ISNULL(b.tk7_val, '') AS tk7_val,
                        ISNULL(b.tk8_val, '') AS tk8_val,
                        ISNULL(b.tk9_val, '') AS tk9_val,
                        ISNULL(b.tk10_val, '') AS tk10_val,
                        b.tk1_val_fringe AS tk1_val_fringe,
--	b.occ_description AS occupation,
                        hg_schedule_occupation.Schedule_Occupation_id as idScheduleOccupation,
--	hg_schedule_occupation.description AS occupation,
                        cc.cost_group_detail_description AS occupation,
--	b.union_description AS union_name,
                        ax_union_local.Union_Local_Id as idUnionLocal,
                        ax_union_local.description AS union_name,
                        b.pay_card_is_corp AS is_corp,
                        b.ideor_employee AS ideor_employee,
                        CONCAT(b.eor_employee_last_name ,', '
                        , b.eor_employee_first_name , ' '
                        , b.eor_employee_middle_initial) AS employee_name,
                        ( CASE WHEN LEN(b.eor_employee_ssn) = 9
                               THEN 'xxx-xx-' + RIGHT(b.eor_employee_ssn, 4)
                               ELSE b.eor_employee_ssn
                          END ) AS social_security,
                        NULL AS regular_unit,
                        NULL AS regular_amount,
                        NULL AS overtime_unit,
                        NULL AS overtime_amount,
                        NULL AS other_unit,
                        NULL AS other_unit,
                        NULL AS reimbursable_unit,
                        NULL AS reimbursable_amount,
                        b.er_fica AS fica,
                        b.er_medicare AS medicare,
                        b.er_futa AS fui,
                        b.er_suta AS sui,
                        b.wc_amount AS wc,
                        ( ( CASE WHEN tax_type_is_employer = 1
                                 THEN b.tax_amount
                                 ELSE 0
                            END ) - b.er_fica - b.er_medicare - b.er_futa
                          - b.er_suta ) AS other_tax,
                        NULL AS phw,
                        NULL AS vacation,
                        NULL AS vacation_paid,
                        NULL AS holiday,
                        NULL AS holiday_paid,
                        ( CASE WHEN b.line_type NOT IN ( 'T', 'W', 'F' )
                               THEN b.amount
                               ELSE 0
                          END ) AS other2,
                        b.fee_amount AS handling_fee,
                        ISNULL(cc.cat_type, '') AS ccattype,
                        cc.cat_type_description AS ccatdesc,
-- 	IFNULL(cc_cat_type.cat_type,'') AS ccattype,	
-- 	cc_cat_type.description AS ccatdesc,
                        b.job_number AS cpono,
                        ISNULL(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
                        ISNULL(cl_client_prod_job_num.description, '') AS cprddesc,
--	cc.cost_code_description AS ccostdesc,
                        cc.cost_group_detail_description AS ccostdesc,
-- 	cc_cost_group_detail.description AS ccostdesc,
                        b.eor_loan_out_corp_name AS cempyco,
                        b.eor_loan_out_corp_fed_id AS cfedid,
                        b.office_process_center_name AS process_center_name,
                        b.office_addr_line_1 AS pc_addr_line_1,
                        b.office_addr_line_2 AS pc_addr_line_2,
                        b.office_addr_city AS pc_addr_city,
                        b.office_addr_state AS pc_addr_state,
                        b.office_addr_zip AS pc_addr_zip,
                        b.office_addr_country AS pc_country,
                        b.office_phone AS pc_phone
                FROM    #stt_billings b -- LEFT JOIN tFilter_eo_eor_employee_address
-- 	ON tFilter_eo_eor_employee_address.ideor_employee = b.ideor_employee
-- LEFT JOIN
-- 	(SELECT
-- 			ideor_employee,
-- 			MAX(ideor_employee_address) AS ideor_employee_address
-- 		FROM eo_eor_employee_address
-- 		WHERE is_deleted = 0
-- 			AND address_type = 'P'
-- 		GROUP BY ideor_employee
-- ) tFilter_eo_eor_employee_address
-- 	ON tFilter_eo_eor_employee_address.ideor_employee = b.ideor_employee
-- LEFT JOIN eo_eor_employee_address
-- 	ON eo_eor_employee_address.ideor_employee_address = tFilter_eo_eor_employee_address.ideor_employee_address
-- 	AND eo_eor_employee_address.is_deleted = 0
                        LEFT JOIN [CapsPay].tc_timecard_header ON tc_timecard_header.Timecard_header_id = b.idtimecard_header
                                                        AND tc_timecard_header.is_deleted = 0
                        LEFT JOIN ( SELECT  idtimecard_header,
                                            work_date,
                                            MAX(idpay_card_gross) AS idpay_card_gross
                                    FROM    #tWorkingEarnings
                                    GROUP BY idtimecard_header,
                                            work_date
                                  ) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = b.idtimecard_header
                                                              AND tWorkingEarnings_filter.work_date = b.work_date
                        LEFT JOIN #tWorkingEarningsClone ON #tWorkingEarningsClone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
                        LEFT JOIN [CapsPay].ps_pay_sheet ON ps_pay_sheet.pay_sheet_id = b.idpay_sheet
                                                  AND ps_pay_sheet.is_deleted = 0
                        LEFT JOIN [CapsPay].eo_eor_employee_address ON eo_eor_employee_address.eor_employee_address_id = ps_pay_sheet.eor_employee_address_res_id
                                                             AND eo_eor_employee_address.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_client ON cl_client.Client_id = b.idclient
                                               AND cl_client.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_project ON cl_project.Project_Id = b.idproject
                                                AND cl_project.is_deleted = 0
-- LEFT JOIN stt_cost_codes cc
-- 	ON cc.ideor = b.ideor
-- 	AND cc.idcost_group = cl_client.idcost_group 
-- 	and IFNULL(cc.tk1_val,'') = IFNULL(b.tk1_val,'')
-- -- 	AND IFNULL(cc.tk2_val,'') = IFNULL(b.tk2_val,'')
-- -- 	AND IFNULL(cc.tk3_val,'') = IFNULL(b.tk3_val,'')
-- -- 	AND IFNULL(cc.tk4_val,'') = IFNULL(b.tk4_val,'')
-- -- 	AND IFNULL(cc.tk5_val,'') = IFNULL(b.tk5_val,'')
-- -- 	AND IFNULL(cc.tk6_val,'') = IFNULL(b.tk6_val,'')
-- -- 	AND IFNULL(cc.tk7_val,'') = IFNULL(b.tk7_val,'')
-- -- 	AND IFNULL(cc.tk8_val,'') = IFNULL(b.tk8_val,'')
-- -- 	AND IFNULL(cc.tk9_val,'') = IFNULL(b.tk9_val,'')
-- -- 	AND IFNULL(cc.tk10_val,'') = IFNULL(b.tk10_val,'')	
                        LEFT JOIN #t cc ON cc.ideor = b.ideor
                                          AND cc.idcost_group = ISNULL(cl_client.cost_group_id,
                                                              cl_project.cost_group_id)
                                          AND ISNULL(cc.tk1_val, '') = ISNULL(b.tk1_val,
                                                              '')
                        LEFT JOIN cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_id = cl_project.client_prod_job_num_id
                                                            AND cl_client_prod_job_num.Client_id = cl_client.Client_Id
                                                            AND cl_client_prod_job_num.is_deleted = 0
                        LEFT JOIN su_tracking_key_set ON su_tracking_key_set.Tracking_key_set_id = ISNULL(cl_project.Tracking_key_set_id,
                                                              cl_client.Tracking_key_set_id)
                                                         AND su_tracking_key_set.is_deleted = 0
                        LEFT JOIN ax_union_local ON ax_union_local.union_local_id = tc_timecard_header.union_local_id
                                                    AND ax_union_local.is_deleted = 0
                        LEFT JOIN hg_schedule_occupation ON hg_schedule_occupation.Schedule_Occupation_Id = #tWorkingEarningsClone.idscheduleoccupation
                                                            AND hg_schedule_occupation.is_deleted = 0
                        LEFT JOIN cf_fee_type ON cf_fee_type.Fee_type_id = b.idfee_type
                                                 AND cf_fee_type.is_deleted = 0
                        LEFT JOIN cc_overhead_type ON cc_overhead_type.overhead_type_id = cf_fee_type.overhead_type_id
                                                      AND cc_overhead_type.is_deleted = 0
                WHERE   ( ISNULL(@peor, '') = ''
                          OR @peor = b.ideor
                        )
                        AND ( ISNULL(@pInvoiceDate_from, '') = ''
                              OR @pInvoiceDate_from <= b.invoice_date
                            )
                        AND ( ISNULL(@pInvoiceDate_to, '') = ''
                              OR @pInvoiceDate_to >= b.invoice_date
                            )
                        AND ( ISNULL(@pWorkState, '') = ''
                              OR @pWorkState = b.work_state
                            )
                        AND ( ISNULL(@pResState, '') = ''
                              OR @pResState = eo_eor_employee_address.state
                            );

        INSERT  INTO #tWorking
                ( record_type,
                  aggregateby,
                  idpay_card_gross,
                  idpay_card,
                  idInvoice,
                  idtimecard_billing,
                  idtimecard_header,
                  idtimecard_day,
                  idpay_sheet,
                  idtc_fringe,
                  idinvoice_group,
                  idBatch,
                  invoice_number,
                  idClient,
                  client_name,
                  TK1_name,
                  TK2_name,
                  TK3_name,
                  TK4_name,
                  TK5_name,
                  TK6_name,
                  TK7_name,
                  TK8_name,
                  TK9_name,
                  TK10_name,
                  project_name,
                  idProject,
                  invoice_date,
                  work_date,
                  work_state,
                  min_aggregateby_work_date,
                  max_aggregateby_work_date,
                  work_date_first,
                  work_date_last,
                  cost_code,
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
                  idscheduleoccupation,
                  occupation,
                  idunionlocal,
                  union_name,
                  is_corp,
                  idEor_employee,
                  employee_name,
                  social_security,
                  regular_unit,
                  regular_amount,
                  overtime_unit,
                  overtime_amount,
                  other_unit,
                  other_amount,
                  reimbursable_unit,
                  reimbursable_amount,
                  fica,
                  medicare,
                  fui,
                  sui,
                  wc,
                  other_tax,
                  phw,
                  vacation,
                  vacation_paid,
                  holiday,
                  holiday_paid,
                  other2,
                  handling_fee,
                  ccattype,
                  ccatdesc,
                  cpono,
                  ccustprdno,
                  cprddesc,
                  ccostdesc,
                  cempyco,
                  cfedid,
                  process_center_name,
                  pc_addr_line_1,
                  pc_addr_line_2,
                  pc_addr_city,
                  pc_addr_state,
                  pc_addr_zip,
                  pc_country,
                  pc_phone
                )
                SELECT  'Fringe' AS record_type,
                        ( CASE WHEN @pAggregateBy = 'Invoice'
                               THEN CONVERT(VARCHAR, f.invoice_num)
                               WHEN @pAggregateBy = 'Job' THEN f.proj_name
                               WHEN @pAggregateBy = 'Employee'
                               THEN CONVERT(VARCHAR, f.ideor_employee)
                               ELSE CONVERT(VARCHAR, f.invoice_num)
                          END ) AS aggregateby,
                        NULL AS idpay_card_gross,
                        f.idpay_card AS idpay_card,
                        f.idinvoice,
                        NULL AS idtimecard_billing,
                        f.idtimecard_header,
                        f.idtimecard_day,
                        f.idpay_sheet,
                        f.idtc_fringe,
                        f.idinvoice_group,
                        f.idbatch,
                        f.invoice_num AS invoice_number,
                        f.idclient,
                        f.client_name,
                        ( CASE WHEN su_tracking_key_set.TK1_name IS NULL
                                    OR su_tracking_key_set.TK1_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK1_name
                          END ) AS TK1_name,
                        ( CASE WHEN su_tracking_key_set.TK2_name IS NULL
                                    OR su_tracking_key_set.TK2_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK2_name
                          END ) AS TK2_name,
                        ( CASE WHEN su_tracking_key_set.TK3_name IS NULL
                                    OR su_tracking_key_set.TK3_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK3_name
                          END ) AS TK3_name,
                        ( CASE WHEN su_tracking_key_set.TK4_name IS NULL
                                    OR su_tracking_key_set.TK4_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK4_name
                          END ) AS TK4_name,
                        ( CASE WHEN su_tracking_key_set.TK5_name IS NULL
                                    OR su_tracking_key_set.TK5_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK5_name
                          END ) AS TK5_name,
                        ( CASE WHEN su_tracking_key_set.TK6_name IS NULL
                                    OR su_tracking_key_set.TK6_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK6_name
                          END ) AS TK6_name,
                        ( CASE WHEN su_tracking_key_set.TK7_name IS NULL
                                    OR su_tracking_key_set.TK7_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK7_name
                          END ) AS TK7_name,
                        ( CASE WHEN su_tracking_key_set.TK8_name IS NULL
                                    OR su_tracking_key_set.TK8_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK8_name
                          END ) AS TK8_name,
                        ( CASE WHEN su_tracking_key_set.TK9_name IS NULL
                                    OR su_tracking_key_set.TK9_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK9_name
                          END ) AS TK9_name,
                        ( CASE WHEN su_tracking_key_set.TK10_name IS NULL
                                    OR su_tracking_key_set.TK10_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK10_name
                          END ) AS TK10_name,
                        f.proj_name AS project_name,
                        f.idproject,
                        f.invoice_date,
                        #tWorkingEarningsClone.work_date AS work_date,
                        #tWorkingEarningsClone.work_state AS work_state,
                        NULL AS min_aggregateby_work_date,
                        NULL AS max_aggregateby_work_date,
                        NULL AS work_date_first,
                        NULL AS work_date_last,
                        ( CASE WHEN ISNULL(f.tk1_val, '') = '' THEN ''
                               ELSE ISNULL(f.tk1_val, '')
                          END )
                        + ( CASE WHEN ISNULL(f.tk2_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk2_val, '')
                            END )
                        + ( CASE WHEN ISNULL(f.tk3_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk3_val, '')
                            END )
                        + ( CASE WHEN ISNULL(f.tk4_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk4_val, '')
                            END )
                        + ( CASE WHEN ISNULL(f.tk5_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk5_val, '')
                            END )
                        + ( CASE WHEN ISNULL(f.tk6_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk6_val, '')
                            END )
                        + ( CASE WHEN ISNULL(f.tk7_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk7_val, '')
                            END )
                        + ( CASE WHEN ISNULL(f.tk8_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk8_val, '')
                            END )
                        + ( CASE WHEN ISNULL(f.tk9_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk9_val, '')
                            END )
                        + ( CASE WHEN ISNULL(f.tk10_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(f.tk10_val, '')
                            END ) AS cost_code,
                        ISNULL(f.tk1_val, '') AS tk1_val,
                        ISNULL(f.tk2_val, '') AS tk2_val,
                        ISNULL(f.tk3_val, '') AS tk3_val,
                        ISNULL(f.tk4_val, '') AS tk4_val,
                        ISNULL(f.tk5_val, '') AS tk5_val,
                        ISNULL(f.tk6_val, '') AS tk6_val,
                        ISNULL(f.tk7_val, '') AS tk7_val,
                        ISNULL(f.tk8_val, '') AS tk8_val,
                        ISNULL(f.tk9_val, '') AS tk9_val,
                        ISNULL(f.tk10_val, '') AS tk10_val,
                        f.tk1_val_fringe AS tk1_val_fringe,
                        hg_schedule_occupation.Schedule_Occupation_Id as idScheduleOccupation,
                        cc.cost_group_detail_description AS occupation,
                        ax_union_local.union_local_id as idUnionLocal,
                        ax_union_local.description AS union_name,
                        f.pay_card_is_corp AS is_corp,
                        f.ideor_employee AS ideor_employee,
                        CONCAT(f.eor_employee_last_name, ', ',
                               f.eor_employee_first_name, ' ',
                               f.eor_employee_middle_initial) AS employee_name,
                        ( CASE WHEN LEN(f.eor_employee_ssn) = 9
                               THEN 'xxx-xx-' + RIGHT(f.eor_employee_ssn, 4)
                               ELSE f.eor_employee_ssn
                          END ) AS social_security,
                        NULL AS regular_unit,
                        NULL AS regular_amount,
                        NULL AS overtime_unit,
                        NULL AS overtime_amount,
                        NULL AS other_unit,
                        NULL AS other_unit,
                        NULL AS reimbursable_unit,
                        NULL AS reimbursable_amount,
                        NULL AS fica,
                        NULL AS medicare,
                        NULL AS fui,
                        NULL AS sui,
                        NULL AS wc,
                        NULL AS other_tax,
                        ( CASE WHEN f.fringe_type_is_vacation = 0
                                    AND f.fringe_type_is_holiday = 0
                               THEN f.fringe_amount
                               ELSE 0
                          END ) AS phw,
                        NULL AS vacation,
                        NULL AS vacation_paid,
                        NULL AS holiday,
                        NULL AS holiday_paid,
                        NULL AS other2,
                        NULL AS handling_fee,
                        ISNULL(cc.cat_type, '') AS ccattype,
                        cc.cat_type_description AS ccatdesc,
                        f.job_number AS cpono,
                        ISNULL(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
                        ISNULL(cl_client_prod_job_num.description, '') AS cprddesc,
                        cc.cost_group_detail_description AS ccostdesc,
                        f.eor_loan_out_corp_name AS cempyco,
                        f.eor_loan_out_corp_fed_id AS cfedid,
                        f.office_process_center_name AS process_center_name,
                        f.office_addr_line_1 AS pc_addr_line_1,
                        f.office_addr_line_2 AS pc_addr_line_2,
                        f.office_addr_city AS pc_addr_city,
                        f.office_addr_state AS pc_addr_state,
                        f.office_addr_zip AS pc_addr_zip,
                        f.office_addr_country AS pc_country,
                        f.office_phone AS pc_phone
                FROM    #stt_fringes f
                        LEFT JOIN tc_timecard_header ON tc_timecard_header.Timecard_header_Id = f.idtimecard_header
                                                        AND tc_timecard_header.is_deleted = 0
                        LEFT JOIN tc_timecard_day ON tc_timecard_day.Timecard_header_Id = f.idtimecard_header
                                                     AND tc_timecard_day.Timecard_day_Id = f.idtimecard_day
                                                     AND tc_timecard_day.is_deleted = 0
                        LEFT JOIN ( SELECT  idtimecard_header,
                                            idtimecard_day,
                                            work_date,
                                            MAX(idpay_card_gross) AS idpay_card_gross
                                    FROM    #tWorkingEarnings
                                    GROUP BY idtimecard_header,
                                            idtimecard_day,
                                            work_date
                                  ) tWorkingEarnings_filter ON tWorkingEarnings_filter.idtimecard_header = tc_timecard_day.Timecard_header_Id
                                                              AND tWorkingEarnings_filter.idtimecard_day = tc_timecard_day.Timecard_day_Id
                                                              AND tWorkingEarnings_filter.work_date = tc_timecard_day.g_date
                        LEFT JOIN #tWorkingEarningsClone ON #tWorkingEarningsClone.idpay_card_gross = tWorkingEarnings_filter.idpay_card_gross
                        LEFT JOIN [CapsPay].ps_pay_sheet ON ps_pay_sheet.pay_sheet_id = f.idpay_sheet
                                                  AND ps_pay_sheet.is_deleted = 0
                        LEFT JOIN [CapsPay].eo_eor_employee_address ON eo_eor_employee_address.eor_employee_address_id = ps_pay_sheet.eor_employee_address_res_id
                                                             AND eo_eor_employee_address.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_client ON cl_client.Client_Id = f.idclient
                                               AND cl_client.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_project ON cl_project.Project_Id = f.idproject
                                                AND cl_project.is_deleted = 0
                        LEFT JOIN #t cc ON cc.ideor = f.ideor
                                          AND cc.idcost_group = ISNULL(cl_client.cost_group_id,
                                                              cl_project.cost_group_id)
                                          AND ISNULL(cc.tk1_val, '') = ISNULL(f.tk1_val,
                                                              '')
                        LEFT JOIN [CapsPay].cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_id = cl_project.client_prod_job_num_id
                                                            AND cl_client_prod_job_num.Client_Id = cl_client.Client_Id
                                                            AND cl_client_prod_job_num.is_deleted = 0
                        LEFT JOIN [CapsPay].su_tracking_key_set ON su_tracking_key_set.Tracking_key_set_id = ISNULL(cl_project.Tracking_key_set_id,
                                                              cl_client.Tracking_key_set_id)
                                                         AND su_tracking_key_set.is_deleted = 0	
                        LEFT JOIN [CapsPay].ax_union_local ON ax_union_local.union_local_id = tc_timecard_header.union_local_id
                                                    AND ax_union_local.is_deleted = 0
                        LEFT JOIN [CapsPay].hg_schedule_occupation ON hg_schedule_occupation.Schedule_Occupation_id = #tWorkingEarningsClone.idscheduleoccupation
                                                            AND hg_schedule_occupation.is_deleted = 0
                WHERE   f.fringe_line_pay_to_employee = 0
                        AND ( ISNULL(@peor, '') = ''
                              OR @peor = f.ideor
                            )
                        AND ( ISNULL(@pInvoiceDate_from, '') = ''
                              OR @pInvoiceDate_from <= f.invoice_date
                            )
                        AND ( ISNULL(@pInvoiceDate_to, '') = ''
                              OR @pInvoiceDate_to >= f.invoice_date
                            )
                        AND ( ISNULL(@pWorkState, '') = ''
                              OR @pWorkState = #tWorkingEarningsClone.work_state
                            )
                        AND ( ISNULL(@pResState, '') = ''
                              OR @pResState = eo_eor_employee_address.state
                            );
--	batch billing
        INSERT  INTO #tWorking
                ( record_type,
                  aggregateby,
                  idpay_card_gross,
                  idpay_card,
                  idInvoice,
                  idtimecard_billing,
                  idtimecard_header,
                  idtimecard_day,
                  idpay_sheet,
                  idtc_fringe,
                  idinvoice_group,
                  idBatch,
                  invoice_number,
                  idClient,
                  client_name,
                  TK1_name,
                  TK2_name,
                  TK3_name,
                  TK4_name,
                  TK5_name,
                  TK6_name,
                  TK7_name,
                  TK8_name,
                  TK9_name,
                  TK10_name,
                  project_name,
                  idProject,
                  invoice_date,
                  work_date,
                  work_state,
                  min_aggregateby_work_date,
                  max_aggregateby_work_date,
                  work_date_first,
                  work_date_last,
                  cost_code,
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
                  idscheduleoccupation,
                  occupation,
                  idunionlocal,
                  union_name,
                  is_corp,
                  idEor_employee,
                  employee_name,
                  social_security,
                  regular_unit,
                  regular_amount,
                  overtime_unit,
                  overtime_amount,
                  other_unit,
                  other_amount,
                  reimbursable_unit,
                  reimbursable_amount,
                  fica,
                  medicare,
                  fui,
                  sui,
                  wc,
                  other_tax,
                  phw,
                  vacation,
                  vacation_paid,
                  holiday,
                  holiday_paid,
                  other2,
                  handling_fee,
                  ccattype,
                  ccatdesc,
                  cpono,
                  ccustprdno,
                  cprddesc,
                  ccostdesc,
                  cempyco,
                  cfedid,
                  process_center_name,
                  pc_addr_line_1,
                  pc_addr_line_2,
                  pc_addr_city,
                  pc_addr_state,
                  pc_addr_zip,
                  pc_country,
                  pc_phone
                )
                SELECT  'Billing' AS record_type,
                        ( CASE WHEN @pAggregateBy = 'Invoice'
                               THEN CONVERT(VARCHAR, b.invoice_num)
                               WHEN @pAggregateBy = 'Job' THEN b.proj_name
                               WHEN @pAggregateBy = 'Employee' THEN NULL
                               ELSE CONVERT(VARCHAR, b.invoice_num)
                          END ) AS aggregateby,
                        NULL AS idpay_card_gross,
                        NULL AS idpay_card,
                        b.idinvoice,
                        NULL AS idtimecard_billing,
                        NULL AS idtimecard_header,
                        NULL AS idtimecard_day,
                        NULL AS idpay_sheet,
                        NULL AS idtc_fringe,
                        b.idinvoice_group,
                        b.idbatch,
                        b.invoice_num AS invoice_number,
                        b.idclient,
                        b.client_name,
                        ( CASE WHEN su_tracking_key_set.TK1_name IS NULL
                                    OR su_tracking_key_set.TK1_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK1_name
                          END ) AS TK1_name,
                        ( CASE WHEN su_tracking_key_set.TK2_name IS NULL
                                    OR su_tracking_key_set.TK2_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK2_name
                          END ) AS TK2_name,
                        ( CASE WHEN su_tracking_key_set.TK3_name IS NULL
                                    OR su_tracking_key_set.TK3_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK3_name
                          END ) AS TK3_name,
                        ( CASE WHEN su_tracking_key_set.TK4_name IS NULL
                                    OR su_tracking_key_set.TK4_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK4_name
                          END ) AS TK4_name,
                        ( CASE WHEN su_tracking_key_set.TK5_name IS NULL
                                    OR su_tracking_key_set.TK5_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK5_name
                          END ) AS TK5_name,
                        ( CASE WHEN su_tracking_key_set.TK6_name IS NULL
                                    OR su_tracking_key_set.TK6_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK6_name
                          END ) AS TK6_name,
                        ( CASE WHEN su_tracking_key_set.TK7_name IS NULL
                                    OR su_tracking_key_set.TK7_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK7_name
                          END ) AS TK7_name,
                        ( CASE WHEN su_tracking_key_set.TK8_name IS NULL
                                    OR su_tracking_key_set.TK8_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK8_name
                          END ) AS TK8_name,
                        ( CASE WHEN su_tracking_key_set.TK9_name IS NULL
                                    OR su_tracking_key_set.TK9_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK9_name
                          END ) AS TK9_name,
                        ( CASE WHEN su_tracking_key_set.TK10_name IS NULL
                                    OR su_tracking_key_set.TK10_name = ''
                               THEN ''
                               ELSE su_tracking_key_set.TK10_name
                          END ) AS TK10_name,
                        b.proj_name AS project_name,
                        b.idproject,
                        b.invoice_date,
                        b.work_date AS work_date,
                        NULL AS work_state,
                        NULL AS min_aggregateby_work_date,
                        NULL AS max_aggregateby_work_date,
                        NULL AS work_date_first,
                        NULL AS work_date_last,
                        ( CASE WHEN ISNULL(b.tk1_val, '') = '' THEN ''
                               ELSE ISNULL(b.tk1_val, '')
                          END )
                        + ( CASE WHEN ISNULL(b.tk2_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk2_val, '')
                            END )
                        + ( CASE WHEN ISNULL(b.tk3_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk3_val, '')
                            END )
                        + ( CASE WHEN ISNULL(b.tk4_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk4_val, '')
                            END )
                        + ( CASE WHEN ISNULL(b.tk5_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk5_val, '')
                            END )
                        + ( CASE WHEN ISNULL(b.tk6_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk6_val, '')
                            END )
                        + ( CASE WHEN ISNULL(b.tk7_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk7_val, '')
                            END )
                        + ( CASE WHEN ISNULL(b.tk8_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk8_val, '')
                            END )
                        + ( CASE WHEN ISNULL(b.tk9_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk9_val, '')
                            END )
                        + ( CASE WHEN ISNULL(b.tk10_val, '') = '' THEN ''
                                 ELSE '|' + ISNULL(b.tk10_val, '')
                            END ) AS cost_code,
                        ISNULL(b.tk1_val, '') AS tk1_val,
                        ISNULL(b.tk2_val, '') AS tk2_val,
                        ISNULL(b.tk3_val, '') AS tk3_val,
                        ISNULL(b.tk4_val, '') AS tk4_val,
                        ISNULL(b.tk5_val, '') AS tk5_val,
                        ISNULL(b.tk6_val, '') AS tk6_val,
                        ISNULL(b.tk7_val, '') AS tk7_val,
                        ISNULL(b.tk8_val, '') AS tk8_val,
                        ISNULL(b.tk9_val, '') AS tk9_val,
                        ISNULL(b.tk10_val, '') AS tk10_val,
                        ISNULL(b.tk1_val, '') AS tk1_val_fringe,
                        NULL AS idScheduleOccupation,
                        cc.cost_group_detail_description AS occupation,
                        NULL AS idUnionLocal,
                        NULL AS union_name,
                        NULL AS is_corp,
                        NULL AS ideor_employee,
                        b.fee_description AS employee_name,
                        NULL AS social_security,
                        NULL AS regular_unit,
                        NULL AS regular_amount,
                        NULL AS overtime_unit,
                        NULL AS overtime_amount,
                        NULL AS other_unit,
                        NULL AS other_unit,
                        NULL AS reimbursable_unit,
                        NULL AS reimbursable_amount,
                        NULL AS fica,
                        NULL AS medicare,
                        NULL AS fui,
                        NULL AS sui,
                        NULL AS wc,
                        NULL AS other_tax,	
                        ( CASE WHEN cc_overhead_type.overhead_type IN ( 'PEN',
                                                              'PW' )
                               THEN b.amount
                               ELSE 0
                          END ) AS phw,
                        NULL AS vacation,
                        NULL AS vacation_paid,
                        NULL AS holiday,
                        NULL AS holiday_paid,
                        NULL AS other2,
                        ( CASE WHEN cc_overhead_type.overhead_type IN ( 'PEN',
                                                              'PW' ) THEN 0
                               ELSE b.amount
                          END ) AS handling_fee,
                        ISNULL(cc.cat_type, '') AS ccattype,
                        cc.cat_type_description AS ccatdesc,
                        b.job_number AS cpono,
                        ISNULL(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
                        ISNULL(cl_client_prod_job_num.description, '') AS cprddesc,
                        cc.cost_group_detail_description AS ccostdesc,
                        NULL AS cempyco,
                        NULL AS cfedid,
                        b.office_process_center_name AS process_center_name,
                        b.office_addr_line_1 AS pc_addr_line_1,
                        b.office_addr_line_2 AS pc_addr_line_2,
                        b.office_addr_city AS pc_addr_city,
                        b.office_addr_state AS pc_addr_state,
                        b.office_addr_zip AS pc_addr_zip,
                        b.office_addr_country AS pc_country,
                        b.office_phone AS pc_phone
                FROM    #stt_batch_billings b
                        LEFT JOIN [CapsPay].cl_client ON cl_client.Client_Id = b.idclient
                                               AND cl_client.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_project ON cl_project.Project_Id = b.idproject
                                                AND cl_project.is_deleted = 0
                        LEFT JOIN #t cc ON cc.ideor = b.ideor
                                          AND cc.idcost_group = ISNULL(cl_client.cost_group_id,
                                                              cl_project.cost_group_id)
                                          AND ISNULL(cc.tk1_val, '') = ISNULL(b.tk1_val,
                                                              '')	
                        LEFT JOIN [CapsPay].cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_id = b.idclient_prod_job_num
                                                            AND cl_client_prod_job_num.is_deleted = 0
                        LEFT JOIN [CapsPay].su_tracking_key_set ON su_tracking_key_set.Tracking_key_set_id = ISNULL(cl_project.Tracking_key_set_id,
                                                              cl_client.Tracking_key_set_id)
                                                         AND su_tracking_key_set.is_deleted = 0
                        LEFT JOIN [CapsPay].cf_fee_type ON cf_fee_type.Fee_type_id = b.idfee_type
                                                 AND cf_fee_type.is_deleted = 0
                        LEFT JOIN [CapsPay].cc_overhead_type ON cc_overhead_type.overhead_type_id = cf_fee_type.overhead_type_id
                                                      AND cc_overhead_type.is_deleted = 0
                WHERE   ( ISNULL(@peor, '') = ''
                          OR @peor = b.ideor
                        )
                        AND ( ISNULL(@pInvoiceDate_from, '') = ''
                              OR @pInvoiceDate_from <= b.invoice_date
                            )
                        AND ( ISNULL(@pInvoiceDate_to, '') = ''
                              OR @pInvoiceDate_to >= b.invoice_date
                            );

        INSERT  INTO #tFringeValueLookup
                ( idtimecard_header,
                  tk1_val_fringe
                )
                SELECT  idtimecard_header,
                        MAX(tk1_val_fringe) AS tk1_val_fringe
                FROM    #tWorking
                GROUP BY idtimecard_header;
	
        UPDATE  #tWorking
        SET     tk1_val_fringe = #tFringeValueLookup.tk1_val_fringe
        FROM    #tWorking
                INNER JOIN #tFringeValueLookup ON #tFringeValueLookup.idtimecard_header = #tWorking.idtimecard_header
        WHERE   #tWorking.record_type = 'Earnings';
-- Ticket -- 2154 - Use Production Company for Client Name if it's available
        UPDATE  #tWorking
        SET     client_name = cl_client_billing_contact.production_company
        FROM    #tWorking
                INNER JOIN cl_client_billing_contact ON cl_client_billing_contact.Client_id = #tWorking.idClient
                                                        AND cl_client_billing_contact.addr_type = 'P'
                                                        AND cl_client_billing_contact.is_deleted = 0
        WHERE   ISNULL(cl_client_billing_contact.production_company, '') != '';
        UPDATE  #tWorking
        SET     work_date_first = i.work_date_first,
                work_date_last = i.work_date_last
        FROM    #tWorking w
                INNER JOIN ( SELECT ideor_employee,
                                    aggregateby,
                                    MIN(CASE WHEN is_negative_adjustment = 1
                                             THEN NULL
                                             ELSE work_date
                                        END) AS work_date_first,
                                    MAX(CASE WHEN is_negative_adjustment = 1
                                             THEN NULL
                                             ELSE work_date
                                        END) AS work_date_last
                             FROM   #tWorkingEarnings
                             GROUP BY ideor_employee,
                                    aggregateby
                           ) i ON i.ideor_employee = w.idEor_employee
                                  AND i.aggregateby = w.aggregateby;	
        UPDATE  #tWorking
        SET     min_aggregateby_work_date = i.min_aggregateby_work_date,
                max_aggregateby_work_date = i.max_aggregateby_work_date
        FROM    #tWorking w
                INNER JOIN ( SELECT aggregateby,
                                    MIN(CASE WHEN is_negative_adjustment = 1
                                             THEN NULL
                                             ELSE work_date
                                        END) AS min_aggregateby_work_date,
                                    MAX(CASE WHEN is_negative_adjustment = 1
                                             THEN NULL
                                             ELSE work_date
                                        END) AS max_aggregateby_work_date
                             FROM   #tWorkingEarnings
                             GROUP BY aggregateby
                           ) i ON i.aggregateby = w.aggregateby;
        SELECT TOP 0
                *
        INTO    #tWorkingClone
        FROM    #tWorking;
        INSERT  INTO #tWorkingClone
                SELECT  *
                FROM    #tWorking;

        UPDATE  #tWorking
        SET     idbatch_group = i.idbatch_group
        FROM    #tWorking w
                INNER JOIN ( SELECT aggregateby,
                                    NULL /* GROUP_CONCAT function is not supported in SQL Server. GROUP_CONCAT(DISTINCT idbatch)*/ AS idbatch_group
                             FROM   #tWorkingClone
                             GROUP BY aggregateby
                           ) i ON i.aggregateby = w.aggregateby;
	

	
        IF @pReportType = 1
            BEGIN
                INSERT  #tResult
                        ( caggregate,
                          cost_code,
                          TK1_name,
                          TK2_name,
                          TK3_name,
                          TK4_name,
                          TK5_name,
                          TK6_name,
                          TK7_name,
                          TK8_name,
                          TK9_name,
                          TK10_name,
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
                          regular_unit,
                          regular_amount,
                          overtime_unit,
                          overtime_amount,
                          other_unit,
                          other_amount,
                          reimbursable_unit,
                          reimbursable_amount,
                          fica,
                          medicare,
                          fui,
                          sui,
                          wc,
                          other,
                          phw,
                          vacation,
                          vacation_paid,
                          holiday,
                          holiday_paid,
                          other2,
                          handling_fee,
                          TotalWagesHours,
                          TotalWagesDollars,
                          FringeTotal,
                          LineTotal,
                          eff_rate_numerator,
                          eff_rate_denominator,
                          logo_path,
                          eor_name,
                          user_name,
                          parameters
	                   )
                        SELECT  aggregateby,
                                '' AS cost_code,
                                '' AS TK1_name,
                                '' AS TK2_name,
                                '' AS TK3_name,
                                '' AS TK4_name,
                                '' AS TK5_name,
                                '' AS TK6_name,
                                '' AS TK7_name,
                                '' AS TK8_name,
                                '' AS TK9_name,
                                '' AS TK10_name,
                                '' AS tk1_val,
                                '' AS tk2_val,
                                '' AS tk3_val,
                                '' AS tk4_val,
                                '' AS tk5_val,
                                '' AS tk6_val,
                                '' AS tk7_val,
                                '' AS tk8_val,
                                '' AS tk9_val,
                                '' AS tk10_val,
                                tk1_val_fringe AS tk1_val_fringe,
                                SUM(ISNULL(regular_unit, 0)) AS regular_units,
                                SUM(ISNULL(regular_amount, 0)) AS regular_amount,
                                SUM(ISNULL(overtime_unit, 0)) AS overtime_unit,
                                SUM(ISNULL(overtime_amount, 0)) AS overtime_amount,
                                SUM(ISNULL(other_unit, 0)) AS other_unit,
                                SUM(ISNULL(other_amount, 0)) AS other_amount,
                                SUM(ISNULL(reimbursable_unit, 0)) AS reimbursable_unit,
                                SUM(ISNULL(reimbursable_amount, 0)) AS reimbursable_amount,
                                SUM(ISNULL(fica, 0)) AS fica,
                                SUM(ISNULL(medicare, 0)) AS medicare,
                                SUM(ISNULL(fui, 0)) AS fui,
                                SUM(ISNULL(sui, 0)) AS sui,
                                SUM(ISNULL(wc, 0)) AS wc,
                                SUM(ISNULL(other_tax, 0)) AS other,
                                SUM(ISNULL(phw, 0)) AS phw,
                                SUM(ISNULL(vacation, 0)) AS vacation,
                                SUM(ISNULL(vacation_paid, 0)) AS vacation_paid,
                                SUM(ISNULL(holiday, 0)) AS holiday,
                                SUM(ISNULL(holiday_paid, 0)) AS holiday_paid,
                                SUM(ISNULL(other2, 0)) AS other2,
                                SUM(ISNULL(handling_fee, 0)) AS handling_fee,
                                SUM(ISNULL(regular_unit, 0)
                                    + ISNULL(overtime_unit, 0)
                                    + ISNULL(other_unit, 0)) AS TotalWagesHours,
                                SUM(ISNULL(regular_amount, 0)
                                    + ISNULL(overtime_amount, 0)
                                    + ISNULL(other_amount, 0)) AS TotalWagesDollars,
                                SUM(ISNULL(fica, 0) + ISNULL(medicare, 0)
                                    + ISNULL(fui, 0) + ISNULL(sui, 0)
                                    + ISNULL(wc, 0) + ISNULL(other_tax, 0)
                                    + ISNULL(phw, 0)
                                    + ISNULL(vacation_paid, 0)
                                    + ISNULL(vacation, 0)
                                    + ISNULL(holiday_paid, 0)
                                    + ISNULL(holiday, 0) + ISNULL(other2,0)
                                    + ISNULL(handling_fee, 0)) AS FringeTotal,
							 SUM(ISNULL(fica, 0) + ISNULL(medicare, 0)
                                    + ISNULL(fui, 0) + ISNULL(sui, 0)
                                    + ISNULL(wc, 0) + ISNULL(other_tax, 0)
                                    + ISNULL(phw, 0)
                                    + ISNULL(vacation_paid, 0)
                                    + ISNULL(vacation, 0)
                                    + ISNULL(holiday_paid, 0)
                                    + ISNULL(holiday, 0) + ISNULL(other2,0)
                                    + ISNULL(handling_fee, 0)) AS LineTotal,
                                SUM(ISNULL(fica, 0) + ISNULL(medicare, 0)
                                    + ISNULL(fui, 0) + ISNULL(sui, 0)
                                    + ISNULL(wc, 0) + ISNULL(other_tax, 0)
                                    + ISNULL(phw, 0) + ISNULL(handling_fee,
                                                              0)) AS eff_rate_numerator,
                                SUM(ISNULL(regular_amount, 0)
                                    + ISNULL(overtime_amount, 0)
                                    + ISNULL(other_amount, 0)
                                    + ISNULL(vacation_paid, 0)
                                    + ISNULL(vacation, 0)
                                    + ISNULL(holiday_paid, 0)
                                    + ISNULL(holiday, 0)) AS eff_rate_denominator,
                                @SWGV_logopath AS logo_path,
                                @SWGV_eor_name AS eor_name,
                                @SWGV_username,
                                @SWGV_paramStr AS parameters
                        FROM    #tWorking
                        WHERE   ISNULL(tk1_val, '') <> ''
                        GROUP BY aggregateby,
                                tk1_val_fringe;
	  
                DELETE  FROM #tResult
                WHERE   LineTotal = 0;
            END;
        ELSE
            BEGIN

                INSERT  #tResult
                        ( caggregate,
                          batch_number,
                          invoice_number,
                          client_name,
                          project_name,
                          job_number,
                          invoice_date,
                          min_invoice_work_date,
                          max_invoice_work_date,
                          work_date_first,
                          work_date_last,
                          tk1_val_fringe,
                          occupation,
                          union_name,
                          is_corp,
                          ideor_employee,
                          employee_name,
                          social_security,
                          regular_unit,
                          regular_amount,
                          overtime_unit,
                          overtime_amount,
                          other_unit,
                          other_amount,
                          reimbursable_unit,
                          reimbursable_amount,
                          fica,
                          medicare,
                          fui,
                          sui,
                          wc,
                          other,
                          phw,
                          vacation,
                          vacation_paid,
                          holiday,
                          holiday_paid,
                          other2,
                          handling_fee,
                          TotalWagesHours,
                          TotalWagesDollars,
                          TotalWagesHours2,
                          TotalWagesDollars2,
                          FringeTotal,
                          FringeTotal2,
                          LineTotal,
                          eff_rate_numerator,
                          eff_rate_denominator,
                          lbilldedu,
                          ccattype,
                          ccatdesc,
                          cpono,
                          ccustprdno,
                          cprddesc,
                          ccostdesc,
                          cempyco,
                          cfedid,
                          logo_path,
                          eor_name,
                          user_name,
                          process_center_name,
                          pc_addr_line_1,
                          pc_addr_line_2,
                          pc_addr_city,
                          pc_addr_state,
                          pc_addr_zip,
                          pc_country,
                          pc_phone,
                          parameters
                        )
                        SELECT  aggregateby,
                                CASE WHEN @pAggregateBy = 'Invoice'
                                     THEN MAX(idbatch)
                                     ELSE ''
                                END AS batch_number,
                                CASE WHEN @pAggregateBy = 'Invoice'
                                     THEN invoice_number
                                     ELSE ''
                                END,
                                client_name,
                                project_name,
                                idProject AS job_number,
                                MIN(invoice_date) AS invoice_date,
                                min_aggregateby_work_date,
                                max_aggregateby_work_date,
                                work_date_first,
                                work_date_last,
                                tk1_val_fringe,
                                occupation,
                                union_name,
                                MAX(is_corp) AS is_corp,
                                idEor_employee,
                                employee_name,
                                social_security,
                                SUM(ISNULL(regular_unit, 0)) AS regular_units,
                                SUM(ISNULL(regular_amount, 0)) AS regular_amount,
                                SUM(ISNULL(overtime_unit, 0)) AS overtime_unit,
                                SUM(ISNULL(overtime_amount, 0)) AS overtime_amount,
                                SUM(ISNULL(other_unit, 0)) AS other_unit,
                                SUM(ISNULL(other_amount, 0)) AS other_amount,
                                SUM(ISNULL(reimbursable_unit, 0)) AS reimbursable_unit,
                                SUM(ISNULL(reimbursable_amount, 0)) AS reimbursable_amount,
                                SUM(ISNULL(fica, 0)) AS fica,
                                SUM(ISNULL(medicare, 0)) AS medicare,
                                SUM(ISNULL(fui, 0)) AS fui,
                                SUM(ISNULL(sui, 0)) AS sui,
                                SUM(ISNULL(wc, 0)) AS wc,
                                SUM(ISNULL(other_tax, 0)) AS other,
                                SUM(ISNULL(phw, 0)) AS phw,
                                SUM(ISNULL(vacation, 0)) AS vacation,
                                SUM(ISNULL(vacation_paid, 0)) AS vacation_paid,
                                SUM(ISNULL(holiday, 0)) AS holiday,
                                SUM(ISNULL(holiday_paid, 0)) AS holiday_paid,
                                SUM(ISNULL(other2, 0)) AS other2,
                                SUM(ISNULL(handling_fee, 0)) AS handling_fee,
                                SUM(ISNULL(regular_unit, 0)
                                    + ISNULL(overtime_unit, 0)
                                    + ISNULL(other_unit, 0)) AS TotalWagesHours,
                                SUM(ISNULL(regular_amount, 0)
                                    + ISNULL(overtime_amount, 0)
                                    + ISNULL(other_amount, 0)) AS TotalWagesDollars,
                                SUM(ISNULL(regular_unit, 0)
                                    + ISNULL(overtime_unit, 0)
                                    + ISNULL(other_unit, 0)) AS TotalWagesHours2,
                                SUM(ISNULL(regular_amount, 0)
                                    + ISNULL(overtime_amount, 0)
                                    + ISNULL(other_amount, 0)
                                    + ISNULL(vacation_paid, 0)
                                    + ISNULL(vacation, 0)
                                    + ISNULL(holiday_paid, 0)
                                    + ISNULL(holiday, 0)) AS TotalWagesDollars2,
                                SUM(ISNULL(fica, 0) + ISNULL(medicare, 0)
                                    + ISNULL(fui, 0) + ISNULL(sui, 0)
                                    + ISNULL(wc, 0) + ISNULL(other_tax, 0)
                                    + ISNULL(phw, 0)
                                    + ISNULL(vacation_paid, 0)
                                    + ISNULL(vacation, 0)
                                    + ISNULL(holiday_paid, 0)
                                    + ISNULL(holiday, 0) + ISNULL(other2,
                                                              0)) AS FringeTotal,
                                SUM(ISNULL(fica, 0) + ISNULL(medicare, 0)
                                    + ISNULL(fui, 0) + ISNULL(sui, 0)
                                    + ISNULL(wc, 0) + ISNULL(other_tax, 0)
                                    + ISNULL(phw, 0) + ISNULL(other2, 0)) AS FringeTotal2, 
							 SUM(ISNULL(fica, 0) + ISNULL(medicare, 0)
                                    + ISNULL(fui, 0) + ISNULL(sui, 0)
                                    + ISNULL(wc, 0) + ISNULL(other_tax, 0)
                                    + ISNULL(phw, 0)
                                    + ISNULL(vacation_paid, 0)
                                    + ISNULL(vacation, 0)
                                    + ISNULL(holiday_paid, 0)
                                    + ISNULL(holiday, 0) + ISNULL(other2,
                                                              0)
                                    + ISNULL(handling_fee, 0)) AS LineTotal,
                                SUM(ISNULL(fica, 0) + ISNULL(medicare, 0)
                                    + ISNULL(fui, 0) + ISNULL(sui, 0)
                                    + ISNULL(wc, 0) + ISNULL(other_tax, 0)
                                    + ISNULL(phw, 0) + ISNULL(handling_fee,
                                                              0)) AS eff_rate_numerator,
                                SUM(ISNULL(regular_amount, 0)
                                    + ISNULL(overtime_amount, 0)
                                    + ISNULL(other_amount, 0)
                                    + ISNULL(vacation_paid, 0)
                                    + ISNULL(vacation, 0)
                                    + ISNULL(holiday_paid, 0)
                                    + ISNULL(holiday, 0)) AS eff_rate_denominator,
                                NULL AS lbilldedu,
                                ccattype,
                                ccatdesc,
                                cpono,
                                ccustprdno,
                                cprddesc,
                                ccostdesc,
                                cempyco,
                                cfedid,
                                LTRIM(RTRIM(@SWGV_logopath)) AS logo_path,
                                @SWGV_eor_name AS eor_name,
                                @SWGV_username,
                                process_center_name,
                                pc_addr_line_1,
                                pc_addr_line_2,
                                pc_addr_city,
                                pc_addr_state,
                                pc_addr_zip,
                                pc_country,
                                pc_phone,
                                @SWGV_paramStr AS parameters
                        FROM    #tWorking
                        GROUP BY aggregateby,
                                CASE WHEN @pAggregateBy = 'Invoice'
                                     THEN invoice_number
                                     ELSE ''
                                END,
                                client_name,
                                project_name,
                                idProject,
                                CASE WHEN @pAggregateBy = 'Invoice'
                                     THEN invoice_date
                                     ELSE ''
                                END,
                                min_aggregateby_work_date,
                                max_aggregateby_work_date,
                                work_date_first,
                                work_date_last,
                                tk1_val_fringe,
                                occupation,
                                union_name,
                                idEor_employee,
                                employee_name,
                                social_security,
                                ccattype,
                                ccatdesc,
                                cpono,
                                ccustprdno,
                                cprddesc,
                                ccostdesc,
                                cempyco,
                                cfedid,
                                process_center_name,
                                pc_addr_line_1,
                                pc_addr_line_2,
                                pc_addr_city,
                                pc_addr_state,
                                pc_addr_zip,
                                pc_country,
                                pc_phone;
	  
                DELETE  FROM #tResult
                WHERE   LineTotal = 0;
                IF @pReportType = 2	
                    RETURN;
                ELSE
                    SELECT  caggregate,
                            batch_number,
                            invoice_number,
                            client_name,
                            TK1_name,
                            TK2_name,
                            TK3_name,
                            TK4_name,
                            TK5_name,
                            TK6_name,
                            TK7_name,
                            TK8_name,
                            TK9_name,
                            TK10_name,
                            project_name,
                            job_number,
                            invoice_date,
                            min_invoice_work_date,
                            max_invoice_work_date,
                            work_date_first,
                            work_date_last,
                            cost_code,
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
                            occupation,
                            union_name,
                            is_corp,
                            employee_name,
                            social_security,
                            regular_unit,
                            regular_amount,
                            overtime_unit,
                            overtime_amount,
                            other_unit,
                            other_amount,
                            reimbursable_unit,
                            reimbursable_amount,
                            fica,
                            medicare,
                            fui,
                            sui,
                            wc,
                            other,
                            phw,
                            vacation,
                            vacation_paid,
                            holiday,
                            holiday_paid,
                            other2,
                            handling_fee,
                            TotalWagesHours,
                            TotalWagesDollars,
                            TotalWagesHours2,
                            TotalWagesDollars2,
                            FringeTotal,
                            FringeTotal2,
                            LineTotal,
                            eff_rate_numerator,
                            eff_rate_denominator,
                            lbilldedu,
                            ccattype,
                            ccatdesc,
                            cpono,
                            ccustprdno,
                            cprddesc,
                            ccostdesc,
                            cempyco,
                            cfedid,
                            LTRIM(RTRIM(logo_path)) AS logo_path,
                            eor_name,
                            user_name,
                            process_center_name,
                            pc_addr_line_1,
                            pc_addr_line_2,
                            pc_addr_city,
                            pc_addr_state,
                            pc_addr_zip,
                            pc_country,
                            pc_phone,
                            parameters
                    FROM    #tResult
                    ORDER BY caggregate,
                            batch_number,
                            ccustprdno,
                            ccattype,
                            tk1_val_fringe,
                            employee_name;

		
            END;

        IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
            DROP TABLE   #tWorking;
        IF OBJECT_ID('tempdb..#tWorkingClone') IS NOT NULL
            DROP TABLE   #tWorkingClone;
        IF OBJECT_ID('tempdb..#tWorkingEarnings') IS NOT NULL
            DROP TABLE   #tWorkingEarnings;
        IF OBJECT_ID('tempdb..#tWorkingEarningsClone') IS NOT NULL
            DROP TABLE   #tWorkingEarningsClone;
        IF OBJECT_ID('tempdb..#tFringeValueLookup') IS NOT NULL
            DROP TABLE   #tFringeValueLookup;
        IF OBJECT_ID('tempdb..#stt_earnings') IS NOT NULL
            DROP TABLE #stt_earnings;   
        IF OBJECT_ID('tempdb..#stt_billings') IS NOT NULL
            DROP TABLE #stt_billings;     
        IF OBJECT_ID('tempdb..#stt_fringes') IS NOT NULL
            DROP TABLE #stt_fringes;	
        IF OBJECT_ID('tempdb..#stt_batch_billings') IS NOT NULL
            DROP TABLE   #stt_batch_billings;

end




