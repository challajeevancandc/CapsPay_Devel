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
[Garnishment_Work_Week] [tinyint] NOT NULL CONSTRAINT [DF_Cl_Project_Garnishment_Work_Week] DEFAULT ((0)),
[CC_Project] [bigint] NULL,
[Product_Line_Id] [tinyint] NULL CONSTRAINT [DF_Cl_Project_Product_Line_Id] DEFAULT (NULL),
[is_Allow_Special_Character_TK_Values] [bit] NOT NULL CONSTRAINT [DF_Cl_Project_is_Allow_Special_Character_TK_Values] DEFAULT ((0)),
[Pay_Frequency] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Extras_Project_Type_Id] [INT] NULL CONSTRAINT [DF_Cl_Project_Extras_Project_Type_Id] DEFAULT (NULL),
[Project_Org_Id] [INT] NULL CONSTRAINT [DF_Cl_Project_Project_Org_Id] DEFAULT (NULL),
[Project_Org_Edits_Id] [INT] NULL CONSTRAINT [DF_Cl_Project_Project_Org_Edits_Id] DEFAULT (NULL),
[Project_Org_Invoices_Id] [INT] NULL CONSTRAINT [DF_Cl_Project_Project_Org_Invoices_Id] DEFAULT (NULL),
[Is_Tax_Incentive_Project] [bit] NULL CONSTRAINT [DF_Cl_Project_Is_Tax_Incentive_Project] DEFAULT ((0)),
[Is_Studio_Plus_Folder_Created] [bit] NULL,
[Is_Exclude_From_WComp_Validation] [bit] NOT NULL CONSTRAINT [DF_Cl_Project_Is_Exclude_From_WComp_Validation] DEFAULT ((0)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[IPCP_Assessment_Type] [tinyint] NULL DEFAULT ((0)),
[Is_White_Listed_In_IPCP] [bit] NULL,
[IPCP_Project_Id]  [INT] NULL,
[Last_Payroll_Input_Id] [bigint] NULL,
[Estimated_Wrap_Date] [DATE] NULL,
[Is_Use_Nondiscretionary_Paycodes] [BIT] NOT NULL CONSTRAINT [DF_Cl_Project_Is_Use_Nondiscretionary_Paycodes] DEFAULT((1)),
[Source] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tenant_Id] [INT] NULL,
[Is_Pay_Sheet_Per_Timecard] [bit] NULL,
[Start_Date] [DATE] NULL
 CONSTRAINT PK_Cl_Project PRIMARY KEY CLUSTERED 
(
	[Project_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].Cl_Project )
)
GO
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
