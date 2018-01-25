SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_stt_fringes_v4] @P_Eor_Id                    INT,
                                          @P_Invoice_Group_Id_From     BIGINT,
                                          @P_Invoice_Group_Id_To       BIGINT,
                                          @P_Invoice_Id_From           BIGINT,
                                          @P_Invoice_Id_To             BIGINT,
                                          @P_Invoice_Number_From      BIGINT,
                                          @P_Invoice_Number_To        BIGINT,
                                          @P_Batch_Id_From             BIGINT,
                                          @P_Batch_Id_To               BIGINT,
                                          @P_Office_Id_From            BIGINT,
                                          @P_Office_Id_To              BIGINT,
                                          @P_Process_Center_Name_From VARCHAR(50),
                                          @P_Process_Center_Name_To   VARCHAR(50),
                                          @P_Client_Id		            VARCHAR(MAX),
                                          @P_Project_Id		           VARCHAR(MAX),
                                          @P_Union_Local_From        VARCHAR(MAX),
                                          @P_Union_Local_To          VARCHAR(MAX),
                                          @P_Union_Id_From            VARCHAR(MAX),
                                          @P_Union_Id_To              VARCHAR(MAX),
                                          @P_Contract_Id_From          VARCHAR(MAX),
                                          @P_Contract_Id_To           VARCHAR(MAX),
                                          @P_Contract_Name_From       VARCHAR(MAX),
                                          @P_Contract_Name_To         VARCHAR(MAX),
                                          @P_Invoice_Date_From         DATE,
                                          @P_Invoice_Date_To           DATE,
                                          @P_Check_Date_From           DATE,
                                          @P_Check_Date_To             DATE
AS

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

BEGIN
-- --------------------------------------------------------------------------------
-- Testing
/*
CALL rp_stt_fringes_v2(
	1,NULL,NULL,NULL,NULL,
	NULL, NULL, NULL, NULL,NULL,NULL,
	NULL,NULL,NULL,NULL,'SUPPLY & DEMAND, INC.', 'SUPPLY & DEMAND, INC.',
	NULL,NULL,'SPORTS AUTHORITY #14007','SPORTS AUTHORITY #14007',NULL,NULL,
	NULL,NULL,NULL,NULL,NULL,NULL,
	'2014-01-01','2014-03-20',NULL,NULL);
*/


	----------------------------------------------------------------------------------------------------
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

	IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
	   DROP TABLE #tmp_client_id;

	IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
	   DROP TABLE #tmp_project_id;
	----------------------------------------------------------------------------------------------------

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
	

		 IF OBJECT_ID('tempdb..#tmp_union_local_id') IS NULL 
		 BEGIN

			  CREATE TABLE #tmp_union_local_id
				(
				   union_local_id INT
				)

			  SET @Sql='INSERT INTO #tmp_union_local_id Select '
					   + REPLACE(@P_Union_Local_From, ',', ' UNION ALL Select ')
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



	  IF @P_Invoice_Group_Id_To IS NULL SET @P_Invoice_Group_Id_To = @P_Invoice_Group_Id_From;
	  IF @P_Invoice_Number_To IS NULL SET @P_Invoice_Number_To = @P_Invoice_Number_From;
	  IF @P_Batch_Id_To IS NULL SET @P_Batch_Id_To = @P_Batch_Id_From;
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
		CREATE TABLE  #stt_fringe_rate_date
	(timecard_day_id BIGINT,rate_group VARCHAR(20))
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
	COALESCE(proj.Cost_Group_Id, cl.Cost_Group_Id) idcost_group
FROM CapsPay.Tc_Timecard_Header tched
	INNER JOIN CapsPay.Pa_Batch pb
		ON tched.Batch_Id = pb.Batch_Id
			AND tched.Is_Deleted = 0
			AND pb.Is_Deleted = 0
       INNER JOIN      Capspay.Cl_Project proj ON proj.project_id = pb.project_id
                                                  AND proj.is_deleted = 0
										AND (@P_Project_Id IS NULL OR proj.Project_Id IN (@P_Project_Id))
       INNER JOIN      Capspay.Cl_Client cl ON cl.client_id = proj.client_id
                                               AND cl.is_deleted = 0
									  AND (@P_Client_Id IS NULL OR cl.Client_Id IN (@P_Client_Id))
	INNER JOIN CapsPay.Pr_Invoice inv
		ON pb.Invoice_Id = inv.Invoice_Id
			AND inv.Is_Deleted = 0
	INNER JOIN CapsPay.Pr_Invoice_Group prgroup
		ON inv.Invoice_Group_Id = prgroup.Invoice_Group_Id
			AND prgroup.Is_Deleted = 0
			AND (@P_Invoice_Date_From IS NULL OR (prgroup.pay_date >= @P_Invoice_Date_From AND prgroup.pay_date <= @P_Invoice_Date_To))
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
WHERE (aa_eor.Eor_Id = @P_Eor_Id)
	AND (@P_Invoice_Group_Id_From IS NULL OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
 	AND (@P_Invoice_Id_From IS NULL OR (inv.Invoice_Id >= @P_Invoice_Id_From AND inv.Invoice_Id <= @P_Invoice_Id_To))
 	AND (@P_Invoice_Number_From IS NULL OR (inv.Invoice_Num >= @P_Invoice_Number_From AND inv.Invoice_Num <= @P_Invoice_Number_To))
	AND (@P_Batch_Id_From IS NULL OR (pb.Batch_Id >= @P_Batch_Id_From AND pb.Batch_Id <= @P_Batch_Id_to))
 	AND (@P_Client_Id IS NULL
                                  OR (cl.client_id IN (SELECT *
                                                       FROM   #tmp_client_id)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT *
                                                          FROM   #tmp_project_id)))
 	AND (@P_Invoice_Date_From IS NULL OR (prgroup.pay_date >= @P_Invoice_Date_From AND prgroup.pay_date <= @P_Invoice_Date_To))
  	AND (@P_Office_Id_From IS NULL OR (prgroup.Invoice_Office_Id >= @P_Office_Id_From AND prgroup.Invoice_Office_Id <= @P_Office_Id_To))
  	AND (@P_Process_Center_Name_From IS NULL OR (ax.process_center_name >= @P_Process_Center_Name_From AND ax.process_center_name <= @P_Process_Center_Name_To))
  	AND (@P_Union_Local_From IS NULL 
              OR (alocal.Union_Local_Id IN (SELECT *
                 FROM   #tmp_union_local_id))
		)
  	AND (@P_Union_Id_From IS NULL 
        OR (alocal.Union_Local_Id IN (SELECT *
                 FROM   #tmp_union_local_id))

		)
  	AND (@P_Contract_Id_From IS NULL 
              OR (hgc.Contract_Id IN (SELECT *
                 FROM   #tmp_contract_id))

		)
  	AND (@P_Contract_Name_From IS NULL OR (hgc.contract_name >= @P_Contract_Name_From AND hgc.contract_name <= @P_Contract_Name_To))
 	AND (@P_Check_Date_From IS NULL OR (paysht.pay_date >= @P_Check_Date_From AND paysht.pay_date <= @P_Check_Date_To))
	AND (
		prgroup.is_sent_to_accounting = 1
		OR
				(
				(@P_Invoice_Group_Id_From IS NOT NULL AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
				OR (@P_Invoice_Number_From IS NOT NULL AND @P_Invoice_Number_From = @P_Invoice_Number_To)
				OR (@P_Batch_Id_From IS NOT NULL AND @P_Batch_Id_From = @P_Batch_Id_To)
				)	
		);


SELECT st.idtimecard_day,
       uncont.Union_Contract_Id,
       MAX(bg.effective_date) AS Effective_Date
INTO   #stt_bgrg
FROM   #stt_fringes st
JOIN   Capspay.Tc_Timecard_Day tcd ON tcd.timecard_day_id = st.idtimecard_day
JOIN   Capspay.Hg_Union_Contract uncont ON uncont.contract_id = st.idcontract
                                           AND uncont.union_local_id = st.idunionlocal
                                           AND uncont.is_deleted = 0
JOIN   Capspay.Hg_Union_Contract_Benefit_Group bg ON bg.Union_Contract_Id = uncont.Union_Contract_Id
                                                     AND bg.is_deleted = 0
WHERE  tcd.g_date >= bg.effective_date
GROUP  BY
  st.idtimecard_day,
  uncont.Union_Contract_Id 


	INSERT INTO #stt_fringe_rate_date
	SELECT DISTINCT idtimecard_day,bg.Rate_Group FROM #stt_bgrg
		JOIN   Capspay.Hg_Union_Contract_Benefit_Group bg ON #stt_bgrg.Union_Contract_Id = bg.Union_Contract_Id
		AND bg.Effective_Date = #stt_bgrg.Effective_Date
														 AND bg.is_deleted = 0


	UPDATE #stt_fringes
	SET    rate_group = stdate.rate_group
	FROM   #stt_fringes st
		   JOIN #stt_fringe_rate_date stdate ON stdate.timecard_day_id = st.idtimecard_day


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
		COALESCE(cgo.tk1_val,'') AS tk1_val_cgo, 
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
		   AND cc.tk1_val = COALESCE(zz.tk1_val,'')
	JOIN CapsPay.cc_cost_group_detail cgd ON cgd.Cost_Group_Id = cgo.Cost_Group_Id AND cgd.Is_Deleted = 0
		   AND cgo.Cat_Type_Id = cgd.Cat_Type_Id AND cgo.Is_Deleted = 0
		   AND cc.Cost_Code_Id = cgd.Cost_Code_Id 
	WHERE tcb.Is_Deleted = 0;
	
	INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		expense.tk1_val AS tk1_val_pcg,
		COALESCE(cgo.tk1_val,'') AS tk1_val_cgo, 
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
		   AND cc.tk1_val = COALESCE(zz.tk1_val,'')
	JOIN CapsPay.cc_cost_group_detail cgd ON cgd.Cost_Group_Id = cgo.Cost_Group_Id AND cgd.Is_Deleted = 0
		   AND cgo.Cat_Type_Id = cgd.Cat_Type_Id AND cgo.Is_Deleted = 0
		   AND cc.Cost_Code_Id = cgd.Cost_Code_Id 
	WHERE tcb.Is_Deleted = 0;

		INSERT INTO #tmpNullFringeCostCodes
	SELECT 	DISTINCT zz.idTimecard_header, zz.idtc_fringe,
		other.tk1_val AS tk1_val_pcg,
		COALESCE(cgo.tk1_val,'') AS tk1_val_cgo, 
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
		   AND cc.tk1_val = COALESCE(zz.tk1_val,'')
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

INSERT INTO #tmpRateGroupByPayCard
SELECT DISTINCT idpay_card, rate_group
FROM #stt_fringes 
WHERE rate_group IS NOT NULL;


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

	IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
	   DROP TABLE #tmp_client_id;

	IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
	   DROP TABLE #tmp_project_id;
	--------------------------------------------------------------------------------------------------

END













GO
