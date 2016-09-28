SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_earnings_v2]		 @P_Eor_Id                   TINYINT,
				 									@P_Invoice_Group_Id_From    INT,
						                            @P_Invoice_Group_Id_To      INT,
								                    @P_Invoice_Id_From          INT,
									                @P_Invoice_Id_To            INT,
											        @P_Invoice_Number_From      BIGINT,
                                                    @P_Invoice_Number_To        BIGINT,
                                                    @P_Batch_Id_From            INT,
                                                    @P_Batch_Id_To              INT,
                                                    @P_Office_Id_From           INT,
													@P_Office_Id_To             INT,
													@P_Process_Center_Name_From VARCHAR(45),
													@P_Process_Center_Name_To   VARCHAR(45),
													@P_Client_Id                VARCHAR(Max),
													@P_Project_Id               VARCHAR(Max),
													@P_Union_Local_Id_From      INT,
													@P_Union_Local_Id_To        INT,
													@P_Union_Id_From            VARCHAR(20),
													@P_Union_Id_To              VARCHAR(20),
													@P_Contract_Id_From         INT,
													@P_Contract_Id_To           INT,
													@P_Contract_Name_From       VARCHAR(128),
													@P_Contract_Name_To         VARCHAR(128),
													@P_Invoice_Date_From        DATE,
													@P_Invoice_Date_To          DATE,
													@P_Check_Date_From          DATE,
													@P_Check_Date_To            DATE,
													@P_Work_Start_Date_From     DATE,
													@P_Work_Start_Date_To       DATE,
													@P_Work_State_From          VARCHAR(20),
													@P_Work_State_To            VARCHAR(20)
AS
  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

-- PRINT 'STARTED EARNINGS'
      -- --------------------------------------------------------------------------------
      -- Testing
  /*
  CALL rp_stt_earnings_v2(
  	1,NULL,NULL,NULL,NULL,
  	NULL, NULL, NULL, NULL,NULL,NULL,
  	NULL,NULL,NULL,NULL,'SUPPLY & DEMAND, INC.', 'SUPPLY & DEMAND, INC.',
  	NULL,NULL,'SPORTS AUTHORITY --14007','SPORTS AUTHORITY --14007',NULL,NULL,
  	NULL,NULL,NULL,NULL,NULL,NULL,
  	'2014-01-01','2014-03-20',NULL,NULL,NULL,NULL,
  	NULL,NULL);
  */

     
BEGIN TRY

          DECLARE @Sql NVARCHAR(Max);

          CREATE TABLE #tmp_client_id
            (
               client_id INT
            )

          SET @Sql='INSERT INTO #tmp_client_id Select '
                   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

          CREATE TABLE #tmp_project_id
            (
               project_id INT
            )

          SET @Sql='INSERT INTO #tmp_project_id Select '
                   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

          EXEC sp_executesql
            @Sql

IF @P_Invoice_Group_Id_To IS NULL SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;
IF @P_Invoice_Number_To IS NULL SET @P_Invoice_Number_To = @P_Invoice_Number_From;
IF @P_Batch_Id_To IS NULL SET @P_Batch_Id_To = @P_Batch_Id_From;


----------------
--Gross Amounts
----------------
INSERT INTO #stt_earnings
                      (idpay_card_gross,
                       idpay_card,
                       is_negative_adjustment,
                       idbatch,
                       idinvoice,
                       Batch_Type,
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
SELECT
			gross.Timecard_Gross_Id as idpay_card_gross,
			tcHed.Timecard_Header_Id as idpay_card,
			ISNULL(tcAdj.Is_Negative_Adjustment,0) as is_negative_adjustment,
			batch.Batch_id as idbatch,
			inv.Invoice_Id as idinvoice,
			batch.Batch_Type,
			inv.Invoice_Num,
			inv_grp.pay_date as invoice_date,
			inv_grp.Invoice_Group_Id as idinvoice_group,
			tcHed.Timecard_Header_Id as idtimecard_header,
			gross.Timecard_Day_Id as idtimecard_day,
			tcHed.Pay_Sheet_Id as idpay_sheet,
			sheet.Pay_Date as pay_sheet_pay_date,
			gross.Tk1_Val,
			gross.Tk2_Val,
			gross.Tk3_Val,
			gross.Tk4_Val,
			gross.Tk5_Val,
			gross.Tk6_Val,
			gross.Tk7_Val,
			gross.Tk8_Val,
			gross.Tk9_Val,
			gross.Tk10_Val,
			gross.G_Mult as multiplier,
			gross.G_Calc_Pay_Rate as calc_rate,
			gross.Hourly_Scale_Rate,
			gross.G_Hours as pay_units,
			gross.G_Gross as pay_amount,
			(CASE 
				WHEN payType.Is_Regular_Pay = 1
						AND ISNULL(payType.Is_Vacation,0) <> 1
						AND ISNULL(payType.Is_Holiday,0) <> 1 THEN
					gross.G_Hours
				ELSE
						0
			END) AS regular_hours,
			(CASE 
				WHEN payType.Is_Regular_Pay = 1
						AND ISNULL(payType.Is_Vacation,0) <> 1
						AND ISNULL(payType.Is_Holiday,0) <> 1 THEN
					gross.G_Gross
				ELSE
						0
			END) AS regular_earnings,
			(CASE
				WHEN payType.Is_Overtime_Pay = 1
						AND ISNULL(payType.is_Vacation, 0) <> 1
						AND ISNULL(payType.Is_Holiday, 0) <> 1 THEN
					gross.G_Hours
				ELSE
					0
			END) AS overtime_hours,
			(CASE
				WHEN payType.Is_Overtime_Pay = 1
						AND ISNULL(payType.is_Vacation, 0) <> 1
						AND ISNULL(payType.Is_Holiday, 0) <> 1 THEN
					gross.G_Gross
				ELSE
					0
			END) AS overtime_earnings,
			(CASE 
				WHEN payType.Is_Vacation = 1 THEN
					gross.G_hours
				ELSE
					0
			END) AS vacation_hours,
			(CASE 
				WHEN payType.Is_Vacation = 1 THEN
					gross.G_Gross
				ELSE
					0
			END) AS vacation_earnings,
			(CASE 
				WHEN payType.Is_Holiday = 1 THEN
					gross.G_hours
				ELSE
					0
			END) AS holiday_hours,
			(CASE 
				WHEN payType.Is_Holiday = 1 THEN
					gross.G_Gross
				ELSE
					0
			END) AS holiday_earnings,
			(CASE	
				WHEN payType.Is_Fringeable = 1 THEN
					gross.G_hours
				ELSE 
					0 
			END) AS pension_hours,
			inv_grp.pay_date AS invoice_group_pay_date,
			gross.Work_Start_Date,
			gross.Work_End_Date, 
			gross.Work_State,
			em_occ.Schedule_Occupation_Id AS idschedule_occupation,
			occ.Occ_Code,
			occ.Description AS occ_description,
			gross.Pay_Type_Id as idpay_type,
			payType.Pay_Type,
			payType.description AS pay_type_description,
            payType.scale AS pay_type_scale,
            payType.is_taxable AS pay_type_is_taxable,
            payType.is_fringeable AS pay_type_is_fringeable,
            payType.is_regular_pay AS pay_type_is_regular_pay,
            payType.is_overtime_pay AS pay_type_is_overtime_pay,
            payType.is_vacation AS pay_type_is_vacation,
            payType.is_holiday AS pay_type_is_holiday,
            payType.is_expense AS pay_type_is_expense,
            payType.Is_Other_Pay AS pay_type_is_session,
            tcHed.Union_Local_Id AS idUnionlocal,
            unLoc.union_id,
            unLoc.description AS union_description,
            tcHed.Contract_Id AS idContract,
            cont.contract_name,
            cont.description AS contract_description,
            contType.contract_type,
            tcHed.Project_Employee_Id AS idProject_employee,
            cli_emp.Eor_Employee_Id AS ideor_employee,
            mast.last_name AS eor_employee_last_name,
            mast.first_name AS eor_employee_first_name,
            mast.middle_initial AS eor_employee_middle_initial,
            mast.SSN AS eor_employee_ssn,
            loan.corp_name AS eor_loan_out_corp_name,
            loan.fed_id AS eor_loan_out_corp_fed_id,
            mast.ssn AS am_employee_num,
			(CASE
				WHEN eor_emp.Employee_Type_Id <> 2 THEN	
					1
				ELSE
					2
			END) AS pay_card_is_corp,
            inv_grp.Eor_Id AS ideor,
            eor.corp_code AS eor_corp_code,
            eor.corp_name AS eor_corp_name,
            inv_grp.Office_Id AS idOffice,
            inv_grp.Invoice_Office_Id idOffice_Invoice,
            office.Process_Center_Name AS office_process_center_name,
            office.Addr_Line_1 AS office_addr_line_1,
            office.Addr_Line_2 AS office_addr_line_2,
            office.Addr_City AS office_addr_city,
            office.Addr_State AS office_addr_state,
            office.Addr_Zip AS office_addr_zip,
            office.Addr_Country AS office_addr_country,
            office.phone AS office_phone,
            inv_grp.Client_Id AS idClient,
            cli.client_name,
            COALESCE(proj.Cost_Group_Id, cli.Cost_Group_Id) AS idcost_group,
            inv_grp.Project_Id AS idProject,
            proj.proj_name,
            proj.job_number,
            cliProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
            cliProd.prod_job_num AS client_prod_job_num,
            cliProd.description AS client_prod_job_description,
            sig.Signatory_Id AS idsignatory,
            sig.signatory_number,
            sig.signatory_name,
            payType.is_fringeable,
            inv_grp.is_checks_printed,
            inv_grp.is_sent_to_accounting,
            inv_grp.finalized_date
FROM		CapsPay.Tc_Timecard_Header tcHed
INNER JOIN	CapsPay.Pa_Batch batch					ON tcHed.Batch_Id = batch.Batch_Id
													AND tcHed.Is_Deleted = 0
													AND batch.Is_Deleted = 0
INNER JOIN 	CapsPay.Cl_Project proj					ON batch.Project_Id = proj.Project_Id
INNER JOIN	CapsPay.Cl_Client cli					ON proj.Client_Id = cli.Client_Id
INNER JOIN	CapsPay.Pr_Invoice inv					ON batch.Invoice_Id = inv.Invoice_id
													AND inv.Is_Deleted = 0
INNER JOIN	CapsPay.Pr_Invoice_Group inv_grp		ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
													AND inv_grp.Is_Deleted = 0
INNER JOIN	CapsPay.Ps_Pay_Sheet sheet				ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
													AND sheet.Is_Deleted = 0
INNER JOIN  CapsPay.Tc_Timecard_Gross gross			ON tcHed.Timecard_Header_Id = gross.Timecard_Header_Id
													AND gross.Is_Deleted = 0
INNER JOIN	CapsPay.Pr_Pay_Type payType				ON gross.Pay_Type_Id = payType.Pay_Type_Id
INNER JOIN  CapsPay.Aa_Eor	eor						ON inv_grp.Eor_Id = eor.Eor_Id
LEFT JOIN	CapsPay.Ax_Union_Local unLoc			ON tcHed.Union_Local_Id = unLoc.Union_Local_Id
LEFT JOIN	CapsPay.Hg_Contract cont				ON tcHed.Contract_Id = cont.Contract_Id
LEFT JOIN	CapsPay.Ax_Office office				ON inv_grp.Office_Id = office.Office_Id
LEFT JOIN	CapsPay.Em_Occupation em_occ			ON tcHed.Occupation_Id = em_occ.Occupation_Id
LEFT JOIN	CapsPay.Hg_Schedule_Occupation occ		ON em_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id 
LEFT JOIN	CapsPay.Cl_Client_Prod_Job_Num cliprod	ON iif(isnull(gross.client_prod_job_num_id, 0) <> 0, gross.client_prod_job_num_id, iif(
                                                       isnull(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id,
													   iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
													   Proj.client_prod_job_num_id, NULL))) = cliprod.Client_Prod_Job_Num_Id
LEFT JOIN	CapsPay.Aa_Signatory sig				ON proj.Signatory_Number = sig.Signatory_Number
													AND inv_grp.Eor_Id = sig.Eor_Id
													AND sig.Is_Deleted = 0
LEFT JOIN	CapsPay.Em_Project_Employee proj_emp	ON tcHed.Project_Employee_Id = proj_emp.Project_Employee_Id
LEFT JOIN	CapsPay.Em_Employee cli_emp				ON proj_emp.Employee_Id = cli_emp.Employee_Id
LEFT JOIN	CapsPay.Eo_Eor_Employee eor_emp			ON cli_emp.Eor_Employee_Id = eor_emp.Eor_Employee_Id
INNER JOIN	CapsPay.Eo_Eor_Employee_Master mast		ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
LEFT JOIN	CapsPay.Eo_Eor_Loan_Out_Corp loan		ON eor_emp.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
LEFT JOIN	CapsPay.Tc_Timecard_Header_Adjustment tcadj		ON tcHed.Timecard_Header_Id = tcadj.Timecard_Header_Id
LEFT JOIN	CapsPay.Hg_Contract_Type contType		on cont.Contract_Type_Id = contType.Contract_Type_Id
WHERE      tched.is_deleted = 0
                     AND (Eor.eor_id = @P_Eor_Id)
                     AND (@P_Invoice_Group_Id_From IS NULL
                           OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                               AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                     AND (@P_Invoice_Id_From IS NULL
                           OR (Inv.invoice_id >= @P_Invoice_Id_From
                               AND Inv.invoice_id <= @P_Invoice_Id_To))
                     AND (@P_Invoice_Number_From IS NULL
                           OR (Inv.invoice_num >= @P_Invoice_Number_From
                               AND Inv.invoice_num <= @P_Invoice_Number_To))
                     AND (@P_Batch_Id_From IS NULL
                           OR (batch.batch_id >= @P_Batch_Id_From
                               AND batch.batch_id <= @P_Batch_Id_To))
                     AND (@P_Invoice_Date_From IS NULL
                           OR (inv_grp.pay_date >= @P_Invoice_Date_From
                               AND inv_grp.pay_date <= @P_Invoice_Date_To))
                     AND (@P_Office_Id_From IS NULL
                           OR (inv_grp.office_id >= @P_Office_Id_From
                               AND inv_grp.office_id <= @P_Office_Id_To))
                     AND (@P_Process_Center_Name_From IS NULL
                           OR (office.process_center_name >= @P_Process_Center_Name_From
                               AND office.process_center_name <= @P_Process_Center_Name_To))
                     AND (@P_Client_Id IS NULL
                           OR (cli.client_id IN (SELECT *
                                                FROM   #tmp_client_id)))
                     AND (@P_Project_Id IS NULL
                           OR (proj.project_id IN (SELECT *
                                                   FROM   #tmp_project_id)))
                     AND (@P_Union_Local_Id_From IS NULL
                           OR (tched.union_local_id >= @P_Union_Local_Id_From
                               AND tched.union_local_id <= @P_Union_Local_Id_To))
                     AND (@P_Union_Id_From IS NULL
                           OR (unLoc.union_id >= @P_Union_Id_From
                               AND unLoc.union_id <= @P_Union_Id_To))
                     AND (@P_Contract_Id_From IS NULL
                           OR (tcHed.contract_id >= @P_Contract_Id_From
                               AND tcHed.contract_id <= @P_Contract_Id_To))
                     AND (@P_Contract_Name_From IS NULL
                           OR (Cont.contract_name >= @P_Contract_Name_From
                               AND Cont.contract_name <= @P_Contract_Name_To))
                     AND (@P_Check_Date_From IS NULL
                           OR (sheet.pay_date >= @P_Check_Date_From
                               AND sheet.pay_date <= @P_Check_Date_To))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR (gross.Work_Start_Date >= @P_Work_Start_Date_From
                               AND gross.Work_Start_Date <= @P_Work_Start_Date_To))
                     AND (@P_Work_State_From IS NULL
                           OR (gross.Work_State >= @P_Work_State_From
                               AND gross.Work_State <= @P_Work_State_To))
                     AND (inv_grp.is_sent_to_accounting = 1
                           OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Number_From IS NOT NULL
                                    AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                OR (@P_Batch_Id_From IS NOT NULL
                                    AND @P_Batch_Id_From = @P_Batch_Id_To)))
---------------
--Expense Amounts
---------------
INSERT INTO #stt_earnings
                      (idpay_card_gross,
                       idpay_card,
                       is_negative_adjustment,
                       idbatch,
                       idinvoice,
                       Batch_Type,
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
SELECT
			expense.Timecard_Expense_Id as idpay_card_gross,
			tcHed.Timecard_Header_Id as idpay_card,
			ISNULL(tcAdj.Is_Negative_Adjustment,0) as is_negative_adjustment,
			batch.Batch_id as idbatch,
			inv.Invoice_Id as idinvoice,
			batch.Batch_Type,
			inv.Invoice_Num,
			inv_grp.pay_date as invoice_date,
			inv_grp.Invoice_Group_Id as idinvoice_group,
			tcHed.Timecard_Header_Id as idtimecard_header,
			'' as idtimecard_day,
			tcHed.Pay_Sheet_Id as idpay_sheet,
			sheet.Pay_Date as pay_sheet_pay_date,
			expense.Tk1_Val,
			expense.Tk2_Val,
			expense.Tk3_Val,
			expense.Tk4_Val,
			expense.Tk5_Val,
			expense.Tk6_Val,
			expense.Tk7_Val,
			expense.Tk8_Val,
			expense.Tk9_Val,
			expense.Tk10_Val,
			'100' AS multiplier,
			expense.expense_rate AS calc_rate,
			expense.Expense_Rate AS Hourly_Scale_Rate,
			1.00 as pay_units,
			Expense.Expense_Amount as pay_amount,
			(CASE 
				WHEN payType.Is_Regular_Pay = 1
						AND ISNULL(payType.Is_Vacation,0) <> 1
						AND ISNULL(payType.Is_Holiday,0) <> 1 THEN
						1
				ELSE
						0
			END) AS regular_hours,
			(CASE 
				WHEN payType.Is_Regular_Pay = 1
						AND ISNULL(payType.Is_Vacation,0) <> 1
						AND ISNULL(payType.Is_Holiday,0) <> 1 THEN
						expense.Expense_Amount
				ELSE
						0
			END) AS regular_earnings,
			(CASE
				WHEN payType.Is_Overtime_Pay = 1
						AND ISNULL(payType.is_Vacation, 0) <> 1
						AND ISNULL(payType.Is_Holiday, 0) <> 1 THEN
					1
				ELSE
					0
			END) AS overtime_hours,
			(CASE
				WHEN payType.Is_Overtime_Pay = 1
						AND ISNULL(payType.is_Vacation, 0) <> 1
						AND ISNULL(payType.Is_Holiday, 0) <> 1 THEN
					expense.Expense_Amount
				ELSE
					0
			END) AS overtime_earnings,
			(CASE 
				WHEN payType.Is_Vacation = 1 THEN
					1
				ELSE
					0
			END) AS vacation_hours,
			(CASE 
				WHEN payType.Is_Vacation = 1 THEN
					expense.Expense_Amount
				ELSE
					0
			END) AS vacation_earnings,
			(CASE 
				WHEN payType.Is_Holiday = 1 THEN
					1
				ELSE
					0
			END) AS holiday_hours,
			(CASE 
				WHEN payType.Is_Holiday = 1 THEN
					expense.Expense_Amount
				ELSE
					0
			END) AS holiday_earnings,
			(CASE	
				WHEN payType.Is_Fringeable = 1 THEN
					1
				ELSE 
					0 
			END) AS pension_hours,
			inv_grp.pay_date AS invoice_group_pay_date,
			expense.Expense_Date AS Work_Start_Date,
			expense.Expense_Date AS Work_End_Date, 
			Loc.Loc_State AS Work_State,
			em_occ.Schedule_Occupation_Id AS idschedule_occupation,
			occ.Occ_Code,
			occ.Description AS occ_description,
			expense.Pay_Type_Id as idpay_type,
			payType.Pay_Type,
			payType.description AS pay_type_description,
            payType.scale AS pay_type_scale,
            payType.is_taxable AS pay_type_is_taxable,
            payType.is_fringeable AS pay_type_is_fringeable,
            payType.is_regular_pay AS pay_type_is_regular_pay,
            payType.is_overtime_pay AS pay_type_is_overtime_pay,
            payType.is_vacation AS pay_type_is_vacation,
            payType.is_holiday AS pay_type_is_holiday,
            payType.is_expense AS pay_type_is_expense,
            payType.Is_Other_Pay AS pay_type_is_session,
            tcHed.Union_Local_Id AS idUnionlocal,
            unLoc.union_id,
            unLoc.description AS union_description,
            tcHed.Contract_Id AS idContract,
            cont.contract_name,
            cont.description AS contract_description,
            contType.contract_type,
            tcHed.Project_Employee_Id AS idProject_employee,
            cli_emp.Eor_Employee_Id AS ideor_employee,
            mast.last_name AS eor_employee_last_name,
            mast.first_name AS eor_employee_first_name,
            mast.middle_initial AS eor_employee_middle_initial,
            mast.SSN AS eor_employee_ssn,
            loan.corp_name AS eor_loan_out_corp_name,
            loan.fed_id AS eor_loan_out_corp_fed_id,
            mast.ssn AS am_employee_num,
			(CASE
				WHEN eor_emp.Employee_Type_Id <> 2 THEN	
					1
				ELSE
					2
			END) AS pay_card_is_corp,
            inv_grp.Eor_Id AS ideor,
            eor.corp_code AS eor_corp_code,
            eor.corp_name AS eor_corp_name,
            inv_grp.Office_Id AS idOffice,
            inv_grp.Invoice_Office_Id idOffice_Invoice,
            office.Process_Center_Name AS office_process_center_name,
            office.Addr_Line_1 AS office_addr_line_1,
            office.Addr_Line_2 AS office_addr_line_2,
            office.Addr_City AS office_addr_city,
            office.Addr_State AS office_addr_state,
            office.Addr_Zip AS office_addr_zip,
            office.Addr_Country AS office_addr_country,
            office.phone AS office_phone,
            inv_grp.Client_Id AS idClient,
            cli.client_name,
            COALESCE(proj.Cost_Group_Id, cli.Cost_Group_Id) AS idcost_group,
            inv_grp.Project_Id AS idProject,
            proj.proj_name,
            proj.job_number,
            cliProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
            cliProd.prod_job_num AS client_prod_job_num,
            cliProd.description AS client_prod_job_description,
            sig.Signatory_Id AS idsignatory,
            sig.signatory_number,
            sig.signatory_name,
            payType.is_fringeable,
            inv_grp.is_checks_printed,
            inv_grp.is_sent_to_accounting,
            inv_grp.finalized_date
FROM		CapsPay.Tc_Timecard_Header tcHed
INNER JOIN	CapsPay.Pa_Batch batch					ON tcHed.Batch_Id = batch.Batch_Id
													AND tcHed.Is_Deleted = 0
													AND batch.Is_Deleted = 0
INNER JOIN 	CapsPay.Cl_Project proj					ON batch.Project_Id = proj.Project_Id
INNER JOIN	CapsPay.Cl_Client cli					ON proj.Client_Id = cli.Client_Id
INNER JOIN	CapsPay.Pr_Invoice inv					ON batch.Invoice_Id = inv.Invoice_id
													AND inv.Is_Deleted = 0
INNER JOIN	CapsPay.Pr_Invoice_Group inv_grp		ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
													AND inv_grp.Is_Deleted = 0
INNER JOIN	CapsPay.Ps_Pay_Sheet sheet				ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
													AND sheet.Is_Deleted = 0
INNER JOIN  CapsPay.Tc_Expense expense				ON tcHed.Timecard_Header_Id = expense.Timecard_Header_Id
													AND expense.Is_Deleted = 0
INNER JOIN	CapsPay.Pr_Pay_Type payType				ON expense.Pay_Type_Id = payType.Pay_Type_Id
INNER JOIN  CapsPay.Aa_Eor	eor						ON inv_grp.Eor_Id = eor.Eor_Id
LEFT JOIN	CapsPay.Ax_Union_Local unLoc			ON tcHed.Union_Local_Id = unLoc.Union_Local_Id
LEFT JOIN	CapsPay.Hg_Contract cont				ON tcHed.Contract_Id = cont.Contract_Id
LEFT JOIN	CapsPay.Ax_Office office				ON inv_grp.Office_Id = office.Office_Id
LEFT JOIN	CapsPay.Em_Occupation em_occ			ON tcHed.Occupation_Id = em_occ.Occupation_Id
LEFT JOIN	CapsPay.Hg_Schedule_Occupation occ		ON em_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id 
LEFT JOIN	CapsPay.Cl_Client_Prod_Job_Num cliprod	ON iif(isnull(expense.client_prod_job_num_id, 0) <> 0, expense.client_prod_job_num_id, iif(
                                                       isnull(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id,
													   iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
													   Proj.client_prod_job_num_id, NULL))) = cliprod.Client_Prod_Job_Num_Id
LEFT JOIN	CapsPay.Aa_Signatory sig				ON proj.Signatory_Number = sig.Signatory_Number
													AND inv_grp.Eor_Id = sig.Eor_Id
													AND sig.Is_Deleted = 0
LEFT JOIN	CapsPay.Em_Project_Employee proj_emp	ON tcHed.Project_Employee_Id = proj_emp.Project_Employee_Id
LEFT JOIN	CapsPay.Em_Employee cli_emp				ON proj_emp.Employee_Id = cli_emp.Employee_Id
LEFT JOIN	CapsPay.Eo_Eor_Employee eor_emp			ON cli_emp.Eor_Employee_Id = eor_emp.Eor_Employee_Id
INNER JOIN	CapsPay.Eo_Eor_Employee_Master mast		ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
LEFT JOIN	CapsPay.Eo_Eor_Loan_Out_Corp loan		ON eor_emp.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
LEFT JOIN	CapsPay.Tc_Timecard_Header_Adjustment tcadj		ON tcHed.Timecard_Header_Id = tcadj.Timecard_Header_Id
LEFT JOIN	CapsPay.Hg_Contract_Type contType		on cont.Contract_Type_Id = contType.Contract_Type_Id
LEFT JOIN	Capspay.Su_Location loc					ON Loc.location_id = isnull(expense.Location_Id, tcHed.location_id)
													AND Loc.is_deleted = 0
WHERE      tched.is_deleted = 0
                     AND (Eor.eor_id = @P_Eor_Id)
                     AND (@P_Invoice_Group_Id_From IS NULL
                           OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                               AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                     AND (@P_Invoice_Id_From IS NULL
                           OR (Inv.invoice_id >= @P_Invoice_Id_From
                               AND Inv.invoice_id <= @P_Invoice_Id_To))
                     AND (@P_Invoice_Number_From IS NULL
                           OR (Inv.invoice_num >= @P_Invoice_Number_From
                               AND Inv.invoice_num <= @P_Invoice_Number_To))
                     AND (@P_Batch_Id_From IS NULL
                           OR (batch.batch_id >= @P_Batch_Id_From
                               AND batch.batch_id <= @P_Batch_Id_To))
                     AND (@P_Invoice_Date_From IS NULL
                           OR (inv_grp.pay_date >= @P_Invoice_Date_From
                               AND inv_grp.pay_date <= @P_Invoice_Date_To))
                     AND (@P_Office_Id_From IS NULL
                           OR (inv_grp.office_id >= @P_Office_Id_From
                               AND inv_grp.office_id <= @P_Office_Id_To))
                     AND (@P_Process_Center_Name_From IS NULL
                           OR (office.process_center_name >= @P_Process_Center_Name_From
                               AND office.process_center_name <= @P_Process_Center_Name_To))
                     AND (@P_Client_Id IS NULL
                           OR (cli.client_id IN (SELECT *
                                                FROM   #tmp_client_id)))
                     AND (@P_Project_Id IS NULL
                           OR (proj.project_id IN (SELECT *
                                                   FROM   #tmp_project_id)))
                     AND (@P_Union_Local_Id_From IS NULL
                           OR (tched.union_local_id >= @P_Union_Local_Id_From
                               AND tched.union_local_id <= @P_Union_Local_Id_To))
                     AND (@P_Union_Id_From IS NULL
                           OR (unLoc.union_id >= @P_Union_Id_From
                               AND unLoc.union_id <= @P_Union_Id_To))
                     AND (@P_Contract_Id_From IS NULL
                           OR (tcHed.contract_id >= @P_Contract_Id_From
                               AND tcHed.contract_id <= @P_Contract_Id_To))
                     AND (@P_Contract_Name_From IS NULL
                           OR (Cont.contract_name >= @P_Contract_Name_From
                               AND Cont.contract_name <= @P_Contract_Name_To))
                     AND (@P_Check_Date_From IS NULL
                           OR (sheet.pay_date >= @P_Check_Date_From
                               AND sheet.pay_date <= @P_Check_Date_To))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR (expense.Expense_Date >= @P_Work_Start_Date_From
                               AND expense.Expense_Date <= @P_Work_Start_Date_To))
                     AND (@P_Work_State_From IS NULL
                           OR (loc.Loc_State >= @P_Work_State_From
                               AND loc.Loc_State <= @P_Work_State_To))
                     AND (inv_grp.is_sent_to_accounting = 1
                           OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Number_From IS NOT NULL
                                    AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                OR (@P_Batch_Id_From IS NOT NULL
                                    AND @P_Batch_Id_From = @P_Batch_Id_To)))


INSERT INTO #stt_earnings
                      (idpay_card_gross,
                       idpay_card,
                       is_negative_adjustment,
                       idbatch,
                       idinvoice,
                       Batch_Type,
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
SELECT
			other.Timecard_Other_Pay_Id as idpay_card_gross,
			tcHed.Timecard_Header_Id as idpay_card,
			ISNULL(tcAdj.Is_Negative_Adjustment,0) as is_negative_adjustment,
			batch.Batch_id as idbatch,
			inv.Invoice_Id as idinvoice,
			batch.Batch_Type,
			inv.Invoice_Num,
			inv_grp.pay_date as invoice_date,
			inv_grp.Invoice_Group_Id as idinvoice_group,
			tcHed.Timecard_Header_Id as idtimecard_header,
			'' as idtimecard_day,
			tcHed.Pay_Sheet_Id as idpay_sheet,
			sheet.Pay_Date as pay_sheet_pay_date,
			other.Tk1_Val,
			other.Tk2_Val,
			other.Tk3_Val,
			other.Tk4_Val,
			other.Tk5_Val,
			other.Tk6_Val,
			other.Tk7_Val,
			other.Tk8_Val,
			other.Tk9_Val,
			other.Tk10_Val,
			'100' AS multiplier,
			other.Other_Pay_Rate AS calc_rate,
			other.Other_Pay_Rate AS Hourly_Scale_Rate,
			1.00 as pay_units,
			other.Other_Pay_Total_Gross as pay_amount,
			(CASE 
				WHEN payType.Is_Regular_Pay = 1
						AND ISNULL(payType.Is_Vacation,0) <> 1
						AND ISNULL(payType.Is_Holiday,0) <> 1 THEN
						1
				ELSE
						0
			END) AS regular_hours,
			(CASE 
				WHEN payType.Is_Regular_Pay = 1
						AND ISNULL(payType.Is_Vacation,0) <> 1
						AND ISNULL(payType.Is_Holiday,0) <> 1 THEN
						other.Other_Pay_Total_Gross
				ELSE
						0
			END) AS regular_earnings,
			(CASE
				WHEN payType.Is_Overtime_Pay = 1
						AND ISNULL(payType.is_Vacation, 0) <> 1
						AND ISNULL(payType.Is_Holiday, 0) <> 1 THEN
					1
				ELSE
					0
			END) AS overtime_hours,
			(CASE
				WHEN payType.Is_Overtime_Pay = 1
						AND ISNULL(payType.is_Vacation, 0) <> 1
						AND ISNULL(payType.Is_Holiday, 0) <> 1 THEN
					other.Other_Pay_Total_Gross
				ELSE
					0
			END) AS overtime_earnings,
			(CASE 
				WHEN payType.Is_Vacation = 1 THEN
					1
				ELSE
					0
			END) AS vacation_hours,
			(CASE 
				WHEN payType.Is_Vacation = 1 THEN
					other.Other_Pay_Total_Gross
				ELSE
					0
			END) AS vacation_earnings,
			(CASE 
				WHEN payType.Is_Holiday = 1 THEN
					1
				ELSE
					0
			END) AS holiday_hours,
			(CASE 
				WHEN payType.Is_Holiday = 1 THEN
					other.Other_Pay_Total_Gross
				ELSE
					0
			END) AS holiday_earnings,
			(CASE	
				WHEN payType.Is_Fringeable = 1 THEN
					1
				ELSE 
					0 
			END) AS pension_hours,
			inv_grp.pay_date AS invoice_group_pay_date,
			other.Other_Pay_Date AS Work_Start_Date,
			other.Other_Pay_Date AS Work_End_Date, 
			Loc.Loc_State AS Work_State,
			em_occ.Schedule_Occupation_Id AS idschedule_occupation,
			occ.Occ_Code,
			occ.Description AS occ_description,
			other.Pay_Type_Id as idpay_type,
			payType.Pay_Type,
			payType.description AS pay_type_description,
            payType.scale AS pay_type_scale,
            payType.is_taxable AS pay_type_is_taxable,
            payType.is_fringeable AS pay_type_is_fringeable,
            payType.is_regular_pay AS pay_type_is_regular_pay,
            payType.is_overtime_pay AS pay_type_is_overtime_pay,
            payType.is_vacation AS pay_type_is_vacation,
            payType.is_holiday AS pay_type_is_holiday,
            payType.is_expense AS pay_type_is_expense,
            payType.Is_Other_Pay AS pay_type_is_session,
            tcHed.Union_Local_Id AS idUnionlocal,
            unLoc.union_id,
            unLoc.description AS union_description,
            tcHed.Contract_Id AS idContract,
            cont.contract_name,
            cont.description AS contract_description,
            contType.contract_type,
            tcHed.Project_Employee_Id AS idProject_employee,
            cli_emp.Eor_Employee_Id AS ideor_employee,
            mast.last_name AS eor_employee_last_name,
            mast.first_name AS eor_employee_first_name,
            mast.middle_initial AS eor_employee_middle_initial,
            mast.SSN AS eor_employee_ssn,
            loan.corp_name AS eor_loan_out_corp_name,
            loan.fed_id AS eor_loan_out_corp_fed_id,
            mast.ssn AS am_employee_num,
			(CASE
				WHEN eor_emp.Employee_Type_Id <> 2 THEN	
					1
				ELSE
					2
			END) AS pay_card_is_corp,
            inv_grp.Eor_Id AS ideor,
            eor.corp_code AS eor_corp_code,
            eor.corp_name AS eor_corp_name,
            inv_grp.Office_Id AS idOffice,
            inv_grp.Invoice_Office_Id idOffice_Invoice,
            office.Process_Center_Name AS office_process_center_name,
            office.Addr_Line_1 AS office_addr_line_1,
            office.Addr_Line_2 AS office_addr_line_2,
            office.Addr_City AS office_addr_city,
            office.Addr_State AS office_addr_state,
            office.Addr_Zip AS office_addr_zip,
            office.Addr_Country AS office_addr_country,
            office.phone AS office_phone,
            inv_grp.Client_Id AS idClient,
            cli.client_name,
            COALESCE(proj.Cost_Group_Id, cli.Cost_Group_Id) AS idcost_group,
            inv_grp.Project_Id AS idProject,
            proj.proj_name,
            proj.job_number,
            cliProd.Client_Prod_Job_Num_Id AS idclient_prod_job_num,
            cliProd.prod_job_num AS client_prod_job_num,
            cliProd.description AS client_prod_job_description,
            sig.Signatory_Id AS idsignatory,
            sig.signatory_number,
            sig.signatory_name,
            payType.is_fringeable,
            inv_grp.is_checks_printed,
            inv_grp.is_sent_to_accounting,
            inv_grp.finalized_date
FROM		CapsPay.Tc_Timecard_Header tcHed
INNER JOIN	CapsPay.Pa_Batch batch					ON tcHed.Batch_Id = batch.Batch_Id
													AND tcHed.Is_Deleted = 0
													AND batch.Is_Deleted = 0
INNER JOIN 	CapsPay.Cl_Project proj					ON batch.Project_Id = proj.Project_Id
INNER JOIN	CapsPay.Cl_Client cli					ON proj.Client_Id = cli.Client_Id
INNER JOIN	CapsPay.Pr_Invoice inv					ON batch.Invoice_Id = inv.Invoice_id
													AND inv.Is_Deleted = 0
INNER JOIN	CapsPay.Pr_Invoice_Group inv_grp		ON inv.Invoice_Group_Id = inv_grp.Invoice_Group_Id
													AND inv_grp.Is_Deleted = 0
INNER JOIN	CapsPay.Ps_Pay_Sheet sheet				ON tcHed.Pay_Sheet_Id = sheet.Pay_Sheet_Id
													AND sheet.Is_Deleted = 0
INNER JOIN  CapsPay.Tc_Other_Pay other				ON tcHed.Timecard_Header_Id = other.Timecard_Header_Id
													AND other.Is_Deleted = 0
INNER JOIN	CapsPay.Pr_Pay_Type payType				ON other.Pay_Type_Id = payType.Pay_Type_Id
INNER JOIN  CapsPay.Aa_Eor	eor						ON inv_grp.Eor_Id = eor.Eor_Id
LEFT JOIN	CapsPay.Ax_Union_Local unLoc			ON tcHed.Union_Local_Id = unLoc.Union_Local_Id
LEFT JOIN	CapsPay.Hg_Contract cont				ON tcHed.Contract_Id = cont.Contract_Id
LEFT JOIN	CapsPay.Ax_Office office				ON inv_grp.Office_Id = office.Office_Id
LEFT JOIN	CapsPay.Em_Occupation em_occ			ON tcHed.Occupation_Id = em_occ.Occupation_Id
LEFT JOIN	CapsPay.Hg_Schedule_Occupation occ		ON em_occ.Schedule_Occupation_Id = occ.Schedule_Occupation_Id 
LEFT JOIN	CapsPay.Cl_Client_Prod_Job_Num cliprod	ON iif(isnull(tched.client_prod_job_num_id, 0) <> 0, tched.client_prod_job_num_id, iif(
                                                       isnull(batch.client_prod_job_num_id, 0) <> 0, batch.client_prod_job_num_id,
													   iif(isnull(Proj.client_prod_job_num_id, 0) <> 0,
													   Proj.client_prod_job_num_id, NULL))) = cliprod.Client_Prod_Job_Num_Id
LEFT JOIN	CapsPay.Aa_Signatory sig				ON proj.Signatory_Number = sig.Signatory_Number
													AND inv_grp.Eor_Id = sig.Eor_Id
													AND sig.Is_Deleted = 0
LEFT JOIN	CapsPay.Em_Project_Employee proj_emp	ON tcHed.Project_Employee_Id = proj_emp.Project_Employee_Id
LEFT JOIN	CapsPay.Em_Employee cli_emp				ON proj_emp.Employee_Id = cli_emp.Employee_Id
LEFT JOIN	CapsPay.Eo_Eor_Employee eor_emp			ON cli_emp.Eor_Employee_Id = eor_emp.Eor_Employee_Id
INNER JOIN	CapsPay.Eo_Eor_Employee_Master mast		ON eor_emp.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
LEFT JOIN	CapsPay.Eo_Eor_Loan_Out_Corp loan		ON eor_emp.Eor_Loan_Out_Corp_Id = loan.Eor_Loan_Out_Corp_Id
LEFT JOIN	CapsPay.Tc_Timecard_Header_Adjustment tcadj		ON tcHed.Timecard_Header_Id = tcadj.Timecard_Header_Id
LEFT JOIN	CapsPay.Hg_Contract_Type contType		on cont.Contract_Type_Id = contType.Contract_Type_Id
LEFT JOIN	Capspay.Su_Location loc					ON Loc.location_id = tcHed.location_id
													AND Loc.is_deleted = 0
WHERE      tched.is_deleted = 0
                     AND (Eor.eor_id = @P_Eor_Id)
                     AND (@P_Invoice_Group_Id_From IS NULL
                           OR (inv_grp.invoice_group_id >= @P_Invoice_Group_Id_From
                               AND inv_grp.invoice_group_id <= @P_Invoice_Group_Id_To))
                     AND (@P_Invoice_Id_From IS NULL
                           OR (Inv.invoice_id >= @P_Invoice_Id_From
                               AND Inv.invoice_id <= @P_Invoice_Id_To))
                     AND (@P_Invoice_Number_From IS NULL
                           OR (Inv.invoice_num >= @P_Invoice_Number_From
                               AND Inv.invoice_num <= @P_Invoice_Number_To))
                     AND (@P_Batch_Id_From IS NULL
                           OR (batch.batch_id >= @P_Batch_Id_From
                               AND batch.batch_id <= @P_Batch_Id_To))
                     AND (@P_Invoice_Date_From IS NULL
                           OR (inv_grp.pay_date >= @P_Invoice_Date_From
                               AND inv_grp.pay_date <= @P_Invoice_Date_To))
                     AND (@P_Office_Id_From IS NULL
                           OR (inv_grp.office_id >= @P_Office_Id_From
                               AND inv_grp.office_id <= @P_Office_Id_To))
                     AND (@P_Process_Center_Name_From IS NULL
                           OR (office.process_center_name >= @P_Process_Center_Name_From
                               AND office.process_center_name <= @P_Process_Center_Name_To))
                     AND (@P_Client_Id IS NULL
                           OR (cli.client_id IN (SELECT *
                                                FROM   #tmp_client_id)))
                     AND (@P_Project_Id IS NULL
                           OR (proj.project_id IN (SELECT *
                                                   FROM   #tmp_project_id)))
                     AND (@P_Union_Local_Id_From IS NULL
                           OR (tched.union_local_id >= @P_Union_Local_Id_From
                               AND tched.union_local_id <= @P_Union_Local_Id_To))
                     AND (@P_Union_Id_From IS NULL
                           OR (unLoc.union_id >= @P_Union_Id_From
                               AND unLoc.union_id <= @P_Union_Id_To))
                     AND (@P_Contract_Id_From IS NULL
                           OR (tcHed.contract_id >= @P_Contract_Id_From
                               AND tcHed.contract_id <= @P_Contract_Id_To))
                     AND (@P_Contract_Name_From IS NULL
                           OR (Cont.contract_name >= @P_Contract_Name_From
                               AND Cont.contract_name <= @P_Contract_Name_To))
                     AND (@P_Check_Date_From IS NULL
                           OR (sheet.pay_date >= @P_Check_Date_From
                               AND sheet.pay_date <= @P_Check_Date_To))
                     AND (@P_Work_Start_Date_From IS NULL
                           OR (other.Other_Pay_Date >= @P_Work_Start_Date_From
                               AND other.Other_Pay_Date <= @P_Work_Start_Date_To))
                     AND (@P_Work_State_From IS NULL
                           OR (loc.Loc_State >= @P_Work_State_From
                               AND loc.Loc_State <= @P_Work_State_To))
                     AND (inv_grp.is_sent_to_accounting = 1
                           OR ((@P_Invoice_Group_Id_From IS NOT NULL
                                AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
                                OR (@P_Invoice_Number_From IS NOT NULL
                                    AND @P_Invoice_Number_From = @P_Invoice_Number_To)
                                OR (@P_Batch_Id_From IS NOT NULL
                                    AND @P_Batch_Id_From = @P_Batch_Id_To)))
      END TRY

      BEGIN CATCH
          SELECT error_number() AS ErrorNumber,
                 error_severity() AS ErrorSeverity,
                 error_state() AS ErrorState,
                 error_procedure() AS ErrorProcedure,
                 error_line() AS ErrorLine,
                 error_message() AS ErrorMessage;
      END CATCH
  END 
GO
