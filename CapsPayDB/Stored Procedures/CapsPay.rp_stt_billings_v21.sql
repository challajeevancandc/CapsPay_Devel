SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON;
GO


CREATE PROCEDURE [CapsPay].[rp_stt_billings_v21] @P_eor                    VARCHAR(50),
                                           @P_invoice_group_from     VARCHAR(50),
                                           @P_invoice_group_to       VARCHAR(50),
                                           @P_invoice_from           VARCHAR(50),
                                           @P_invoice_to             VARCHAR(50),
                                           @P_invoice_number_from      VARCHAR(50),
                                           @P_invoice_number_to        VARCHAR(50),
                                           @P_batch_from             VARCHAR(50),
                                           @P_batch_to               VARCHAR(50),
                                           @P_office_from            VARCHAR(50),
                                           @P_office_to              VARCHAR(50),
                                           @P_process_center_name_from VARCHAR(50),
                                           @P_process_center_name_to   VARCHAR(50),
                                           @P_client_from            VARCHAR(50),
                                           @P_client_to              VARCHAR(50),
                                           @P_client_name_from         VARCHAR(50),
                                           @P_client_name_to           VARCHAR(50),
                                           @P_project_from           VARCHAR(50),
                                           @P_project_to             VARCHAR(50),
                                           @P_proj_name_from           VARCHAR(50),
                                           @P_proj_name_to             VARCHAR(50),
                                           @P_unionlocal_from        VARCHAR(50),
                                           @P_unionlocal_to          VARCHAR(50),
                                           @P_union_id_from            VARCHAR(50),
                                           @P_union_id_to              VARCHAR(50),
                                           @P_contract_from          VARCHAR(50),
                                           @P_contract_to            VARCHAR(50),
                                           @P_contract_name_from       VARCHAR(50),
                                           @P_contract_name_to         VARCHAR(50),
                                           @P_invoicedate_from         VARCHAR(50),
                                           @P_invoicedate_to           VARCHAR(50),
                                           @P_checkdate_from           VARCHAR(50),
                                           @P_checkdate_to             VARCHAR(50)
AS
  BEGIN
      SET Nocount ON;
      SET TRANSACTION Isolation Level READ Uncommitted;

	  -- EXEC [CapsPay].[rp_stt_billings_v21] NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL;

      IF OBJECT_ID('tempdb..#t_billings') IS NOT NULL
        DROP TABLE #t_billings

	  CREATE TABLE #t_billings
			(
			[Timecard_Header_Id] [bigint] NULL,
			[Timecard_Billing_Deduction_Id] [bigint] NULL,
			[Timecard_Billing_Fee_Id] [bigint] NULL,
			[Timecard_Billing_Fringe_Id] [bigint] NULL,
			[Timecard_Billing_Tax_Id] [bigint] NULL,
			[Timecard_Billing_Workers_Comp_Id] [bigint] NULL,
			[Amount] [decimal](18, 2) NULL,
			[Amount_Billed_On] [decimal](18, 2) NULL,
			[Calc_By] [varchar](5) NULL,
			[Client_Prod_Job_Num_Id] [int] SPARSE  NULL,
			[Country] [varchar](2) NULL,
			[Deduction_Type_Id] [int] SPARSE  NULL,
			[Description] [varchar](50) NULL,
			[Fee_Type_Id] [int] SPARSE  NULL,
			[Fr_Fringe_Line_Id] [int] NULL,
			[Is_Flat] [bit] NULL,
			[Line_Type] [varchar](1) NULL,
			[Schedule_Occupation_Id] [int] NULL,
			[State] [varchar](2) NULL,
			[Tax_Rate] [decimal](16, 6) NULL,
			[Tax_Type] [varchar](50) NULL,
			[Tax_Type_Id] [int] SPARSE  NULL,
			[Taxable_Amount] [decimal](18, 2) NULL,
			[Temp_Id] [bigint] NULL,
			[Tk_Work_State] [varchar](2) NULL,
			[Tk1_Val_Fringe] [varchar](20) NULL,
			[Tk1_Val] [varchar](20) SPARSE  NULL,
			[Tk2_Val] [varchar](15) SPARSE  NULL,
			[Tk3_Val] [varchar](15) SPARSE  NULL,
			[Tk4_Val] [varchar](15) SPARSE  NULL,
			[Tk5_Val] [varchar](15) SPARSE  NULL,
			[Tk6_Val] [varchar](15) SPARSE  NULL,
			[Tk7_Val] [varchar](15) SPARSE  NULL,
			[Tk8_Val] [varchar](15) SPARSE  NULL,
			[Tk9_Val] [varchar](15) SPARSE  NULL,
			[Tk10_Val] [varchar](15) SPARSE  NULL,
			[Wc_Code_Id] [int] NULL,
			[Wc_State_Id] [int] NULL,
			[Work_Date] [date] NULL,
			[Work_State] [varchar](2) NULL,
			 occ_code                    VARCHAR(20),
			   occ_description             VARCHAR(128),
			   idfee_type                  BIGINT,
			   fee_type                    VARCHAR(50),
			   fee_description             VARCHAR(40),
			   idoverhead_type             BIGINT,
			   idtax_type                  BIGINT,
			   tax_type_overhead_type      VARCHAR(10),
			   tax_type_mastertax_code     VARCHAR(30),
			   tax_type_description        VARCHAR(255),
			   tax_type_state              VARCHAR(2),
			  tax_type_is_employer        SMALLINT,
			  tax_type_is_fed             SMALLINT,
			   tax_type_is_state           SMALLINT,
			   tax_type_is_local           SMALLINT,
			   idwc_code                   BIGINT,
			   iddeduction_type            BIGINT,
			   deduction_type              VARCHAR(20),
			   deduction_type_description  VARCHAR(50),
			   fee_amount                  DECIMAL(18, 2),
			   tax_amount                  DECIMAL(18, 2),
			   wc_amount                   DECIMAL(18, 2),
			   deduction_amount            DECIMAL(18, 2),
			   er_fica                     DECIMAL(18, 2),
			   er_medicare                 DECIMAL(18, 2),
			   ee_fica                     DECIMAL(18, 2),
			   ee_medicare                 DECIMAL(18, 2),
			   er_futa                     DECIMAL(18, 2),
			   er_suta                     DECIMAL(18, 2),
			   ee_futa                     DECIMAL(18, 2),
			   ee_suta                     DECIMAL(18, 2),
			   idunionlocal                BIGINT,
			   union_id                    VARCHAR(20),
			   union_description           VARCHAR(255),
			   idcontract                  BIGINT,
			   contract_name               VARCHAR(128),
			   contract_description        VARCHAR(255),
			   contract_type               VARCHAR(20),
			   idproject_employee          BIGINT,
			   ideor_employee              BIGINT,
			   pay_card_is_corp            SMALLINT,
			   eor_employee_last_name      VARCHAR(45),
			   eor_employee_first_name     VARCHAR(45),
			   eor_employee_middle_initial VARCHAR(2),
			   eor_employee_ssn            VARCHAR(10),
			   eor_loan_out_corp_name      VARCHAR(45),
			   eor_loan_out_corp_fed_id    VARCHAR(11),
			   am_employee_num             VARCHAR(15),
			   ideor                       BIGINT,
			   eor_corp_code               VARCHAR(8),
			   eor_corp_name               VARCHAR(45),
			   idoffice                    BIGINT,
			   process_center_name         VARCHAR(45),
			   office_process_center_name  VARCHAR(45),
			   office_addr_line_1          VARCHAR(45),
			   office_addr_line_2          VARCHAR(45),
			   office_addr_city            VARCHAR(45),
			   office_addr_state           VARCHAR(15),
			   office_addr_zip             VARCHAR(10),
			   office_addr_country         VARCHAR(25),
			   office_phone                VARCHAR(20),
			   idclient                    BIGINT,
			   client_name                 VARCHAR(100),
			   idproject                   BIGINT,
			   proj_name                   VARCHAR(45),
			   job_number                  VARCHAR(20),
			   idclient_prod_job_num       BIGINT,
			   is_checks_printed           SMALLINT,
			   is_sent_to_accounting       SMALLINT
		);

		INSERT INTO #t_billings
		   ([Timecard_Billing_Tax_Id]
		   ,[Timecard_Header_Id]
           ,[Tax_Type_Id]
           ,[Schedule_Occupation_Id]
           ,[Work_Date]
           ,[Work_State]
           ,[Is_Flat]
           ,[Amount_Billed_On]
           ,[Taxable_Amount]
           ,[Tax_Rate]
           ,[Calc_By]
           ,[Amount]
           ,[Description]
           ,[Country]
           ,[State]
           ,[Client_Prod_Job_Num_Id]
           ,[Tk1_Val_Fringe]
           ,[Tk1_Val]
           ,[Tk2_Val]
           ,[Tk3_Val]
           ,[Tk4_Val]
           ,[Tk5_Val]
           ,[Tk6_Val]
           ,[Tk7_Val]
           ,[Tk8_Val]
           ,[Tk9_Val]
           ,[Tk10_Val]
           ,[Tk_Work_State]
           ,[Tax_Type],
			 occ_code                    ,
			   occ_description             ,
			   idfee_type                  ,
			   fee_type                    ,
			   fee_description             ,
			   idoverhead_type             ,
			   idtax_type                  ,
			   tax_type_overhead_type      ,
			   tax_type_mastertax_code     ,
			   tax_type_description        ,
			   tax_type_state              ,
			  tax_type_is_employer        ,
			  tax_type_is_fed             ,
			   tax_type_is_state           ,
			   tax_type_is_local           ,
			   idwc_code                   ,
			   iddeduction_type            ,
			   deduction_type              ,
			   deduction_type_description  ,
			   fee_amount                  ,
			   tax_amount                  ,
			   wc_amount                   ,
			   deduction_amount            ,
			   er_fica                     ,
			   er_medicare                 ,
			   ee_fica                     ,
			   ee_medicare                 ,
			   er_futa                     ,
			   er_suta                     ,
			   ee_futa                     ,
			   ee_suta                     ,
			   idunionlocal                ,
			   union_id                    ,
			   union_description           ,
			   idcontract                  ,
			   contract_name               ,
			   contract_description        ,
			   contract_type               ,
			   idproject_employee          ,
			   ideor_employee              ,
			   pay_card_is_corp            ,
			   eor_employee_last_name      ,
			   eor_employee_first_name     ,
			   eor_employee_middle_initial ,
			   eor_employee_ssn            ,
			   eor_loan_out_corp_name      ,
			   eor_loan_out_corp_fed_id    ,
			   am_employee_num             ,
			   ideor                       ,
			   eor_corp_code               ,
			   eor_corp_name               ,
			   idoffice                    ,
			   process_center_name         ,
			   office_process_center_name  ,
			   office_addr_line_1          ,
			   office_addr_line_2          ,
			   office_addr_city            ,
			   office_addr_state           ,
			   office_addr_zip             ,
			   office_addr_country         ,
			   office_phone                ,
			   idclient                    ,
			   client_name                 ,
			   idproject                   ,
			   proj_name                   ,
			   job_number                  ,
			   idclient_prod_job_num       ,
			   is_checks_printed           ,
			   is_sent_to_accounting       
		   )
		   -- 780 rows only
           SELECT 
		   btax.[Timecard_Billing_Tax_Id]
		   ,btax.[Timecard_Header_Id]
           ,btax.[Tax_Type_Id]
           ,btax.[Schedule_Occupation_Id]
           ,btax.[Work_Date]
           ,btax.[Work_State]
           ,btax.[Is_Flat]
           ,btax.[Amount_Billed_On]
           ,btax.[Taxable_Amount]
           ,btax.[Tax_Rate]
           ,btax.[Calc_By]
           ,btax.[Amount]
           ,btax.[Description]
           ,btax.[Country]
           ,btax.[State]
           ,btax.[Client_Prod_Job_Num_Id]
           ,btax.[Tk1_Val_Fringe]
           ,btax.[Tk1_Val]
           ,btax.[Tk2_Val]
           ,btax.[Tk3_Val]
           ,btax.[Tk4_Val]
           ,btax.[Tk5_Val]
           ,btax.[Tk6_Val]
           ,btax.[Tk7_Val]
           ,btax.[Tk8_Val]
           ,btax.[Tk9_Val]
           ,btax.[Tk10_Val]
           ,btax.[Tk_Work_State]
           ,btax.[Tax_Type],
			[Hg_Schedule_Occupation].occ_code                    ,
			   [Hg_Schedule_Occupation].description             ,
				null          ,
null                    ,
null             ,
			   null             ,
			   btax.tax_type_id as idtax_type                  ,
			   [Pr_Tax_Type].[Overhead_Type] as tax_type_overhead_type      ,
			   [Pr_Tax_Type].[Mastertax_Code] as tax_type_mastertax_code     ,
			   [Pr_Tax_Type].[Description] as tax_type_description        ,
			   [CapsPay].[Pr_Tax_Type].[State] as tax_type_state              ,
			  [Pr_Tax_Type].[Is_Employer] as tax_type_is_employer        ,
			  [Pr_Tax_Type].[Is_Fed] as tax_type_is_fed             ,
			   [Pr_Tax_Type].[Is_State] as tax_type_is_state           ,
			   [Pr_Tax_Type].[Is_Local] as tax_type_is_local           ,
null                   ,
null            ,
null              ,
null  ,
null                  ,
			   btax.Amount as amount                  ,
null                   ,
null            ,
				(CASE                   WHEN btax.tax_type_id IS NOT NULL                          AND Pr_tax_type.is_employer = 1                          AND Pr_tax_type.tax_type LIKE '%FICA%' THEN                       isnull(btax.amount, 0)                     ELSE                       0                   END) AS er_fica                     ,
			    (CASE                   WHEN btax.tax_type_id IS NOT NULL                         AND Pr_tax_type.is_employer = 1                          AND Pr_tax_type.tax_type LIKE '%MEDI%' THEN                       isnull(btax.amount, 0)                     ELSE                       0                   END) AS er_medicare                 ,
			    (CASE                     WHEN btax.tax_type_id IS NOT NULL                          AND isnull(Pr_tax_type.is_employer, 0) <> 1                          AND Pr_tax_type.tax_type LIKE '%FICA%' THEN                       isnull(btax.amount, 0)                     ELSE                       0                   END) AS ee_fica                     ,
                 (CASE                   WHEN btax.tax_type_id IS NOT NULL                         AND isnull(Pr_tax_type.is_employer, 0) <> 1                          AND Pr_tax_type.tax_type LIKE '%MEDI%' THEN                       isnull(btax.amount, 0)                     ELSE                       0                   END) AS er_medi,
                 (CASE                     WHEN btax.tax_type_id IS NOT NULL                          AND Pr_tax_type.is_employer = 1                          AND Pr_tax_type.tax_type LIKE '%FUTA%' THEN                       isnull(btax.amount, 0)                     ELSE                       0                   END) AS er_futa, 
                 (CASE                     WHEN btax.tax_type_id IS NOT NULL                          AND Pr_tax_type.is_employer = 1                          AND Pr_tax_type.tax_type LIKE '%SUTA%' THEN                       isnull(btax.amount, 0)                     ELSE                       0                   END) AS er_suta,
                 (CASE                    WHEN btax.tax_type_id IS NOT NULL                          AND isnull(Pr_tax_type.is_employer, 0) <> 1                          AND Pr_tax_type.tax_type LIKE '%FUTA%' THEN                       isnull(btax.amount, 0)                     ELSE                       0                   END) AS ee_futa,
                 (CASE                     WHEN btax.tax_type_id IS NOT NULL                          AND isnull(Pr_tax_type.is_employer, 0) <> 1                          AND Pr_tax_type.tax_type LIKE '%SUTA%' THEN                       isnull(btax.amount, 0)                     ELSE                       0                   END) AS ee_suta,
			   [Ax_Union_Local].[Union_Local_Id] AS idunionlocal                ,
			   [Ax_Union_Local].[Union_Id] AS union_id                    ,
			   [Ax_Union_Local].[Description] AS union_description           ,
			   [Hg_Contract].[Contract_Id] AS idcontract                  ,
			   [Hg_Contract].[Contract_Name] AS contract_name               ,
			   [Hg_Contract].[Description] AS contract_description        ,
			   [Hg_Contract_Type].[Contract_Type] AS contract_type               ,
			   [Em_Project_Employee].[Project_Employee_Id] AS idproject_employee          ,
			   [Eo_Eor_Employee].[Eor_Employee_Id] AS ideor_employee              ,
			   CASE ISNULL(Eo_eor_loan_out_corp.Eor_Loan_Out_Corp_Id, 0) WHEN 0 THEN 0 ELSE 1 END AS pay_card_is_corp            ,
			   [Eo_Eor_Employee_Master].[Last_Name] AS eor_employee_last_name      ,
			   [Eo_Eor_Employee_Master].[First_Name] ASeor_employee_first_name     ,
			   [Eo_Eor_Employee_Master].[Middle_Initial] ASeor_employee_middle_initial ,
			   [Eo_Eor_Employee_Master].[SSN] ASeor_employee_ssn            ,
			   [Eo_Eor_Loan_Out_Corp].[Corp_Name] AS eor_loan_out_corp_name      ,
			   [Eo_Eor_Loan_Out_Corp].[Fed_Id] AS eor_loan_out_corp_fed_id    ,
			   Em_employee.am_employee_num AS am_employee_num             ,
			   ig.eor_id as ideor                       ,
			   Aa_eor.corp_code AS  eor_corp_code               ,
			   Aa_eor.corp_name AS  eor_corp_name               ,
			   ig.office_id  as idoffice                    ,
                 Ax_office.process_center_name,
                 Ax_office.process_center_name AS office_process_center_name,
                 Ax_office.addr_line_1 AS office_addr_line_1,
                 Ax_office.addr_line_2 AS office_addr_line_2,
                 Ax_office.addr_city AS office_addr_city,
                 Ax_office.addr_state AS office_addr_state,
                 Ax_office.addr_zip AS office_addr_zip,
                 Ax_office.addr_country AS office_addr_country,
                 Ax_office.phone AS office_phone,
                 cl_client.client_id,
                 Cl_client.client_name,
                 ig.project_id,
                 Cl_project.proj_name,
                 Cl_project.job_number,
                 cpjn.Prod_Job_Num as client_prod_job_num,
                 ig.is_checks_printed,
                 ig.is_sent_to_accounting
      FROM 
	  [CapsPay].Pa_batch 
      INNER JOIN [CapsPay].Cl_project ON Pa_batch.project_id = Cl_project.project_id
	                               AND Pa_batch.Is_Deleted = 0
      INNER JOIN [CapsPay].Cl_client ON Cl_project.client_id = Cl_client.client_id
      INNER JOIN [CapsPay].Pr_invoice ON Pa_batch.invoice_id = Pr_invoice.invoice_id
                               AND Pr_invoice.Is_Deleted = 0
      INNER JOIN [CapsPay].Pr_invoice_group ig ON Pr_invoice.invoice_group_id = ig.invoice_group_id
                                     AND ig.Is_Deleted = 0
      INNER JOIN [CapsPay].Tc_timecard_header ON pa_batch.batch_id = Tc_timecard_header.batch_id
                                       AND Tc_timecard_header.Is_Deleted = 0
      INNER JOIN [CapsPay].Ps_pay_sheet ON Tc_timecard_header.pay_sheet_id = Ps_pay_sheet.pay_sheet_id
                                 AND Ps_pay_sheet.Is_Deleted = 0
      JOIN [CapsPay].Tc_timecard_billing_tax btax ON Tc_timecard_header.timecard_header_id = btax.timecard_header_id
                                        AND btax.Is_Deleted = 0
      INNER JOIN [CapsPay].Aa_eor ON ig.eor_id = Aa_eor.eor_id
                 JOIN [CapsPay].eo_eor_employee ON eo_eor_employee.eor_employee_id = tc_timecard_header.eor_employee_id
				 JOIN [CapsPay].eo_eor_employee_master ON eo_eor_employee.eor_employee_master_id = eo_eor_employee_master.eor_employee_master_id
                 LEFT JOIN [CapsPay].eo_eor_loan_out_corp ON eo_eor_loan_out_corp.eor_loan_out_corp_id = ps_pay_sheet.eor_loan_out_corp_id
  	  LEFT JOIN  [CapsPay].Hg_schedule_occupation ON Hg_schedule_occupation.schedule_occupation_id = btax.schedule_occupation_id
      LEFT JOIN  [CapsPay].Pr_tax_type ON Pr_tax_type.tax_type_id = btax.tax_type_id
      LEFT JOIN  [CapsPay].Hg_schedule ON Hg_schedule.schedule_id = Hg_schedule_occupation.schedule_id
      LEFT JOIN  [CapsPay].Hg_union_contract ON Hg_union_contract.union_contract_id = Hg_schedule.union_contract_id
      LEFT JOIN  [CapsPay].Ax_union_local ON Ax_union_local.union_local_id = Hg_union_contract.union_local_id
      LEFT JOIN  [CapsPay].Hg_contract ON Hg_contract.contract_id = Hg_union_contract.contract_id
	  LEFT JOIN  [CapsPay].Hg_contract_type ON Hg_contract.contract_type_id = Hg_contract_type.contract_type_id
      LEFT JOIN  [CapsPay].Em_project_employee ON Ps_pay_sheet.project_employee_id = Em_project_employee.project_employee_id
      LEFT JOIN  [CapsPay].Em_employee ON Em_employee.employee_id = Em_project_employee.employee_id
	  LEFT JOIN [CapsPay].Cl_Client_Prod_Job_Num cpjn on cpjn.Client_Prod_Job_Num_Id = btax.Client_Prod_Job_Num_Id
                 LEFT JOIN [CapsPay].aa_signatory ON aa_signatory.signatory_number = cl_project.signatory_number
                                           AND aa_signatory.eor_id = ig.eor_id
                                           AND aa_signatory.Is_Deleted = 0
      LEFT JOIN [CapsPay].ax_office ON ax_office.Office_Id = COALESCE(ig.Office_Id, pa_batch.Office_Id)
	  where ig.Invoice_group_id = 218252;


	  INSERT INTO #t_billings
	  ( [Timecard_Billing_Fee_Id]
           ,[Timecard_Header_Id]
           ,[Fee_Type_Id]
           ,[Wc_Code_Id]
           ,[Wc_State_Id]
           ,[Fr_Fringe_Line_Id]
           ,[Line_Type]
           ,[Schedule_Occupation_Id]
           ,[Work_Date]
           ,[Work_State]
           ,[Is_Flat]
           ,[Amount_Billed_On]
           ,[Taxable_Amount]
           ,[Tax_Rate]
           ,[Calc_By]
           ,[Amount]
           ,[Description]
           ,[Country]
           ,[State]
           ,[Client_Prod_Job_Num_Id]
           ,[Tk1_Val_Fringe]
           ,[Tk1_Val]
           ,[Tk2_Val]
           ,[Tk3_Val]
           ,[Tk4_Val]
           ,[Tk5_Val]
           ,[Tk6_Val]
           ,[Tk7_Val]
           ,[Tk8_Val]
           ,[Tk9_Val]
           ,[Tk10_Val]
           ,[Tk_Work_State]
		   )
		   -- 147 records
	  SELECT bfee.[Timecard_Billing_Fee_Id]
           ,bfee.[Timecard_Header_Id]
           ,bfee.[Fee_Type_Id]
           ,bfee.[Wc_Code_Id]
           ,bfee.[Wc_State_Id]
           ,bfee.[Fr_Fringe_Line_Id]
           ,bfee.[Line_Type]
           ,bfee.[Schedule_Occupation_Id]
           ,bfee.[Work_Date]
           ,bfee.[Work_State]
           ,bfee.[Is_Flat]
           ,bfee.[Amount_Billed_On]
           ,bfee.[Taxable_Amount]
           ,bfee.[Tax_Rate]
           ,bfee.[Calc_By]
           ,bfee.[Amount]
           ,bfee.[Description]
           ,bfee.[Country]
           ,bfee.[State]
           ,bfee.[Client_Prod_Job_Num_Id]
           ,bfee.[Tk1_Val_Fringe]
           ,bfee.[Tk1_Val]
           ,bfee.[Tk2_Val]
           ,bfee.[Tk3_Val]
           ,bfee.[Tk4_Val]
           ,bfee.[Tk5_Val]
           ,bfee.[Tk6_Val]
           ,bfee.[Tk7_Val]
           ,bfee.[Tk8_Val]
           ,bfee.[Tk9_Val]
           ,bfee.[Tk10_Val]
           ,bfee.[Tk_Work_State]
      FROM   
	  [CapsPay].Pa_batch 
      INNER JOIN [CapsPay].Cl_project ON Pa_batch.project_id = Cl_project.project_id
	                               AND Pa_batch.Is_Deleted = 0
      INNER JOIN [CapsPay].Cl_client ON Cl_project.client_id = Cl_client.client_id
      INNER JOIN [CapsPay].Pr_invoice ON Pa_batch.invoice_id = Pr_invoice.invoice_id
                               AND Pr_invoice.Is_Deleted = 0
      INNER JOIN [CapsPay].Pr_invoice_group ig ON Pr_invoice.invoice_group_id = ig.invoice_group_id
                                     AND ig.Is_Deleted = 0
      INNER JOIN [CapsPay].Tc_timecard_header ON pa_batch.batch_id = Tc_timecard_header.batch_id
                                       AND Tc_timecard_header.Is_Deleted = 0
      INNER JOIN [CapsPay].Ps_pay_sheet ON Tc_timecard_header.pay_sheet_id = Ps_pay_sheet.pay_sheet_id
                                 AND Ps_pay_sheet.Is_Deleted = 0
	  JOIN [CapsPay].Tc_timecard_billing_fee bfee ON Tc_timecard_header.timecard_header_id = bfee.timecard_header_id
                                        AND bfee.Is_Deleted = 0
      INNER JOIN [CapsPay].Aa_eor ON ig.eor_id = Aa_eor.eor_id
	  where ig.Invoice_group_id = 218252;


	  INSERT INTO #t_billings
	  (
			[Timecard_Billing_Workers_Comp_Id]
           ,[Timecard_Header_Id]
           ,[Wc_Code_Id]
           ,[Wc_State_Id]
           ,[Schedule_Occupation_Id]
           ,[Work_Date]
           ,[Work_State]
           ,[Is_Flat]
           ,[Amount_Billed_On]
           ,[Taxable_Amount]
           ,[Tax_Rate]
           ,[Calc_By]
           ,[Amount]
           ,[Description]
           ,[Country]
           ,[State]
           ,[Client_Prod_Job_Num_Id]
           ,[Tk1_Val_Fringe]
           ,[Tk1_Val]
           ,[Tk2_Val]
           ,[Tk3_Val]
           ,[Tk4_Val]
           ,[Tk5_Val]
           ,[Tk6_Val]
           ,[Tk7_Val]
           ,[Tk8_Val]
           ,[Tk9_Val]
           ,[Tk10_Val]
           ,[Tk_Work_State]
		)
		-- 235 records
	  SELECT 
			bwc.[Timecard_Billing_Workers_Comp_Id]
           ,bwc.[Timecard_Header_Id]
           ,bwc.[Wc_Code_Id]
           ,bwc.[Wc_State_Id]
           ,bwc.[Schedule_Occupation_Id]
           ,bwc.[Work_Date]
           ,bwc.[Work_State]
           ,bwc.[Is_Flat]
           ,bwc.[Amount_Billed_On]
           ,bwc.[Taxable_Amount]
           ,bwc.[Tax_Rate]
           ,bwc.[Calc_By]
           ,bwc.[Amount]
           ,bwc.[Description]
           ,bwc.[Country]
           ,bwc.[State]
           ,bwc.[Client_Prod_Job_Num_Id]
           ,bwc.[Tk1_Val_Fringe]
           ,bwc.[Tk1_Val]
           ,bwc.[Tk2_Val]
           ,bwc.[Tk3_Val]
           ,bwc.[Tk4_Val]
           ,bwc.[Tk5_Val]
           ,bwc.[Tk6_Val]
           ,bwc.[Tk7_Val]
           ,bwc.[Tk8_Val]
           ,bwc.[Tk9_Val]
           ,bwc.[Tk10_Val]
           ,bwc.[Tk_Work_State]
      FROM 
	  [CapsPay].Pa_batch 
      INNER JOIN [CapsPay].Cl_project ON Pa_batch.project_id = Cl_project.project_id
	                               AND Pa_batch.Is_Deleted = 0
      INNER JOIN [CapsPay].Cl_client ON Cl_project.client_id = Cl_client.client_id
      INNER JOIN [CapsPay].Pr_invoice ON Pa_batch.invoice_id = Pr_invoice.invoice_id
                               AND Pr_invoice.Is_Deleted = 0
      INNER JOIN [CapsPay].Pr_invoice_group ig ON Pr_invoice.invoice_group_id = ig.invoice_group_id
                                     AND ig.Is_Deleted = 0
      INNER JOIN [CapsPay].Tc_timecard_header ON pa_batch.batch_id = Tc_timecard_header.batch_id
                                       AND Tc_timecard_header.Is_Deleted = 0
      INNER JOIN [CapsPay].Ps_pay_sheet ON Tc_timecard_header.pay_sheet_id = Ps_pay_sheet.pay_sheet_id
                                 AND Ps_pay_sheet.Is_Deleted = 0
      JOIN [CapsPay].Tc_timecard_billing_workers_comp bwc ON Tc_timecard_header.timecard_header_id = bwc.timecard_header_id
                                        AND bwc.Is_Deleted = 0
      INNER JOIN [CapsPay].Aa_eor ON ig.eor_id = Aa_eor.eor_id
	  where ig.Invoice_group_id = 218252;

	  insert into #t_billings( [Timecard_Billing_Deduction_Id]
	       ,[Timecard_Header_Id]
           ,[Deduction_Type_Id]
           ,[Schedule_Occupation_Id]
           ,[Work_Date]
           ,[Work_State]
           ,[Is_Flat]
           ,[Amount_Billed_On]
           ,[Taxable_Amount]
           ,[Tax_Rate]
           ,[Calc_By]
           ,[Amount]
           ,[Description]
           ,[Country]
           ,[State]
           ,[Client_Prod_Job_Num_Id]
           ,[Tk1_Val_Fringe]
           ,[Tk1_Val]
           ,[Tk2_Val]
           ,[Tk3_Val]
           ,[Tk4_Val]
           ,[Tk5_Val]
           ,[Tk6_Val]
           ,[Tk7_Val]
           ,[Tk8_Val]
           ,[Tk9_Val]
           ,[Tk10_Val]
           ,[Tk_Work_State]
)
	  SELECT btcd.[Timecard_Billing_Deduction_Id]
	       ,btcd.[Timecard_Header_Id]
           ,btcd.[Deduction_Type_Id]
           ,btcd.[Schedule_Occupation_Id]
           ,btcd.[Work_Date]
           ,btcd.[Work_State]
           ,btcd.[Is_Flat]
           ,btcd.[Amount_Billed_On]
           ,btcd.[Taxable_Amount]
           ,btcd.[Tax_Rate]
           ,btcd.[Calc_By]
           ,btcd.[Amount]
           ,btcd.[Description]
           ,btcd.[Country]
           ,btcd.[State]
           ,btcd.[Client_Prod_Job_Num_Id]
           ,btcd.[Tk1_Val_Fringe]
           ,btcd.[Tk1_Val]
           ,btcd.[Tk2_Val]
           ,btcd.[Tk3_Val]
           ,btcd.[Tk4_Val]
           ,btcd.[Tk5_Val]
           ,btcd.[Tk6_Val]
           ,btcd.[Tk7_Val]
           ,btcd.[Tk8_Val]
           ,btcd.[Tk9_Val]
           ,btcd.[Tk10_Val]
           ,btcd.[Tk_Work_State]
      FROM
	  [CapsPay].Pa_batch 
      INNER JOIN [CapsPay].Cl_project ON Pa_batch.project_id = Cl_project.project_id
	                               AND Pa_batch.Is_Deleted = 0
      INNER JOIN [CapsPay].Cl_client ON Cl_project.client_id = Cl_client.client_id
      INNER JOIN [CapsPay].Pr_invoice ON Pa_batch.invoice_id = Pr_invoice.invoice_id
                               AND Pr_invoice.Is_Deleted = 0
      INNER JOIN [CapsPay].Pr_invoice_group ig ON Pr_invoice.invoice_group_id = ig.invoice_group_id
                                     AND ig.Is_Deleted = 0
      INNER JOIN [CapsPay].Tc_timecard_header ON pa_batch.batch_id = Tc_timecard_header.batch_id
                                       AND Tc_timecard_header.Is_Deleted = 0
      INNER JOIN [CapsPay].Ps_pay_sheet ON Tc_timecard_header.pay_sheet_id = Ps_pay_sheet.pay_sheet_id
                                 AND Ps_pay_sheet.Is_Deleted = 0
      JOIN [CapsPay].Tc_timecard_billing_deduction btcd ON Tc_timecard_header.timecard_header_id = btcd.timecard_header_id
                                        AND btcd.Is_Deleted = 0
      INNER JOIN [CapsPay].Aa_eor ON ig.eor_id = Aa_eor.eor_id
	  where ig.Invoice_group_id = 218252;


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



	SELECT * FROM #t_billings;

/*





--	  where pr_invoice_group.invoice_group_id = 218252;
      WHERE      (Aa_eor.eor_id = @P_eor)
                 AND (@P_invoice_group_from IS NULL
                       OR (Pr_invoice_group.invoice_group_id >= @P_invoice_group_from
                           AND Pr_invoice_group.invoice_group_id <= @P_invoice_group_to))
                 AND (@P_invoice_from IS NULL
                       OR (Pr_invoice.invoice_id >= @P_invoice_from
                           AND Pr_invoice.invoice_id <= @P_invoice_to))
                 AND (@P_invoice_number_from IS NULL
                       OR (Pr_invoice.invoice_num >= @P_invoice_number_from
                           AND Pr_invoice.invoice_num <= @P_invoice_number_to))
                 AND (@P_batch_from IS NULL
                       OR (Pa_batch.batch_id >= @P_batch_from
                           AND Pa_batch.batch_id <= @P_batch_to))
                 AND (@P_client_name_from IS NULL
                       OR (Cl_client.am_customer_num >= @P_client_name_from
                           AND Cl_client.am_customer_num <= @P_client_name_to))
                 AND (@P_proj_name_from IS NULL
                       OR (Cl_project.proj_name >= @P_proj_name_from
                           AND Cl_project.proj_name <= @P_proj_name_to))
                 AND (@P_invoicedate_from IS NULL
                       OR (Pr_invoice_group.pay_date >= @P_invoicedate_from
                           AND Pr_invoice_group.pay_date <= @P_invoicedate_to))
                 AND (@P_office_from IS NULL
                       OR (Pr_invoice_group.office_id >= @P_office_from
                           AND Pr_invoice_group.office_id <= @P_office_to))
                 AND (@P_process_center_name_from IS NULL
                       OR (Ax_office.process_center_name >= @P_process_center_name_from
                           AND Ax_office.process_center_name <= @P_process_center_name_to))
                 AND (@P_client_from IS NULL
                       OR (Pr_invoice_group.client_id >= @P_client_from
                           AND Pr_invoice_group.client_id <= @P_client_to))
                 AND (@P_project_from IS NULL
                       OR (Pr_invoice_group.project_id >= @P_project_from
                           AND Pr_invoice_group.project_id <= @P_project_to))
                 AND (@P_unionlocal_from IS NULL
                       OR (Ax_union_local.union_local_id >= @P_unionlocal_from
                           AND Ax_union_local.union_local_id <= @P_unionlocal_to))
                 AND (@P_union_id_from IS NULL
                       OR (Ax_union_local.union_id >= @P_union_id_from
                           AND Ax_union_local.union_id <= @P_union_id_to))
                 AND (@P_contract_from IS NULL
                       OR (Hg_contract.contract_id >= @P_contract_from
                           AND Hg_contract.contract_id <= @P_contract_to))
                 AND (@P_contract_name_from IS NULL
                       OR (Hg_contract.contract_name >= @P_contract_name_from
                           AND Hg_contract.contract_name <= @P_contract_name_to))
                 AND (@P_checkdate_from IS NULL
                       OR (Ps_pay_sheet.pay_date >= @P_checkdate_from
                           AND Ps_pay_sheet.pay_date <= @P_checkdate_to))
                 AND (Pr_invoice_group.is_sent_to_accounting = 1
                       OR ((@P_invoice_group_from IS NOT NULL
                            AND @P_invoice_group_from = @P_invoice_group_to)
                            OR (@P_invoice_number_from IS NOT NULL
                                AND @P_invoice_number_from = @P_invoice_number_to)
                            OR (@P_batch_from IS NOT NULL
                                AND @P_batch_from = @P_batch_to)))

*/











END






GO


