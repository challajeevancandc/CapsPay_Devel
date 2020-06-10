SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE  PROCEDURE [CapsPay].[rp_cost_code_fringe_1]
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
    sproc:
    BEGIN
        SET NOCOUNT ON;
        SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
-- This procedure was converted on Wed Feb 18 17:01:01 2015 using Ispirer SQLWays 6.0 Build 2631 64bit Licensed to CAPS Payroll - David Lee - US (Professional License, Ispirer SQLWays 6.0 MySQL to MSSQLServer Database Migration Tool, 200 GB, 3000 Tables, 175000 LOC, 12 Months, 20150815).
 
-- --------------------------------------------------------------------------------
-- Target DB:   CAPS_PAYROLL
--
-- Description: Returns FRINGE cost codes
--
-- Params:     
--
-- Test:
/*
exec rp_cost_code_fringe
    NULL, -- office
    'SUPPLY & DEMAND, INC.', -- client
    'SUPPLY & DEMAND, INC.', 
    'JEEP --14004', -- project
    'JEEP --14004', 
    NULL, -- invoice group
    NULL,
    NULL, -- invoice
    NULL,
    NULL, -- batch
    NULL, 
    NULL, -- work st
    NULL, -- res st
	'2014-01-01', -- Invoice Date
	'2014-03-31',
	NULL, -- Work Date
	NULL,
	NULL, -- Aggregate By
	NULL, -- Print params	
    1,
    8,
    NULL -- ReportType
   
*/

        DECLARE @SWGV_paramStr VARCHAR(8000);
        DECLARE @SWGV_username VARCHAR(8000);
        DECLARE @SWGV_logopath VARCHAR(8000);
        DECLARE @SWGV_eor_name VARCHAR(8000);
        IF COALESCE(@peor, '') = ''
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
              pc_phone VARCHAR(50),
			  is_tax_relief BIT NULL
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

	   EXECUTE CapsPay.rp_stt_earnings_v2
		@peor,
		@pInvoiceGroup_from,
		@pInvoiceGroup_to,-- int
		NULL,-- @P_Invoice_Id_From
		NULL,-- @P_Invoice_Id_To
		@pInvoice_from,
		@pInvoice_to,
		@pBatch_from,
		@pBatch_to,
		@pOffice,
		@pOffice,
		NULL,-- @P_Process_Center_Name_From
		NULL,-- @P_Process_Center_Name_To
		@pClient_from,
		@pProject_from,
		NULL,-- @P_Union_Local_Id_From
		NULL,-- @P_Union_Local_Id_To
		NULL,-- @P_Union_Id_From
		NULL,-- @P_Union_Id_To
		NULL,-- @P_Contract_Id_From
		NULL,-- @P_Contract_Id_To
		NULL,-- @P_Contract_Name_From
		NULL,-- @P_Contract_Name_To
		@pInvoiceDate_from,
		@pInvoiceDate_to,
		NULL,--   @P_Check_Date_From
		NULL,--   @P_Check_Date_To
		@pWorkDate_from,
		@pWorkDate_to,
		@pWorkState,
		@pWorkState,
		0; 

        EXECUTE CapsPay.rp_stt_billings_v2 @peor, 
		    @pInvoiceGroup_from, @pInvoiceGroup_to, 
			NULL, NULL, 
			@pInvoice_from, @pInvoice_to,
            @pBatch_from, @pBatch_to, 
			@pOffice, @pOffice, NULL, NULL, 
            @pClient_from, @pProject_from,
            NULL, NULL, NULL, NULL, 
			NULL, NULL, NULL, NULL,
            @pInvoiceDate_from, @pInvoiceDate_to, 
			NULL, NULL;

        EXECUTE CapsPay.rp_stt_fringes_v2 @peor, 
		    @pInvoiceGroup_from, @pInvoiceGroup_to, 
			NULL, NULL, 
			@pInvoice_from, @pInvoice_to,
            @pBatch_from, @pBatch_to, 
			 @pOffice, @pOffice, NULL, NULL,
			@pClient_from, @pProject_from,
            NULL, NULL, NULL, NULL, 
			NULL, NULL, NULL, NULL,
            @pInvoiceDate_from, @pInvoiceDate_to, 
			NULL, NULL;

        EXECUTE CapsPay.rp_stt_batch_billings @peor, 
		    @pInvoiceGroup_from, @pInvoiceGroup_to, 
			NULL, NULL, 
			@pInvoice_from, @pInvoice_to,
            @pBatch_from, @pBatch_to, 
			 @pOffice, @pOffice, NULL, NULL,
            @pClient_from, 
   		    @pProject_from,
			@pInvoiceDate_from, @pInvoiceDate_to;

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
                        COALESCE(tk1_val, '') AS tk1_val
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
						ISNULL(proj.Cost_Group_Id,cl.cost_group_id) AS idCost_group,
                        COALESCE(tk1_val, '') AS tk1_val
                FROM    #stt_billings b
				        INNER JOIN CapsPay.Cl_Project proj ON b.idproject=proj.Project_Id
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
                        ISNULL(proj.Cost_Group_Id,cl.cost_group_id) AS idCost_group,
                        COALESCE(tk1_val, '') AS tk1_val
                FROM    #stt_fringes b
				        INNER JOIN CapsPay.Cl_Project proj ON b.idproject=proj.Project_Id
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
                        ISNULL(proj.Cost_Group_Id,cl.cost_group_id) AS idCost_group,
                        COALESCE(tk1_val, '') AS tk1_val
                FROM    #stt_batch_billings b
				        INNER JOIN CapsPay.Cl_Project proj ON b.idproject=proj.Project_Id
                        INNER JOIN CapsPay.Cl_Client cl ON b.idclient = cl.Client_Id;
			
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
                  pc_phone,
				  is_tax_relief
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
                        ( CASE WHEN COALESCE(e.tk1_val, '') = '' THEN ''
                               ELSE COALESCE(e.tk1_val, '')
                          END )
                        + ( CASE WHEN COALESCE(e.tk2_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk2_val, '')
                            END )
                        + ( CASE WHEN COALESCE(e.tk3_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk3_val, '')
                            END )
                        + ( CASE WHEN COALESCE(e.tk4_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk4_val, '')
                            END )
                        + ( CASE WHEN COALESCE(e.tk5_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk5_val, '')
                            END )
                        + ( CASE WHEN COALESCE(e.tk6_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk6_val, '')
                            END )
                        + ( CASE WHEN COALESCE(e.tk7_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk7_val, '')
                            END )
                        + ( CASE WHEN COALESCE(e.tk8_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk8_val, '')
                            END )
                        + ( CASE WHEN COALESCE(e.tk9_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk9_val, '')
                            END )
                        + ( CASE WHEN COALESCE(e.tk10_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(e.tk10_val, '')
                            END ) AS cost_code,
                        COALESCE(e.tk1_val, '') AS tk1_val,
                        COALESCE(e.tk2_val, '') AS tk2_val,
                        COALESCE(e.tk3_val, '') AS tk3_val,
                        COALESCE(e.tk4_val, '') AS tk4_val,
                        COALESCE(e.tk5_val, '') AS tk5_val,
                        COALESCE(e.tk6_val, '') AS tk6_val,
                        COALESCE(e.tk7_val, '') AS tk7_val,
                        COALESCE(e.tk8_val, '') AS tk8_val,
                        COALESCE(e.tk9_val, '') AS tk9_val,
                        COALESCE(e.tk10_val, '') AS tk10_val,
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
                                    AND COALESCE(e.pay_type_is_vacation, 0) <> 1
                                    AND COALESCE(e.pay_type_is_holiday, 0) <> 1
                               THEN e.pay_units
                               ELSE 0
                          END ) AS regular_unit,
                        ( CASE WHEN e.pay_type_is_regular_pay = 1
                                    AND COALESCE(e.pay_type_is_vacation, 0) <> 1
                                    AND COALESCE(e.pay_type_is_holiday, 0) <> 1
                               THEN e.pay_amount
                               ELSE 0
                          END ) AS regular_amount,
                        ( CASE WHEN e.pay_type_is_overtime_pay = 1
                                    AND COALESCE(e.pay_type_is_vacation, 0) <> 1
                                    AND COALESCE(e.pay_type_is_holiday, 0) <> 1
                               THEN e.pay_units
                               ELSE 0
                          END ) AS overtime_unit,
                        ( CASE WHEN e.pay_type_is_overtime_pay = 1
                                    AND COALESCE(e.pay_type_is_vacation, 0) <> 1
                                    AND COALESCE(e.pay_type_is_holiday, 0) <> 1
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
                        COALESCE(cc.cat_type, '') AS ccattype,
                        cc.cat_type_description AS ccatdesc,
                        e.job_number AS cpono,
                        COALESCE(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
                        COALESCE(cl_client_prod_job_num.description, '') AS cprddesc,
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
                        e.office_phone AS pc_phone,
						0 AS is_tax_relief
                FROM    #stt_earnings e
                        LEFT JOIN [CapsPay].ps_pay_sheet ON ps_pay_sheet.pay_sheet_id = e.idpay_sheet
                                                  AND ps_pay_sheet.is_deleted = 0
                        LEFT JOIN [CapsPay].eo_eor_employee_address ON eo_eor_employee_address.eor_employee_address_id = ps_pay_sheet.eor_employee_address_res_id
                                                             AND eo_eor_employee_address.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_client ON cl_client.Client_Id = e.idclient
                                               AND cl_client.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_project ON cl_project.Project_Id = e.idproject
                                                AND cl_project.is_deleted = 0		
                        LEFT JOIN ( SELECT  cc_cost_code.eor_id as ideor,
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
                                            cc_cat_type.description AS cat_type_description
                                    FROM    #stt_earnings2
                                            INNER JOIN [CapsPay].cc_cost_group ON #stt_earnings2.idcost_group = cc_cost_group.Cost_group_Id
                                                              AND #stt_earnings2.idEor = cc_cost_group.eor_id
                                            INNER JOIN [CapsPay].cc_cost_group_detail ON cc_cost_group_detail.cost_group_id = cc_cost_group.Cost_group_id
                                                              AND cc_cost_group_detail.is_deleted = 0
                                                              AND cc_cost_group.is_deleted = 0
                                            INNER JOIN [CapsPay].cc_cost_code ON cc_cost_code.cost_code_id = cc_cost_group_detail.cost_code_id
                                                              AND cc_cost_code.eor_id = cc_cost_group.eor_id
                                                              AND cc_cost_code.is_deleted = 0
                                                              AND COALESCE(cc_cost_code.tk1_val,
                                                              '') = #stt_earnings2.tk1_val
                                                              AND cc_cost_code.acct_type = cc_cost_group.acct_type
                                            INNER JOIN [CapsPay].cc_cat_type ON cc_cat_type.cat_type_id = cc_cost_group_detail.cat_type_id
                                                              AND cc_cat_type.eor_id = cc_cost_group.eor_id
                                                              AND cc_cat_type.is_deleted = 0
                                    WHERE   ( COALESCE(@peor, '') = ''
                                              OR @peor = cc_cost_group.eor_id
                                            )
                                  ) cc ON cc.ideor = e.ideor
                                          AND cc.idcost_group = COALESCE(cl_project.cost_group_id,cl_client.cost_group_id )
                                          AND COALESCE(cc.tk1_val, '') = COALESCE(e.tk1_val,
                                                              '')
                        LEFT JOIN [CapsPay].cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_id = cl_project.client_prod_job_num_id
                                                            AND cl_client_prod_job_num.Client_Id = cl_client.Client_Id
                                                            AND cl_client_prod_job_num.is_deleted = 0
                        LEFT JOIN [CapsPay].su_tracking_key_set ON su_tracking_key_set.Tracking_key_set_id = COALESCE(cl_project.Tracking_key_set_id,
                                                              cl_client.Tracking_key_set_id)
                                                         AND su_tracking_key_set.is_deleted = 0
                WHERE   ( COALESCE(@peor, '') = ''
                          OR @peor = e.ideor
                        )
                        AND ( COALESCE(@pInvoiceDate_from, '') = ''
                              OR @pInvoiceDate_from <= e.invoice_date
                            )
                        AND ( COALESCE(@pInvoiceDate_to, '') = ''
                              OR @pInvoiceDate_to >= e.invoice_date
                            )
                        AND ( COALESCE(@pWorkState, '') = ''
                              OR @pWorkState = e.work_state
                            )
                        AND ( COALESCE(@pResState, '') = ''
                              OR @pResState = eo_eor_employee_address.state
                            )
                        AND ( COALESCE(@pWorkDate_from, '') = ''
                              OR @pWorkDate_from <= e.work_start_date
                            )
                        AND ( COALESCE(@pWorkDate_to, '') = ''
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
                  pc_phone,
				  is_tax_relief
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
                        ( CASE WHEN COALESCE(b.tk1_val, '') = '' THEN ''
                               ELSE b.tk1_val
                          END )
                        + ( CASE WHEN COALESCE(b.tk2_val, '') = '' THEN ''
                                 ELSE '|' + b.tk2_val
                            END )
                        + ( CASE WHEN COALESCE(b.tk3_val, '') = '' THEN ''
                                 ELSE '|' + b.tk3_val
                            END )
                        + ( CASE WHEN COALESCE(b.tk4_val, '') = '' THEN ''
                                 ELSE '|' + b.tk4_val
                            END )
                        + ( CASE WHEN COALESCE(b.tk5_val, '') = '' THEN ''
                                 ELSE '|' + b.tk5_val
                            END )
                        + ( CASE WHEN COALESCE(b.tk6_val, '') = '' THEN ''
                                 ELSE '|' + b.tk6_val
                            END )
                        + ( CASE WHEN COALESCE(b.tk7_val, '') = '' THEN ''
                                 ELSE '|' + b.tk7_val
                            END )
                        + ( CASE WHEN COALESCE(b.tk8_val, '') = '' THEN ''
                                 ELSE '|' + b.tk8_val
                            END )
                        + ( CASE WHEN COALESCE(b.tk9_val, '') = '' THEN ''
                                 ELSE '|' + b.tk9_val
                            END )
                        + ( CASE WHEN COALESCE(b.tk10_val, '') = '' THEN ''
                                 ELSE '|' + b.tk10_val
                            END ) AS cost_code,
                        COALESCE(b.tk1_val, '') AS tk1_val,
                        COALESCE(b.tk2_val, '') AS tk2_val,
                        COALESCE(b.tk3_val, '') AS tk3_val,
                        COALESCE(b.tk4_val, '') AS tk4_val,
                        COALESCE(b.tk5_val, '') AS tk5_val,
                        COALESCE(b.tk6_val, '') AS tk6_val,
                        COALESCE(b.tk7_val, '') AS tk7_val,
                        COALESCE(b.tk8_val, '') AS tk8_val,
                        COALESCE(b.tk9_val, '') AS tk9_val,
                        COALESCE(b.tk10_val, '') AS tk10_val,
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
                        COALESCE(cc.cat_type, '') AS ccattype,
                        cc.cat_type_description AS ccatdesc,
-- 	IFNULL(cc_cat_type.cat_type,'') AS ccattype,	
-- 	cc_cat_type.description AS ccatdesc,
                        b.job_number AS cpono,
                        COALESCE(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
                        COALESCE(cl_client_prod_job_num.description, '') AS cprddesc,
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
                        b.office_phone AS pc_phone,
						btax.is_tax_relief AS is_tax_relief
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
                        LEFT JOIN ( SELECT  cc_cost_code.eor_id as ideor,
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
                                            cc_cost_group.Cost_group_id as idCost_group,
                                            cc_cost_group.cost_group,
                                            cc_cost_group.description AS cost_group_description,
                                            cc_cat_type.cat_type_id as idCat_type,
                                            cc_cat_type.cat_type,
                                            cc_cat_type.description AS cat_type_description
                                    FROM    #stt_billings2
                                            INNER JOIN cc_cost_group ON #stt_billings2.idcost_group = cc_cost_group.Cost_group_id
                                                              AND #stt_billings2.idEor = cc_cost_group.eor_id
                                            INNER JOIN cc_cost_group_detail ON cc_cost_group_detail.cost_group_id = cc_cost_group.Cost_group_id
                                                              AND cc_cost_group_detail.is_deleted = 0
                                                              AND cc_cost_group.is_deleted = 0
                                            INNER JOIN cc_cost_code ON cc_cost_code.cost_code_id = cc_cost_group_detail.cost_code_id
                                                              AND cc_cost_code.eor_id = cc_cost_group.eor_id
                                                              AND cc_cost_code.is_deleted = 0
                                                              AND COALESCE(cc_cost_code.tk1_val,
                                                              '') = #stt_billings2.tk1_val
                                                              AND cc_cost_code.acct_type = cc_cost_group.acct_type
                                            INNER JOIN cc_cat_type ON cc_cat_type.cat_type_id = cc_cost_group_detail.cat_type_id
                                                              AND cc_cat_type.eor_id = cc_cost_group.eor_id
                                                              AND cc_cat_type.is_deleted = 0
                                    WHERE   ( COALESCE(@peor, '') = ''
                                              OR @peor = cc_cost_group.eor_id
                                            )
                                  ) cc ON cc.ideor = b.ideor
                                          AND cc.idcost_group = COALESCE(cl_project.cost_group_id,
                                                              cl_client.cost_group_id)
                                          AND COALESCE(cc.tk1_val, '') = COALESCE(b.tk1_val,
                                                              '')
                        LEFT JOIN cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_id = cl_project.client_prod_job_num_id
                                                            AND cl_client_prod_job_num.Client_id = cl_client.Client_Id
                                                            AND cl_client_prod_job_num.is_deleted = 0
                        LEFT JOIN su_tracking_key_set ON su_tracking_key_set.Tracking_key_set_id = COALESCE(cl_project.Tracking_key_set_id,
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
						LEFT JOIN CapsPay.Tc_Timecard_Billing_Tax btax ON b.idtimecard_billing = btax.Timecard_Billing_Tax_Id
                                                 AND btax.is_deleted = 0
                WHERE   ( COALESCE(@peor, '') = ''
                          OR @peor = b.ideor
                        )
                        AND ( COALESCE(@pInvoiceDate_from, '') = ''
                              OR @pInvoiceDate_from <= b.invoice_date
                            )
                        AND ( COALESCE(@pInvoiceDate_to, '') = ''
                              OR @pInvoiceDate_to >= b.invoice_date
                            )
                        AND ( COALESCE(@pWorkState, '') = ''
                              OR @pWorkState = b.work_state
                            )
                        AND ( COALESCE(@pResState, '') = ''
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
                  pc_phone,
				  is_tax_relief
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
                        ( CASE WHEN COALESCE(f.tk1_val, '') = '' THEN ''
                               ELSE COALESCE(f.tk1_val, '')
                          END )
                        + ( CASE WHEN COALESCE(f.tk2_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk2_val, '')
                            END )
                        + ( CASE WHEN COALESCE(f.tk3_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk3_val, '')
                            END )
                        + ( CASE WHEN COALESCE(f.tk4_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk4_val, '')
                            END )
                        + ( CASE WHEN COALESCE(f.tk5_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk5_val, '')
                            END )
                        + ( CASE WHEN COALESCE(f.tk6_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk6_val, '')
                            END )
                        + ( CASE WHEN COALESCE(f.tk7_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk7_val, '')
                            END )
                        + ( CASE WHEN COALESCE(f.tk8_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk8_val, '')
                            END )
                        + ( CASE WHEN COALESCE(f.tk9_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk9_val, '')
                            END )
                        + ( CASE WHEN COALESCE(f.tk10_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(f.tk10_val, '')
                            END ) AS cost_code,
                        COALESCE(f.tk1_val, '') AS tk1_val,
                        COALESCE(f.tk2_val, '') AS tk2_val,
                        COALESCE(f.tk3_val, '') AS tk3_val,
                        COALESCE(f.tk4_val, '') AS tk4_val,
                        COALESCE(f.tk5_val, '') AS tk5_val,
                        COALESCE(f.tk6_val, '') AS tk6_val,
                        COALESCE(f.tk7_val, '') AS tk7_val,
                        COALESCE(f.tk8_val, '') AS tk8_val,
                        COALESCE(f.tk9_val, '') AS tk9_val,
                        COALESCE(f.tk10_val, '') AS tk10_val,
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
                        COALESCE(cc.cat_type, '') AS ccattype,
                        cc.cat_type_description AS ccatdesc,
                        f.job_number AS cpono,
                        COALESCE(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
                        COALESCE(cl_client_prod_job_num.description, '') AS cprddesc,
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
                        f.office_phone AS pc_phone,
						0 AS is_tax_relief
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
                        LEFT JOIN ( SELECT  cc_cost_code.eor_id as ideor,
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
                                            cc_cost_group.Cost_group_id as idCost_group,
                                            cc_cost_group.cost_group,
                                            cc_cost_group.description AS cost_group_description,
                                            cc_cat_type.cat_type_id as idCat_type,
                                            cc_cat_type.cat_type,
                                            cc_cat_type.description AS cat_type_description
                                    FROM    #stt_fringes2
                                            INNER JOIN [CapsPay].cc_cost_group ON #stt_fringes2.idcost_group = cc_cost_group.Cost_group_id
                                                              AND #stt_fringes2.idEor = cc_cost_group.eor_id
                                            INNER JOIN [CapsPay].cc_cost_group_detail ON cc_cost_group_detail.cost_group_id = cc_cost_group.Cost_group_id
                                                              AND cc_cost_group_detail.is_deleted = 0
                                                              AND cc_cost_group.is_deleted = 0
                                            INNER JOIN [CapsPay].cc_cost_code ON cc_cost_code.cost_code_id = cc_cost_group_detail.cost_code_id
                                                              AND cc_cost_code.eor_id = cc_cost_group.eor_id
                                                              AND COALESCE(cc_cost_code.tk1_val,
                                                              '') = #stt_fringes2.tk1_val
                                                              AND cc_cost_code.is_deleted = 0
                                                              AND cc_cost_code.acct_type = cc_cost_group.acct_type
                                            INNER JOIN [CapsPay].cc_cat_type ON cc_cat_type.cat_type_id = cc_cost_group_detail.cat_type_id
                                                              AND cc_cat_type.eor_id = cc_cost_group.eor_id
                                                              AND cc_cat_type.is_deleted = 0
                                    WHERE   ( COALESCE(@peor, '') = ''
                                              OR @peor = cc_cost_group.eor_id
                                            )
                                  ) cc ON cc.ideor = f.ideor
                                          AND cc.idcost_group = COALESCE(cl_project.cost_group_id,
                                                             cl_client.cost_group_id )
                                          AND COALESCE(cc.tk1_val, '') = COALESCE(f.tk1_val,
                                                              '')
                        LEFT JOIN [CapsPay].cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_id = cl_project.client_prod_job_num_id
                                                            AND cl_client_prod_job_num.Client_Id = cl_client.Client_Id
                                                            AND cl_client_prod_job_num.is_deleted = 0
                        LEFT JOIN [CapsPay].su_tracking_key_set ON su_tracking_key_set.Tracking_key_set_id = COALESCE(cl_project.Tracking_key_set_id,
                                                              cl_client.Tracking_key_set_id)
                                                         AND su_tracking_key_set.is_deleted = 0	
                        LEFT JOIN [CapsPay].ax_union_local ON ax_union_local.union_local_id = tc_timecard_header.union_local_id
                                                    AND ax_union_local.is_deleted = 0
                        LEFT JOIN [CapsPay].hg_schedule_occupation ON hg_schedule_occupation.Schedule_Occupation_id = #tWorkingEarningsClone.idscheduleoccupation
                                                            AND hg_schedule_occupation.is_deleted = 0
                WHERE   f.fringe_line_pay_to_employee = 0
                        AND ( COALESCE(@peor, '') = ''
                              OR @peor = f.ideor
                            )
                        AND ( COALESCE(@pInvoiceDate_from, '') = ''
                              OR @pInvoiceDate_from <= f.invoice_date
                            )
                        AND ( COALESCE(@pInvoiceDate_to, '') = ''
                              OR @pInvoiceDate_to >= f.invoice_date
                            )
                        AND ( COALESCE(@pWorkState, '') = ''
                              OR @pWorkState = #tWorkingEarningsClone.work_state
                            )
                        AND ( COALESCE(@pResState, '') = ''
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
                  pc_phone,
				  is_tax_relief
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
                        ( CASE WHEN COALESCE(b.tk1_val, '') = '' THEN ''
                               ELSE COALESCE(b.tk1_val, '')
                          END )
                        + ( CASE WHEN COALESCE(b.tk2_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk2_val, '')
                            END )
                        + ( CASE WHEN COALESCE(b.tk3_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk3_val, '')
                            END )
                        + ( CASE WHEN COALESCE(b.tk4_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk4_val, '')
                            END )
                        + ( CASE WHEN COALESCE(b.tk5_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk5_val, '')
                            END )
                        + ( CASE WHEN COALESCE(b.tk6_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk6_val, '')
                            END )
                        + ( CASE WHEN COALESCE(b.tk7_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk7_val, '')
                            END )
                        + ( CASE WHEN COALESCE(b.tk8_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk8_val, '')
                            END )
                        + ( CASE WHEN COALESCE(b.tk9_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk9_val, '')
                            END )
                        + ( CASE WHEN COALESCE(b.tk10_val, '') = '' THEN ''
                                 ELSE '|' + COALESCE(b.tk10_val, '')
                            END ) AS cost_code,
                        COALESCE(b.tk1_val, '') AS tk1_val,
                        COALESCE(b.tk2_val, '') AS tk2_val,
                        COALESCE(b.tk3_val, '') AS tk3_val,
                        COALESCE(b.tk4_val, '') AS tk4_val,
                        COALESCE(b.tk5_val, '') AS tk5_val,
                        COALESCE(b.tk6_val, '') AS tk6_val,
                        COALESCE(b.tk7_val, '') AS tk7_val,
                        COALESCE(b.tk8_val, '') AS tk8_val,
                        COALESCE(b.tk9_val, '') AS tk9_val,
                        COALESCE(b.tk10_val, '') AS tk10_val,
                        COALESCE(b.tk1_val, '') AS tk1_val_fringe,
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
                        COALESCE(cc.cat_type, '') AS ccattype,
                        cc.cat_type_description AS ccatdesc,
                        b.job_number AS cpono,
                        COALESCE(cl_client_prod_job_num.prod_job_num, '') AS ccustprdno,
                        COALESCE(cl_client_prod_job_num.description, '') AS cprddesc,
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
                        b.office_phone AS pc_phone,
						0 AS is_tax_relief
                FROM    #stt_batch_billings b
                        LEFT JOIN [CapsPay].cl_client ON cl_client.Client_Id = b.idclient
                                               AND cl_client.is_deleted = 0
                        LEFT JOIN [CapsPay].cl_project ON cl_project.Project_Id = b.idproject
                                                AND cl_project.is_deleted = 0
                        LEFT JOIN ( SELECT  cc_cost_code.eor_id as ideor,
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
                                            cc_cost_group.Cost_group_id as idCost_group,
                                            cc_cost_group.cost_group,
                                            cc_cost_group.description AS cost_group_description,
                                            cc_cat_type.cat_type_id as idCat_type,
                                            cc_cat_type.cat_type,
                                            cc_cat_type.description AS cat_type_description
                                    FROM    #stt_batch_billings2
                                            INNER JOIN [CapsPay].cc_cost_group ON #stt_batch_billings2.idcost_group = cc_cost_group.Cost_group_id
                                                              AND #stt_batch_billings2.idEor = cc_cost_group.eor_id
                                            INNER JOIN [CapsPay].cc_cost_group_detail ON cc_cost_group_detail.cost_group_id = cc_cost_group.Cost_group_id
                                                              AND cc_cost_group_detail.is_deleted = 0
                                                              AND cc_cost_group.is_deleted = 0
                                            INNER JOIN [CapsPay].cc_cost_code ON cc_cost_code.cost_code_id = cc_cost_group_detail.cost_code_id
                                                              AND cc_cost_code.eor_id = cc_cost_group.eor_id
                                                              AND COALESCE(cc_cost_code.tk1_val,
                                                              '') = #stt_batch_billings2.tk1_val
                                                              AND cc_cost_code.is_deleted = 0
                                                              AND cc_cost_code.acct_type = cc_cost_group.acct_type
                                            INNER JOIN [CapsPay].cc_cat_type ON cc_cat_type.cat_type_id = cc_cost_group_detail.cat_type_id
                                                              AND cc_cat_type.eor_id = cc_cost_group.eor_id
                                                              AND cc_cat_type.is_deleted = 0
                                    WHERE   ( COALESCE(@peor, '') = ''
                                              OR @peor = cc_cost_group.eor_id
                                            )
                                  ) cc ON cc.ideor = b.ideor
                                          AND cc.idcost_group = COALESCE(cl_project.cost_group_id,
                                                              cl_client.cost_group_id)
                                          AND COALESCE(cc.tk1_val, '') = COALESCE(b.tk1_val,
                                                              '')	
                        LEFT JOIN [CapsPay].cl_client_prod_job_num ON cl_client_prod_job_num.client_prod_job_num_id = b.idclient_prod_job_num
                                                            AND cl_client_prod_job_num.is_deleted = 0
                        LEFT JOIN [CapsPay].su_tracking_key_set ON su_tracking_key_set.Tracking_key_set_id = COALESCE(cl_project.Tracking_key_set_id,
                                                              cl_client.Tracking_key_set_id)
                                                         AND su_tracking_key_set.is_deleted = 0
                        LEFT JOIN [CapsPay].cf_fee_type ON cf_fee_type.Fee_type_id = b.idfee_type
                                                 AND cf_fee_type.is_deleted = 0
                        LEFT JOIN [CapsPay].cc_overhead_type ON cc_overhead_type.overhead_type_id = cf_fee_type.overhead_type_id
                                                      AND cc_overhead_type.is_deleted = 0
                WHERE   ( COALESCE(@peor, '') = ''
                          OR @peor = b.ideor
                        )
                        AND ( COALESCE(@pInvoiceDate_from, '') = ''
                              OR @pInvoiceDate_from <= b.invoice_date
                            )
                        AND ( COALESCE(@pInvoiceDate_to, '') = ''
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
        WHERE   COALESCE(cl_client_billing_contact.production_company, '') != '';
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
						  is_tax_relief,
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
                                SUM(COALESCE(regular_unit, 0)) AS regular_units,
                                SUM(COALESCE(regular_amount, 0)) AS regular_amount,
                                SUM(COALESCE(overtime_unit, 0)) AS overtime_unit,
                                SUM(COALESCE(overtime_amount, 0)) AS overtime_amount,
                                SUM(COALESCE(other_unit, 0)) AS other_unit,
                                SUM(COALESCE(other_amount, 0)) AS other_amount,
                                SUM(COALESCE(reimbursable_unit, 0)) AS reimbursable_unit,
                                SUM(COALESCE(reimbursable_amount, 0)) AS reimbursable_amount,
                                SUM(COALESCE(fica, 0)) AS fica,
                                SUM(COALESCE(medicare, 0)) AS medicare,
                                SUM(COALESCE(fui, 0)) AS fui,
                                SUM(COALESCE(sui, 0)) AS sui,
                                SUM(COALESCE(wc, 0)) AS wc,
                                SUM(COALESCE(other_tax, 0)) AS other,
                                SUM(COALESCE(phw, 0)) AS phw,
                                SUM(COALESCE(vacation, 0)) AS vacation,
                                SUM(COALESCE(vacation_paid, 0)) AS vacation_paid,
                                SUM(COALESCE(holiday, 0)) AS holiday,
                                SUM(COALESCE(holiday_paid, 0)) AS holiday_paid,
                                SUM(COALESCE(other2, 0)) AS other2,
                                SUM(COALESCE(handling_fee, 0)) AS handling_fee,
                                SUM(COALESCE(regular_unit, 0)
                                    + COALESCE(overtime_unit, 0)
                                    + COALESCE(other_unit, 0)) AS TotalWagesHours,
                                SUM(COALESCE(regular_amount, 0)
                                    + COALESCE(overtime_amount, 0)
                                    + COALESCE(other_amount, 0)) AS TotalWagesDollars,
                                SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                                    + COALESCE(fui, 0) + COALESCE(sui, 0)
                                    + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                                    + COALESCE(phw, 0)
                                    + COALESCE(vacation_paid, 0)
                                    + COALESCE(vacation, 0)
                                    + COALESCE(holiday_paid, 0)
                                    + COALESCE(holiday, 0) + COALESCE(other2,
                                                              0)
                                    + COALESCE(handling_fee, 0)) AS FringeTotal,
							 SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                                    + COALESCE(fui, 0) + COALESCE(sui, 0)
                                    + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                                    + COALESCE(phw, 0)
                                    + COALESCE(vacation_paid, 0)
                                    + COALESCE(vacation, 0)
                                    + COALESCE(holiday_paid, 0)
                                    + COALESCE(holiday, 0) + COALESCE(other2,
                                                              0)
                                    + COALESCE(handling_fee, 0)) AS LineTotal,
                                SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                                    + COALESCE(fui, 0) + COALESCE(sui, 0)
                                    + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                                    + COALESCE(phw, 0) + COALESCE(handling_fee,
                                                              0)) AS eff_rate_numerator,
                                SUM(COALESCE(regular_amount, 0)
                                    + COALESCE(overtime_amount, 0)
                                    + COALESCE(other_amount, 0)
                                    + COALESCE(vacation_paid, 0)
                                    + COALESCE(vacation, 0)
                                    + COALESCE(holiday_paid, 0)
                                    + COALESCE(holiday, 0)) AS eff_rate_denominator,
                                @SWGV_logopath AS logo_path,
                                @SWGV_eor_name AS eor_name,
								is_tax_relief,
                                @SWGV_username,
                                @SWGV_paramStr AS parameters
                        FROM    #tWorking
                        WHERE   COALESCE(tk1_val, '') <> ''
                        GROUP BY aggregateby,
                                tk1_val_fringe,
								is_tax_relief;
	  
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
						  is_tax_relief,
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
                                SUM(COALESCE(regular_unit, 0)) AS regular_units,
                                SUM(COALESCE(regular_amount, 0)) AS regular_amount,
                                SUM(COALESCE(overtime_unit, 0)) AS overtime_unit,
                                SUM(COALESCE(overtime_amount, 0)) AS overtime_amount,
                                SUM(COALESCE(other_unit, 0)) AS other_unit,
                                SUM(COALESCE(other_amount, 0)) AS other_amount,
                                SUM(COALESCE(reimbursable_unit, 0)) AS reimbursable_unit,
                                SUM(COALESCE(reimbursable_amount, 0)) AS reimbursable_amount,
                                SUM(COALESCE(fica, 0)) AS fica,
                                SUM(COALESCE(medicare, 0)) AS medicare,
                                SUM(COALESCE(fui, 0)) AS fui,
                                SUM(COALESCE(sui, 0)) AS sui,
                                SUM(COALESCE(wc, 0)) AS wc,
                                SUM(COALESCE(other_tax, 0)) AS other,
                                SUM(COALESCE(phw, 0)) AS phw,
                                SUM(COALESCE(vacation, 0)) AS vacation,
                                SUM(COALESCE(vacation_paid, 0)) AS vacation_paid,
                                SUM(COALESCE(holiday, 0)) AS holiday,
                                SUM(COALESCE(holiday_paid, 0)) AS holiday_paid,
                                SUM(COALESCE(other2, 0)) AS other2,
                                SUM(COALESCE(handling_fee, 0)) AS handling_fee,
                                SUM(COALESCE(regular_unit, 0)
                                    + COALESCE(overtime_unit, 0)
                                    + COALESCE(other_unit, 0)) AS TotalWagesHours,
                                SUM(COALESCE(regular_amount, 0)
                                    + COALESCE(overtime_amount, 0)
                                    + COALESCE(other_amount, 0)) AS TotalWagesDollars,
                                SUM(COALESCE(regular_unit, 0)
                                    + COALESCE(overtime_unit, 0)
                                    + COALESCE(other_unit, 0)) AS TotalWagesHours2,
                                SUM(COALESCE(regular_amount, 0)
                                    + COALESCE(overtime_amount, 0)
                                    + COALESCE(other_amount, 0)
                                    + COALESCE(vacation_paid, 0)
                                    + COALESCE(vacation, 0)
                                    + COALESCE(holiday_paid, 0)
                                    + COALESCE(holiday, 0)) AS TotalWagesDollars2,
                                SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                                    + COALESCE(fui, 0) + COALESCE(sui, 0)
                                    + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                                    + COALESCE(phw, 0)
                                    + COALESCE(vacation_paid, 0)
                                    + COALESCE(vacation, 0)
                                    + COALESCE(holiday_paid, 0)
                                    + COALESCE(holiday, 0) + COALESCE(other2,
                                                              0)) AS FringeTotal,
                                SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                                    + COALESCE(fui, 0) + COALESCE(sui, 0)
                                    + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                                    + COALESCE(phw, 0) + COALESCE(other2, 0)) AS FringeTotal2, 
							 SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                                    + COALESCE(fui, 0) + COALESCE(sui, 0)
                                    + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                                    + COALESCE(phw, 0)
                                    + COALESCE(vacation_paid, 0)
                                    + COALESCE(vacation, 0)
                                    + COALESCE(holiday_paid, 0)
                                    + COALESCE(holiday, 0) + COALESCE(other2,
                                                              0)
                                    + COALESCE(handling_fee, 0)) AS LineTotal,
                                SUM(COALESCE(fica, 0) + COALESCE(medicare, 0)
                                    + COALESCE(fui, 0) + COALESCE(sui, 0)
                                    + COALESCE(wc, 0) + COALESCE(other_tax, 0)
                                    + COALESCE(phw, 0) + COALESCE(handling_fee,
                                                              0)) AS eff_rate_numerator,
                                SUM(COALESCE(regular_amount, 0)
                                    + COALESCE(overtime_amount, 0)
                                    + COALESCE(other_amount, 0)
                                    + COALESCE(vacation_paid, 0)
                                    + COALESCE(vacation, 0)
                                    + COALESCE(holiday_paid, 0)
                                    + COALESCE(holiday, 0)) AS eff_rate_denominator,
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
								is_tax_relief,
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
                                pc_phone,
								is_tax_relief;
	  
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
							is_tax_relief,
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

    END;





GO


