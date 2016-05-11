CREATE TABLE [CapsPay].[cf_wc_state]
(
[Wc_State_Id] [int] NOT NULL IDENTITY(21672, 1),
[Wc_Group_Id] [int] NULL,
[Wc_Code_Id] [smallint] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Effective_Date] [date] NULL,
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Based_On_Hours] [bit] NULL,
[Is_Exclude_Corp] [bit] NULL,
[Rate] [decimal] (16, 6) NULL,
[Limit] [decimal] (16, 4) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Employee_Workers_Comp] [bit] NULL,
[sub_wc_code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Is_Deleted] ON [CapsPay].[cf_wc_state] ([Is_Deleted]) INCLUDE ([Effective_Date], [Rate], [State], [Wc_Code_Id], [Wc_Group_Id])
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Is_Employee_Workers_Comp] ON [CapsPay].[cf_wc_state] ([Is_Employee_Workers_Comp]) INCLUDE ([Effective_Date], [State], [Wc_Code_Id], [Wc_Group_Id])
GO
CREATE NONCLUSTERED INDEX [Ix_cf_wc_state_wc_code_id] ON [CapsPay].[cf_wc_state] ([Wc_Code_Id]) INCLUDE ([Effective_Date], [Is_Based_On_Hours], [Is_Deleted], [Is_Employee_Workers_Comp], [Is_Exclude_Corp], [Rate], [State], [sub_wc_code], [Updated_On], [Wc_Group_Id], [Wc_State_Id])
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Wc_Group_Id_Is_Deleted] ON [CapsPay].[cf_wc_state] ([Wc_Group_Id], [Is_Deleted]) INCLUDE ([Is_Based_On_Hours], [Is_Employee_Workers_Comp], [Is_Exclude_Corp], [Limit], [Rate], [State], [Wc_Code_Id], [Wc_State_Id])
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Wc_Group_Id_Is_Employee_Workers_Comp_Effective_Date] ON [CapsPay].[cf_wc_state] ([Wc_Group_Id], [Is_Employee_Workers_Comp], [Effective_Date]) INCLUDE ([State], [Wc_Code_Id])
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Wc_Group_Id_State_Is_Deleted] ON [CapsPay].[cf_wc_state] ([Wc_Group_Id], [State], [Is_Deleted])
GO
CREATE NONCLUSTERED INDEX [IX_cf_wc_state_Wc_State_Id] ON [CapsPay].[cf_wc_state] ([Wc_State_Id])
GO
