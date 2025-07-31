SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON

GO
CREATE PROCEDURE [CapsPay].[rp_stt_fringes_v31] @P_Eor_Id                   TINYINT,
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
                                               @P_Client_Id           VARCHAR(MAX),
                                               @P_Project_Id          VARCHAR(MAX),                                               
                                               @P_Invoice_Date_From        DATE,
                                               @P_Invoice_Date_To          DATE,
                                               @P_Check_Date_From          DATE,
                                               @P_Check_Date_To            DATE
AS
  BEGIN
    SET Nocount ON;
    SET TRANSACTION Isolation Level READ Uncommitted;

	BEGIN TRY

    SET @P_Invoice_Group_Id_From    = ISNULL(@P_Invoice_Group_Id_From,-1)
	SET @P_Invoice_Group_Id_To      = ISNULL(@P_Invoice_Group_Id_To,@P_Invoice_Group_Id_From)
	SET @P_Invoice_Id_From          = ISNULL(@P_Invoice_Id_From,-1)
	SET @P_Invoice_Id_To            = ISNULL(@P_Invoice_Id_To,@P_Invoice_Id_From)
	SET @P_Invoice_Number_From      = ISNULL(@P_Invoice_Number_From,-1)
	SET @P_Invoice_Number_To        = ISNULL(@P_Invoice_Number_To,@P_Invoice_Number_From)
	SET @P_Batch_Id_From            = ISNULL(@P_Batch_Id_From,-1)
	SET @P_Batch_Id_To              = ISNULL(@P_Batch_Id_To,@P_Batch_Id_From)
	SET @P_Office_Id_From           = ISNULL(@P_Office_Id_From,-1)
	SET @P_Office_Id_To				= ISNULL(@P_Office_Id_To,@P_Office_Id_From)
	SET @P_Process_Center_Name_From = ISNULL(@P_Process_Center_Name_From,-1)
	SET @P_Process_Center_Name_To	= ISNULL(@P_Process_Center_Name_To,@P_Process_Center_Name_From)
	SET @P_Invoice_Date_From        = ISNULL(@P_Invoice_Date_From,'1900-01-01')
	SET @P_Invoice_Date_To			= ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From)
	SET @P_Check_Date_From		    = ISNULL(@P_Check_Date_From,'1900-01-01')
	SET @P_Check_Date_To		    = ISNULL(@P_Check_Date_To,@P_Check_Date_From)
      
	 DECLARE @Sql NVARCHAR(MAX);

			DROP TABLE IF EXISTS #tmp_client_id
            CREATE TABLE #tmp_client_id
              (
                 client_id INT
              )

            SET @Sql='INSERT INTO #tmp_client_id Select '
                     + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
			
			DROP TABLE IF EXISTS #tmp_project_id
            CREATE TABLE #tmp_project_id
              (
                 project_id INT
              )

            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql

			IF(@P_Client_Id IS NOT NULL AND @P_Project_Id IS NULL)
			BEGIN
			  INSERT INTO #tmp_project_id
			      (
			          project_id
			      )
			  SELECT proj.Project_Id
			  FROM #tmp_client_id cl
			  JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.client_id AND proj.Is_Deleted=0
			END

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

			IF(@P_Project_Id IS NOT NULL OR @P_Client_Id IS NOT NULL)
			BEGIN
			SET @sqltext = @sqltext+
			'
			INNER JOIN #tmp_project_id p on p.project_id= pb.project_id 
			INNER JOIN Capspay.Cl_Project proj ON p.project_id = proj.project_id AND proj.Is_Deleted=0
			INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id AND cl.Is_Deleted=0'		
			END
        

			SET @where=
			'
			WHERE ig.Is_deleted = 0
			AND (ig.eor_id = '+CONVERT(VARCHAR,@P_Eor_Id)+')
             AND ('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+'  =-1
                   OR (ig.invoice_group_id >= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+'
                       AND ig.invoice_group_id <= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+'))
             AND ('+CONVERT(VARCHAR,@P_Invoice_Id_From)+'  =-1
                   OR (inv.invoice_id >= '+CONVERT(VARCHAR,@P_Invoice_Id_From)+'
                       AND inv.invoice_id <= '+CONVERT(VARCHAR,@P_Invoice_Id_To)+'))
             AND ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+'  =-1
                   OR (inv.invoice_num >= '+CONVERT(VARCHAR,@P_Invoice_Number_From)+'
                       AND inv.invoice_num <= '+CONVERT(VARCHAR,@P_Invoice_Number_To)+'))
             AND ('+CONVERT(VARCHAR,@P_Batch_Id_From)+'  =-1
                   OR (pb.batch_id >= '+CONVERT(VARCHAR,@P_Batch_Id_From)+'
                       AND pb.batch_id <= '+CONVERT(VARCHAR,@P_Batch_Id_To)+'))
             AND ('''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''  =''1900-01-01''
                   OR (ig.pay_date >= '''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''
                       AND ig.pay_date <= '''+CONVERT(VARCHAR,@P_Invoice_Date_To)+'''))
             AND ('+CONVERT(VARCHAR,@P_Office_Id_From)+'  =-1
                   OR (ig.office_id >= '+CONVERT(VARCHAR,@P_Office_Id_From)+'
                       AND ig.office_id <= '+CONVERT(VARCHAR,@P_Office_Id_To)+'))
             AND ('+CONVERT(VARCHAR,@P_Process_Center_Name_From)+'  = -1
                   OR (ofc.process_center_name >= CAST('+CONVERT(VARCHAR,@P_Process_Center_Name_From)+' AS VARCHAR)
                       AND ofc.process_center_name <= CAST('+CONVERT(VARCHAR,@P_Process_Center_Name_To)+' AS VARCHAR)))
             AND ('''+CONVERT(VARCHAR,@P_Check_Date_From)+'''  =''1900-01-01''
                   OR (ps.pay_date >= '''+CONVERT(VARCHAR,@P_Check_Date_From)+'''
                       AND ps.pay_date <= '''+CONVERT(VARCHAR,@P_Check_Date_To)+'''))
             AND (ig.is_sent_to_accounting = 1
                   OR (('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' !=-1
                        AND '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' = '+ CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+')
                        OR ('+CONVERT(VARCHAR,@P_Invoice_Number_From)+' !=-1
                            AND '+CONVERT(VARCHAR,@P_Invoice_Number_From)+' = '+ CONVERT(VARCHAR,@P_Invoice_Number_To)+')
                        OR ('+CONVERT(VARCHAR,@P_Batch_Id_From)+' !=-1
                            AND '+CONVERT(VARCHAR,@P_Batch_Id_From)+' = '+CONVERT(VARCHAR,@P_Batch_Id_To)+')))'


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
                 ig.invoice_group_id,
                 --	pc_pay_card.idPay_Card,
                 tch.timecard_header_id AS idpay_card,
                 pb.batch_id,
                 inv.invoice_id,
                 pb.batch_type,
                 inv.invoice_num,
                 ig.pay_date AS invoice_date,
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
                 schedocc.schedule_occupation_id,
                 schedocc.occ_code,
                 schedocc.description AS occ_description,
                 --	schedocc.occ_code as occ_code,
                 --	schedocc.description as occ_description,
                 frt.fringe_type,
                 frt.fringe_sub_type,
                 isnull(frt.is_vacation, 0) AS fringe_type_is_vacation,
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
                 unlocal.union_local_id,
                 --	tch.union_id,
                 unlocal.union_id,
                 unlocal.description AS union_description,
                 --	tch.idContract,
                 cont.contract_id,
                 cont.contract_name,
                 cont.description AS contract_description,
                 conttype.contract_type,
                 ps.project_employee_id AS idproject_employee,
                 ps.eor_employee_id AS ideor_employee,
                 -- pc_pay_card.is_corp AS pay_card_is_corp,
                 clemp.is_corp_ind AS pay_card_is_corp,
                 empm.last_name AS eor_employee_last_name,
                 empm.first_name AS eor_employee_first_name,
                 empm.middle_initial AS eor_employee_middle_initial,
                 empm.ssn AS eor_employee_ssn,
                 Eo_loc.corp_name AS eor_loan_out_corp_name,
                 Eo_loc.fed_id AS eor_loan_out_corp_fed_id,
                 clemp.am_employee_num AS am_employee_num,
                 ig.eor_id,
                 eor.corp_code AS eor_corp_code,
                 eor.corp_name AS eor_corp_name,
                 ig.office_id,
                 ofc.process_center_name,
                 ofc.process_center_name AS office_process_center_name,
                 ofc.addr_line_1 AS office_addr_line_1,
                 ofc.addr_line_2 AS office_addr_line_2,
                 ofc.addr_city AS office_addr_city,
                 ofc.addr_state AS office_addr_state,
                 ofc.addr_zip AS office_addr_zip,
                 ofc.addr_country AS office_addr_country,
                 ofc.phone AS office_phone,
                 ig.client_id,
                 cl.client_name,
                 ig.project_id,
                 proj.proj_name,
                 proj.job_number,
                 tcf.client_prod_job_num_id,
                 ig.is_checks_printed,
                 ig.is_sent_to_accounting,
                 frl.is_pay_to_employee AS fringe_line_pay_to_employee,
                 frl.fr_fringe_rule_id,
                 frl.pay_type_code,
                 tcf.fringe_effective_date,
                 COALESCE(proj.cost_group_id, cl.cost_group_id) idcost_group
      FROM  #tmp_fringe_id tf  
	  INNER JOIN Capspay.Tc_Fringe tcf ON tf.fringe_id = tcf.Tc_Fringe_Id
	  INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcf.timecard_header_id AND tch.is_deleted = 0 
	  INNER JOIN Capspay.Ps_Pay_Sheet ps ON tch.pay_sheet_id = ps.pay_sheet_id AND ps.is_deleted = 0
	  INNER JOIN Capspay.Fr_Fringe_Line frl ON frl.fr_fringe_line_id = tcf.fr_fringe_line_id AND frl.Is_Info_Only=0
	  INNER JOIN Capspay.Fr_Fringe_Type frt ON frt.fr_fringe_type_id = frl.fr_fringe_type_id AND frt.is_deleted = 0
	  INNER JOIN Capspay.Pa_Batch pb ON pb.batch_id = tch.batch_id AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Project proj ON pb.project_id = proj.project_id
                                       AND pb.is_deleted = 0
      INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id
      INNER JOIN Capspay.Pr_Invoice inv ON pb.invoice_id = inv.invoice_id
                                       AND inv.is_deleted = 0
      INNER JOIN Capspay.Pr_Invoice_Group ig ON inv.invoice_group_id = ig.invoice_group_id
                                             AND ig.is_deleted = 0    
      INNER JOIN Capspay.Aa_Eor eor ON ig.eor_id = eor.eor_id
      LEFT JOIN  Capspay.Hg_Schedule_Occupation schedocc ON schedocc.schedule_occupation_id = tcf.schedule_occupation_id
      LEFT JOIN  Capspay.Hg_Schedule sched ON sched.schedule_id = schedocc.schedule_id
      LEFT JOIN  Capspay.Hg_Union_Contract uncont ON uncont.union_contract_id = sched.union_contract_id
      LEFT JOIN  Capspay.Ax_Union_Local unlocal ON unlocal.union_local_id = uncont.union_local_id
      LEFT JOIN  Capspay.Hg_Contract cont ON cont.contract_id = uncont.contract_id
      LEFT JOIN  Capspay.Hg_Contract_Type conttype ON conttype.contract_type_id = cont.contract_type_id
      LEFT JOIN  Capspay.Ax_Office ofc ON ig.Invoice_Office_Id = ofc.office_id
      LEFT JOIN  Capspay.Eo_Eor_Employee emp ON ps.eor_employee_id = emp.eor_employee_id
      LEFT JOIN  Capspay.Eo_Eor_Employee_Master empm ON empm.eor_employee_master_id = emp.eor_employee_master_id
      LEFT JOIN  Capspay.Eo_Eor_Loan_Out_Corp Eo_loc ON ps.eor_loan_out_corp_id = Eo_loc.eor_loan_out_corp_id
      LEFT JOIN  Capspay.Em_Project_Employee projemp ON ps.project_employee_id = projemp.project_employee_id
      LEFT JOIN  Capspay.Em_Employee clemp ON clemp.Employee_Id = projemp.Employee_Id
      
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







