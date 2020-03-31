SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE Procedure [CapsPay].[rp_stt_deductions_v2] @ideor TINYINT,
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
 	@P_Process_Center_Name_From VARCHAR(50),
 	@P_Process_Center_Name_To VARCHAR(50),
	@P_Client_Id			VARCHAR(MAX),
	@P_Project_Id			VARCHAR(MAX),
	@P_Union_Local_Id_From VARCHAR(MAX),
	@P_Union_Local_Id_To VARCHAR(MAX),
	@P_Union_Id_From VARCHAR(MAX),
	@P_Union_Id_To VARCHAR(MAX),
	@P_Contract_Id_From VARCHAR(MAX),
	@P_Contract_Id_To VARCHAR(MAX),
	@P_Contract_Name_From VARCHAR(MAX),
	@P_Contract_Name_To VARCHAR(MAX),
	@P_Invoice_Date_From DATE,
	@P_Invoice_Date_To DATE,
	@P_Check_Date_From DATE,
	@P_Check_Date_To DATE
AS
	
BEGIN
SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

-- Testing
/*
exec rp_stt_deductions_v2
	1,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL, 
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL, 
	NULL,
	NULL,
	NULL,
	null,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	NULL,
	'2014-01-01',
	'2014-01-05',
	NULL,
	NULL
*/
	  DECLARE @Sql		NVARCHAR(MAX)
	  DECLARE @Sqlproj	NVARCHAR(MAX)	 
	 
	 IF OBJECT_ID('tempdb..#tmp_project_id_ded') IS NULL 
	 BEGIN
		  CREATE TABLE #tmp_project_id_ded
			(
			   project_id INT
			)
		  IF @P_Project_Id IS NOT NULL
		  BEGIN

			  SET @Sqlproj='INSERT INTO #tmp_project_id_ded Select '
					   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

			  EXEC sp_executesql
				@Sqlproj
			END
	  END
		 IF OBJECT_ID('tempdb..#tmp_client_id_ded') IS NULL 
		 BEGIN
		  CREATE TABLE #tmp_client_id_ded
			(
			   client_id INT
			)

		  SET @Sql='INSERT INTO #tmp_client_id_ded Select '
				   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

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
                   + REPLACE(@P_Union_Local_Id_from, ',', ' UNION ALL Select ')
	  EXEC sp_executesql
	    @Sql

	end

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

	end


   INSERT INTO #stt_deductions(idtimecard_deduction,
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
	eor_employee_ssn_masked,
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
	CONCAT('xxx-xx-', SUBSTRING(mast.SSN, 6, 4)) AS eor_employee_ssn_masked,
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
   FROM CapsPay.Tc_Timecard_Deduction ded
   INNER JOIN CapsPay.Tc_Timecard_Header tcHed
   ON tcHed.Timecard_Header_Id = ded.Timecard_Header_Id
   AND tcHed.Is_Deleted = 0
   AND ded.Is_Deleted = 0
   AND ded.is_not_taken = 0
   INNER JOIN CapsPay.Ps_Pay_Sheet paysht
   ON paysht.Pay_Sheet_Id = tcHed.Pay_Sheet_Id
   AND paysht.Is_Deleted = 0
   INNER JOIN CapsPay.Pr_Invoice_Group prgroup
   ON prgroup.Invoice_Group_Id = paysht.Invoice_Group_Id
   AND prgroup.Is_Deleted = 0
   INNER JOIN CapsPay.Pa_Batch batch
   ON batch.Batch_Id = tcHed.Batch_Id
   AND batch.Is_Deleted = 0
   INNER JOIN CapsPay.Pr_Invoice inv
   ON inv.Invoice_Id = batch.Invoice_Id
   AND inv.Is_Deleted = 0
   INNER JOIN CapsPay.Pr_Deduction_Type dedType
   ON dedType.Deduction_Type_Id = ded.Deduction_Type_Id
   INNER JOIN CapsPay.Pr_Deduction_Class dedClass
	ON dedType.Deduction_Class_Id = dedClass.Deduction_Class_Id
   INNER JOIN CapsPay.Aa_Eor aa_eor
   ON aa_eor.Eor_Id = prgroup.Eor_Id
   LEFT JOIN CapsPay.Em_Occupation emOcc
   ON tcHed.Occupation_Id = emOcc.Occupation_Id
   LEFT JOIN CapsPay.Hg_Schedule_Occupation hsOcc
   ON emOcc.Schedule_Occupation_Id = hsOcc.Schedule_Occupation_Id
   LEFT JOIN CapsPay.Hg_Contract hcont
   ON hcont.Contract_id = tcHed.Contract_Id
   AND hcont.Is_Deleted = 0
   INNER JOIN CapsPay.Hg_Contract_Type hType
   on hcont.Contract_Type_Id = hType.Contract_Type_Id
   LEFT JOIN CapsPay.Ax_Office ax
   ON ax.Office_Id = prgroup.Office_Id
   INNER JOIN CapsPay.Cl_Project proj
   ON proj.Project_Id = batch.Project_Id
   INNER JOIN CapsPay.Cl_Client clc
   ON clc.Client_Id = proj.Client_Id
   LEFT JOIN CapsPay.Ax_Union_Local unLoc
   ON unLoc.Union_Local_Id = tcHed.Union_Local_Id
   AND unLoc.Is_Deleted = 0
   LEFT JOIN CapsPay.Eo_Eor_Employee eor
   ON eor.Eor_Employee_Id = paysht.Eor_Employee_Id	
   INNER JOIN CapsPay.Eo_Eor_Employee_Master mast
   ON eor.Eor_Employee_Master_Id = mast.Eor_Employee_Master_Id
   LEFT JOIN CapsPay.Em_Project_Employee empProj
   ON empProj.Project_Employee_Id = paysht.Project_Employee_Id
   LEFT JOIN Capspay.Em_Employee em
   ON em.Employee_Id = empProj.Employee_Id
   WHERE (aa_eor.Eor_Id = @ideor)
   AND (ISNULL(CONVERT(VARCHAR,@P_Invoice_Group_Id_From),'') = '' OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,@P_Invoice_Id_From),'') = '' OR (inv.Invoice_Id >= @P_Invoice_Id_From AND inv.Invoice_Id <= @P_Invoice_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,@Invoice_Number_From),'') = '' OR (inv.invoice_num >= @Invoice_Number_From AND inv.invoice_num <= @Invoice_Number_To))
   AND (ISNULL(CONVERT(VARCHAR,@Batch_Id_From),'') = '' OR (batch.Batch_Id >= @Batch_Id_From AND batch.Batch_Id <= @Batch_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,CONVERT(DATE, @P_Invoice_Date_From)),'') = '' OR (prgroup.pay_date >= CONVERT(DATE, @P_Invoice_Date_From) AND prgroup.pay_date <= CONVERT(DATE, @P_Invoice_Date_To)))
   AND (ISNULL(CONVERT(VARCHAR,@Office_Id_From),'') = '' OR (prgroup.Invoice_Office_Id >= @Office_Id_From AND prgroup.Invoice_Office_Id <= @Office_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,@P_Process_Center_Name_From),'') = '' OR (ax.Process_Center_Name >= @P_Process_Center_Name_From AND ax.Process_Center_Name <= @P_Process_Center_Name_To))
   AND (@P_Client_Id IS NULL
                                  OR (clc.client_id IN (SELECT client_id
                                                       FROM   #tmp_client_id_ded)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT project_id
                                                          FROM   #tmp_project_id_ded)))
   AND (ISNULL(CONVERT(VARCHAR,@P_Union_Local_Id_From),'') = '' 
			OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id))
														  )
   AND (ISNULL(CONVERT(VARCHAR,@P_Union_Id_From),'') = '' 
			OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id))
														  )
   AND (ISNULL(CONVERT(VARCHAR,@P_Contract_Id_From),'') = '' 
   OR 
	(hCont.Contract_id IN (SELECT contract_id
                 FROM   #tmp_contract_id))
   )
   AND (ISNULL(CONVERT(VARCHAR,@P_Contract_Name_From),'') = '' OR (hcont.contract_name >= @P_Contract_Name_From AND hcont.contract_name <= @P_Contract_Name_To))
   AND (ISNULL(CONVERT(VARCHAR,CONVERT(DATE, @P_Check_Date_From)),'') = '' OR (paysht.pay_date >= CONVERT(DATE, @P_Check_Date_From) AND paysht.pay_date <= CONVERT(DATE, @P_Check_Date_To)))
   AND (prgroup.is_sent_to_accounting = 1
   OR
				(
				(@P_Invoice_Group_Id_From IS NOT NULL AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
   OR (@Invoice_Number_From IS NOT NULL AND @Invoice_Number_From = @Invoice_Number_To)
   OR (@Batch_Id_From IS NOT NULL AND @Batch_Id_From = @Batch_Id_To)))
   	 
	 IF OBJECT_ID('tempdb..#tmp_client_id_ded') IS NOT NULL 
		DROP TABLE #tmp_client_id_ded;
	 IF OBJECT_ID('tempdb..#tmp_project_id_ded') IS NOT NULL 
		DROP TABLE #tmp_project_id_ded;

END























