ALTER TABLE CapsPay.Eo_Eor_Employee ADD Source Varchar(10)
GO
Alter TABLE CapsPay.Pa_Batch ADD Source Varchar(10)
GO

UPDATE CapsPay.Pr_Tax_States
SET State_Name = REPLACE(State_Name,' ','')
GO

CREATE TABLE [CapsPay].[Rp_Submit_Report_Audit](
	[Report_Audit_Id] [INT] IDENTITY(7731459,1) PRIMARY KEY,
	[File_Name] [VARCHAR](128) NULL,
	[File_Ext] [VARCHAR](8) NULL,
	[Report_Id] [INT] NULL,
	[Report_Name_Id] [VARCHAR](100) NULL,
	[Security_User_Id] [INT] NULL,
	[Eor_Id] [TINYINT] NULL,
	[Invoice_Group_Id] [BIGINT] NULL,
	[Report_Params] [VARCHAR](4000) NULL,
	[Created_On] [DATETIME] NULL,
	[Report_Complete_Datetime] [DATETIME] NULL,
	[Build_Elap_Time] [TIME](7) NULL,
	[Report_Submit_Type] [VARCHAR](45) NULL,
	[Is_Crystal] [BIT] NULL,
	[Is_Pdf_Only] [BIT] NULL,
	[Is_User_Viewable] [BIT] NULL,
	[Viewed_Datetime] [DATETIME] NULL,
	[Viewer_Id] [INT] NULL,
	[Viewed_Count] [SMALLINT] NULL,
	[Remove_Datetime] [DATETIME] NULL,
	[Report_Group_Id] [SMALLINT] NULL,
	[Project_Id] [INT] NULL,
	[Batch_Id] [BIGINT] NULL,
	[Is_Error] [BIT] NULL
) ON [PRIMARY]
GO

UPDATE CapsPay.Cl_Client
SET Start_Of_Producers_Week=NULL
WHERE YEAR(Start_Of_Producers_Week)<1970
GO

UPDATE CapsPay.Hg_Ot_Rule_Detail
SET Is_Travel_In_Min_Call = COALESCE(Is_Travel_In_Min_Call, 0), Is_Apply_Ot_Ceiling = COALESCE(Is_Apply_Ot_Ceiling, 0),
Is_Travel_Outside_Mc_Counts_To_Gold = COALESCE(Is_Travel_Outside_Mc_Counts_To_Gold, 0)
GO

UPDATE CapsPay.Eo_Eor_Employee_W4_Fed
SET Sui_State=NULL
WHERE (Sui_State='' OR Sui_State=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_W4_Fed
SET Filing_Status=NULL
WHERE (Filing_Status='' OR Filing_Status=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Master
SET Ethnicity=NULL
WHERE (Ethnicity='' OR Ethnicity=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Address
SET State=NULL
WHERE (State='' OR State=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Address
SET Country=NULL
WHERE (Country='' OR Country=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Master
SET Citizen_Status=NULL
WHERE (Citizen_Status='' OR Citizen_Status=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee
SET Status=NULL
WHERE (Status='' OR Status=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Document=NULL
WHERE (A_Document='' OR A_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Document=NULL
WHERE (B_Document='' OR B_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Document=NULL
WHERE (C_Document='' OR C_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_W4_State
SET State=NULL
WHERE (State='' OR State=' ')
GO

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Phone1 = NULL
WHERE (Phone1='' OR Phone1=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Master
SET Phone2 = NULL
WHERE (Phone2='' OR Phone2=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Master
SET Email = NULL
WHERE (Email='' OR Email=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Master
SET Home_Venue = NULL
WHERE (Home_Venue='' OR Home_Venue=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Master
SET Home_Division = NULL
WHERE (Home_Division='' OR Home_Division=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Master
SET Home_Department = NULL
WHERE (Home_Department='' OR Home_Department=' ')
GO

UPDATE CapsPay.Eo_Eor_Employee_Master
SET Middle_Initial = NULL
WHERE (Middle_Initial='' OR Middle_Initial=' ')
GO

UPDATE CapsPay.Eo_Eor_Employee
SET Warning_Message = NULL
WHERE (Warning_Message='' OR Warning_Message=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee
SET Check_Memo = NULL
WHERE (Check_Memo='' OR Check_Memo=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Address
SET Addr_Line_1 = NULL
WHERE (Addr_Line_1='' OR Addr_Line_1=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_Address
SET Addr_Line_2 = NULL
WHERE (Addr_Line_2='' OR Addr_Line_2=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Document = NULL
WHERE (A_Document='' OR A_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Document = NULL
WHERE (B_Document='' OR B_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Document = NULL
WHERE (C_Document='' OR C_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Issuing_Authority = NULL
WHERE (A_Issuing_Authority='' OR A_Issuing_Authority=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Issuing_Authority = NULL
WHERE (B_Issuing_Authority='' OR B_Issuing_Authority=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Issuing_Authority = NULL
WHERE (C_Issuing_Authority='' OR C_Issuing_Authority=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Document_Num = NULL
WHERE (A_Document_Num='' OR A_Document_Num=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Document_Num = NULL
WHERE (B_Document_Num='' OR B_Document_Num=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Document_Num = NULL
WHERE (C_Document_Num='' OR C_Document_Num=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Document = NULL
WHERE (A_Document='' OR A_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Document = NULL
WHERE (B_Document='' OR B_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Document = NULL
WHERE (C_Document='' OR C_Document=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET A_Issuing_Authority = NULL
WHERE (A_Issuing_Authority='' OR A_Issuing_Authority=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET B_Issuing_Authority = NULL
WHERE (B_Issuing_Authority='' OR B_Issuing_Authority=' ')
GO
UPDATE CapsPay.Eo_Eor_Employee_I9
SET C_Issuing_Authority = NULL
WHERE (C_Issuing_Authority='' OR C_Issuing_Authority=' ')
GO
DROP TABLE CapsPay.Tc_Timecard_Billing_Fringe
GO

--UPDATE CapsPay.rp_report_param SET Is_Deleted=0 WHERE Report_Id =994 AND Param_Id=52
--GO
--UPDATE CapsPay.rp_report_param SET Is_Deleted=0 WHERE Report_Id =997 AND Param_Id=16
--GO

UPDATE CapsPay.Rp_Param Set Filter= 'aa_bank.Bank_Id' Where Filter='aa_bank.bank_no'
UPDATE CapsPay.Rp_Param Set Filter= 'aa_employee_type.employee_type_id' Where Filter='aa_employee_type.employee_type'
UPDATE CapsPay.Rp_Param Set Filter= 'aa_eor.Eor_Id' Where Filter='aa_eor.corp_name'
UPDATE CapsPay.Rp_Param Set Filter= 'ax_office.office_id' Where Filter='ax_office.Process_Center_Name'
UPDATE CapsPay.Rp_Param Set Filter= 'ax_product_line.Product_Line_Id' Where Filter='ax_product_line.product_line'
UPDATE CapsPay.Rp_Param Set Filter= 'ax_sales_person.Sales_Person_Id' Where Filter='ax_salesperson.salesperson_code'
UPDATE CapsPay.Rp_Param Set Filter= 'ax_union_local.union_local_id' Where Filter='ax_union_local.union_id'
UPDATE CapsPay.Rp_Param Set Filter= 'ax_work_comp_def.Ax_Work_Comp_Def_Id' Where Filter='ax_work_comp_def.work_comp_type'
UPDATE CapsPay.Rp_Param Set Filter= 'cf_fee_type.Fee_Type_Id' Where Filter='cf_fee_type.fee_type'
UPDATE CapsPay.Rp_Param Set Filter= 'cf_wc_code.Wc_Code_Id' Where Filter='cf_wc_code.wc_code'
UPDATE CapsPay.Rp_Param Set Filter= 'cf_wc_group.Wc_Code_Id' Where Filter='cf_wc_group.wc_code'
UPDATE CapsPay.Rp_Param Set Filter= 'cl_client.client_id' Where Filter='cl_client.am_customer_num'
UPDATE CapsPay.Rp_Param Set Filter= 'cl_client.client_id' Where Filter='cl_client.Client_Name'
--UPDATE CapsPay.Rp_Param Set Filter= 'cl_client_prod_job_num.Client_Prod_Job_Num_Id' Where Filter='cl_client_prod_job_num.prod_job_num'

UPDATE CapsPay.Rp_Param Set Filter= 'eo_eor_employee_master.Eor_Employee_Master_Id' Where Filter='eo_eor_employee.employee_number'

UPDATE CapsPay.Rp_Param Set Filter= 'eo_eor_employee_master.Eor_Employee_Master_Id' Where Filter='eo_eor_employee.SSN'
UPDATE CapsPay.Rp_Param Set Filter= 'hg_contract.Contract_Id' Where Filter='hg_contract.contract_name'

UPDATE CapsPay.Rp_Param Set Filter= 'pa_batch.batch_id' Where Filter='pa_batch.idBatch'
UPDATE CapsPay.Rp_Param Set Filter= 'pr_deduction_type.Deduction_Type_Id' Where Filter='pr_deduction_type.Deduction_type'
UPDATE CapsPay.Rp_Param Set Filter= 'pr_invoice.invoice_id' Where Filter='pr_invoice.invoice_num'
UPDATE CapsPay.Rp_Param Set Filter= 'pr_invoice_group.Invoice_group_id' Where Filter='pr_invoice_group.idInvoice_group'
UPDATE CapsPay.Rp_Param Set Filter= 'pr_pay_type.pay_type_id' Where Filter='pr_pay_type.pay_type'
UPDATE CapsPay.Rp_Param Set Filter= 'pr_tax_type.Tax_Type_Id' Where Filter='pr_tax_type.description'

UPDATE CapsPay.Rp_Param Set Filter= 'pr_vendor.Pr_Vendor_Id' Where Filter='pr_vendor.am_vendor_no'
UPDATE CapsPay.Rp_Param Set Filter= 'ps_deduction.Deduction_type_id' Where Filter='ps_deduction.idDeduction_type'
UPDATE CapsPay.Rp_Param Set Filter= 'ps_payment.check_number' Where Filter='ps_payment.check_number'
UPDATE CapsPay.Rp_Param Set Filter= 'su_location.Location_Id' Where Filter='su_location.loc_state'
UPDATE CapsPay.Rp_Param Set Filter= 'vw_project.idproject' Where Filter='vw_project.Proj_Name'


UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'client_id' Where Source_Report_Value='am_customer_num'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Pr_Vendor_Id' Where Source_Report_Value='am_vendor_no'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Bank_Id' Where Source_Report_Value='bank_no'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'check_number' Where Source_Report_Value='check_number'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'client_id' Where Source_Report_Value='Client_Name'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'contract_id' Where Source_Report_Value='contract_name'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Eor_Id' Where Source_Report_Value='corp_name'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Deduction_type_id' Where Source_Report_Value='Deduction_type'

UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Eor_Employee_Master_Id' Where Source_Report_Value='employee_number'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'employee_type_id' Where Source_Report_Value='employee_type'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'fee_type_id' Where Source_Report_Value='fee_type'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Deduction_type_id' Where Source_Report_Value='idDeduction_type'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'eor_id' Where Source_Report_Value='ideor'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Invoice_group_id' Where Source_Report_Value='idInvoice_group'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Invoice_id' Where Source_Report_Value='invoice_num'


UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Location_Id' Where Source_Report_Value='loc_state'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'pay_type_id' Where Source_Report_Value='pay_type'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'office_id' Where Source_Report_Value='Process_Center_Name'
--UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Client_Prod_Job_Num_Id' Where Source_Report_Value='prod_job_num'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'product_line_id' Where Source_Report_Value='product_line'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'project_id' Where Source_Report_Value='Proj_Name'

UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Sales_Person_Id' Where Source_Report_Value='salesperson_code'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Eor_Employee_Master_Id' Where Source_Report_Value='SSN'

UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'union_local_id' Where Source_Report_Value='union_id'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Wc_Code_Id' Where Source_Report_Value='wc_code'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'wc_group_id' Where Source_Report_Value='wc_group'
UPDATE CapsPay.Rp_Param Set Source_Report_Value= 'Ax_Work_Comp_Def_Id' Where Source_Report_Value='work_comp_type'


--VI Interface Tables
CREATE TABLE [CapsPay].[Vi_Interface_Batch]
(
[Interface_Batch_Id] [bigint] NOT NULL IDENTITY(11512, 1) PRIMARY KEY,
[File_Name] [Varchar] (255)  NOT NULL,
[Description] [varchar] (255)  NOT NULL,
[Batch_Id] [bigint] NULL,
[Client_Id] [INT] NOT NULL,
[Project_Id] [INT] NOT NULL,
[Status] [varchar] (14)  NULL,
[Msg] [varchar] (255)  NULL,
[Is_Deleted] [smallint] NOT NULL CONSTRAINT [DF__vi_interf__Delet__78DED853] DEFAULT ((0)),
[Update_Count] [int] NOT NULL CONSTRAINT [DF__vi_interf__updat__79D2FC8C] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT DF_Vi_Interface_Batch_Created_On DEFAULT (GETDATE()),
[Updated_On] [datetime] NULL CONSTRAINT DF_Vi_Interface_Batch_Updated_On DEFAULT (GETDATE()),
[Updated_By] [INT] NOT NULL
) ON [PRIMARY]
GO





CREATE TABLE [CapsPay].[Vi_Interface_Timecard]
([Interface_Timecard_Id] [bigint] IDENTITY(710214, 1) PRIMARY KEY,
[Interface_Batch_Id] [bigint] NOT NULL,
[Work_Address_1] [varchar] (40)  NULL,
[Work_City] [varchar] (30)  NULL,
[Work_State] [varchar] (2)  NOT NULL,
[Work_Zip] [varchar] (10)  NULL,
[Work_Country] [varchar] (3)  NULL,
[Work_Start_Date] [date] NULL,
[Work_End_Date] [date] NULL,
[Week_Start_Date] [date] NULL,
[Ssn] [varchar] (11)  NOT NULL,
[Work_Department] [varchar] (10)  NOT NULL,
[Work_Division] [varchar] (10)  NOT NULL,
[Project_Gl] [varchar] (12)  NOT NULL,
[Job_Gl] [varchar] (12)  NOT NULL,
[Client_Prod_Job_Num] [bigint] NULL,
[Union_Code] [varchar] (10)  NOT NULL,
[Earnings_Code] [varchar] (40)  NOT NULL,
[Performance_Type] [varchar] (20)  NOT NULL,
[Contract_Name] [varchar] (128)  NOT NULL,
[Contract_Id] [int] NOT NULL,
[Worker_Comp_Type] [varchar] (10)  NOT NULL,
[Paid_Rate] [decimal] (20, 6) NOT NULL CONSTRAINT [DF__vi_interf__paid___0BF1ACC7] DEFAULT ((0.0000)),
[Scale_Rate] [decimal] (20, 6) NOT NULL CONSTRAINT [DF__vi_interf__scale__0CE5D100] DEFAULT ((0.0000)),
[Cost_Code] [varchar] (20)  NOT NULL,
[Pay_Period] [varchar] (2)  NOT NULL,
[Work_Units] [decimal] (9, 2) NOT NULL,
[Time_In] [decimal] (9, 2) NULL,
[Meal1_Out] [decimal] (9, 2) NULL,
[Meal1_In] [decimal] (9, 2) NULL,
[Meal2_Out] [decimal] (9, 2) NULL,
[Meal2_In] [decimal] (9, 2) NULL,
[Time_Out] [decimal] (9, 2) NULL,
[Num_100_Hrs] [decimal] (9, 2) NULL,
[Num_150_Hrs] [decimal] (9, 2) NULL,
[Num_200_Hrs] [decimal] (9, 2) NULL,
[Num_Oth_Hrs] [decimal] (9, 2) NULL,
[Oth_Multiplier] [decimal] (5, 2) NULL,
[Per_Diem_Amount] [decimal] (20, 2) NULL,
[Misc_Amount] [decimal] (20, 2) NULL,
[Status] [varchar] (14) ,
[Msg] [varchar] (255) ,
[Is_Deleted] BIT NOT NULL CONSTRAINT [DF__vi_interf__Delet__0DD9F539] DEFAULT ((0)),
[Update_Count] [int] NOT NULL CONSTRAINT DF_Vi_Interface_Timecard_Update_Count DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT DF_Vi_Interface_Timecard_Created_On DEFAULT (GETDATE()),
[Updated_On] [datetime] NULL CONSTRAINT DF_Vi_Interface_Timecard_Updated_On DEFAULT (GETDATE()),
[Updated_By] INT NOT NULL,
[Is_Deduction] BIT NULL CONSTRAINT DF_Vi_Interface_Timecard_Is_Deduction DEFAULT ((0)),
[Timecard_Header_Id] [bigint] NULL 
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Vi_Interface_Timecard] WITH NOCHECK ADD CONSTRAINT [Fk_Vi_Interface_Timecard_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES CapsPay.Vi_Interface_Batch ([Interface_Batch_Id])
GO


CREATE TABLE [CapsPay].[Vi_Interface_Employee]
(
[Interface_Employee_Id] [INT] IDENTITY(188933, 1) PRIMARY KEY,
[Interface_Batch_Id] [bigint] NOT NULL,
[Ssn] [varchar] (11)  NOT NULL,
[First_Name] [varchar] (20)  NOT NULL,
[Last_Name] [varchar] (20)  NOT NULL,
[Middle_Initial] [varchar] (2)  NOT NULL,
[Employee_Type] [varchar] (2)  NOT NULL,
[Fed_Id] [varchar] (11)  NULL,
[Corp_Name] [varchar] (11)  NULL,
[Birth_Date] [date] NOT NULL,
[Addr_Line_1] [varchar] (50)  NOT NULL,
[Addr_Line_2] [varchar] (50)  NOT NULL,
[City] [varchar] (30)  NOT NULL,
[State] [varchar] (2)  NOT NULL,
[Zip] [varchar] (10)  NOT NULL,
[Phone] [varchar] (20)  NOT NULL,
[Gender] [varchar] (1)  NOT NULL,
[Ethnicity] [varchar] (1)  NOT NULL,
[EEO1_Class] [varchar] (3)  NOT NULL,
[Hire_Date] [date] NOT NULL,
[Rehire_Date] [date] NULL,
[Service_Date] [date] NULL,
[Term_Date] [date] NULL,
[Union_Id] [varchar] (10)  NOT NULL,
[Tax_State] [varchar] (2)  NOT NULL,
[Eligible_For_Rehire] [varchar] (1)  NULL,
[Marital_Status] [varchar] (2)  NOT NULL,
[Num_Allowances] [smallint] NOT NULL,
[Employee_Id] [INT] NULL,
[Project_Employee_Id] [INT] NULL,
[Eor_Employee_Id] [INT] NULL,
[Eor_Loan_Out_Corp_Id] [INT] NULL,
[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF_Vi_Interface_Employee_Deleted] DEFAULT ((0)),
[Status] [varchar] (14)  NULL,
[Msg] [varchar] (255)  NULL,
[Misc_1_Info] [varchar] (40)  NULL,
[Misc_2_Info] [varchar] (40)  NULL,
[Misc_3_Info] [varchar] (40)  NULL,
[Misc_4_Info] [varchar] (40)  NULL,
[Department] [varchar] (40)  NULL,
[Team_Area] [varchar] (40)  NULL,
[Wt_Gl_Pr_Code] [varchar] (40)  NULL,
[Pay_Rate] [decimal] (20, 6) NULL,
[Performance_Type] [varchar] (20)  NULL,
[Pay_Frequency] [varchar] (2)  NULL,
[Email] [varchar] (60)  NULL,
[Citizen_Status] [varchar] (2)  NULL,
[Update_Count] [int] NOT NULL CONSTRAINT [DF_Vi_Interface_Employee_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL CONSTRAINT DF_Vi_Interface_Employee_Created_On DEFAULT (GETDATE()),
[Updated_On] [datetime] NULL CONSTRAINT DF_Vi_Interface_Employee_Updated_On DEFAULT (GETDATE()),
[Updated_By] [INT] NOT NULL,
) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Vi_Interface_Employee] WITH NOCHECK ADD CONSTRAINT [Fk_Vi_Interface_Employee_Vi_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])
GO


CREATE TABLE [CapsPay].[Vi_Interface_Audit]
(
[Interface_Audit_Id] [bigint] PRIMARY KEY,
[Interface_Batch_Id] [bigint] NOT NULL,
[Status] [varchar] (10)  NOT NULL,
[Msg] [varchar] (255)  NULL,
[Created_On] [datetime] NULL CONSTRAINT DF_Vi_Interface_Audit_Created_On DEFAULT (GETDATE())
) ON [PRIMARY]
GO


ALTER TABLE [CapsPay].[Vi_Interface_Audit] WITH NOCHECK ADD CONSTRAINT [Fk_Interface_Audit_Interface_Batch] FOREIGN KEY ([Interface_Batch_Id]) REFERENCES CapsPay.vi_Interface_Batch ([Interface_Batch_Id])
GO

CREATE TYPE CapsPay.utp_tbl_id AS TABLE(Id BIGINT NULL)

CREATE TYPE [CapsPay].[Utp_Tbl_Gross_Lines] AS TABLE(
	[Client_Id] [INT] NULL,
	[Am_Customer_Num] [VARCHAR](15) NULL,
	[Project_Id] [INT] NULL,
	[Project_Name] [VARCHAR](45) NULL,
	[Invoice_Group_Id] [BIGINT] NULL,
	[Invoiced_Date] [DATE] NULL,
	[SSN] [VARCHAR](11) NULL,
	[Invoice_Id] [INT] NULL,
	[Invoice_Number] [BIGINT] NULL,
	[Batch_Id] [BIGINT] NULL,
	[Timecard_Header_Id] [BIGINT] NULL,
	[Timecard_Day_Id] [BIGINT] NULL,
	[Timecard_Gross_Id] [BIGINT] NULL,
	[Timecard_Expense_Id] [BIGINT] NULL,
	[Timecard_Other_Pay_Id] [BIGINT] NULL,
	[Project_Employee_Id] [INT] NULL,
	[Eor_Employee_Id] [INT] NULL,
	[Contract_Id] [INT] NULL,
	[Union_Local_Id] [INT] NULL,
	[Union_Id] [VARCHAR](20) NULL,
	[Hire_Location_Id] [SMALLINT] NULL,
	[Voucher_Number] [VARCHAR](15) NULL,
	[Location_Id] [SMALLINT] NULL,
	[Project_Location_Id] [INT] NULL,
	[Client_Prod_Job_Num_Id] [INT] NULL,
	[Occupation_Id] [INT] NULL,
	[Schedule_Occupation_Id] [INT] NULL,
	[Occ_Code] [VARCHAR](20) NULL,
	[Occ_Desc] [VARCHAR](255) NULL,
	[Pay_Rate] [DECIMAL](16, 6) NULL,
	[Hourly_Pay_Rate] [DECIMAL](16, 6) NULL,
	[Hourly_Ot_Rate] [DECIMAL](16, 6) NULL,
	[Work_Start_Date] [DATE] NULL,
	[Work_End_Date] [DATE] NULL,
	[Rate_Units] [VARCHAR](3) NULL,
	[Work_State] [VARCHAR](20) NULL,
	[Tk1_Val] [VARCHAR](20) NULL,
	[Tk2_Val] [VARCHAR](20) NULL,
	[Tk3_Val] [VARCHAR](20) NULL,
	[Tk4_Val] [VARCHAR](20) NULL,
	[Tk5_Val] [VARCHAR](20) NULL,
	[Tk6_Val] [VARCHAR](20) NULL,
	[Tk7_Val] [VARCHAR](20) NULL,
	[Tk8_Val] [VARCHAR](20) NULL,
	[Tk9_Val] [VARCHAR](20) NULL,
	[Tk10_Val] [VARCHAR](20) NULL,
	[Pay_Type_Code] [VARCHAR](50) NULL,
	[Pay_Type] [VARCHAR](20) NULL,
	[Calc_Rate] [DECIMAL](16, 6) NULL,
	[Multiplier] [INT] NULL,
	[Pay_Units] [DECIMAL](9, 2) NULL,
	[Pay_Amount] [DECIMAL](20, 6) NULL,
	[Actual_Work_Hours] [DECIMAL](9, 2) NULL,
	[Pension_Hours] [DECIMAL](9, 2) NULL,
	[Hourly_Scale_Rate] [DECIMAL](20, 6) NULL,
	[Benefit_Hourly_Scale_Rate] [DECIMAL](20, 6) NULL,
	[Sort_Order] [INT] NULL,
	[Pay_Type_Id] [INT] NULL,
	[Is_Multiple] [BIT] NULL,
	[Is_Usage] [BIT] NULL,
	[Is_Other_Pay] [BIT] NULL,
	[Scale] [DECIMAL](16, 4) NULL,
	[Is_Vacation] [BIT] NULL,
	[Is_Holiday] [BIT] NULL,
	[Is_Misc] [BIT] NULL,
	[Is_Expense] [BIT] NULL,
	[Is_Taxable] [BIT] NULL,
	[Is_Compable] [BIT] NULL,
	[Is_Fringeable] [BIT] NULL,
	[Is_Commissionable] [BIT] NULL,
	[Is_Feesable] [BIT] NULL,
	[Rev_Mask] [VARCHAR](30) NULL,
	[Exp_Mask] [VARCHAR](30) NULL,
	[Job_Gl] [VARCHAR](15) NULL,
	[Proj_Gl] [VARCHAR](15) NULL,
	[Work_Div] [VARCHAR](15) NULL,
	[Work_Dept] [VARCHAR](15) NULL,
	[Rev_Mask_Corp] [VARCHAR](30) NULL,
	[Exp_Mask_Corp] [VARCHAR](30) NULL,
	[Is_Supplemental_Pay] [BIT] NULL,
	[Geocode] [VARCHAR](40) NULL,
	[Pay_Sheet_Id] [BIGINT] NULL,
	[Check_Date] [DATE] NULL,
	[Is_Override_Pay_Amount] [BIT] NULL,
	[Is_Hide_Rate] [BIT] NULL,
	[Is_Override_Sick_Time_Hours] [BIT] NULL,
	[Sick_Time_Hours] [DECIMAL](8, 2) NULL
)
GO

SET IDENTITY_INSERT Capspay.Vi_interface_batch ON

INSERT INTO Capspay.Vi_Interface_Batch
            (interface_batch_id,
             file_name,
             description,
             batch_id,
             client_id,
             project_id,
             status,
             msg,
             is_deleted,
             update_count,
             created_on,
             updated_on,
             updated_by)
SELECT idinterface_batch,
       file_name,
       description,
       idbatch,
       id_client,
       id_project,
       status,
       msg,
       deleted,
       update_count,
       create_datetime,
       update_datetime,
       update_user
FROM   Dbo.Vi_Interface_Batch

SET IDENTITY_INSERT Capspay.Vi_interface_batch OFF
SET IDENTITY_INSERT Capspay.Vi_interface_timecard ON

INSERT INTO Capspay.Vi_Interface_Timecard
            (interface_timecard_id,
             interface_batch_id,
             work_address_1,
             work_city,
             work_state,
             work_zip,
             work_country,
             work_start_date,
             work_end_date,
             week_start_date,
             ssn,
             work_department,
             work_division,
             project_gl,
             job_gl,
             client_prod_job_num,
             union_code,
             earnings_code,
             performance_type,
             contract_name,
             contract_id,
             worker_comp_type,
             paid_rate,
             scale_rate,
             cost_code,
             pay_period,
             work_units,
             time_in,
             meal1_out,
             meal1_in,
             meal2_out,
             meal2_in,
             time_out,
             num_100_hrs,
             num_150_hrs,
             num_200_hrs,
             num_oth_hrs,
             oth_multiplier,
             per_diem_amount,
             misc_amount,
             status,
             msg,
             is_deleted,
             update_count,
             created_on,
             updated_on,
             updated_by,
             is_deduction,
             timecard_header_id)
SELECT idinterface_timecard,
       idinterface_batch,
       work_address_1,
       work_city,
       work_state,
       work_zip,
       work_country,
       work_start_date,
       work_end_date,
       week_start_date,
       ssn,
       work_department,
       work_division,
       project_gl,
       job_gl,
       idclient_prod_job_num,
       union_code,
       earnings_code,
       performance_type,
       contract_name,
       id_contract,
       worker_comp_type,
       paid_rate,
       scale_rate,
       cost_code,
       pay_period,
       work_units,
       time_in,
       meal1_out,
       meal1_in,
       meal2_out,
       meal2_in,
       time_out,
       num_100_hrs,
       num_150_hrs,
       num_200_hrs,
       num_oth_hrs,
       oth_multiplier,
       per_diem_amount,
       misc_amount,
       status,
       msg,
       deleted,
       update_count,
       create_datetime,
       update_datetime,
       update_user,
       is_deduction,
       idtimecard_header
FROM   Dbo.Vi_Interface_Timecard

SET IDENTITY_INSERT Capspay.Vi_interface_timecard OFF
SET IDENTITY_INSERT Capspay.Vi_interface_employee ON

INSERT INTO Capspay.Vi_Interface_Employee
            (interface_employee_id,
             interface_batch_id,
             ssn,
             first_name,
             last_name,
             middle_initial,
             employee_type,
             fed_id,
             corp_name,
             birth_date,
             addr_line_1,
             addr_line_2,
             city,
             state,
             zip,
             phone,
             gender,
             ethnicity,
             eeo1_class,
             hire_date,
             rehire_date,
             service_date,
             term_date,
             union_id,
             tax_state,
             eligible_for_rehire,
             marital_status,
             num_allowances,
             employee_id,
             project_employee_id,
             eor_employee_id,
             eor_loan_out_corp_id,
             is_deleted,
             status,
             msg,
             misc_1_info,
             misc_2_info,
             misc_3_info,
             misc_4_info,
             department,
             team_area,
             wt_gl_pr_code,
             pay_rate,
             performance_type,
             pay_frequency,
             email,
             citizen_status,
             update_count,
             created_on,
             updated_on,
             updated_by)
SELECT idinterface_employee,
       idinterface_batch,
       ssn,
       first_name,
       last_name,
       middle_initial,
       employee_type,
       fed_id,
       corp_name,
       birth_date,
       address_1,
       address_2,
       city,
       state,
       zip,
       phone,
       gender,
       ethnicity,
       eeo1_class,
       hire_date,
       rehire_date,
       service_date,
       term_date,
       union_id,
       tax_state,
       eligible_for_rehire,
       marital_status,
       num_allowances,
       idemployee,
       idproject_employee,
       ideor_employee,
       ideor_loan_out_corp,
       deleted,
       status,
       msg,
       misc_1_info,
       misc_2_info,
       misc_3_info,
       misc_4_info,
       department,
       team_area,
       wt_gl_pr_code,
       pay_rate,
       performance_type,
       pay_frequency,
       email,
       citizen_status,
       update_count,
       create_datetime,
       update_datetime,
       update_user
FROM   Dbo.Vi_Interface_Employee

SET IDENTITY_INSERT Capspay.Vi_interface_employee OFF

UPDATE CapsPay.Rp_Report SET Is_Crystal = 0, File_Name='fringe_recap_report_aeg.jasper' WHERE report_code = 'TJ_AEGFRRCPJ'
GO


--Batches Delete Before 2014
SELECT batch_id
INTO   #tmp_batch_id
FROM   Capspay.Pa_Batch
WHERE  is_deleted = 0
AND ISNULL(Batch_Status,'')<>'Invoiced'
       AND YEAR(created_on) < 2014

CREATE INDEX Ix_pa_batch_batch_id
  ON #tmp_batch_id(batch_id)

    UPDATE pb
    SET    is_deleted = 1,
    pb.Updated_By=4756,
    pb.Updated_On=GETDATE()
    FROM CapsPay.Pa_Batch pb
    INNER JOIN #tmp_batch_id ON #tmp_batch_id.Batch_Id = pb.Batch_Id
    WHERE  is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Gross tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Day tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Deduction tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Expense tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Other_Pay tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Fringe tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Header_Adjustment tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Header_Tk tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Billing_Deduction tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Billing_Fee tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Billing_Tax tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

    UPDATE tcg
    SET    Is_Deleted = 1
    FROM   Capspay.Tc_Timecard_Billing_Workers_Comp tcg
		 INNER JOIN Capspay.Tc_Timecard_Header tch ON tch.timecard_header_id = tcg.timecard_header_id
											 AND tch.is_deleted = 0
		 INNER JOIN #tmp_batch_id ON #tmp_Batch_Id.batch_id = tch.batch_id
    WHERE  tcg.is_deleted = 0

--ALTER TABLE [CapsPay].Tc_Timecard_Deduction_Alloc
--ADD CONSTRAINT PK_Tc_Timecard_Deduction_Alloc PRIMARY KEY (Timecard_Deduction_Alloc_Id);

--ALTER TABLE [CapsPay].Tc_Timecard_Expense_Alloc
--ADD CONSTRAINT PK_Tc_Timecard_Expense_Alloc PRIMARY KEY (Timecard_Expense_Alloc_Id);

--ALTER TABLE [CapsPay].Tc_Timecard_Gross_Alloc
--ADD CONSTRAINT PK_Tc_Timecard_Gross_Alloc PRIMARY KEY (Timecard_Gross_Alloc_Id);


--ALTER TABLE [CapsPay].Cl_Client
--ADD CONSTRAINT FK_Cl_Client_Client_Type_Id FOREIGN KEY (Client_Type_Id)
--    REFERENCES [CapsPay].Cl_Client_Type(Client_Type_Id) ON DELETE NO ACTION;

--ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment ADD Employee_Ganishment_Description VARCHAR(255)
--GO

UPDATE CapsPay.Rp_Report SET Is_Crystal = 0, File_Name = 'payroll_summary_aeg.jasper', Updated_On = GETDATE(), Update_Count = Update_Count + 1 WHERE Report_Code = 'TJ_PAYSUMAEG';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'garnishment_transaction.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_GARNISHMENT';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'customer_performance.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_CUSTPERF';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'customer_revenue.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_CUSTREV';


UPDATE  CapsPay.Rp_Report
SET     File_name = '401k_audit.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_401KAUD';


UPDATE  CapsPay.Rp_Report
SET     File_name = 'deduction_transactions.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_DEDUCTIONTRS';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'cancelled_check.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'PP_CANCHECK';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'production_employee.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_PRODBIRTH';

UPDATE  CapsPay.Rp_Report
SET     File_name = '401k_Summary_BMP.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_401KSUM_BMP';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'deduction_transactions_BMP.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_DEDUCTIONTRS_BMP';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'sagpphp_summary.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_SAGPPHPSUM';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'new_hire_aeg.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_AEGNEWHIRE';

UPDATE  CapsPay.Rp_Report
SET     File_name = 'rose_quarter_check_roster.jasper',
        Update_Count = Update_Count + 1,
        Updated_On = GETDATE()
WHERE   Report_Code = 'TJ_CHKROSAEG';

UPDATE CapsPay.Rp_Report_Param SET Is_Deleted = 1 WHERE Report_Param_Id = 10731

UPDATE CapsPay.Rp_Param SET Param_Type = 'LOOKUPRANGEV', Source_Sql = 'SELECT DISTINCT loc_state  AS sourceDisplayValue, loc_state  AS sourceReportValue FROM CapsPay.su_location WHERE Loc_State<>'' '' ORDER BY loc_state' WHERE Param_Id = 20

 ALTER TABLE CapsPay.Cl_Project ADD
 Garnishment_Work_Week TINYINT NOT NULL
 DEFAULT 0 ;


ALTER TABLE CapsPay.Hg_Schedule
ADD is_show_daily_rate BIT NOT NULL DEFAULT 0

ALTER TABLE CapsPay.Ps_Deduction ADD Work_Period INT


--Moved VI Interface table Foreign Key changes to Misceleaneous Script

ALTER TABLE CapsPay.Vi_Interface_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Audit_Interface_Batch_Id_Vi_Interface_Batch FOREIGN KEY (Interface_Batch_Id) REFERENCES CapsPay.Vi_Interface_Batch(Interface_Batch_Id)
GO

ALTER TABLE CapsPay.Vi_Interface_Batch WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Batch_Batch_Id_Pa_Batch FOREIGN KEY (Batch_Id) REFERENCES CapsPay.Pa_Batch(Batch_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Batch WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Batch_Client_Id_Cl_Client FOREIGN KEY (Client_Id) REFERENCES CapsPay.Cl_Client(Client_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Batch WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Batch_Project_Id_Cl_Project FOREIGN KEY (Project_Id) REFERENCES CapsPay.Cl_Project(Project_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Timecard WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Timecard_Contract_Id_Hg_Contract FOREIGN KEY (Contract_Id) REFERENCES CapsPay.Hg_Contract(Contract_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Timecard WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Timecard_Interface_Batch_Id_Vi_Interface_Batch FOREIGN KEY (Interface_Batch_Id) REFERENCES CapsPay.Vi_Interface_Batch(Interface_Batch_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Timecard WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Timecard_Timecard_Header_Id_Tc_Timecard_Header FOREIGN KEY (Timecard_Header_Id) REFERENCES CapsPay.Tc_Timecard_Header(Timecard_Header_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Employee WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Employee_Employee_Id_Em_Employee FOREIGN KEY (Employee_Id) REFERENCES CapsPay.Em_Employee(Employee_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Employee WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Employee_Eor_Employee_Id_Eo_Eor_Employee FOREIGN KEY (Eor_Employee_Id) REFERENCES CapsPay.Eo_Eor_Employee(Eor_Employee_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Employee WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Employee_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp FOREIGN KEY (Eor_Loan_Out_Corp_Id) REFERENCES CapsPay.Eo_Eor_Loan_Out_Corp(Eor_Loan_Out_Corp_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Employee WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Employee_Interface_Batch_Id_Vi_Interface_Batch FOREIGN KEY (Interface_Batch_Id) REFERENCES CapsPay.Vi_Interface_Batch(Interface_Batch_Id)
GO
ALTER TABLE CapsPay.Vi_Interface_Employee WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Employee_Project_Employee_Id_Em_Project_Employee FOREIGN KEY (Project_Employee_Id) REFERENCES CapsPay.Em_Project_Employee(Project_Employee_Id)
GO
--ALTER TABLE CapsPay.Vi_Interface_Timecard WITH NOCHECK ADD  CONSTRAINT  FK_Vi_Interface_Timecard_Contract_Id_Hg_Contract FOREIGN KEY (Contract_Id) REFERENCES CapsPay.Hg_Contract(Contract_Id)
--GO


ALTER TABLE CapsPay.Rp_Submit_Report_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Rp_Submit_Report_Audit_Batch_Id_Pa_Batch FOREIGN KEY (Batch_Id) REFERENCES CapsPay.Pa_Batch(Batch_Id)
GO
ALTER TABLE CapsPay.Rp_Submit_Report_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Rp_Submit_Report_Audit_Eor_Id_Aa_Eor FOREIGN KEY (Eor_Id) REFERENCES CapsPay.Aa_Eor(Eor_Id)
GO
ALTER TABLE CapsPay.Rp_Submit_Report_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Rp_Submit_Report_Audit_Invoice_Group_Id_Pr_Invoice_Group FOREIGN KEY (Invoice_Group_Id) REFERENCES CapsPay.Pr_Invoice_Group(Invoice_Group_Id)
GO
ALTER TABLE CapsPay.Rp_Submit_Report_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Rp_Submit_Report_Audit_Project_Id_Cl_Project FOREIGN KEY (Project_Id) REFERENCES CapsPay.Cl_Project(Project_Id)
GO
ALTER TABLE CapsPay.Rp_Submit_Report_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Rp_Submit_Report_Audit_Report_Group_Id_Rp_Report_Group FOREIGN KEY (Report_Group_Id) REFERENCES CapsPay.Rp_Report_Group(Report_Group_Id)
GO
ALTER TABLE CapsPay.Rp_Submit_Report_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Rp_Submit_Report_Audit_Report_Id_Rp_Report FOREIGN KEY (Report_Id) REFERENCES CapsPay.Rp_Report(Report_Id)
GO
ALTER TABLE CapsPay.Rp_Submit_Report_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Rp_Submit_Report_Audit_Security_User_Id_Sys_Security_User FOREIGN KEY (Security_User_Id) REFERENCES CapsPay.Sys_Security_User(Security_User_Id)
GO
ALTER TABLE CapsPay.Rp_Submit_Report_Audit WITH NOCHECK ADD  CONSTRAINT  FK_Rp_Submit_Report_Audit_Viewer_Id_Sys_Security_User FOREIGN KEY (Viewer_Id) REFERENCES CapsPay.Sys_Security_User(Security_User_Id)
GO

IF EXISTS(SELECT 1 FROM capspay.rp_report WHERE report_code = 'TJ_MOUNION' AND Is_Deleted=0 AND File_name != 'monthly_union.jasper')
	UPDATE capspay.rp_report SET File_Name = 'monthly_union.jasper' WHERE report_code = 'TJ_MOUNION' AND Is_Deleted = 0 AND File_name != 'monthly_union.jasper'
ELSE
	PRINT 'Not updated:  TJ_MOUNION was already updated with the jasper report:  monthly_union.jasper'


ALTER TABLE CapsPay.Ps_Deduction
ADD Ps_Deduction_Adjustment_From_Id BIGINT NULL

Alter table CapsPay.Vi_Interface_Audit DROP Constraint Fk_Interface_Audit_Interface_Batch
Alter table vi_interface_audit DROP Constraint fk_interfaceAudit_interfaceBatch
--Alter table CapsPay.Eo_Eor_Employee DROP Constraint FK_eo_eor_employee_Eor_Employee_Master_Id
--Alter table CapsPay.Cl_Project_Benefit_Grp DROP Constraint FK_Cl_Project_Benefit_Grp_Benefit_Grp_Id_Cc_Benefit_Group
--Alter table CapsPay.Cl_Client_Benefit_Grp DROP Constraint FK_Cl_Client_Benefit_Grp_Benefit_Grp_Id_Cc_Benefit_Group
--Alter table CapsPay.Cl_Client DROP Constraint FK_Cl_Client_Client_Type_Id

CREATE TABLE CapsPay.Pr_Gtn_Invoice_Log
(Gtn_Invoice_Log_Id INT IDENTITY PRIMARY KEY,
 Invoice_Group_Id BIGINT,
 Process_Type VARCHAR(30),
 Process_Start_Time DATETIME,
 Updated_By INT)


ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment_Credit
ADD Pay_Sheet_Id BIGINT NULL 

  ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment_Credit
ADD Eor_Employee_Id INT NULL

ALTER TABLE CapsPay.Eo_Eor_Employee_Garnishment_Credit
ADD Garnishment_Type_Id TINYINT NULL 
GO
sp_rename 'CapsPay.Cl_Project_Payfreq_Override','Cl_Project_Payfreq_Override_Old','Object'
GO

CREATE TABLE CapsPay.Cl_Project_Payfreq_Override
(Project_Payfreq_Override_Id INT IDENTITY,
Project_Id INT,
Pay_Freq VARCHAR(10),
Is_Deleted BIT,
Created_On DATETIME,
Created_By INT,
Updated_On DATETIME,
Updated_By INT
CONSTRAINT [PK_Cl_Project_Payfreq_Override] PRIMARY KEY CLUSTERED 
(
    [Project_Payfreq_Override_Id] ASC
)
)
GO
INSERT INTO CapsPay.Cl_Project_Payfreq_Override
SELECT Project_Id,
Pay_Freq,
Is_Deleted,
'01/01/2014' AS created_on,
4756 AS created_by,
'01/01/2014' AS updated_on,
4756 AS updated_by
FROM CapsPay.Cl_Project_Payfreq_Override_Old
GO
DROP TABLE CapsPay.Cl_Project_Payfreq_Override_Old
GO
ALTER TABLE CapsPay.Cl_Project_Payfreq_Override WITH NOCHECK ADD  CONSTRAINT  FK_Cl_Project_Payfreq_Override_Project_Id_Cl_Project FOREIGN KEY (Project_Id) REFERENCES CapsPay.Cl_Project(Project_Id)
GO
Alter table CapsPay.Cl_Project_Payfreq_Override WITH NOCHECK Add Constraint DF_Cl_Project_Payfreq_Override_Is_Deleted DEFAULT(((0))) FOR Is_Deleted
GO
sp_rename 'CapsPay.As_Day_Type_Code','As_Day_Type_Code_Old','Object'
GO
CREATE TABLE CapsPay.As_Day_Type_Code
(Day_Type_Code_Id SMALLINT IDENTITY,
Day_Type_Code	Varchar(15) NULL,
Description	Varchar(255)NULL,	     	     
Day_Type_Group	Varchar(5) NULL,
Sort_Order	INT,
Is_Deleted BIT DEFAULT 0,
Created_On  DATETIME,
Created_By INT,
Updated_On DATETIME,
Updated_By INT
CONSTRAINT [PK_As_Day_Type_Code] PRIMARY KEY CLUSTERED 
(
    [Day_Type_Code_Id] ASC
)
)
GO
INSERT INTO CapsPay.As_Day_Type_Code
SELECT Day_Type_Code,
Description,
Day_Type_Group,
Sort_Order,
0 AS Is_Deleted,
'01/01/2014' AS created_on,
4756 AS created_by,
'01/01/2014' AS updated_on,
4756 AS updated_by
FROM CapsPay.As_Day_Type_Code_Old
GO
DROP TABLE CapsPay.As_Day_Type_Code_Old
GO

UPDATE CapsPay.Rp_Report_Param
SET Source_Sql='SELECT DISTINCT printer_name AS sourceDisplayValue,
            printer_name AS sourceReportValue
                FROM capspay.sys_printer ORDER BY printer_name'
WHERE Report_Param_Id=11099
GO

UPDATE CapsPay.Rp_Report_Param
SET Source_Sql='SELECT DISTINCT printer_name AS sourceDisplayValue,
            printer_name AS sourceReportValue
            FROM capspay.sys_printer ORDER BY printer_name'
WHERE Report_Param_Id = 11111
GO
UPDATE Capspay.Rp_Report
SET    file_name = 'insurance_employee_work.jasper',
       update_count = update_count + 1,
       updated_on = GETDATE()
WHERE  report_id = 679; 

GO 

UPDATE Capspay.Rp_Report
SET    file_name = 'aso_phbp_report.jasper',
       update_count = update_count + 1,
	  updated_on = GETDATE()
WHERE  report_id = 706 ;
GO 

UPDATE Capspay.Rp_Report
SET    file_name = 'sag_pphp_report.jasper',
       update_count = update_count + 1,
	  updated_on = GETDATE()
WHERE  report_id = 601 ;
GO 

UPDATE Capspay.Rp_Report
SET    file_name = 'production_tax_credit_ny.jasper',
Updated_On = GETDATE()
WHERE  report_id = 1017 
GO 

UPDATE CapsPay.Rp_Param SET Filter='su_location.loc_state', Source_Report_Value='loc_state' WHERE Param_Id=61
GO

SELECT     -- emaster.Eor_Employee_Master_Id, eo.Eor_Employee_Id, eo.Eor_Id, eo.Employee_Type_Id, em.Employee_Id, em.*
em.employee_id
INTO #zz_client_employees
-- DISTINCT em.Employee_Id
FROM       Capspay.Em_Employee em
INNER JOIN Capspay.Eo_Eor_Employee_Master emaster ON em.first_name = emaster.first_name
                                                     AND em.last_name = emaster.last_name
                                                     AND emaster.ssn = em.ssn
INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_master_id = emaster.eor_employee_master_id
                                         AND eo.status = 'A'
                                         AND ((eo.employee_type_id = 2
                                               AND EM.is_corp_ind = 1)
                                               OR (eo.employee_type_id != 2
                                                   AND em.is_corp_ind = 0))
INNER JOIN Capspay.Cl_Client cl ON cl.client_id = em.client_id
                                   AND cl.eor_id = eo.eor_id
WHERE      em.is_deleted = 0
           AND (em.eor_employee_id IS NULL
                 OR em.eor_employee_id = 0)
           AND emaster.is_deleted = 0
           AND eo.is_deleted = 0
           -- AND em.employee_id = 958811
-- AND emaster.ssn =  '059569702'
-- AND em.Is_Corp_Ind = 1
GROUP      BY
  em.employee_id
HAVING
  COUNT(em.employee_id) = 1
-- 144781
-- 144762


-- SELECT  -- emaster.Eor_Employee_Master_Id, eo.Eor_Employee_Id, eo.Eor_Id, eo.Employee_Type_Id, em.Employee_Id, em.*
UPDATE CapsPay.Em_Employee
SET Eor_Employee_Id = eo.Eor_Employee_Id
FROM       Capspay.Em_Employee em
INNER JOIN #zz_client_employees t1 ON t1.Employee_Id = em.Employee_Id
INNER JOIN Capspay.Eo_Eor_Employee_Master emaster ON em.first_name = emaster.first_name
                                                     AND em.last_name = emaster.last_name
                                                     AND emaster.ssn = em.ssn
INNER JOIN Capspay.Eo_Eor_Employee eo ON eo.eor_employee_master_id = emaster.eor_employee_master_id
                                         AND eo.status = 'A'
                                         AND ((eo.employee_type_id = 2
                                               AND EM.is_corp_ind = 1)
                                               OR (eo.employee_type_id != 2
                                                   AND em.is_corp_ind = 0))
INNER JOIN Capspay.Cl_Client cl ON cl.client_id = em.client_id
                                   AND cl.eor_id = eo.eor_id
WHERE      em.is_deleted = 0
           AND (em.eor_employee_id IS NULL
                 OR em.eor_employee_id = 0)
           AND emaster.is_deleted = 0
           AND eo.is_deleted = 0
		   
		   
UPDATE CapsPay.Tc_Timecard_Header
SET Eor_Employee_Id = em.Eor_Employee_Id
FROM CapsPay.Tc_Timecard_Header tch
INNER JOIN CapsPay.Em_Project_Employee epe ON epe.Project_Employee_Id = tch.Project_Employee_Id
INNER JOIN CapsPay.Em_Employee em ON em.Employee_Id = epe.Employee_Id
INNER JOIN CapsPay.Pa_Batch pb ON pb.Batch_Id = tch.Batch_Id
WHERE tch.Is_Deleted = 0 AND pb.Is_Deleted = 0 AND pb.Batch_Status = 'Open' AND tch.Eor_Employee_Id IS NULL 
AND epe.Is_Deleted = 0 AND em.Is_Deleted = 0
AND (em.Eor_Employee_Id IS NOT NULL OR em.Eor_Employee_Id  != 0)		   

IF EXISTS(SELECT 1 FROM capspay.rp_report WHERE report_code = 'TJ_MOUNION' AND Is_Deleted=0 AND File_name != 'monthly_union.jasper')
	UPDATE capspay.rp_report SET File_Name = 'monthly_union.jasper' WHERE report_code = 'TJ_MOUNION' AND Is_Deleted = 0 AND File_name != 'monthly_union.jasper'
ELSE
	PRINT 'Not updated:  TJ_MOUNION was already updated with the jasper report:  monthly_union.jasper'


	
	
	
IF NOT EXISTS (SELECT 1 FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE'  AND TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Vi_Interface_Timecard_Deduction')
BEGIN
	CREATE TABLE [CapsPay].[Vi_Interface_Timecard_Deduction](
		[Interface_Timecard_Id] [bigint] IDENTITY(710214,1) NOT NULL,
		[Interface_Batch_Id] [bigint] NOT NULL,
		[Work_Address_1] [varchar](40) NULL,
		[Work_City] [varchar](30) NULL,
		[Work_State] [varchar](2) NOT NULL,
		[Work_Zip] [varchar](10) NULL,
		[Work_Country] [varchar](3) NULL,
		[Work_Start_Date] [date] NULL,
		[Work_End_Date] [date] NULL,
		[Week_Start_Date] [date] NULL,
		[Ssn] [varchar](10) NOT NULL,
		[Work_Department] [varchar](10) NOT NULL,
		[Work_Division] [varchar](10) NOT NULL,
		[Project_Gl] [varchar](12) NOT NULL,
		[Job_Gl] [varchar](12) NOT NULL,
		[Client_Prod_Job_Num] [bigint] NULL,
		[Union_Code] [varchar](10) NOT NULL,
		[Earnings_Code] [varchar](40) NOT NULL,
		[Performance_Type] [varchar](20) NOT NULL,
		[Contract_Name] [varchar](128) NOT NULL,
		[Contract_Id] [bigint] NOT NULL,
		[Worker_Comp_Type] [varchar](10) NOT NULL,
		[Paid_Rate] [decimal](20, 6) NOT NULL CONSTRAINT [DF__vi_interf__paid___0BF1AC99]  DEFAULT ((0.0000)),
		[Scale_Rate] [decimal](20, 6) NOT NULL CONSTRAINT [DF__vi_interf__scale__0CE5D199]  DEFAULT ((0.0000)),
		[Cost_Code] [varchar](20) NOT NULL,
		[Pay_Period] [varchar](2) NOT NULL,
		[Work_Units] [decimal](9, 2) NOT NULL,
		[Time_In] [decimal](9, 2) NULL,
		[Meal1_Out] [decimal](9, 2) NULL,
		[Meal1_In] [decimal](9, 2) NULL,
		[Meal2_Out] [decimal](9, 2) NULL,
		[Meal2_In] [decimal](9, 2) NULL,
		[Time_Out] [decimal](9, 2) NULL,
		[Num_100_Hrs] [decimal](9, 2) NULL,
		[Num_150_Hrs] [decimal](9, 2) NULL,
		[Num_200_Hrs] [decimal](9, 2) NULL,
		[Num_Oth_Hrs] [decimal](9, 2) NULL,
		[Oth_Multiplier] [decimal](5, 2) NULL,
		[Per_Diem_Amount] [decimal](20, 2) NULL,
		[Misc_Amount] [decimal](20, 2) NULL,
		[Status] [varchar](14) NULL,
		[Msg] [varchar](255) NULL,
		[Is_Deleted] [bit] NOT NULL CONSTRAINT [DF__vi_interf__Delet__0DD9F599]  DEFAULT ((0)),
		[Update_Count] [int] NOT NULL CONSTRAINT [DF_vi_interface_timecard_deduction_Update_Count]  DEFAULT ((0)),
		[Created_On] [datetime] NULL CONSTRAINT [DF_vi_interface_timecard_deduction_Created_On]  DEFAULT (getdate()),
		[Updated_On] [datetime] NULL CONSTRAINT [DF_vi_interface_timecard_deduction_Updated_On]  DEFAULT (getdate()),
		[Updated_By] [int] NOT NULL,
		[Is_Deduction] [bit] NULL CONSTRAINT [DF_vi_interface_timecard_deduction_Is_Deduction]  DEFAULT ((0)),
		[Timecard_Header_Id] [bigint] NULL,
	PRIMARY KEY CLUSTERED 
	(
		[Interface_Timecard_Id] ASC
	)
	) 


	ALTER TABLE [CapsPay].[Vi_Interface_Timecard_Deduction]  WITH NOCHECK ADD  CONSTRAINT [Fk_vi_interface_timecard_deduction_Vi_Interface_Batch] FOREIGN KEY([Interface_Batch_Id])
	REFERENCES [CapsPay].[Vi_Interface_Batch] ([Interface_Batch_Id])

	ALTER TABLE [CapsPay].[Vi_Interface_Timecard_Deduction] CHECK CONSTRAINT [Fk_vi_interface_timecard_deduction_Vi_Interface_Batch]

END

	
IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE'  AND TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Vi_Incoming_Interface_Column_Mapping')
BEGIN
CREATE TABLE [CapsPay].[Vi_Incoming_Interface_Column_Mapping](
	[Incoming_Interface_Column_Mapping_Id] [bigint] IDENTITY(359,1) NOT FOR REPLICATION NOT NULL,
	[Incoming_Interface_Id] [char](30) NOT NULL,
	[column_name_in] [char](100) NOT NULL,
	[column_name_out] [char](100) NOT NULL,
	[is_earnings_column] [smallint] NULL DEFAULT ((0)),
	[pay_type] [varchar](20) NOT NULL DEFAULT (''),
PRIMARY KEY CLUSTERED 
(
	[Incoming_Interface_Column_Mapping_Id] ASC
)
) 

END



/*

 INSERT INTO [CapsPay].[Vi_Incoming_Interface_Column_Mapping](
	[Incoming_Interface_Id],
	[column_name_in],
	[column_name_out],
	[is_earnings_column],
	[pay_type])
SELECT
	[idIncoming_Interface],
	[column_name_in],
	[column_name_out],
	[is_earnings_column],
	[pay_type]
	FROM DBO.[Vi_Incoming_Interface_Column_Mapping]

*/

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE'  AND TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'Vi_Incoming_Interface')
BEGIN
CREATE TABLE [CapsPay].[Vi_Incoming_Interface](
	[Incoming_Interface_Id] [char](30) NOT NULL,
	[Description] [char](240) NULL,
	[Sort_Order] [char](24) NULL,
	[Default_Union_Code] [varchar](10) NULL DEFAULT ('NON'),
	[Default_AM_Customer_Num] [varchar](15) NULL DEFAULT (''),
	[Default_File_Location] [varchar](250) NULL DEFAULT (''),
	[Default_Timecard_File_Format] [varchar](30) NULL DEFAULT ('*.xls'),
	[Default_Employee_File_Format] [varchar](30) NULL DEFAULT ('*.csv'),
	[Use_Employee_Home_Location_For_Work_Location] [smallint] NULL DEFAULT ((0)),
	[Default_Work_Location] [char](10) NULL DEFAULT (''),
	[Default_Prod_Job_Num] [varchar](15) NULL DEFAULT (''),
PRIMARY KEY CLUSTERED 
(
	[Incoming_Interface_Id] ASC
)
) 
END




/*
INSERT INTO [CapsPay].[Vi_Incoming_Interface](
	[Incoming_Interface_Id],
	[Description],
	[Sort_Order],
	[Default_Union_Code],
	[Default_AM_Customer_Num],
	[Default_File_Location],
	[Default_Timecard_File_Format],
	[Default_Employee_File_Format],
	[Use_Employee_Home_Location_For_Work_Location],
	[Default_Work_Location],
	[Default_Prod_Job_Num])
SELECT
[idIncoming_Interface],
	[Description],
	[Sort_Order],
	[Default_Union_Code],
	[Default_AM_Customer_Num],
	[Default_File_Location],
	[Default_Timecard_File_Format],
	[Default_Employee_File_Format],
	[Use_Employee_Home_Location_For_Work_Location],
	[Default_Work_Location],
	[Default_Prod_Job_Num]
FROM [dbo].[Vi_Incoming_Interface]
*/

IF NOT EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_TYPE = 'BASE TABLE'  AND TABLE_SCHEMA = 'CapsPay' and TABLE_NAME = 'vi_interface_occ_code_map')
BEGIN
CREATE TABLE [CapsPay].[vi_interface_occ_code_map](
	[Contract_Id] [bigint] NOT NULL,
	[occ_code_in] [varchar](20) NOT NULL DEFAULT (''),
	[occ_code_out] [varchar](20) NOT NULL DEFAULT (''),
PRIMARY KEY CLUSTERED 
(
	[Contract_Id] ASC,
	[occ_code_in] ASC
)
) 
END

/*
INSERT INTO
[CapsPay].[vi_interface_occ_code_map](
	[Contract_Id] ,
	[occ_code_in] ,
	[occ_code_out])
SELECT idcontract,
	occ_code_in,
	occ_code_out
	from dbo.vi_interface_occ_code_map;
*/



UPDATE capspay.pr_garnishment_type SET Gl_Acct = '2530-00-00' WHERE Garnishment_type = 'SUPPORT' AND Gl_Acct IS NULL;

-- Ticket #251
UPDATE Capspay.Rp_Report_Param
SET    source_sql = 'SELECT ''BANKRUPTCY'' as sourceDisplayValue, ''BANKRUPTCY'' as sourceReportValue
			UNION SELECT ''SUPPORT'', ''SUPPORT''
			UNION SELECT ''IRS_LEVY'', ''IRS_LEVY''
			UNION SELECT ''OTHERS'', ''OTHERS''
			UNION SELECT ''STATE'', ''STATE'''
WHERE  report_param_id = 8592
        OR report_param_id = 8707
           AND is_deleted = 0 
	
	
	
INSERT INTO Capspay.Sys_Security_Securable
            (securable_name,
             description,
             is_deleted,
             update_count,
             updated_on,
             updated_by)
VALUES      ( 'EorEmployeeType_RW',-- Securable_Name - varchar(45)
              'EorEmployee Type Element **WRITE**',-- Description - varchar(255)
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6737 -- Updated_By - int
);

INSERT INTO Capspay.Sys_Security_Securable
            (securable_name,
             description,
             is_deleted,
             update_count,
             updated_on,
             updated_by)
VALUES      ( 'EorEmployeeHireDate_RW',-- Securable_Name - varchar(45)
              'EorEmployee HireDate Element **WRITE**',-- Description - varchar(255)
              0,-- Is_Deleted - bit
              0,-- Update_Count - int
              GETDATE(),-- Updated_On - datetime
              6737 -- Updated_By - int
); 	
	
GO	
UPDATE CapsPay.Cl_Project
SET Job_Number=NULL
WHERE (Job_Number=' ' OR Job_Number='')
GO
UPDATE CapsPay.Cl_Project
SET Contact_Email=NULL
WHERE (Contact_Email=' ' OR Contact_Email='')
GO


UPDATE Capspay.Rp_Report
SET    file_name = 'production_tax_credit.jasper',
       update_count = update_count + 1,
       is_crystal = 0,
       updated_on = GETDATE()
WHERE  report_id = 604
       AND report_code = 'TJ_PRODTAX' 
