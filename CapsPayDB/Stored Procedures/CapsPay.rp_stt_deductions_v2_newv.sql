SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [CapsPay].[rp_stt_deductions_v2_newv] 
												@ideor TINYINT,
												@P_Invoice_Group_Id_From BIGINT,
												@P_Invoice_Group_Id_To BIGINT,
												@P_Invoice_Id_From BIGINT,
												@P_Invoice_Id_To BIGINT,
												@Invoice_Number_From BIGINT,
												@Invoice_Number_To BIGINT,	
												@Batch_Id_From BIGINT,
												@Batch_Id_To BIGINT,
 												@Office_Id_From VARCHAR(50),
 												@Office_Id_To VARCHAR(50),
												@P_Client_Id  VARCHAR(MAX),
												@P_Project_Id VARCHAR(MAX),
												@P_Union_Local_Id_From VARCHAR(MAX),
												@P_Union_Local_Id_To VARCHAR(MAX),
												@P_Contract_Id_From VARCHAR(MAX),
												@P_Contract_Id_To VARCHAR(MAX),
												@P_Invoice_Date_From DATE,
												@P_Invoice_Date_To DATE,
												@P_Check_Date_From DATE,
												@P_Check_Date_To DATE
AS
	
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN TRY

			SET @P_Invoice_Group_Id_From    = ISNULL(@P_Invoice_Group_Id_From,-1)
			SET @P_Invoice_Group_Id_To      = ISNULL(@P_Invoice_Group_Id_To,@P_Invoice_Group_Id_From)
			SET @P_Invoice_Id_From          = ISNULL(@P_Invoice_Id_From,-1)
			SET @P_Invoice_Id_To            = ISNULL(@P_Invoice_Id_To,@P_Invoice_Id_From)
			SET @Invoice_Number_From        = ISNULL(@Invoice_Number_From,-1)
			SET @Invoice_Number_To          = ISNULL(@Invoice_Number_To,@Invoice_Number_From)
			SET @Batch_Id_From              = ISNULL(@Batch_Id_From,-1)
			SET @Batch_Id_To                = ISNULL(@Batch_Id_To,@Batch_Id_From)
			SET @Office_Id_From             = ISNULL(@Office_Id_From,-1)
			SET @Office_Id_To				= ISNULL(@Office_Id_To,@Office_Id_From)
			SET @P_Invoice_Date_From        = ISNULL(@P_Invoice_Date_From,'1900-01-01')
			SET @P_Invoice_Date_To			= ISNULL(@P_Invoice_Date_To,@P_Invoice_Date_From)
			SET @P_Check_Date_From		    = ISNULL(@P_Check_Date_From,'1900-01-01')
			SET @P_Check_Date_To		    = ISNULL(@P_Check_Date_To,@P_Check_Date_From)


			DECLARE @Sql NVARCHAR(MAX)	 
			
			DROP TABLE IF EXISTS #tmpe_client_id_ded
		    CREATE TABLE #tmpe_client_id_ded
			(
			   client_id INT
			)

		    SET @Sql='INSERT INTO #tmpe_client_id_ded Select '
				   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

		    EXEC sp_executesql @Sql


			DROP TABLE IF EXISTS #tmpe_project_id_ded
			CREATE TABLE #tmpe_project_id_ded
			(
			   project_id INT
			)
				  
			SET @Sql='INSERT INTO #tmpe_project_id_ded Select '
							   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

			EXEC sp_executesql @Sql
					
			 
			IF(@P_Client_Id IS NOT NULL AND @P_Project_Id IS NULL)
			BEGIN
			  INSERT INTO #tmpe_project_id_ded
			      (
			          project_id
			      )
			  SELECT proj.Project_Id
			  FROM #tmpe_client_id_ded cl
			  JOIN CapsPay.Cl_Project proj ON proj.Client_Id = cl.client_id AND proj.Is_Deleted=0
			END
		
			
			DROP TABLE IF EXISTS #tmpe_union_local_id
			CREATE TABLE #tmpe_union_local_id
            (
               union_local_id INT
            )

			SET @Sql='INSERT INTO #tmpe_union_local_id Select '
                   + REPLACE(@P_Union_Local_Id_from, ',', ' UNION ALL Select ')
			
			EXEC sp_executesql @Sql

	

			DROP TABLE IF EXISTS #tmpe_contract_id
            CREATE TABLE #tmpe_contract_id
            (
               contract_id INT
            )

            SET @Sql='INSERT INTO #tmpe_contract_id Select '
                   + REPLACE(@P_Contract_Id_from, ',', ' UNION ALL Select ')
	  
	        EXEC sp_executesql @Sql


			DROP TABLE IF EXISTS #tmpe_deduction_keys
			CREATE TABLE #tmpe_deduction_keys
			(
			deduction_key_id BIGINT
			)

		
			DECLARE @sqltext NVARCHAR(MAX)
			DECLARE @where NVARCHAR(MAX)

			SET @sqltext = ''
			SET @where = ''

			DECLARE @sqlded NVARCHAR(MAX)
			SET @sqlded = ''

			SET @sqlded='
			SELECT distinct ded.Timecard_Deduction_Id
			FROM CapsPay.Pr_Invoice_Group prgroup
			INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON paysht.Invoice_Group_Id = prgroup.Invoice_Group_Id AND paysht.Is_Deleted=0
			INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id AND inv.Is_Deleted=0
			INNER JOIN CapsPay.Aa_Eor aa_eor ON prgroup.Eor_Id = aa_eor.Eor_Id
			INNER JOIN Capspay.Pa_Batch batch ON batch.Invoice_Id = inv.Invoice_Id AND batch.Is_Deleted=0
			INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON tcHed.Pay_Sheet_Id = paysht.Pay_Sheet_Id AND batch.batch_id = tcHed.batch_id AND tcHed.Is_Deleted=0
			INNER JOIN CapsPay.Tc_Timecard_Deduction ded ON tcHed.Timecard_Header_Id = ded.Timecard_Header_Id AND ded.Is_Deleted = 0 AND ded.is_not_taken = 0
			INNER JOIN CapsPay.Pr_Deduction_Type dedType ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
			INNER JOIN CapsPay.Pr_Deduction_Class dedClass ON dedType.Deduction_Class_Id = dedClass.Deduction_Class_Id'


			DECLARE @sqlproj NVARCHAR(max)
			SET @sqlproj = ''

			IF(@P_Project_Id IS NOT NULL OR @P_Client_Id IS NOT NULL)
			BEGIN
			SET @sqlproj = '
			INNER JOIN #tmpe_project_id_ded p on p.project_id= batch.project_id 
			INNER JOIN Capspay.Cl_Project proj ON p.project_id = proj.project_id AND proj.Is_Deleted=0
			INNER JOIN Capspay.Cl_Client cl ON proj.client_id = cl.client_id AND cl.Is_Deleted=0'		
			END


			DECLARE @sqlunLoc NVARCHAR(MAX)
			SET @sqlunLoc = ''

			IF(@P_Union_Local_Id_From IS NOT NULL)
			BEGIN
			SET @sqlunLoc = '
			INNER JOIN #tmpe_union_local_id tu ON tu.union_local_id = tcHed.union_local_id
			INNER JOIN Capspay.Ax_Union_Local unLoc ON tu.union_local_id = unLoc.union_local_id AND unLoc.Is_Deleted=0'
            END


			DECLARE @sqlcont NVARCHAR(MAX)
			SET @sqlcont = ''

			IF(@P_Contract_Id_From IS NOT NULL)
			BEGIN
			SET @sqlcont = '
			INNER JOIN #tmpe_contract_id tc ON tc.contract_id = tcHed.contract_id '
			END

			
			SET @where=
			'
			WHERE prgroup.Is_deleted = 0
			AND (prgroup.eor_id = '+CONVERT(VARCHAR,@ideor)+')
             AND ('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+'  =-1
                   OR (prgroup.invoice_group_id >= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+'
                       AND prgroup.invoice_group_id <= '+CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+'))
             AND ('+CONVERT(VARCHAR,@P_Invoice_Id_From)+'  =-1
                   OR (inv.invoice_id >= '+CONVERT(VARCHAR,@P_Invoice_Id_From)+'
                       AND inv.invoice_id <= '+CONVERT(VARCHAR,@P_Invoice_Id_To)+'))
             AND ('+CONVERT(VARCHAR,@Invoice_Number_From)+'  =-1
                   OR (inv.invoice_num >= '+CONVERT(VARCHAR,@Invoice_Number_From)+'
                       AND inv.invoice_num <= '+CONVERT(VARCHAR,@Invoice_Number_To)+'))
             AND ('+CONVERT(VARCHAR,@Batch_Id_From)+'  =-1
                   OR (batch.batch_id >= '+CONVERT(VARCHAR,@Batch_Id_From)+'
                       AND batch.batch_id <= '+CONVERT(VARCHAR,@Batch_Id_To)+'))
             AND ('''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''  =''1900-01-01''
                   OR (prgroup.pay_date >= '''+CONVERT(VARCHAR,@P_Invoice_Date_From)+'''
                       AND prgroup.pay_date <= '''+CONVERT(VARCHAR,@P_Invoice_Date_To)+'''))
             AND ('+CONVERT(VARCHAR,@Office_Id_From)+'  =-1
                   OR (prgroup.Invoice_Office_Id >= '+CONVERT(VARCHAR,@Office_Id_From)+'
                       AND prgroup.Invoice_Office_Id <= '+CONVERT(VARCHAR,@Office_Id_To)+'))
             AND ('''+CONVERT(VARCHAR,@P_Check_Date_From)+'''  =''1900-01-01''
                   OR (paysht.pay_date >= '''+CONVERT(VARCHAR,@P_Check_Date_From)+'''
                       AND paysht.pay_date <= '''+CONVERT(VARCHAR,@P_Check_Date_To)+'''))
             AND (prgroup.is_sent_to_accounting = 1
                   OR (('+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' !=-1
                        AND '+CONVERT(VARCHAR,@P_Invoice_Group_Id_From)+' = '+ CONVERT(VARCHAR,@P_Invoice_Group_Id_To)+')
                        OR ('+CONVERT(VARCHAR,@Invoice_Number_From)+' !=-1
                            AND '+CONVERT(VARCHAR,@Invoice_Number_From)+' = '+ CONVERT(VARCHAR,@Invoice_Number_To)+')
                        OR ('+CONVERT(VARCHAR,@Batch_Id_From)+' !=-1
                            AND '+CONVERT(VARCHAR,@Batch_Id_From)+' = '+CONVERT(VARCHAR,@Batch_Id_To)+')))'


			SET @sqltext = 'INSERT INTO #tmpe_deduction_keys (deduction_key_id)'
			+ @sqlded +@sqlproj +@sqlunLoc +@sqlcont +@where
			
			EXEC SP_EXECUTESQL @sqltext

			CREATE INDEX Tdedid_idx
			ON #tmpe_deduction_keys (deduction_key_id)
	


			INSERT INTO #stt_deductions(
			idtimecard_deduction,
			idTimecard_header,
			idpay_sheet,
			idinvoice_group,
			idPay_Card,
			idBatch,
			idInvoice,
			Batch_Type,
			invoice_num,
			iddeduction_type,
			is_dga_ee_pension,
			deduction_date,
			pay_sheet_pay_date,
			deduction_type,
			deduction_description,
			deduction_short_description,
			deduction_class,
			deduction_amount,
			deduction_calculated_on,
			idunionlocal,
			union_id,
			union_description,
			idcontract,
			contract_name,
			contract_description,
			contract_type,
			occ_code,
			occ_description,
			idproject_employee,
			ideor_employee,
			eor_employee_last_name,
			eor_employee_first_name,
			eor_employee_middle_initial,
			eor_employee_ssn,
			am_employee_num,
			ideor,
			eor_corp_code,
			eor_corp_name,
			idoffice,
			process_center_name,
			idclient,
			client_name,
			idproject,
			Proj_Name,
			job_number,
			is_checks_printed,
			is_sent_to_accounting)
			SELECT
			ded.Timecard_Header_Id AS idtimecard_deduction,
			tcHed.Timecard_Header_Id AS idTimecard_header,
			paysht.Pay_Sheet_Id AS idpay_sheet,
			prgroup.Invoice_Group_Id AS idInvoice_group,
			tcHed.Timecard_Header_Id as idPay_card,
			batch.Batch_Id AS idBatch,
			inv.Invoice_ID AS idInvoice,
			batch.Batch_Type,
			inv.invoice_num,
			ded.Deduction_Type_Id AS idDeduction_type,
			dedType.is_dga_ee_pension,
			ded.deduction_date,
			paysht.pay_date AS pay_sheet_pay_date,
			dedType.deduction_type,
			dedType.description AS deduction_description,
			dedType.short_description AS deduction_short_description,
			dedClass.description AS deduction_class,
			ded.amount AS deduction_amount,
			ded.Amount_Calculated_On AS deduction_calculated_on,
			NULL AS idunionlocal,
			unLoc.union_id,
			unLoc.description AS union_description,
			tcHed.Contract_ID AS idContract,
			hcont.contract_name,
			hcont.description AS contract_description,
			hType.contract_type,
			hsOcc.occ_code AS occ_code,
			hsOcc.description AS occ_description,
			paysht.Project_Employee_Id AS idproject_employee,
			paysht.Eor_Employee_Id AS  ideor_employee,
			mast.last_name AS eor_employee_last_name,
			mast.first_name AS eor_employee_first_name,
			mast.middle_initial AS eor_employee_middle_initial,
			mast.SSN AS eor_employee_ssn,
			em.am_employee_num,
			prgroup.Eor_Id AS ideor,
			aa_eor.corp_code AS eor_corp_code,
			aa_eor.corp_name AS eor_corp_name,
			prgroup.Office_Id AS idOffice,
			ax.Process_Center_Name,
			prgroup.Client_Id AS idClient,
			clc.client_name,
			prgroup.Project_Id AS idProject,
			proj.proj_name,
			proj.job_number,
			prgroup.is_checks_printed,
			prgroup.is_sent_to_accounting
			FROM #tmpe_deduction_keys dkey
			INNER JOIN CapsPay.Tc_Timecard_Deduction ded ON dkey.deduction_key_id = ded.Timecard_Deduction_Id AND ded.Is_Deleted = 0 AND ded.is_not_taken = 0
			INNER JOIN CapsPay.Tc_Timecard_Header tcHed ON tcHed.Timecard_Header_Id = ded.Timecard_Header_Id AND tcHed.Is_Deleted = 0  
			INNER JOIN CapsPay.Ps_Pay_Sheet paysht ON paysht.Pay_Sheet_Id = tcHed.Pay_Sheet_Id AND paysht.Is_Deleted = 0
			INNER JOIN CapsPay.Pr_Invoice_Group prgroup ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id AND prgroup.Is_Deleted = 0
			INNER JOIN CapsPay.Pa_Batch batch ON batch.Batch_Id = tcHed.Batch_Id AND batch.Is_Deleted = 0
			INNER JOIN CapsPay.Pr_Invoice inv ON inv.Invoice_Id = batch.Invoice_Id AND inv.Is_Deleted = 0
			INNER JOIN CapsPay.Pr_Deduction_Type dedType ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
			INNER JOIN CapsPay.Pr_Deduction_Class dedClass ON dedType.Deduction_Class_Id = dedClass.Deduction_Class_Id
			INNER JOIN CapsPay.Aa_Eor aa_eor ON aa_eor.Eor_Id = prgroup.Eor_Id
			LEFT JOIN CapsPay.Em_Occupation emOcc ON tcHed.Occupation_Id = emOcc.Occupation_Id
			LEFT JOIN CapsPay.Hg_Schedule_Occupation hsOcc ON emOcc.Schedule_Occupation_Id = hsOcc.Schedule_Occupation_Id
			LEFT JOIN CapsPay.Hg_Contract hcont ON hcont.Contract_id = tcHed.Contract_Id AND hcont.Is_Deleted = 0
			INNER JOIN CapsPay.Hg_Contract_Type hType on hcont.Contract_Type_Id = hType.Contract_Type_Id
			LEFT JOIN CapsPay.Ax_Office ax ON ax.Office_Id = prgroup.Office_Id
			INNER JOIN CapsPay.Cl_Project proj ON proj.Project_Id = batch.Project_Id
			INNER JOIN CapsPay.Cl_Client clc ON clc.Client_Id = proj.Client_Id
			LEFT JOIN CapsPay.Ax_Union_Local unLoc ON unLoc.Union_Local_Id = tcHed.Union_Local_Id AND unLoc.Is_Deleted = 0
			LEFT JOIN CapsPay.Eo_Eor_Employee eor ON eor.Eor_Employee_Id = paysht.Eor_Employee_Id	
			INNER JOIN CapsPay.Eo_Eor_Employee_Master mast ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
			LEFT JOIN CapsPay.Em_Project_Employee empProj ON empProj.Project_Employee_Id = paysht.Project_Employee_Id
			LEFT JOIN Capspay.Em_Employee em ON em.Employee_Id = empProj.Employee_Id
			
   	 
	  
			DROP TABLE IF EXISTS #tmpe_client_id_ded;
	 
			DROP TABLE IF EXISTS #tmpe_project_id_ded;


	END TRY

    BEGIN CATCH
        SELECT ERROR_NUMBER() AS ErrorNumber,
               ERROR_SEVERITY() AS ErrorSeverity,
               ERROR_STATE() AS ErrorState,
               ERROR_PROCEDURE() AS ErrorProcedure,
               ERROR_LINE() AS ErrorLine,
               ERROR_MESSAGE() AS ErrorMessage;
    END CATCH

END