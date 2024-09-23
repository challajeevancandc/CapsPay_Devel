CREATE TABLE [CapsPay].[Cl_Project]
(
[Project_Id] [int] NOT NULL IDENTITY(35945, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Tracking_Key_Set_Id] [smallint] NULL,
[Report_Group_Id] [smallint] NULL,
[Client_Prod_Job_Num_Id] [int] NULL,
[Client_Billing_Contact_Id] [int] NULL,
[Wc_Group_Id] [int] NULL,
[Cost_Group_Id] [int] NULL,
[Proj_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Job_Number] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Signatory_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contact_Name] [varchar] (310) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contact_Phone] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contact_Email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Start_Of_Producers_Week] [date] NULL,
[Principal_Photo_Start_Date] [date] NULL,
[Is_Use_French_Hours] [bit] NULL,
[Is_Allow_Walking_Meals] [bit] NULL,
[Is_Option_To_Waive_Mp] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Option_To_Waive_Mp] DEFAULT ((0)),
[Is_Waive_Mp] [bit] NULL,
[Is_Ignore_Premium_Ot] [bit] NULL,
[Is_Travel_At_Ot_Prem_Rate] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Travel_At_Ot_Prem_Rate] DEFAULT ((0)),
[Is_Force_Zero_Scale] [bit] NULL,
[Am_Job_Num] [int] NULL,
[Hire_Location_Id] [smallint] NULL,
[Wcomp_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Allow_Pay_Below_Scale] [bit] NULL,
[Is_Use_Costcode_Mapping] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Use_Costcode_Mapping] DEFAULT ((0)),
[Default_Work_Zone] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Default_On_Prod] [bit] NULL,
[Default_Time_In] [decimal] (5, 2) NULL,
[Default_Time_M1_Out] [decimal] (5, 2) NULL,
[Default_Time_M1_In] [decimal] (5, 2) NULL,
[Default_Time_Out] [decimal] (5, 2) NULL,
[Default_Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk2_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk3_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk4_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk5_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk6_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk7_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk8_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk9_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Default_Tk10_Val] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Allow_Client_Use] [bit] NULL,
[Is_Default_Sui_On_Res] [bit] NULL,
[Is_Default_Wc_On_Res] [bit] NULL,
[Is_No_Billing_Cutoffs] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_No_Billing_Cutoffs] DEFAULT ((0)),
[Is_Send_Check_To_Client] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Send_Check_To_Client] DEFAULT ((0)),
[Check_Stub_Detail] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Email_Reports_To_Client] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Email_Reports_To_Client] DEFAULT ((0)),
[Is_Active] [bit] NULL,
[Is_Internal_Use] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Internal_Use] DEFAULT ((0)),
[Is_Other_Pay] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Other_Pay] DEFAULT ((1)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Cfwt_Exempt] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Cfwt_Exempt] DEFAULT ((0)),
[Is_Sick_Time_Accrual] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Sick_Time_Accrual] DEFAULT ((1)),
[Credit_Terms] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Disk_Format_Id] [smallint] NULL,
[Project_Special_Rule_Id] [smallint] NULL,
[Contract_Type_Id] [smallint] NULL,
[Budget_Type_Id] [tinyint] NULL,
[Department_Id] [tinyint] NULL,
[Project_Category_Id] [tinyint] NULL,
[Garnishment_Work_Week] [tinyint] NOT NULL CONSTRAINT [DF__Cl_Projec__Garni__3517B69E] DEFAULT ((0)),
[CC_Project] [bigint] NULL,
[Product_Line_Id] [tinyint] NULL CONSTRAINT [DF__Cl_Projec__Produ__7CDE4A73] DEFAULT (NULL),
[is_Allow_Special_Character_TK_Values] [bit] NOT NULL CONSTRAINT [DF__Cl_Projec__is_Al__71F6A7AC] DEFAULT ((0)),
[Pay_Frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Extras_Project_Type_Id] [INT] NULL CONSTRAINT [DF_Cl_Project_Extras_Project_Type_Id] DEFAULT (NULL),
[Project_Org_Id] [INT] NULL CONSTRAINT [DF_Cl_Project_Project_Org_Id] DEFAULT (NULL),
[Project_Org_Edits_Id] [INT] NULL CONSTRAINT [DF_Cl_Project_Project_Org_Edits_Id] DEFAULT (NULL),
[Project_Org_Invoices_Id] [INT] NULL CONSTRAINT [DF_Cl_Project_Project_Org_Invoices_Id] DEFAULT (NULL),
[Is_Tax_Incentive_Project] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Tax_Incentive_Project] DEFAULT ((0)),
[Is_Studio_Plus_Folder_Created] [bit] NULL,
[Is_Exclude_From_WComp_Validation] [bit] NOT NULL CONSTRAINT [DF_Cl_Project_Is_Exclude_From_WComp_Validation] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[IPCP_Assessment_Type] [tinyint] NULL DEFAULT ((0)),
[Is_White_Listed_In_IPCP] [bit] NULL,
[IPCP_Project_Id]  [INT] NULL,
[Last_Payroll_Input_Id] [bigint] NULL,
[Estimated_Wrap_Date] [DATE] NULL,
[Is_Use_Nondiscretionary_Paycodes] [BIT] NOT NULL CONSTRAINT [DF_Cl_Project_Is_Use_Nondiscretionary_Paycodes] DEFAULT((1)),
[Source] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tenant_Id] [INT] NULL,
[Has_Pay_Period] [bit] NULL CONSTRAINT [DF_Cl_Project_Has_Pay_Period] DEFAULT ((0))
 CONSTRAINT PK_Cl_Project PRIMARY KEY CLUSTERED 
(
	[Project_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].Cl_Project )
--)
--GO
SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON;
GO
CREATE TRIGGER [CapsPay].[utrig_cc_project]
ON [CapsPay].[Cl_Project]
After INSERT, UPDATE
AS
  BEGIN
      SET NOCOUNT ON;
      DECLARE @V_Cc_Project BIGINT

      SELECT     @V_Cc_Project = MAX(isnull(cp.cc_project, 0)) + 1
      FROM       CapsPay.Cl_Project cp WITH (NOLOCK)
      INNER JOIN CapsPay.Cl_Client cl WITH (NOLOCK) ON cl.client_id = cp.client_id
                                                       AND cp.is_deleted = 0
                                                       AND cl.is_deleted = 0
      WHERE      cl.cc_prodco = (SELECT     TOP(1) cl.cc_prodco
                                 FROM       Capspay.Cl_Client cl WITH (NOLOCK)
                                 INNER JOIN Inserted p ON cl.client_id = p.client_id
                                                          AND p.is_deleted = 0
                                 INNER JOIN Capspay.Cl_Project proj WITH (NOLOCK) ON proj.client_id = cl.client_id
                                                                                     AND proj.is_deleted = 0
                                 WHERE      cl.is_deleted = 0)

      UPDATE proj
      SET    Proj.CC_Project = @V_Cc_Project
      FROM   Capspay.Cl_Project proj
             JOIN Inserted i ON i.project_id = proj.project_id
      WHERE  proj.is_deleted = 0
             AND isnull(proj.cc_project, 0) = 0
  END 
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Project]
ON [CapsPay].[Cl_Project]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Project
    (
        Project_Id,
        Client_Id,
        Tracking_Key_Set_Id,
        Report_Group_Id,
        Client_Prod_Job_Num_Id,
        Client_Billing_Contact_Id,
        Wc_Group_Id,
        Cost_Group_Id,
        Proj_Name,
        Job_Number,
        Signatory_Number,
        Contact_Name,
        Description,
        Contact_Phone,
        Contact_Email,
        Start_Of_Producers_Week,
        Principal_Photo_Start_Date,
        Is_Use_French_Hours,
        Is_Allow_Walking_Meals,
        Is_Option_To_Waive_Mp,
        Is_Waive_Mp,
        Is_Ignore_Premium_Ot,
        Is_Travel_At_Ot_Prem_Rate,
        Is_Force_Zero_Scale,
        Am_Job_Num,
        Hire_Location_Id,
        Wcomp_Type_Code,
        Is_Allow_Pay_Below_Scale,
        Is_Use_Costcode_Mapping,
        Default_Work_Zone,
        Is_Default_On_Prod,
        Default_Time_In,
        Default_Time_M1_Out,
        Default_Time_M1_In,
        Default_Time_Out,
        Default_Tk1_Val,
        Default_Tk2_Val,
        Default_Tk3_Val,
        Default_Tk4_Val,
        Default_Tk5_Val,
        Default_Tk6_Val,
        Default_Tk7_Val,
        Default_Tk8_Val,
        Default_Tk9_Val,
        Default_Tk10_Val,
        Is_Allow_Client_Use,
        Is_Default_Sui_On_Res,
        Is_Default_Wc_On_Res,
        Is_No_Billing_Cutoffs,
        Is_Send_Check_To_Client,
        Check_Stub_Detail,
        Is_Email_Reports_To_Client,
        Is_Active,
        Is_Internal_Use,
        Is_Other_Pay,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Cfwt_Exempt,
        Is_Sick_Time_Accrual,
        Credit_Terms,
        Disk_Format_Id,
        Project_Special_Rule_Id,
        Contract_Type_Id,
        Budget_Type_Id,
        Department_Id,
        Project_Category_Id,
        Garnishment_Work_Week,
        CC_Project,
        Product_Line_Id,
        is_Allow_Special_Character_TK_Values,
        Pay_Frequency,
        Extras_Project_Type_Id,
        Project_Org_Id,
        Is_Tax_Incentive_Project,
        Is_Exclude_From_WComp_Validation,
        Project_Org_Edits_Id,
        Project_Org_Invoices_Id,
        Is_Studio_Plus_Folder_Created,
        IPCP_Assessment_Type,
        Is_White_Listed_In_IPCP,
        IPCP_Project_Id,
        Is_Use_Nondiscretionary_Paycodes,
        Source,
        Tenant_Id,
        Last_Payroll_Input_Id,
        Estimated_Wrap_Date,
		Has_Pay_Period
    )
    SELECT dd.Project_Id,
           dd.Client_Id,
           dd.Tracking_Key_Set_Id,
           dd.Report_Group_Id,
           dd.Client_Prod_Job_Num_Id,
           dd.Client_Billing_Contact_Id,
           dd.Wc_Group_Id,
           dd.Cost_Group_Id,
           dd.Proj_Name,
           dd.Job_Number,
           dd.Signatory_Number,
           dd.Contact_Name,
           dd.Description,
           dd.Contact_Phone,
           dd.Contact_Email,
           dd.Start_Of_Producers_Week,
           dd.Principal_Photo_Start_Date,
           dd.Is_Use_French_Hours,
           dd.Is_Allow_Walking_Meals,
           dd.Is_Option_To_Waive_Mp,
           dd.Is_Waive_Mp,
           dd.Is_Ignore_Premium_Ot,
           dd.Is_Travel_At_Ot_Prem_Rate,
           dd.Is_Force_Zero_Scale,
           dd.Am_Job_Num,
           dd.Hire_Location_Id,
           dd.Wcomp_Type_Code,
           dd.Is_Allow_Pay_Below_Scale,
           dd.Is_Use_Costcode_Mapping,
           dd.Default_Work_Zone,
           dd.Is_Default_On_Prod,
           dd.Default_Time_In,
           dd.Default_Time_M1_Out,
           dd.Default_Time_M1_In,
           dd.Default_Time_Out,
           dd.Default_Tk1_Val,
           dd.Default_Tk2_Val,
           dd.Default_Tk3_Val,
           dd.Default_Tk4_Val,
           dd.Default_Tk5_Val,
           dd.Default_Tk6_Val,
           dd.Default_Tk7_Val,
           dd.Default_Tk8_Val,
           dd.Default_Tk9_Val,
           dd.Default_Tk10_Val,
           dd.Is_Allow_Client_Use,
           dd.Is_Default_Sui_On_Res,
           dd.Is_Default_Wc_On_Res,
           dd.Is_No_Billing_Cutoffs,
           dd.Is_Send_Check_To_Client,
           dd.Check_Stub_Detail,
           dd.Is_Email_Reports_To_Client,
           dd.Is_Active,
           dd.Is_Internal_Use,
           dd.Is_Other_Pay,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Cfwt_Exempt,
           dd.Is_Sick_Time_Accrual,
           dd.Credit_Terms,
           dd.Disk_Format_Id,
           dd.Project_Special_Rule_Id,
           dd.Contract_Type_Id,
           dd.Budget_Type_Id,
           dd.Department_Id,
           dd.Project_Category_Id,
           dd.Garnishment_Work_Week,
           dd.CC_Project,
           dd.Product_Line_Id,
           dd.is_Allow_Special_Character_TK_Values,
           dd.Pay_Frequency,
           dd.Extras_Project_Type_Id,
           dd.Project_Org_Id,
           dd.Is_Tax_Incentive_Project,
           dd.Is_Exclude_From_WComp_Validation,
           dd.Project_Org_Edits_Id,
           dd.Project_Org_Invoices_Id,
           dd.Is_Studio_Plus_Folder_Created,
           dd.IPCP_Assessment_Type,
           dd.Is_White_Listed_In_IPCP,
           dd.IPCP_Project_Id,
           dd.Is_Use_Nondiscretionary_Paycodes,
           dd.Source,
           dd.Tenant_Id,
           dd.Last_Payroll_Input_Id,
           dd.Estimated_Wrap_Date,
		   dd.Has_Pay_Period
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Project_Id = dd.Project_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Tracking_Key_Set_Id, 0) != ISNULL(dd.Tracking_Key_Set_Id, 0)
              OR ISNULL(id.Report_Group_Id, 0) != ISNULL(dd.Report_Group_Id, 0)
              OR ISNULL(id.Client_Prod_Job_Num_Id, 0) != ISNULL(dd.Client_Prod_Job_Num_Id, 0)
              OR ISNULL(id.Client_Billing_Contact_Id, 0) != ISNULL(dd.Client_Billing_Contact_Id, 0)
              OR ISNULL(id.Wc_Group_Id, 0) != ISNULL(dd.Wc_Group_Id, 0)
              OR ISNULL(id.Cost_Group_Id, 0) != ISNULL(dd.Cost_Group_Id, 0)
              OR ISNULL(id.Proj_Name, '') != ISNULL(dd.Proj_Name, '')
              OR ISNULL(id.Job_Number, '') != ISNULL(dd.Job_Number, '')
              OR ISNULL(id.Signatory_Number, '') != ISNULL(dd.Signatory_Number, '')
              OR ISNULL(id.Contact_Name, '') != ISNULL(dd.Contact_Name, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Contact_Phone, '') != ISNULL(dd.Contact_Phone, '')
              OR ISNULL(id.Contact_Email, '') != ISNULL(dd.Contact_Email, '')
              OR ISNULL(id.Start_Of_Producers_Week, '') != ISNULL(dd.Start_Of_Producers_Week, '')
              OR ISNULL(id.Principal_Photo_Start_Date, '') != ISNULL(dd.Principal_Photo_Start_Date, '')
              OR ISNULL(id.Is_Use_French_Hours, 0) != ISNULL(dd.Is_Use_French_Hours, 0)
              OR ISNULL(id.Is_Allow_Walking_Meals, 0) != ISNULL(dd.Is_Allow_Walking_Meals, 0)
              OR ISNULL(id.Is_Option_To_Waive_Mp, 0) != ISNULL(dd.Is_Option_To_Waive_Mp, 0)
              OR ISNULL(id.Is_Waive_Mp, 0) != ISNULL(dd.Is_Waive_Mp, 0)
              OR ISNULL(id.Is_Ignore_Premium_Ot, 0) != ISNULL(dd.Is_Ignore_Premium_Ot, 0)
              OR ISNULL(id.Is_Travel_At_Ot_Prem_Rate, 0) != ISNULL(dd.Is_Travel_At_Ot_Prem_Rate, 0)
              OR ISNULL(id.Is_Force_Zero_Scale, 0) != ISNULL(dd.Is_Force_Zero_Scale, 0)
              OR ISNULL(id.Am_Job_Num, 0) != ISNULL(dd.Am_Job_Num, 0)
              OR ISNULL(id.Hire_Location_Id, 0) != ISNULL(dd.Hire_Location_Id, 0)
              OR ISNULL(id.Wcomp_Type_Code, '') != ISNULL(dd.Wcomp_Type_Code, '')
              OR ISNULL(id.Is_Allow_Pay_Below_Scale, 0) != ISNULL(dd.Is_Allow_Pay_Below_Scale, 0)
              OR ISNULL(id.Is_Use_Costcode_Mapping, 0) != ISNULL(dd.Is_Use_Costcode_Mapping, 0)
              OR ISNULL(id.Default_Work_Zone, '') != ISNULL(dd.Default_Work_Zone, '')
              OR ISNULL(id.Is_Default_On_Prod, 0) != ISNULL(dd.Is_Default_On_Prod, 0)
              OR ISNULL(id.Default_Time_In, 0) != ISNULL(dd.Default_Time_In, 0)
              OR ISNULL(id.Default_Time_M1_Out, 0) != ISNULL(dd.Default_Time_M1_Out, 0)
              OR ISNULL(id.Default_Time_M1_In, 0) != ISNULL(dd.Default_Time_M1_In, 0)
              OR ISNULL(id.Default_Time_Out, 0) != ISNULL(dd.Default_Time_Out, 0)
              OR ISNULL(id.Default_Tk1_Val, '') != ISNULL(dd.Default_Tk1_Val, '')
              OR ISNULL(id.Default_Tk2_Val, '') != ISNULL(dd.Default_Tk2_Val, '')
              OR ISNULL(id.Default_Tk3_Val, '') != ISNULL(dd.Default_Tk3_Val, '')
              OR ISNULL(id.Default_Tk4_Val, '') != ISNULL(dd.Default_Tk4_Val, '')
              OR ISNULL(id.Default_Tk5_Val, '') != ISNULL(dd.Default_Tk5_Val, '')
              OR ISNULL(id.Default_Tk6_Val, '') != ISNULL(dd.Default_Tk6_Val, '')
              OR ISNULL(id.Default_Tk7_Val, '') != ISNULL(dd.Default_Tk7_Val, '')
              OR ISNULL(id.Default_Tk8_Val, '') != ISNULL(dd.Default_Tk8_Val, '')
              OR ISNULL(id.Default_Tk9_Val, '') != ISNULL(dd.Default_Tk9_Val, '')
              OR ISNULL(id.Default_Tk10_Val, '') != ISNULL(dd.Default_Tk10_Val, '')
              OR ISNULL(id.Is_Allow_Client_Use, 0) != ISNULL(dd.Is_Allow_Client_Use, 0)
              OR ISNULL(id.Is_Default_Sui_On_Res, 0) != ISNULL(dd.Is_Default_Sui_On_Res, 0)
              OR ISNULL(id.Is_Default_Wc_On_Res, 0) != ISNULL(dd.Is_Default_Wc_On_Res, 0)
              OR ISNULL(id.Is_No_Billing_Cutoffs, 0) != ISNULL(dd.Is_No_Billing_Cutoffs, 0)
              OR ISNULL(id.Is_Send_Check_To_Client, 0) != ISNULL(dd.Is_Send_Check_To_Client, 0)
              OR ISNULL(id.Check_Stub_Detail, '') != ISNULL(dd.Check_Stub_Detail, '')
              OR ISNULL(id.Is_Email_Reports_To_Client, 0) != ISNULL(dd.Is_Email_Reports_To_Client, 0)
              OR ISNULL(id.Is_Active, 0) != ISNULL(dd.Is_Active, 0)
              OR ISNULL(id.Is_Internal_Use, 0) != ISNULL(dd.Is_Internal_Use, 0)
              OR ISNULL(id.Is_Other_Pay, 0) != ISNULL(dd.Is_Other_Pay, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Cfwt_Exempt, 0) != ISNULL(dd.Is_Cfwt_Exempt, 0)
              OR ISNULL(id.Is_Sick_Time_Accrual, 0) != ISNULL(dd.Is_Sick_Time_Accrual, 0)
              OR ISNULL(id.Credit_Terms, '') != ISNULL(dd.Credit_Terms, '')
              OR ISNULL(id.Disk_Format_Id, 0) != ISNULL(dd.Disk_Format_Id, 0)
              OR ISNULL(id.Project_Special_Rule_Id, 0) != ISNULL(dd.Project_Special_Rule_Id, 0)
              OR ISNULL(id.Contract_Type_Id, 0) != ISNULL(dd.Contract_Type_Id, 0)
              OR ISNULL(id.Budget_Type_Id, 0) != ISNULL(dd.Budget_Type_Id, 0)
              OR ISNULL(id.Department_Id, 0) != ISNULL(dd.Department_Id, 0)
              OR ISNULL(id.Project_Category_Id, 0) != ISNULL(dd.Project_Category_Id, 0)
              OR ISNULL(id.Garnishment_Work_Week, 0) != ISNULL(dd.Garnishment_Work_Week, 0)
              OR ISNULL(id.CC_Project, 0) != ISNULL(dd.CC_Project, 0)
              OR ISNULL(id.Product_Line_Id, 0) != ISNULL(dd.Product_Line_Id, 0)
              OR ISNULL(id.is_Allow_Special_Character_TK_Values, 0) != ISNULL(
                                                                                 dd.is_Allow_Special_Character_TK_Values,
                                                                                 0
                                                                             )
              OR ISNULL(id.Pay_Frequency, '') != ISNULL(dd.Pay_Frequency, '')
              OR ISNULL(id.Extras_Project_Type_Id, 0) != ISNULL(dd.Extras_Project_Type_Id, 0)
              OR ISNULL(id.Project_Org_Id, 0) != ISNULL(dd.Project_Org_Id, 0)
              OR ISNULL(id.Is_Tax_Incentive_Project, 0) != ISNULL(dd.Is_Tax_Incentive_Project, 0)
              OR ISNULL(id.Is_Exclude_From_WComp_Validation, 0) != ISNULL(dd.Is_Exclude_From_WComp_Validation, 0)
              OR ISNULL(id.Project_Org_Edits_Id, 0) != ISNULL(dd.Project_Org_Edits_Id, 0)
              OR ISNULL(id.Project_Org_Invoices_Id, 0) != ISNULL(dd.Project_Org_Invoices_Id, 0)
              OR ISNULL(id.Is_Studio_Plus_Folder_Created, 0) != ISNULL(dd.Is_Studio_Plus_Folder_Created, 0)
              OR ISNULL(id.IPCP_Assessment_Type, 0) != ISNULL(dd.IPCP_Assessment_Type, 0)
              OR ISNULL(id.Is_White_Listed_In_IPCP, 0) != ISNULL(dd.Is_White_Listed_In_IPCP, 0)
              OR ISNULL(id.IPCP_Project_Id, 0) != ISNULL(dd.IPCP_Project_Id, 0)
              OR ISNULL(id.Is_Use_Nondiscretionary_Paycodes, 0) != ISNULL(dd.Is_Use_Nondiscretionary_Paycodes, 0)
              OR ISNULL(id.Source, '') != ISNULL(dd.Source, '')
              OR ISNULL(id.Tenant_Id, 0) != ISNULL(dd.Tenant_Id, 0)
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
              OR ISNULL(id.Estimated_Wrap_Date, '') != ISNULL(dd.Estimated_Wrap_Date, '')
			  OR ISNULL(id.Has_Pay_Period, 0) != ISNULL(dd.Has_Pay_Period, 0)
          );
END;
GO

CREATE NONCLUSTERED INDEX [IX_Cl_Project_Client_Id_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Project] ([Client_Id], [Is_Active], [Is_Deleted]) INCLUDE ([Tracking_Key_Set_Id], [Proj_Name], [Update_Count], [Updated_On], [Updated_By], [Contract_Type_Id], [Is_Studio_Plus_Folder_Created], [IPCP_Assessment_Type], [Is_White_Listed_In_IPCP]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Project] ([Client_Id], [Is_Deleted]) INCLUDE ([Am_Job_Num], [Budget_Type_Id], [Client_Billing_Contact_Id], [Client_Prod_Job_Num_Id], [Contact_Email], [Contact_Name], [Contact_Phone], [Contract_Type_Id], [Cost_Group_Id], [Credit_Terms], [Default_Time_In], [Default_Time_M1_In], [Default_Time_M1_Out], [Default_Time_Out], [Default_Tk1_Val], [Default_Tk10_Val], [Default_Tk2_Val], [Default_Tk3_Val], [Default_Tk4_Val], [Default_Tk5_Val], [Default_Tk6_Val], [Default_Tk7_Val], [Default_Tk8_Val], [Default_Tk9_Val], [Default_Work_Zone], [Department_Id], [Description], [Disk_Format_Id], [Garnishment_Work_Week], [Hire_Location_Id], [Is_Active], [Is_Allow_Pay_Below_Scale], [Is_Allow_Walking_Meals], [Is_Cfwt_Exempt], [Is_Default_On_Prod], [Is_Force_Zero_Scale], [Is_Ignore_Premium_Ot], [Is_No_Billing_Cutoffs], [Is_Option_To_Waive_Mp], [Is_Other_Pay], [Is_Sick_Time_Accrual], [Is_Travel_At_Ot_Prem_Rate], [Is_Use_Costcode_Mapping], [Is_Use_French_Hours], [Is_Waive_Mp], [Job_Number], [Principal_Photo_Start_Date], [Proj_Name], [Project_Category_Id], [Project_Special_Rule_Id], [Report_Group_Id], [Signatory_Number], [Start_Of_Producers_Week], [Tracking_Key_Set_Id], [Update_Count], [Updated_By], [Updated_On], [Wc_Group_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Client_Id_Is_Deleted_Contract_Type_Id] ON [CapsPay].[Cl_Project] ([Client_Id], [Is_Deleted], [Contract_Type_Id]) INCLUDE ([Proj_Name], [Project_Id], [Update_Count], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Contract_Type_Id] ON [CapsPay].[Cl_Project] ([Contract_Type_Id]) INCLUDE ([Client_Id], [Job_Number], [Proj_Name], [Project_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Project] ([Is_Active], [Is_Deleted]) INCLUDE ([Proj_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Proj_Name] ON [CapsPay].[Cl_Project] ([Proj_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_Cl_Project_Client_Id_Job_Number_Is_Deleted] ON [CapsPay].[Cl_Project] ([Client_Id], [Job_Number], [Is_Deleted]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Is_Deleted] ON [CapsPay].[Cl_Project] ([Is_Deleted]) INCLUDE ([Client_Id], [Is_Studio_Plus_Folder_Created], [Am_Job_Num], [Budget_Type_Id], [Client_Prod_Job_Num_Id], [Cost_Group_Id], [Contract_Type_Id], [Job_Number], [Pay_Frequency], [Proj_Name], [Project_Category_Id], [Project_Id], [Project_Special_Rule_Id], [Report_Group_Id], [Signatory_Number], [Tracking_Key_Set_Id], [Wc_Group_Id], [Wcomp_Type_Code]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Client_Id_Is_Active_Is_Deleted_Is_Internal_Use] ON [CapsPay].[Cl_Project] ([Is_Deleted], [Client_Id], [Is_Active], [Is_Internal_Use]) INCLUDE ([Signatory_Number], [Project_Special_Rule_Id], [Principal_Photo_Start_Date], [Start_Of_Producers_Week], [Wc_Group_Id], [Wcomp_Type_Code], [Update_Count], [Tracking_Key_Set_Id], [Updated_By], [Updated_On], [Product_Line_Id], [Proj_Name], [Project_Category_Id], [Report_Group_Id], [Is_Default_On_Prod], [Is_Default_Sui_On_Res], [Is_Default_Wc_On_Res], [Is_Email_Reports_To_Client], [Is_Ignore_Premium_Ot], [Is_Allow_Client_Use], [Is_Allow_Pay_Below_Scale], [is_Allow_Special_Character_TK_Values], [Is_Allow_Walking_Meals], [Is_Cfwt_Exempt], [Is_Force_Zero_Scale], [Is_No_Billing_Cutoffs], [Is_Option_To_Waive_Mp], [Is_Other_Pay], [Is_Sick_Time_Accrual], [Is_Travel_At_Ot_Prem_Rate], [Is_Use_Costcode_Mapping], [Is_Use_French_Hours], [Is_Waive_Mp], [Job_Number], [Is_Send_Check_To_Client], [Client_Prod_Job_Num_Id], [Contact_Email], [Contact_Name], [Contact_Phone], [Credit_Terms], [Cost_Group_Id], [Client_Billing_Contact_Id], [Check_Stub_Detail], [CC_Project], [Budget_Type_Id], [Am_Job_Num], [Description], [Contract_Type_Id], [Disk_Format_Id], [Default_Time_In], [Default_Time_M1_In], [Default_Time_M1_Out], [Default_Time_Out], [Default_Tk1_Val], [Default_Tk10_Val], [Default_Tk2_Val], [Default_Tk3_Val], [Default_Tk4_Val], [Default_Tk5_Val], [Default_Tk6_Val], [Default_Tk7_Val], [Default_Tk8_Val], [Default_Tk9_Val], [Default_Work_Zone], [Department_Id], [Garnishment_Work_Week], [Hire_Location_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Budget_Type_Id_Cl_Budget_Type] FOREIGN KEY ([Budget_Type_Id]) REFERENCES [CapsPay].[Cl_Budget_Type] ([Budget_Type_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Client_Billing_Contact_Id_Cl_Client_Billing_Contact] FOREIGN KEY ([Client_Billing_Contact_Id]) REFERENCES [CapsPay].[Cl_Client_Billing_Contact] ([Client_Billing_Contact_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Client_Prod_Job_Num_Id_Cl_Client_Prod_Job_Num] FOREIGN KEY ([Client_Prod_Job_Num_Id]) REFERENCES [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Prod_Job_Num_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Contract_Type_Id_Hg_Contract_Type] FOREIGN KEY ([Contract_Type_Id]) REFERENCES [CapsPay].[Hg_Contract_Type] ([Contract_Type_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Cost_Group_Id_Cc_Cost_Group] FOREIGN KEY ([Cost_Group_Id]) REFERENCES [CapsPay].[Cc_Cost_Group] ([Cost_Group_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Department_Id_Cl_Department] FOREIGN KEY ([Department_Id]) REFERENCES [CapsPay].[Cl_Department] ([Department_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Disk_Format_Id_Ax_Disk_Format] FOREIGN KEY ([Disk_Format_Id]) REFERENCES [CapsPay].[Ax_Disk_Format] ([Disk_Format_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Hire_Location_Id_Su_Hire_Location] FOREIGN KEY ([Hire_Location_Id]) REFERENCES [CapsPay].[Su_Hire_Location] ([Hire_Location_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Project_Category_Id_Cl_Project_Category] FOREIGN KEY ([Project_Category_Id]) REFERENCES [CapsPay].[Cl_Project_Category] ([Project_Category_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Project_Special_Rule_Id_Cl_Project_Special_Rule] FOREIGN KEY ([Project_Special_Rule_Id]) REFERENCES [CapsPay].[Cl_Project_Special_Rule] ([Project_Special_Rule_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Report_Group_Id_Rp_Report_Group] FOREIGN KEY ([Report_Group_Id]) REFERENCES [CapsPay].[Rp_Report_Group] ([Report_Group_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Tracking_Key_Set_Id_Su_Tracking_Key_Set] FOREIGN KEY ([Tracking_Key_Set_Id]) REFERENCES [CapsPay].[Su_Tracking_Key_Set] ([Tracking_Key_Set_Id])
GO
ALTER TABLE [CapsPay].[Cl_Project] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Wc_Group_Id_Cf_Wc_Group] FOREIGN KEY ([Wc_Group_Id]) REFERENCES [CapsPay].[Cf_Wc_Group] ([Wc_Group_Id])
GO
