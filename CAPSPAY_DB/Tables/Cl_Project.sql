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
[Contact_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contact_Phone] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Contact_Email] [varchar] (90) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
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
[Garnishment_Work_Week] [tinyint] NOT NULL CONSTRAINT [DF__Cl_Projec__Garni__1C962197] DEFAULT ((0))
)
GO
ALTER TABLE [CapsPay].[Cl_Project] ADD CONSTRAINT [PK_Cl_Project] PRIMARY KEY CLUSTERED  ([Project_Id])
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Project] ([Client_Id], [Is_Deleted]) INCLUDE ([Contract_Type_Id], [Proj_Name], [Tracking_Key_Set_Id], [Update_Count], [Updated_By])
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Client_Id_Is_Deleted_Contract_Type_Id] ON [CapsPay].[Cl_Project] ([Client_Id], [Is_Deleted], [Contract_Type_Id]) INCLUDE ([Proj_Name], [Project_Id], [Update_Count], [Updated_By])
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Project] ([Is_Active], [Is_Deleted]) INCLUDE ([Proj_Name])
GO
CREATE NONCLUSTERED INDEX [Ix_Cl_Project_Is_Deleted] ON [CapsPay].[Cl_Project] ([Is_Deleted]) INCLUDE ([Am_Job_Num], [Client_Id], [Client_Prod_Job_Num_Id], [Contract_Type_Id], [Cost_Group_Id], [Job_Number], [Proj_Name], [Project_Id], [Signatory_Number], [Tracking_Key_Set_Id], [Wc_Group_Id], [Wcomp_Type_Code])
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Project_Proj_Name] ON [CapsPay].[Cl_Project] ([Proj_Name])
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
