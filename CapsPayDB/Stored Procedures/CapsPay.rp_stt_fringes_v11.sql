SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON

GO
CREATE PROCEDURE [CapsPay].[rp_stt_fringes_v11] @P_Eor_Id                   TINYINT,
                                               
                                               @P_Invoice_Number_From      BIGINT,
                                               @P_Invoice_Number_To        BIGINT
                                               
AS
  BEGIN
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

	BEGIN TRY

			SET @P_Invoice_Number_From      = ISNULL(@P_Invoice_Number_From,-1)
			SET @P_Invoice_Number_To        = ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)
			
			DROP TABLE IF EXISTS #tmp_fringe_id
			CREATE TABLE #tmp_fringe_id
			(
			fringe_id BIGINT
			)
		
			DECLARE @sqltext NVARCHAR(MAX)
			DECLARE @where NVARCHAR(MAX)

			SET @sqltext = ''
			SET @where = ''

			SET @sqltext='
			INSERT INTO #tmp_fringe_id (fringe_id)
			SELECT distinct tcf.Tc_Fringe_Id
			FROM CapsPay.Pr_Invoice_Group ig
			INNER JOIN CapsPay.Ps_Pay_Sheet ps ON ps.Invoice_Group_Id = ig.Invoice_Group_Id AND ps.Is_Deleted=0
			INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = ig.Invoice_Group_Id AND inv.Is_Deleted=0
			INNER JOIN Capspay.Pa_Batch pb ON pb.Invoice_Id = inv.Invoice_Id AND pb.Is_Deleted=0
			INNER JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id
			INNER JOIN CapsPay.Tc_Timecard_Header tch ON tch.Pay_Sheet_Id = ps.Pay_Sheet_Id AND pb.batch_id = tch.batch_id AND tch.Is_Deleted=0
			INNER JOIN Capspay.Tc_Fringe tcf ON tch.timecard_header_id = tcf.timecard_header_id AND tcf.is_deleted = 0'

			SET @where=
			'
			WHERE (ig.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+')     
             AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  =-1
                   OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'
                       AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))'


			SET @sqltext = @sqltext + @where
			
			EXEC SP_EXECUTESQL @sqltext

			CREATE INDEX Tfringe_idx
			ON #tmp_fringe_id (fringe_id)


      INSERT INTO #stt_fringes
                  (idtc_fringe,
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
                   idcost_group)
      SELECT     tcf.tc_fringe_id,
                 frl.fr_fringe_line_id,
                 frt.fr_fringe_type_id,
                 tch.timecard_header_id,
                 tcf.timecard_day_id,
                 --	tc_timecard_day.idTimecard_day,
                 ps.pay_sheet_id,
                 Pr_Invoice_Group.invoice_group_id,
                 --	pc_pay_card.idPay_Card,
                 tch.timecard_header_id AS idpay_card,
                 pb.batch_id,
                 Pr_Invoice.invoice_id,
                 pb.batch_type,
                 Pr_Invoice.invoice_num,
                 Pr_Invoice_Group.pay_date AS invoice_date,
                 tcf.tk1_val,
                 tcf.tk2_val,
                 tcf.tk3_val,
                 tcf.tk4_val,
                 tcf.tk5_val,
                 tcf.tk6_val,
                 tcf.tk7_val,
                 tcf.tk8_val,
                 tcf.tk9_val,
                 tcf.tk10_val,
                 tcf.tk1_val_fringe,
                 Hg_Schedule_Occupation.schedule_occupation_id,
                 Hg_Schedule_Occupation.occ_code,
                 Hg_Schedule_Occupation.description AS occ_description,
                 --	hg_schedule_occupation.occ_code as occ_code,
                 --	hg_schedule_occupation.description as occ_description,
                 frt.fringe_type,
                 frt.fringe_sub_type,
                 ISNULL(frt.is_vacation, 0) AS fringe_type_is_vacation,
                 isnull(frt.is_holiday, 0) AS fringe_type_is_holiday,
                 isnull(frt.is_pension, 0) AS fringe_type_is_pension,
                 isnull(frt.is_welfare, 0) AS fringe_type_is_welfare,
                 isnull(frt.is_annuity, 0) AS fringe_type_is_annuity,
                 isnull(frt.is_401k, 0) AS fringe_type_is_401k,
                 frt.description AS fringe_type_description,
                 tcf.fringe_quantity,
                 tcf.fringe_rate,
                 tcf.multiplier_code AS fringe_multiplier_code,
                 tcf.fringe_amount AS fringe_amount,
                 Ax_Union_Local.union_local_id,
                 --	tch.union_id,
                 Ax_Union_Local.union_id,
                 Ax_Union_Local.description AS union_description,
                 --	tch.idContract,
                 Hg_Contract.contract_id,
                 Hg_Contract.contract_name,
                 Hg_Contract.description AS contract_description,
                 Hg_Contract_Type.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 -- pc_pay_card.is_corp AS pay_card_is_corp,
                 Em_Employee.is_corp_ind AS pay_card_is_corp,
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
                 Cl_Client.client_name,
                 Pr_Invoice_Group.project_id,
                 Cl_Project.proj_name,
                 Cl_Project.job_number,
                 tcf.client_prod_job_num_id,
                 Pr_Invoice_Group.is_checks_printed,
                 Pr_Invoice_Group.is_sent_to_accounting,
                 frl.is_pay_to_employee AS fringe_line_pay_to_employee,
                 frl.fr_fringe_rule_id,
                 frl.pay_type_code,
                 tcf.fringe_effective_date,
                 COALESCE(Cl_Project.cost_group_id, Cl_Client.cost_group_id) idcost_group
      FROM       #tmp_fringe_id tf
		INNER JOIN Capspay.Tc_Fringe tcf ON tf.fringe_id = tcf.Tc_Fringe_Id
		INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcf.timecard_header_id AND tch.is_deleted = 0 
		INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
		INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
		INNER JOIN Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id AND frt.is_deleted = 0
		INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project ON pb.project_id = Cl_Project.project_id
                                       AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Client ON Cl_Project.client_id = Cl_Client.client_id
      INNER JOIN Capspay.Pr_Invoice ON pb.invoice_id = Pr_Invoice.invoice_id
                                       AND Pr_Invoice.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ON Pr_Invoice.invoice_group_id = Pr_Invoice_Group.invoice_group_id
                                             AND Pr_Invoice_Group.is_deleted = 0               
      INNER JOIN Capspay.Aa_Eor ON Pr_Invoice_Group.eor_id = Aa_Eor.eor_id
      LEFT JOIN  Capspay.Hg_Schedule_Occupation ON Hg_Schedule_Occupation.schedule_occupation_id = tcf.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Schedule ON Hg_Schedule.schedule_id = Hg_Schedule_Occupation.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract ON Hg_Union_Contract.union_contract_id = Hg_Schedule.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local ON Ax_Union_Local.union_local_id = Hg_Union_Contract.union_local_id
      LEFT JOIN  Capspay.Hg_Contract ON Hg_Contract.contract_id = Hg_Union_Contract.contract_id
      LEFT JOIN  Capspay.Hg_Contract_Type ON Hg_Contract_Type.contract_type_id = Hg_Contract.contract_type_id
      LEFT JOIN  Capspay.Ax_Office ON Pr_Invoice_Group.Invoice_Office_Id = Ax_Office.office_id
      LEFT JOIN  Capspay.Eo_Eor_Employee ON ps.eor_employee_id = Eo_Eor_Employee.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master ON Eo_Eor_Employee_Master.eor_employee_master_id = Eo_Eor_Employee.eor_employee_master_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp ON ps.eor_loan_out_corp_id = Eo_Eor_Loan_Out_Corp.eor_loan_out_corp_id
      LEFT JOIN  Capspay.Em_Project_Employee ON ps.project_employee_id = Em_Project_Employee.project_employee_id
      LEFT JOIN  Capspay.Em_Employee ON Em_Employee.Employee_Id = Em_Project_Employee.Employee_Id
      
	  END TRY

      BEGIN CATCH
          SELECT error_number() AS Errornumber,
                 error_severity() AS Errorseverity,
                 error_state() AS Errorstate,
                 error_procedure() AS Errorprocedure,
                 error_line() AS Errorline,
                 error_message() AS Errormessage;
      END CATCH
     
  END







