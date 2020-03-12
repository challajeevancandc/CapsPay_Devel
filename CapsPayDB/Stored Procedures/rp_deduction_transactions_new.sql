SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [CapsPay].[rp_deduction_transactions_new] @P_Office                  SMALLINT,
                                                      @P_Client_Id               VARCHAR(MAX),
                                                      @P_Project_Id              VARCHAR(MAX),
                                                      @P_Invoice_Group_Id_From   BIGINT,
                                                      @P_Invoice_Group_Id_To     BIGINT,
                                                      @P_Invoice_From            BIGINT,
                                                      @P_Invoice_To              BIGINT,
                                                      @P_Batch_From              BIGINT,
                                                      @P_Batch_To                BIGINT,
                                                      @P_Deductioncoderange_From VARCHAR(MAX),
                                                      @P_Deductioncoderange_To   VARCHAR(50),
                                                      @P_Ssn_From                VARCHAR(50),
                                                      @P_Ssn_To                  VARCHAR(50),
                                                      @P_Invoicedate_From        DATE,
                                                      @P_Invoicedate_To          DATE,
                                                      @P_Checkdate_From          DATE,
                                                      @P_Checkdate_To            DATE,
                                                      @P_Sortby                  VARCHAR(50),
                                                      @P_Printparams             BIT,
                                                      @P_Eor                     SMALLINT,
                                                      @P_Userid                  INT,
                                                      @P_Radiobutton             VARCHAR(50)
AS
    SPROC:

  BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

      -- --------------------------------------------------------------------------------
      DECLARE @V_Param_String VARCHAR(8000)
      DECLARE @V_User_Name VARCHAR(8000)
      DECLARE @Sql NVARCHAR(MAX)

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      IF OBJECT_ID('tempdb..#tPayment') IS NOT NULL
        DROP TABLE #tpayment;

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal;

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions;

      IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL
        DROP TABLE #stt_garnishments;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_id') IS NOT NULL
        DROP TABLE #tmp_project_id;

      SET @V_Param_String = ''

      IF @P_Office IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Office: ', (SELECT process_center_name
                                                                   FROM   CapsPay.Ax_Office
                                                                   WHERE  office_id = @P_Office), ';    ')

      CREATE TABLE #tmp_client_id
        (
           client_id INT
        )

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_client_id Select '
                     + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_project_id
        (
           project_id INT
        )

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_project_id Select '
                     + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      CREATE TABLE #tmp_deduction_code_id
        (
           deduction_code_id INT
        )

      IF @P_Deductioncoderange_From IS NOT NULL
        BEGIN
            SET @Sql='INSERT INTO #tmp_deduction_code_id Select '
                     + REPLACE(@P_Deductioncoderange_From, ',', ' UNION ALL Select ')

            EXEC sp_executesql
              @Sql
        END

      IF @P_Invoice_Group_Id_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Group: ', @P_Invoice_Group_Id_From)

            IF @P_Invoice_Group_Id_To IS NOT NULL
               AND @P_Invoice_Group_Id_To != @P_Invoice_Group_Id_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Invoice_Group_Id_To, ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Invoice_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Number: ', @P_Invoice_From)

            IF @P_Invoice_To IS NOT NULL
               AND @P_Invoice_To != @P_Invoice_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Invoice_To, ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Batch_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Batch: ', @P_Batch_From)

            IF @P_Batch_To IS NOT NULL
               AND @P_Batch_To != @P_Batch_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Batch_To, ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Client_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            CONCAT(';', icl.am_customer_num)
                                                                                     FROM   Capspay.Cl_Client icl
                                                                                     JOIN   #tmp_client_id tc ON tc.client_id = icl.client_id
                                                                                     ORDER  BY
                                                                                      CONCAT(';', icl.am_customer_num)
                                                                                     FOR XML PATH ('')), 1, 1, '') AS clientNum), ';    ')
        END

      IF @P_Project_Id IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Client: ', (SELECT STUFF((SELECT DISTINCT
                                                                                            CONCAT(';', icl.proj_name)
                                                                                     FROM   Capspay.Cl_Project icl
                                                                                     JOIN   #tmp_project_id tc ON tc.project_id = icl.project_id
                                                                                     ORDER  BY
                                                                                      CONCAT(';', icl.proj_name)
                                                                                     FOR XML PATH ('')), 1, 1, '') AS Proj_Name), ';    ')
        END

      IF @P_Deductioncoderange_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Deduction Code: ', (SELECT STUFF((SELECT DISTINCT
                                                                                                    CONCAT(';', icl.deduction_type)
                                                                                             FROM   Capspay.Pr_Deduction_Type icl
                                                                                             JOIN   #tmp_deduction_code_id tc ON tc.deduction_code_id = icl.deduction_type_id
                                                                                             ORDER  BY
                                                                                              CONCAT(';', icl.deduction_type)
                                                                                             FOR XML PATH ('')), 1, 1, '') AS Deduction_Type), ';    ')
        END

      IF @P_Ssn_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'SSN: ', @P_Ssn_From)

            IF @P_Ssn_To IS NOT NULL
               AND @P_Ssn_To != @P_Ssn_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', @P_Ssn_To, ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Invoicedate_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Invoice Date: ', FORMAT(CONVERT(DATE, @P_Invoicedate_From), 'MM/dd/yyyy'))

            IF @P_Invoicedate_To IS NOT NULL
               AND @P_Invoicedate_To != @P_Invoicedate_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Invoicedate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Checkdate_From IS NOT NULL
        BEGIN
            SET @V_Param_String = CONCAT(@V_Param_String, 'Check Date: ', FORMAT(CONVERT(DATE, @P_Checkdate_From), 'MM/dd/yyyy'))

            IF @P_Checkdate_To IS NOT NULL
               AND @P_Checkdate_To != @P_Checkdate_From
              SET @V_Param_String = CONCAT(@V_Param_String, ' to ', FORMAT(CONVERT(DATE, @P_Checkdate_To), 'MM/dd/yyyy'), ';    ')
            ELSE
              SET @V_Param_String = CONCAT(@V_Param_String, ';    ')
        END

      IF @P_Sortby IS NOT NULL
        SET @V_Param_String =CONCAT(@V_Param_String, 'Sort By: ', @P_Sortby, ';    ')

      IF @P_Radiobutton IS NOT NULL
        SET @V_Param_String = CONCAT(@V_Param_String, 'Type: ', @P_Radiobutton, ';    ')

      SET @V_User_Name = (SELECT CONCAT(ISNULL((first_name), ''), ' ', ISNULL((last_name), ''))
                          FROM   Capspay.Sys_Security_User
                          WHERE  is_deleted = 0
                                 AND security_user_id = @P_Userid)

      CREATE TABLE #tworking
        (
           record_type           VARCHAR(50),
           idpay_sheet           BIGINT,
           bank_number           VARCHAR(50),
           check_number          VARCHAR(100),
           check_date            DATE,
           employee_number       VARCHAR(50),
           last_name             VARCHAR(50),
           first_name            VARCHAR(50),
           deduction_code        VARCHAR(50),
           deduction_amount      DECIMAL(18, 2),
           deduction_description VARCHAR(50),
           vendor_number         VARCHAR(20),
           vendor_name           VARCHAR(100),
           vendor_number2        VARCHAR(20),
           vendor_name2          VARCHAR(100),
           case_identifier       VARCHAR(60),
           order_identifier      VARCHAR(60),
           identifier            VARCHAR(60),
           eor_corp_name         VARCHAR(50),
           xsortby               VARCHAR(50),
           sort1                 VARCHAR(100),
           sort2                 VARCHAR(100),
           sort3                 VARCHAR(100),
           sort4                 VARCHAR(100)
        )

      CREATE TABLE #tfinal
        (
           xsortby          VARCHAR(50),
           cbankno          VARCHAR(50),
           cchkno           VARCHAR(100),
           dcheck           DATE,
           cempno           VARCHAR(50),
           clname           VARCHAR(50),
           cfname           VARCHAR(50),
           cdedcode         VARCHAR(50),
           ndedamt          DECIMAL(18, 2),
           cdescript        VARCHAR(50),
           vendor_number    VARCHAR(20),
           vendor_name      VARCHAR(100),
           vendor_number2   VARCHAR(20),
           vendor_name2     VARCHAR(100),
           case_identifier  VARCHAR(60),
           order_identifier VARCHAR(60),
           identifier       VARCHAR(60),
           sort1            VARCHAR(50),
           sort2            VARCHAR(50),
           sort3            VARCHAR(50),
           sort4            VARCHAR(50),
           user_name        VARCHAR(50),
           eor_corp_name    VARCHAR(50),
           parameters       VARCHAR(MAX)
        )

      CREATE TABLE #tpayment
        (
           idpay_sheet  BIGINT,
           bank_no      VARCHAR(1000),
           check_number VARCHAR(1000)
        )

      CREATE TABLE #stt_deductions
        (
           idtimecard_deduction        BIGINT,
           idtimecard_header           BIGINT,
           idpay_sheet                 BIGINT,
           idinvoice_group             BIGINT,
           idpay_card                  BIGINT,
           idbatch                     BIGINT,
           idinvoice                   BIGINT,
           batch_type                  VARCHAR(20),
           invoice_num                 VARCHAR(10),
           iddeduction_type            BIGINT,
           is_dga_ee_pension           SMALLINT,
           deduction_date              DATE,
           pay_sheet_pay_date          DATE,
           deduction_type              VARCHAR(50),
           deduction_description       VARCHAR(50),
           deduction_short_description VARCHAR(50),
           deduction_class             VARCHAR(50),
           deduction_amount            DECIMAL(18, 2),
           deduction_calculated_on     DECIMAL(18, 2),
           idunionlocal                BIGINT,
           union_id                    VARCHAR(20),
           union_description           VARCHAR(255),
           idcontract                  BIGINT,
           contract_name               VARCHAR(128),
           contract_description        VARCHAR(255),
           contract_type               VARCHAR(20),
           occ_code                    VARCHAR(20),
           occ_description             VARCHAR(128),
           idproject_employee          BIGINT,
           ideor_employee              BIGINT,
           eor_employee_last_name      VARCHAR(45),
           eor_employee_first_name     VARCHAR(45),
           eor_employee_middle_initial VARCHAR(2),
           eor_employee_ssn            VARCHAR(10),
           am_employee_num             VARCHAR(15),
           ideor                       BIGINT,
           eor_corp_code               VARCHAR(15),
           eor_corp_name               VARCHAR(45),
           idoffice                    BIGINT,
           process_center_name         VARCHAR(45),
           idclient                    BIGINT,
           client_name                 VARCHAR(100),
           idproject                   BIGINT,
           proj_name                   VARCHAR(45),
           job_number                  VARCHAR(20),
           is_checks_printed           SMALLINT,
           is_sent_to_accounting       SMALLINT
        )

      CREATE TABLE #stt_garnishments
        (
           idps_deduction                  BIGINT,
           idpay_sheet                     BIGINT,
           idinvoice_group                 BIGINT,
           ideor_employee_garnishment      BIGINT,
           ideor_employee_minor_trust_fund BIGINT,
           garnishment_type                VARCHAR(30),
           minor_trust_fund_state          VARCHAR(2),
           deduction_date                  DATE,
           deduction_description           VARCHAR(100),
           garnishment_identifier          VARCHAR(200),
           deduction_amount                DECIMAL(18, 2),
           pay_sheet_pay_date              DATE,
           pay_year                        INT,
           pay_year_month                  INT,
           pay_period_d                    INT,
           pay_period_w                    INT,
           pay_period_bw                   INT,
           pay_period_sm                   INT,
           pay_period_q                    INT,
           pay_period_sa                   INT,
           idproject_employee              BIGINT,
           ideor_employee                  BIGINT,
           eor_employee_last_name          VARCHAR(45),
           eor_employee_first_name         VARCHAR(45),
           eor_employee_middle_initial     VARCHAR(2),
           eor_employee_ssn                VARCHAR(10),
           am_employee_num                 VARCHAR(15),
           ideor                           BIGINT,
           eor_corp_code                   VARCHAR(8),
           eor_corp_name                   VARCHAR(45),
           idoffice                        BIGINT,
           process_center_name             VARCHAR(45),
           idclient                        BIGINT,
           client_name                     VARCHAR(100),
           idproject                       BIGINT,
           proj_name                       VARCHAR(45),
           job_number                      VARCHAR(20),
           is_checks_printed               SMALLINT,
           is_sent_to_accounting           SMALLINT
        )

      IF @P_Eor IS NULL
        BEGIN
            SELECT xsortby,
                   cbankno,
                   cchkno,
                   dcheck,
                   cempno,
                   clname,
                   cfname,
                   cdedcode,
                   ndedamt,
                   cdescript,
                   vendor_number,
                   vendor_name,
                   vendor_number2,
                   vendor_name2,
                   case_identifier,
                   order_identifier,
                   identifier,
                   sort1,
                   sort2,
                   sort3,
                   sort4,
                   user_name,
                   eor_corp_name,
                   parameters
            FROM   #tfinal

            RETURN
        END
-----------------------rp_stt_deductions_v2 start-------------------------------------

	  DECLARE @P_Invoice_Id_From BIGINT=NULL,
			  @P_Invoice_Id_To BIGINT=NULL,
			  @P_Process_Center_Name_From VARCHAR(50)=NULL,
			  @P_Process_Center_Name_To VARCHAR(50)=NULL,
			  @P_Union_Local_Id_From VARCHAR(MAX)=NULL,
			  @P_Union_Local_Id_To VARCHAR(MAX)=NULL,
			  @P_Union_Id_From VARCHAR(MAX)=NULL,
			  @P_Union_Id_To VARCHAR(MAX)=NULL,
			  @P_Contract_Id_From VARCHAR(MAX)=NULL,
			  @P_Contract_Id_To VARCHAR(MAX)=NULL,
			  @P_Contract_Name_From VARCHAR(MAX)=NULL,
			  @P_Contract_Name_To VARCHAR(MAX)=NULL
	BEGIN

	  DECLARE @Sqlproj	NVARCHAR(MAX)	 
	 
	 IF OBJECT_ID('tempdb..#tmp_project_id_ded1') IS NULL 
	 BEGIN
		  CREATE TABLE #tmp_project_id_ded1
			(
			   project_id INT
			)
		  IF @P_Project_Id IS NOT NULL
		  BEGIN

			  SET @Sqlproj='INSERT INTO #tmp_project_id_ded1 Select '
					   + REPLACE(@P_Project_Id, ',', ' UNION ALL Select ')

			  EXEC sp_executesql
				@Sqlproj
			END
	  END
		 IF OBJECT_ID('tempdb..#tmp_client_id_ded1') IS NULL 
		 BEGIN
		  CREATE TABLE #tmp_client_id_ded1
			(
			   client_id INT
			)

		  SET @Sql='INSERT INTO #tmp_client_id_ded1 Select '
				   + REPLACE(@P_Client_Id, ',', ' UNION ALL Select ')

		  EXEC sp_executesql
			@Sql
		END
	 IF OBJECT_ID('tempdb..#tmp_union_local_id1') IS NULL 
	 BEGIN

          CREATE TABLE #tmp_union_local_id1
            (
               union_local_id INT
            )

          SET @Sql='INSERT INTO #tmp_union_local_id1 Select '
                   + REPLACE(@P_Union_Local_Id_from, ',', ' UNION ALL Select ')
	  EXEC sp_executesql
	    @Sql

	end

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
					ON hcont.Contract_Type_Id = hType.Contract_Type_Id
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
   WHERE (aa_eor.Eor_Id = @P_Eor)
   AND (ISNULL(CONVERT(VARCHAR,@P_Invoice_Group_Id_From),'') = '' OR (prgroup.Invoice_Group_Id >= @P_Invoice_Group_Id_From AND prgroup.Invoice_Group_Id <= @P_Invoice_Group_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,@P_Invoice_Id_From),'') = '' OR (inv.Invoice_Id >= @P_Invoice_Id_From AND inv.Invoice_Id <= @P_Invoice_Id_To))
   AND (ISNULL(CONVERT(VARCHAR,@P_Invoice_From),'') = '' OR (inv.invoice_num >= @P_Invoice_From AND inv.invoice_num <= @P_Invoice_To))
   AND (ISNULL(CONVERT(VARCHAR,@P_Batch_From),'') = '' OR (batch.Batch_Id >= @P_Batch_From AND batch.Batch_Id <= @P_Batch_To))
   AND (ISNULL(CONVERT(VARCHAR,CONVERT(DATE, @P_Invoicedate_From)),'') = '' OR (prgroup.pay_date >= CONVERT(DATE, @P_Invoicedate_From) AND prgroup.pay_date <= CONVERT(DATE, @P_Invoicedate_To)))
   AND (ISNULL(CONVERT(VARCHAR,@P_Office),'') = '' OR (prgroup.Invoice_Office_Id >= @P_Office AND prgroup.Invoice_Office_Id <= @P_Office))
   AND (ISNULL(CONVERT(VARCHAR,@P_Process_Center_Name_From),'') = '' OR (ax.Process_Center_Name >= @P_Process_Center_Name_From AND ax.Process_Center_Name <= @P_Process_Center_Name_To))
   AND (@P_Client_Id IS NULL
                                  OR (clc.client_id IN (SELECT client_id
                                                       FROM   #tmp_client_id_ded1)))
                            AND (@P_Project_Id IS NULL
                                  OR (proj.project_id IN (SELECT project_id
                                                          FROM   #tmp_project_id_ded1)))
   AND (ISNULL(CONVERT(VARCHAR,@P_Union_Local_Id_From),'') = '' 
			OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id1))
														  )
   AND (ISNULL(CONVERT(VARCHAR,@P_Union_Id_From),'') = '' 
			OR (unLoc.union_local_id IN (SELECT union_local_id
                                                          FROM   #tmp_union_local_id1))
														  )
   AND (ISNULL(CONVERT(VARCHAR,@P_Contract_Id_From),'') = '' 
   OR 
	(hCont.Contract_id IN (SELECT contract_id
                 FROM   #tmp_contract_id1))
   )
   AND (ISNULL(CONVERT(VARCHAR,@P_Contract_Name_From),'') = '' OR (hcont.contract_name >= @P_Contract_Name_From AND hcont.contract_name <= @P_Contract_Name_To))
   AND (ISNULL(CONVERT(VARCHAR,CONVERT(DATE, @P_Checkdate_From)),'') = '' OR (paysht.pay_date >= CONVERT(DATE, @P_Checkdate_From) AND paysht.pay_date <= CONVERT(DATE, @P_Checkdate_To)))
   AND (prgroup.is_sent_to_accounting = 1
   OR
				(
				(@P_Invoice_Group_Id_From IS NOT NULL AND @P_Invoice_Group_Id_From = @P_Invoice_Group_Id_To)
   OR (@P_Invoice_From IS NOT NULL AND @P_Invoice_From = @P_Invoice_To)
   OR (@P_Batch_From IS NOT NULL AND @P_Batch_From = @P_Batch_To)))
   	 
	 IF OBJECT_ID('tempdb..#tmp_client_id_ded1') IS NOT NULL 
		DROP TABLE #tmp_client_id_ded1;
	 IF OBJECT_ID('tempdb..#tmp_project_id_ded1') IS NOT NULL 
		DROP TABLE #tmp_project_id_ded1;

END
-------------------rp_stt_deductions_v2 end--------------------------------------------

	  EXECUTE Capspay.rp_stt_garnishments
        @P_Eor,
        @P_Invoice_Group_Id_From,
        @P_Invoice_Group_Id_To,
        @P_Office,
        @P_Client_Id,
        @P_Project_Id

      INSERT INTO #tpayment
                  (idpay_sheet,
                   bank_no,
                   check_number)
      SELECT    #stt_Deductions.idpay_sheet,
                STUFF((SELECT DISTINCT
                              CONCAT(';', bank_no)
                       FROM   Capspay.Aa_Bank a1
                       WHERE  a1.bank_id = COALESCE(MAX(psp.bank_id), MAX(prgroup.bank_id), MAX(prgroup.bank_dd_id))
                              AND a1.is_deleted = 0
                       FOR XML PATH ('')), 1, 1, '') AS bank_no,
                STUFF((SELECT DISTINCT
                              CONCAT(';', check_number)
                       FROM   Capspay.Ps_Payment p1
                       WHERE  p1.pay_sheet_id = #stt_Deductions.idpay_sheet
                              AND p1.is_deleted = 0
                       FOR XML PATH ('')), 1, 1, '') AS check_number
      FROM      #stt_deductions
      LEFT JOIN Capspay.Pr_Invoice_Group prgroup ON prgroup.invoice_group_id = #stt_Deductions.idinvoice_group
                                                    AND prgroup.is_deleted = 0
      LEFT JOIN Capspay.Ps_Payment psp ON psp.pay_sheet_id = #stt_Deductions.idpay_sheet
                                          AND psp.is_deleted = 0
      LEFT JOIN Capspay.Aa_Bank bank ON bank.bank_id = COALESCE(psp.bank_id, prgroup.bank_id, prgroup.bank_dd_id)
                                        AND bank.is_deleted = 0
                                        AND (@P_Radiobutton IS NULL
                                              OR @P_Radiobutton = 'All'
                                              OR @P_Radiobutton = 'Deductions')
      GROUP     BY
        #stt_Deductions.idpay_sheet

      INSERT INTO #tworking
                  (record_type,
                   idpay_sheet,
                   bank_number,
                   check_number,
                   check_date,
                   employee_number,
                   last_name,
                   first_name,
                   deduction_code,
                   deduction_amount,
                   deduction_description,
                   vendor_number,
                   vendor_name,
                   vendor_number2,
                   vendor_name2,
                   case_identifier,
                   order_identifier,
                   identifier,
                   eor_corp_name,
                   xsortby,
                   sort1,
                   sort2,
                   sort3,
                   sort4)
      SELECT    'DEDUCTION' AS record_type,
                #stt_Deductions.idpay_sheet,
                MAX(#tpayment.bank_no) AS bank_number,
                MAX(#tpayment.check_number) AS check_number,
                CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50)) AS check_date,
                #stt_Deductions.eor_employee_ssn AS employee_number,
                #stt_Deductions.eor_employee_last_name AS last_name,
                #stt_Deductions.eor_employee_first_name AS first_name,
                #stt_Deductions.deduction_type AS deduction_code,
                SUM(#stt_Deductions.deduction_amount) AS deduction_amount,
                #stt_Deductions.deduction_description AS deduction_description,
                NULL AS vendor_number,
                NULL AS vendor_name,
                NULL AS vendor_number2,
                NULL AS vendor_name2,
                NULL AS case_identifier,
                NULL AS order_identifier,
                NULL AS identifier,
                Aa_Eor.corp_name AS eor_corp_name,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     #stt_Deductions.deduction_type
                   WHEN @P_Sortby = '1' THEN
                     #stt_Deductions.deduction_type
                   WHEN @P_Sortby = '4' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sortby = '3' THEN
                     #stt_Deductions.eor_employee_ssn
                   ELSE
                     #stt_Deductions.deduction_type
                 END) AS xsortby,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     #stt_Deductions.deduction_description
                   WHEN @P_Sortby = '1' THEN
                     #stt_Deductions.deduction_type
                   WHEN @P_Sortby = '4' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sortby = '3' THEN
                     #stt_Deductions.eor_employee_ssn
                   ELSE
                     #stt_Deductions.deduction_description
                 END) AS sort1,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sortby = '1' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sortby = '4' THEN
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sortby = '3' THEN
                     #stt_Deductions.deduction_type
                   ELSE
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                 END) AS sort2,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     #stt_Deductions.eor_employee_ssn
                   WHEN @P_Sortby = '1' THEN
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sortby = '4' THEN
                     #stt_Deductions.deduction_type
                   WHEN @P_Sortby = '3' THEN
                     CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
                 END) AS sort3,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     #stt_Deductions.deduction_type
                   WHEN @P_Sortby = '1' THEN
                     #stt_Deductions.deduction_type
                   WHEN @P_Sortby = '4' THEN
                     NULL
                   WHEN @P_Sortby = '3' THEN
                     NULL
                   ELSE
                     #stt_Deductions.eor_employee_ssn
                 END) AS sort4
      FROM      #stt_deductions
      LEFT JOIN #tpayment ON #tpayment.idpay_sheet = #stt_Deductions.idpay_sheet
      LEFT JOIN Capspay.Pr_Invoice_Group prgroup ON prgroup.invoice_group_id = #stt_Deductions.idinvoice_group
                                                    AND prgroup.is_deleted = 0
      LEFT JOIN Capspay.Aa_Eor aa_eor ON Aa_Eor.eor_id = #stt_Deductions.ideor
                                         AND Aa_Eor.is_deleted = 0
      LEFT JOIN Capspay.Cl_Client client ON client.client_id = #stt_Deductions.idclient
      WHERE     (@P_Office IS NULL
                  OR @P_Office = #stt_Deductions.idoffice)
                AND (@P_Client_Id IS NULL
                      OR (client.client_id IN (SELECT *
                                               FROM   #tmp_client_id)))
                AND (@P_Project_Id IS NULL
                      OR (#stt_Deductions.idproject IN (SELECT *
                                                        FROM   #tmp_project_id)))
                AND (@P_Invoice_Group_Id_From IS NULL
                      OR #stt_Deductions.idinvoice_group BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To)
                AND (@P_Invoice_From IS NULL
                      OR #stt_Deductions.invoice_num BETWEEN @P_Invoice_From AND @P_Invoice_To)
                AND (@P_Batch_From IS NULL
                      OR #stt_Deductions.idbatch BETWEEN @P_Batch_From AND @P_Batch_To)
                AND (@P_Deductioncoderange_From IS NULL
                      OR #stt_Deductions.iddeduction_type IN (SELECT deduction_code_id
                                                              FROM   #tmp_deduction_code_id))
                AND (@P_Ssn_From IS NULL
                      OR #stt_Deductions.eor_employee_ssn BETWEEN @P_Ssn_From AND @P_Ssn_To)
                AND (@P_Invoicedate_From IS NULL
                      OR prgroup.pay_date BETWEEN @P_Invoicedate_From AND @P_Invoicedate_To)
                AND (@P_Checkdate_From IS NULL
                      OR #stt_Deductions.pay_sheet_pay_date BETWEEN @P_Checkdate_From AND @P_Checkdate_To)
                AND (@P_Eor IS NULL
                      OR @P_Eor = #stt_Deductions.ideor)
                AND prgroup.is_sent_to_accounting = 1
                AND #stt_Deductions.is_checks_printed = 1
      GROUP     BY
        #stt_Deductions.idpay_sheet,
        CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50)),
        #stt_Deductions.eor_employee_ssn,
        #stt_Deductions.eor_employee_last_name,
        #stt_Deductions.eor_employee_first_name,
        #stt_Deductions.deduction_type,
        #stt_Deductions.deduction_description,
        (CASE
           WHEN @P_Sortby = '2' THEN
             #stt_Deductions.deduction_type
           WHEN @P_Sortby = '1' THEN
             #stt_Deductions.deduction_type
           WHEN @P_Sortby = '4' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sortby = '3' THEN
             #stt_Deductions.eor_employee_ssn
           ELSE
             #stt_Deductions.deduction_type
         END),
        (CASE
           WHEN @P_Sortby = '2' THEN
             #stt_Deductions.deduction_description
           WHEN @P_Sortby = '1' THEN
             #stt_Deductions.deduction_type
           WHEN @P_Sortby = '4' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sortby = '3' THEN
             #stt_Deductions.eor_employee_ssn
           ELSE
             #stt_Deductions.deduction_description
         END),
        (CASE
           WHEN @P_Sortby = '2' THEN
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sortby = '1' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sortby = '4' THEN
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sortby = '3' THEN
             #stt_Deductions.deduction_type
           ELSE
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
         END),
        (CASE
           WHEN @P_Sortby = '2' THEN
             #stt_Deductions.eor_employee_ssn
           WHEN @P_Sortby = '1' THEN
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sortby = '4' THEN
             #stt_Deductions.deduction_type
           WHEN @P_Sortby = '3' THEN
             CAST(#stt_Deductions.pay_sheet_pay_date AS VARCHAR(50))
         END),
        (CASE
           WHEN @P_Sortby = '2' THEN
             #stt_Deductions.deduction_type
           WHEN @P_Sortby = '1' THEN
             #stt_Deductions.deduction_type
           WHEN @P_Sortby = '4' THEN
             NULL
           WHEN @P_Sortby = '3' THEN
             NULL
           ELSE
             #stt_Deductions.deduction_type
         END),
        Aa_Eor.corp_name

      INSERT INTO #tworking
                  (record_type,
                   idpay_sheet,
                   bank_number,
                   check_number,
                   check_date,
                   employee_number,
                   last_name,
                   first_name,
                   deduction_code,
                   deduction_amount,
                   deduction_description,
                   vendor_number,
                   vendor_name,
                   vendor_number2,
                   vendor_name2,
                   case_identifier,
                   order_identifier,
                   identifier,
                   eor_corp_name,
                   xsortby,
                   sort1,
                   sort2,
                   sort3,
                   sort4)
      SELECT    (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     'GARNISHMENT'
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     'TRUST'
                   ELSE
                     'GARNISHMENT'
                 END) AS record_type,
                #stt_Garnishments.idpay_sheet,
                STUFF((SELECT DISTINCT
                              CONCAT(',', bank_no)
                       FROM   Capspay.Aa_Bank a2
                       WHERE  a2.bank_id = ISNULL(MAX(prgroup.bank_id), MAX(prgroup.bank_dd_id))
                              AND a2.is_deleted = 0
                       FOR XML PATH ('')), 1, 1, '') AS bank_number,
                MIN(ps.check_number) AS check_number,
                CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50)) AS check_date,
                #stt_Garnishments.eor_employee_ssn AS employee_number,
                #stt_Garnishments.eor_employee_last_name AS last_name,
                #stt_Garnishments.eor_employee_first_name AS first_name,
                #stt_Garnishments.garnishment_type AS deduction_code,
                SUM(#stt_Garnishments.deduction_amount) AS deduction_amount,
                (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     'GARNISHMENT'
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     'MINOR TRUST FUND'
                   ELSE
                     'GARNISHMENT'
                 END) AS deduction_description,
                (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     garnish_vendor.am_vendor_no
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     vendor.am_vendor_no
                   ELSE
                     NULL
                 END) AS vendor_number,
                (CASE
                   WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
                     garnish_vendor.vendor_name
                   WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
                     vendor.vendor_name
                   ELSE
                     NULL
                 END) AS vendor_name,
                vendor2.am_vendor_no AS vendor_number2,
                vendor2.vendor_name AS vendor_name2,
                eog.case_identifier AS case_identifier,
                eog.order_identifier AS order_identifier,
                eog.identifier AS identifier,
                Aa_Eor.corp_name AS eor_corp_name,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sortby = '1' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sortby = '4' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sortby = '3' THEN
                     #stt_Garnishments.eor_employee_ssn
                   ELSE
                     #stt_Garnishments.garnishment_type
                 END) AS xsortby,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     #stt_Garnishments.deduction_description
                   WHEN @P_Sortby = '1' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sortby = '4' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sortby = '3' THEN
                     #stt_Garnishments.eor_employee_ssn
                   ELSE
                     #stt_Garnishments.deduction_description
                 END) AS sort1,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sortby = '1' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sortby = '4' THEN
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sortby = '3' THEN
                     #stt_Garnishments.garnishment_type
                   ELSE
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                 END) AS sort2,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     #stt_Garnishments.eor_employee_ssn
                   WHEN @P_Sortby = '1' THEN
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                   WHEN @P_Sortby = '4' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sortby = '3' THEN
                     CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
                   ELSE
                     #stt_Garnishments.eor_employee_ssn
                 END) AS sort3,
                (CASE
                   WHEN @P_Sortby = '2' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sortby = '1' THEN
                     #stt_Garnishments.garnishment_type
                   WHEN @P_Sortby = '4' THEN
                     NULL
                   WHEN @P_Sortby = '3' THEN
                     NULL
                   ELSE
                     #stt_Garnishments.garnishment_type
                 END) AS sort4
      FROM      #stt_garnishments
      LEFT JOIN Capspay.Eo_Eor_Employee_Garnishment eog ON eog.eor_employee_garnishment_id = #stt_Garnishments.ideor_employee_garnishment
                                                           AND eog.is_deleted = 0
      LEFT JOIN Capspay.Eo_Eor_Employee_Minor_Trust_Fund fund ON fund.eor_employee_minor_trust_fund_id = #stt_Garnishments.ideor_employee_minor_trust_fund
                                                                 AND fund.is_deleted = 0
      LEFT JOIN Capspay.Pr_Vendor vendor ON fund.pr_vendor_id = vendor.pr_vendor_id
                                            AND vendor.is_deleted = 0
      LEFT JOIN Capspay.Pr_Vendor vendor2 ON fund.pr_vendor2_id = vendor2.pr_vendor_id
                                             AND vendor2.is_deleted = 0
      LEFT JOIN Capspay.Pr_Vendor garnish_vendor ON garnish_vendor.pr_vendor_id = eog.pr_vendor_id
                                                    AND garnish_vendor.is_deleted = 0
      LEFT JOIN Capspay.Ps_pay_sheet ps ON ps.Pay_sheet_id=#stt_garnishments.Idpay_sheet AND ps.Is_deleted = 0

      LEFT JOIN Capspay.Pr_Invoice_Group prgroup ON prgroup.invoice_group_id = #stt_Garnishments.idinvoice_group
                                                    AND prgroup.is_deleted = 0
      LEFT JOIN Capspay.Aa_Bank aa_bank ON Aa_Bank.Bank_Id = ISNULL(prgroup.bank_id, prgroup.bank_dd_id)
                                           AND Aa_Bank.is_deleted = 0
      LEFT JOIN Capspay.Aa_Eor aa_eor ON Aa_Eor.eor_id = #stt_Garnishments.ideor
      LEFT JOIN Capspay.Cl_Client client ON client.client_id = #stt_Garnishments.idclient
      WHERE     (@P_Office IS NULL
                  OR @P_Office = #stt_Garnishments.process_center_name)
                AND (@P_Client_Id IS NULL
                      OR client.client_id IN (SELECT *
                                              FROM   #tmp_client_id))
                AND (@P_Project_Id IS NULL
                      OR #stt_Garnishments.idproject IN (SELECT *
                                                         FROM   #tmp_project_id))
                AND (@P_Invoice_Group_Id_From IS NULL
                      OR #stt_Garnishments.idinvoice_group BETWEEN @P_Invoice_Group_Id_From AND @P_Invoice_Group_Id_To)
                AND (@P_Ssn_From IS NULL
                      OR #stt_Garnishments.eor_employee_ssn BETWEEN @P_Ssn_From AND @P_Ssn_To)
                AND (@P_Ssn_From IS NULL
                      OR #stt_Garnishments.eor_employee_ssn BETWEEN @P_Ssn_From AND @P_Ssn_To)
                AND (@P_Invoicedate_From IS NULL
                      OR prgroup.pay_date BETWEEN @P_Invoicedate_From AND @P_Invoicedate_To)
                AND (@P_Checkdate_From IS NULL
                      OR #stt_Garnishments.pay_sheet_pay_date BETWEEN @P_Checkdate_From AND @P_Checkdate_To)
                AND (@P_Eor IS NULL
                      OR @P_Eor = #stt_Garnishments.ideor)
                AND prgroup.is_sent_to_accounting = 1
                AND #stt_Garnishments.is_checks_printed = 1
                AND EXISTS(SELECT     1
                           FROM       Capspay.Pr_Invoice_Group prgroup
                           INNER JOIN Capspay.Pr_Invoice inv ON inv.invoice_group_id = prgroup.invoice_group_id
                                                                AND inv.is_deleted = 0
                                                                AND prgroup.is_deleted = 0
                           INNER JOIN Capspay.Pa_Batch batch ON batch.invoice_id = inv.invoice_id
                                                                AND batch.is_deleted = 0
                           WHERE      prgroup.invoice_group_id = #stt_Garnishments.idinvoice_group
                                      AND (@P_Invoice_From IS NULL
                                            OR inv.invoice_num BETWEEN @P_Invoice_From AND @P_Invoice_To)
                                      AND (@P_Batch_From IS NULL
                                            OR batch.batch_id BETWEEN @P_Batch_From AND @P_Batch_To)
                                      AND (@P_Radiobutton IS NULL
                                            OR @P_Radiobutton <> 'Deductions'))
      GROUP     BY
        #stt_Garnishments.idpay_sheet,
        CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50)),
        #stt_Garnishments.eor_employee_ssn,
        #stt_Garnishments.eor_employee_last_name,
        #stt_Garnishments.eor_employee_first_name,
        #stt_Garnishments.garnishment_type,
        --	#stt_garnishments.deduction_amount,
        #stt_Garnishments.deduction_description,
        (CASE
           WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
             'GARNISHMENT'
           WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             'TRUST'
           ELSE
             'GARNISHMENT'
         END),
        (CASE
           WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
             'GARNISHMENT'
           WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             'MINOR TRUST FUND'
           ELSE
             'GARNISHMENT'
         END),
        (CASE
           WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
             garnish_vendor.am_vendor_no
           WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             vendor.am_vendor_no
           ELSE
             NULL
         END),
        (CASE
           WHEN #stt_Garnishments.ideor_employee_garnishment IS NOT NULL THEN
             garnish_vendor.vendor_name
           WHEN #stt_Garnishments.ideor_employee_minor_trust_fund IS NOT NULL THEN
             vendor.vendor_name
           ELSE
             NULL
         END),
        vendor2.am_vendor_no,
        vendor2.vendor_name,
        eog.case_identifier,
        eog.order_identifier,
        eog.identifier,
        Aa_Eor.corp_name,
        (CASE
           WHEN @P_Sortby = '2' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sortby = '1' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sortby = '4' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sortby = '3' THEN
             #stt_Garnishments.eor_employee_ssn
           ELSE
             #stt_Garnishments.garnishment_type
         END),
        (CASE
           WHEN @P_Sortby = '2' THEN
             #stt_Garnishments.deduction_description
           WHEN @P_Sortby = '1' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sortby = '4' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sortby = '3' THEN
             #stt_Garnishments.eor_employee_ssn
         END),
        (CASE
           WHEN @P_Sortby = '2' THEN
             CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sortby = '1' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sortby = '4' THEN
             CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sortby = '3' THEN
             #stt_Garnishments.garnishment_type
         END),
        (CASE
           WHEN @P_Sortby = '2' THEN
             #stt_Garnishments.eor_employee_ssn
           WHEN @P_Sortby = '1' THEN
             CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
           WHEN @P_Sortby = '4' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sortby = '3' THEN
             CAST(#stt_Garnishments.pay_sheet_pay_date AS VARCHAR(50))
         END),
        (CASE
           WHEN @P_Sortby = '2' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sortby = '1' THEN
             #stt_Garnishments.garnishment_type
           WHEN @P_Sortby = '4' THEN
             NULL
           WHEN @P_Sortby = '3' THEN
             NULL
         END)

      INSERT INTO #tfinal
                  (xsortby,
                   cbankno,
                   cchkno,
                   dcheck,
                   cempno,
                   clname,
                   cfname,
                   cdedcode,
                   ndedamt,
                   cdescript,
                   vendor_number,
                   vendor_name,
                   vendor_number2,
                   vendor_name2,
                   case_identifier,
                   order_identifier,
                   identifier,
                   sort1,
                   sort2,
                   sort3,
                   sort4,
                   user_name,
                   eor_corp_name,
                   parameters)
      SELECT xsortby,
             bank_number,
             check_number,
             check_date,
             employee_number,
             -- 	(CASE WHEN LENGTH(employee_number)=9
             -- 		THEN CONCAT(LEFT(employee_number,3),'-',SUBSTRING(employee_number,4,2),'-',RIGHT(employee_number,4))
             -- 		ELSE employee_number END) AS employee_number,	
             last_name,
             first_name,
             deduction_code,
             SUM(deduction_amount) AS deduction_amount,
             deduction_description,
             vendor_number,
             vendor_name,
             vendor_number2,
             vendor_name2,
             case_identifier,
             order_identifier,
             identifier,
             sort1,
             sort2,
             sort3,
             sort4,
             @V_User_Name,
             eor_corp_name,
             @V_Param_String AS parameters
      FROM   #tworking
      WHERE  ((ISNULL(CONVERT(VARCHAR, @P_Radiobutton), '') = '')
               OR (ISNULL(CONVERT(VARCHAR, @P_Radiobutton), '') = 'All')
               OR (ISNULL(CONVERT(VARCHAR, @P_Radiobutton), '') = 'Deductions'
                   AND #tworking.record_type = 'DEDUCTION')
               OR (ISNULL(CONVERT(VARCHAR, @P_Radiobutton), '') = 'Garnishments'
                   AND #tworking.record_type = 'GARNISHMENT')
               OR (ISNULL(CONVERT(VARCHAR, @P_Radiobutton), '') = 'Trusts'
                   AND #tworking.record_type = 'TRUST'))
      GROUP  BY
        xsortby,
        bank_number,
        check_number,
        check_date,
        employee_number,
        last_name,
        first_name,
        deduction_code,
        deduction_description,
        vendor_number,
        vendor_name,
        vendor_number2,
        vendor_name2,
        case_identifier,
        order_identifier,
        identifier,
        sort1,
        sort2,
        sort3,
        sort4,
        -- @V_User_Name,
        eor_corp_name

      --,@V_Param_String
      SELECT xsortby,
             cbankno,
             cchkno,
             dcheck,
             cempno,
             clname,
             cfname,
             cdedcode,
             ndedamt,
             cdescript,
             vendor_number,
             vendor_name,
             vendor_number2,
             vendor_name2,
             case_identifier,
             order_identifier,
             identifier,
             sort1,
             sort2,
             sort3,
             sort4,
             user_name,
             eor_corp_name,
             parameters
      FROM   #tfinal
      ORDER  BY
        sort1,
        sort2,
        sort3,
        sort4

      IF OBJECT_ID('tempdb..#tWorking') IS NOT NULL
        DROP TABLE #tworking;

      IF OBJECT_ID('tempdb..#tPayment') IS NOT NULL
        DROP TABLE #tpayment;

      IF OBJECT_ID('tempdb..#tFinal') IS NOT NULL
        DROP TABLE #tfinal;

      IF OBJECT_ID('tempdb..#stt_deductions') IS NOT NULL
        DROP TABLE #stt_deductions;

      IF OBJECT_ID('tempdb..#stt_garnishments') IS NOT NULL
        DROP TABLE #stt_garnishments;

      IF OBJECT_ID('tempdb..#tmp_client_id') IS NOT NULL
        DROP TABLE #tmp_client_id;

      IF OBJECT_ID('tempdb..#tmp_project_Id') IS NOT NULL
        DROP TABLE #tmp_project_id;
  END

