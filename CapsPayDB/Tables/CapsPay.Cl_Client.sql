CREATE TABLE [CapsPay].[Cl_Client](
	[Client_Id] [int] IDENTITY(10912,1) NOT FOR REPLICATION NOT NULL,
    [Client_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Tracking_Key_Set_Id] [smallint] NULL,
    [Wcomp_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [User_Id_Prefix] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Time_Card_Sow] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Producers_Week_Sow] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Client_Coordinator_Email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Am_Customer_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Is_Waive_Mp] [bit] NULL,
    [Ignore_Premium_Ot] [smallint] NULL,
    [Incl_Gold_Hrs_In_Weekly_Gty] [smallint] NULL,
    [Is_Calc_Taxes] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Calc_Taxes] DEFAULT ((0)),
    [Is_Use_Costcode_Mapping] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Use_Costcode_Mapping] DEFAULT ((0)),
    [Is_Allow_Client_Use] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Allow_Client_Use] DEFAULT ((0)),
    [Is_Hide_Gross_From_Project_User] [bit] NULL,
    [Start_Of_Producers_Week] [date] NULL,
    [Start_Of_Work_Period] [date] NULL,
    [Is_Unlock_Comm_Occ_Pay_Rates] [bit] NULL,
    [Is_Auto_Timecard_Refresh] [bit] NULL,
    [Is_Allow_Employee_Punches] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Allow_Employee_Punches] DEFAULT ((0)),
    [Is_Force_Sui_On_Res] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Force_Sui_On_Res] DEFAULT ((0)),
    [Is_Force_Wc_On_Res] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Force_Wc_On_Res] DEFAULT ((0)),
    [Is_Force_No_Fringe_Calc] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Force_No_Fringe_Calc] DEFAULT ((0)),
    [Is_No_Billing_Cutoffs] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_No_Billing_Cutoffs] DEFAULT ((0)),
    [Is_No_Bill_Futa_Cr] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_No_Bill_Futa_Cr] DEFAULT ((0)),
    [Is_Send_Check_To_Client] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Send_Check_To_Client] DEFAULT ((0)),
    [Check_Stub_Detail] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Credit_Terms] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Credit_Limit] [decimal] (18, 2) NULL,
    [Eor_Id] [tinyint] NULL,
    [Client_Parent_Id] [int] NULL,
    [Is_Active] [bit] NULL,
    [Report_Group_Id] [smallint] NULL,
    [Disk_Format_Id] [smallint] NULL,
    [Cost_Group_Id] [int] NULL,
    [Product_Line_Id] [tinyint] NULL,
    [Wc_Group_Id] [int] NULL,
    [Home_Venue] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [External_Client_Id] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [External_Client_Id_Len] [smallint] NULL,
    [Client_Billing_Pool_Id] [smallint] NULL,
    [Max_Invoice_Amt] [decimal] (18, 2) NULL CONSTRAINT [DF_Cl_Client_Max_Invoice_Amt] DEFAULT ((0.00)),
    [Created_On] [datetime] NULL,
    [Is_Deleted] [bit] NULL,
    [Update_Count] [int] NULL,
    [Updated_By] [int] NULL,
    [Updated_On] [datetime] NULL,
    [Client_R10_Id] [int] NULL,
    [Client_Prod_Id] [int] NULL,
    [Is_Wage_Base_Per_Client] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Wage_Base_Per_Client] DEFAULT ((0)),
    [Fein_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Is_Sick_Time_Accrual] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Sick_Time_Accrual] DEFAULT ((1)),
    [Is_Egnyte] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Egnyte] DEFAULT ((0)),
    [Has_Outstanding_Balance] [tinyint] NULL,
    [Project_Special_Rule_Id] [smallint] NULL,
    [Department_Id] [tinyint] NULL,
    [Client_Type_Id] [tinyint] NULL,
    [CC_ProdCo] [bigint] NULL,
    [ACH_Debit_Consolidate_To_One_Transaction] [bit] NOT NULL CONSTRAINT [cl_client_ACH_Debit_Consolidate_To_One_Transaction] DEFAULT ((0)),
    [ACH_Debit_Special_Requirements] [bit] NOT NULL CONSTRAINT [cl_client_ACH_Debit_Special_Requirements] DEFAULT ((0)),
    [ACH_Debit_Notes] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [Cl_Client_ACH_Debit_Notes] DEFAULT (''),
    [is_Negative_Sick_Time_Warning] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Is_Negative_Sick_Time_Warning] DEFAULT ((1)),
    [Client_Sick_Time_Pool_Id] [int] NULL,
    AKA_Name VARCHAR(100) NULL,
    [Is_Allow_Special_Character_TK_Values] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Is_Allow_Special_Character_TK_Values] DEFAULT ((0)),
    [Client_Org_Id] [INT] NULL CONSTRAINT [DF_Cl_Client_Client_Org_Id] DEFAULT (NULL),
    [Parent_Client_Org_Id] [INT] NULL CONSTRAINT [DF_Cl_Client_Parent_Client_Org_Id] DEFAULT (NULL),
    [Has_Pay_Period] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Has_Pay_Period] DEFAULT ((0)),
    [Pay_Period_SOW] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
    [Pay_Period_Start_Date] [date] NULL,
    [Is_AICP_Member] BIT NULL,
    [External_Id] INT NULL,
    [Is_Studio_Plus_Folder_Created] [bit] NULL,
    [Is_Self_Insured] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Self_Insured] DEFAULT ((0)),
    [Original_Setup_Date] [date] NULL,
    [Is_Volume_Based_Rebate] [bit] NULL,
    [Is_Auto_Send_Invoice] [bit] NOT NULL CONSTRAINT [DF_Cl_Client_Is_Auto_Send_Invoice] DEFAULT ((0)),
    [Auto_Invoice_Report_Group_Id] [INT] NULL,
	--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
	[Is_OT_Across_Projects] [BIT]  NULL CONSTRAINT [DF_Cl_Client_Is_OT_Across_Projects] DEFAULT ((0)),
	[Is_Enabled_For_Automation] [bit] NULL,
	[Project_Category_Id] [tinyint] NULL,
	[Is_AICP_401K] [BIT] NOT NULL CONSTRAINT [DF_Cl_Client_Is_AICP_401K] DEFAULT((0)),
	[Is_Use_Nondiscretionary_Paycodes] [BIT] NOT NULL CONSTRAINT [DF_Cl_Client_Is_Use_Nondiscretionary_Paycodes] DEFAULT((1)),
	[Is_Sage_Export] BIT NOT NULL CONSTRAINT [DF_Cl_Client_Is_Sage_Export] DEFAULT((0)),
	[Is_Pay_Sheet_Per_Timecard] [bit] NULL CONSTRAINT [DF_Cl_Client_Is_Pay_Sheet_Per_Timecard] DEFAULT ((1))
 CONSTRAINT [PK_Cl_Client] PRIMARY KEY CLUSTERED 
(
	[Client_Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[cl_client] )
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Am_Customer_Num] ON [CapsPay].[Cl_Client] ([Am_Customer_Num]) INCLUDE ([Client_Id], [Client_Name], [Client_Parent_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Deleted_Updated_On] ON [CapsPay].[Cl_Client] (  Is_Deleted ASC  , Updated_On ASC  )   WITH (  PAD_INDEX = OFF ,FILLFACTOR = 90   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = OFF , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON  ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Client_Billing_Pool_Id] ON [CapsPay].[Cl_Client] ([Client_Billing_Pool_Id]) INCLUDE ([Client_Id], [Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Client_Billing_Pool_Id_Client_Id] ON [CapsPay].[Cl_Client] ([Client_Billing_Pool_Id], [Client_Id]) INCLUDE ([Update_Count], [Updated_By], [Updated_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Client_Name] ON [CapsPay].[Cl_Client] ([Client_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Eor_Id_Client_Billing_Pool_Id_Is_Deleted] ON [CapsPay].[Cl_Client] ([Eor_Id], [Client_Billing_Pool_Id], [Is_Deleted]) INCLUDE ([Tracking_Key_Set_Id], [Am_Customer_Num], [Client_Id], [Client_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Eor_Id_Is_Active] ON [CapsPay].[Cl_Client] ([Eor_Id], [Is_Active]) INCLUDE ([Client_Parent_Id], [Is_Deleted], [Client_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Eor_Id_Is_Deleted_Client_Billing_Pool_Id] ON [CapsPay].[Cl_Client] ([Eor_Id], [Is_Deleted], [Client_Billing_Pool_Id]) INCLUDE ([Am_Customer_Num], [Client_Id], [Client_Name], [Tracking_Key_Set_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Eor_Id_Is_Deleted_Department_Id] ON [CapsPay].[Cl_Client] ([Eor_Id], [Is_Deleted], [Department_Id]) INCLUDE ([Am_Customer_Num], [Check_Stub_Detail], [Client_Billing_Pool_Id], [User_Id_Prefix], [Wc_Group_Id], [Wcomp_Type_Code], [Start_Of_Work_Period], [Time_Card_Sow], [Tracking_Key_Set_Id], [Update_Count], [Updated_By], [Updated_On], [Max_Invoice_Amt], [Producers_Week_Sow], [Product_Line_Id], [Project_Special_Rule_Id], [Report_Group_Id], [Start_Of_Producers_Week], [Is_Send_Check_To_Client], [Is_Sick_Time_Accrual], [Is_Unlock_Comm_Occ_Pay_Rates], [Is_Use_Costcode_Mapping], [Is_Wage_Base_Per_Client], [Is_Waive_Mp], [Is_Force_No_Fringe_Calc], [Is_Force_Sui_On_Res], [Is_Force_Wc_On_Res], [Is_Hide_Gross_From_Project_User], [Is_No_Bill_Futa_Cr], [Is_No_Billing_Cutoffs], [Is_Active], [Is_Allow_Client_Use], [Is_Allow_Employee_Punches], [Is_Auto_Timecard_Refresh], [Is_Calc_Taxes], [Is_Egnyte], [External_Client_Id], [External_Client_Id_Len], [Fein_Number], [Has_Outstanding_Balance], [Home_Venue], [Ignore_Premium_Ot], [Client_Type_Id], [Cost_Group_Id], [Created_On], [Credit_Limit], [Credit_Terms], [Disk_Format_Id], [Client_Coordinator_Email], [Client_Id], [Client_Name], [Client_Parent_Id], [Client_Prod_Id], [Client_R10_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Fein_Number] ON [CapsPay].[Cl_Client] ([Fein_Number]) INCLUDE ([Is_Deleted], [Client_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Allow_Client_Use] ON [CapsPay].[Cl_Client] ([Is_Allow_Client_Use]) INCLUDE ([Client_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Deleted] ON [CapsPay].[Cl_Client] ([Is_Deleted]) INCLUDE ([Am_Customer_Num], [Client_Id], [Client_Name], [Client_Parent_Id], [Eor_Id], [Report_Group_Id], [Time_Card_Sow], [Client_Sick_Time_Pool_Id],[Is_AICP_401K]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Deleted_CC_ProdCo] ON [CapsPay].[Cl_Client] ([Is_Deleted], [CC_ProdCo]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Deleted_Client_Type_Id] ON [CapsPay].[Cl_Client] ([Is_Deleted], [Client_Type_Id]) INCLUDE ([Client_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Deleted_Cost_Group_Id] ON [CapsPay].[Cl_Client] ([Is_Deleted], [Cost_Group_Id]) INCLUDE ([Tracking_Key_Set_Id], [Client_Id], [Client_Type_Id], [Eor_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Deleted_Fein_Number] ON [CapsPay].[Cl_Client] ([Is_Deleted], [Fein_Number]) INCLUDE ([Client_Name]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Client_Type_Id_Client_Id] on [Capspay].[Cl_client] ([Client_Type_Id],[Client_Id])  INCLUDE ([Tracking_Key_Set_id], [Eor_id], [Client_Parent_Id], [Client_Billing_Pool_Id]) with (sort_in_tempdb = on, online = off, drop_existing = off) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_CL_Client_Client_Parent_Id_Is_Deleted] ON [CapsPay].[Cl_Client] ([Client_Parent_Id], [Is_Deleted]) INCLUDE ([Parent_Client_Org_Id],[Update_Count],[Updated_On]) WITH (sort_in_tempdb = on, online = on) on [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Eor_Id_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Client] ([Eor_Id],[Is_Active],[Is_Deleted]) INCLUDE ([ACH_Debit_Consolidate_To_One_Transaction],[ACH_Debit_Special_Requirements],[Am_Customer_Num],[Client_Name],[Client_Type_Id],[Disk_Format_Id],[Ignore_Premium_Ot],[Is_Allow_Special_Character_TK_Values],[Is_Enabled_For_Automation],[Is_Sick_Time_Accrual],[Is_Studio_Plus_Folder_Created],[Project_Category_Id],[Report_Group_Id],[Tracking_Key_Set_Id],[User_Id_Prefix]) WITH ( PAD_INDEX = OFF ,FILLFACTOR = 70   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = ON , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Eor_Id_Is_Deleted] ON [CapsPay].[Cl_Client] ([Eor_Id], [Is_Deleted]) INCLUDE ([Am_Customer_Num], [Check_Stub_Detail], [Client_Billing_Pool_Id], [Client_Coordinator_Email], [Is_Use_Nondiscretionary_Paycodes], [User_Id_Prefix],[Wc_Group_Id], [Wcomp_Type_Code], [Start_Of_Work_Period], [Time_Card_Sow], [Tracking_Key_Set_Id], [Update_Count], [Updated_By], [Updated_On], [Max_Invoice_Amt],[Producers_Week_Sow], [Product_Line_Id], [Project_Special_Rule_Id], [Report_Group_Id], [Start_Of_Producers_Week], [Is_Send_Check_To_Client], [Is_Sick_Time_Accrual], [Is_Unlock_Comm_Occ_Pay_Rates],[Is_Use_Costcode_Mapping], [Is_Wage_Base_Per_Client], [Is_Waive_Mp], [Is_Force_No_Fringe_Calc], [Is_Force_Sui_On_Res], [Is_Force_Wc_On_Res], [Is_Hide_Gross_From_Project_User], [Is_No_Bill_Futa_Cr],[Is_No_Billing_Cutoffs], [Is_Active], [Is_Allow_Client_Use], [Is_Allow_Employee_Punches], [Is_Auto_Timecard_Refresh], [Is_Calc_Taxes], [Is_Egnyte], [External_Client_Id], [External_Client_Id_Len], [Fein_Number],[Has_Outstanding_Balance], [Home_Venue], [Ignore_Premium_Ot], [Cost_Group_Id], [Created_On], [Credit_Limit], [Credit_Terms], [Department_Id], [Disk_Format_Id], [Client_Name], [Client_Parent_Id],[Client_Prod_Id], [Client_R10_Id], [Client_Type_Id], [Is_AICP_401K])   WITH (  PAD_INDEX = OFF ,FILLFACTOR = 70   ,SORT_IN_TEMPDB = ON , IGNORE_DUP_KEY = OFF , STATISTICS_NORECOMPUTE = OFF , ONLINE = ON , ALLOW_ROW_LOCKS = ON , ALLOW_PAGE_LOCKS = ON ) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Is_Deleted_Client_Sick_Time_Pool_Id ON [CapsPay].[Cl_Client] ([Is_Deleted],[Client_Sick_Time_Pool_Id])INCLUDE ([Am_Customer_Num]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Client_Parent_Id_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Client] ([Is_Deleted], [Client_Parent_Id], [Is_Active]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO 
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Active_Is_Deleted] ON [CapsPay].[Cl_Client] ([Is_Active], [Is_Deleted]) INCLUDE ([Eor_Id], [Am_Customer_Num], [CC_ProdCo], [Credit_Terms], [Client_Billing_Pool_Id], [Client_Parent_Id], [Client_Name], [Product_Line_Id], [Client_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO 
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Is_Active_Product_Line_Id_Is_Deleted] ON [CapsPay].[Cl_Client] ([Is_Deleted], [Is_Active], [Product_Line_Id]) INCLUDE ([Client_Name], [Client_Parent_Id], [Credit_Terms], [CC_ProdCo], [Am_Customer_Num], [Eor_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO 
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Client_Billing_Pool_Id_Cl_Client_Billing_Pool] FOREIGN KEY ([Client_Billing_Pool_Id]) REFERENCES [CapsPay].[Cl_Client_Billing_Pool] ([Client_Billing_Pool_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Client_Parent_Id_Cl_Client] FOREIGN KEY ([Client_Parent_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Client_Sick_Time_Pool_Id_Cl_Client_Sick_Time_Pool] FOREIGN KEY ([Client_Sick_Time_Pool_Id]) REFERENCES [CapsPay].[Cl_Client_Sick_Time_Pool] ([Client_Sick_Time_Pool_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Client_Type_Id_Cl_Client_Type] FOREIGN KEY ([Client_Type_Id]) REFERENCES [CapsPay].[Cl_Client_Type] ([Client_Type_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Cost_Group_Id_Cc_Cost_Group] FOREIGN KEY ([Cost_Group_Id]) REFERENCES [CapsPay].[Cc_Cost_Group] ([Cost_Group_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Department_Id_Cl_Department] FOREIGN KEY ([Department_Id]) REFERENCES [CapsPay].[Cl_Department] ([Department_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Disk_Format_Id_Ax_Disk_Format] FOREIGN KEY ([Disk_Format_Id]) REFERENCES [CapsPay].[Ax_Disk_Format] ([Disk_Format_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Product_Line_Id_Ax_Product_Line] FOREIGN KEY ([Product_Line_Id]) REFERENCES [CapsPay].[Ax_Product_Line] ([Product_Line_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Project_Special_Rule_Id_Cl_Project_Special_Rule] FOREIGN KEY ([Project_Special_Rule_Id]) REFERENCES [CapsPay].[Cl_Project_Special_Rule] ([Project_Special_Rule_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Report_Group_Id_Rp_Report_Group] FOREIGN KEY ([Report_Group_Id]) REFERENCES [CapsPay].[Rp_Report_Group] ([Report_Group_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Tracking_Key_Set_Id_Su_Tracking_Key_Set] FOREIGN KEY ([Tracking_Key_Set_Id]) REFERENCES [CapsPay].[Su_Tracking_Key_Set] ([Tracking_Key_Set_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Wc_Group_Id_Cf_Wc_Group] FOREIGN KEY ([Wc_Group_Id]) REFERENCES [CapsPay].[Cf_Wc_Group] ([Wc_Group_Id])
GO 
