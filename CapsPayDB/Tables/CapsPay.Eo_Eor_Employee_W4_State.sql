CREATE TABLE [CapsPay].[Eo_Eor_Employee_W4_State]
(
[Eor_Employee_W4_State_Id] [bigint] NOT NULL IDENTITY(802670, 1) NOT FOR REPLICATION,
[Eor_Employee_Id] [int] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Effective_Date] [datetime] NULL,
[Internal_Param_Name] [varchar] (128) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Value] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_State_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_State_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Current_State_W4] [bit] NOT NULL CONSTRAINT [DF_Eo_Eor_Employee_W4_State_Is_Current_State_W4] DEFAULT ((0)),
[Last_Payroll_Input_Id] [bigint] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_W4_State] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_W4_State_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_W4_State] )
)
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_W4_State] ADD CONSTRAINT [PK_Eo_Eor_Employee_W4_State] PRIMARY KEY CLUSTERED  ([Eor_Employee_W4_State_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX ix_Eo_Eor_Employee_W4_State_Internal_Param_Name_Value_Is_Deleted ON CapsPay.Eo_Eor_Employee_W4_State ( Internal_Param_Name ASC  , Value ASC  , Is_Deleted ASC )   INCLUDE ( Eor_Employee_Id , State)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_State_Effective_Date_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_W4_State] ([Effective_Date], [Is_Deleted], [State], [Internal_Param_Name], [Value]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_State_Eor_Employee_Id_Is_Deleted_Internal_Param_Name] ON [CapsPay].[Eo_Eor_Employee_W4_State] ([Eor_Employee_Id], [Is_Deleted], [Internal_Param_Name]) INCLUDE ([Effective_Date], [State], [Value]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_State_Is_Deleted] ON [CapsPay].[Eo_Eor_Employee_W4_State] ([Is_Deleted]) INCLUDE ([Effective_Date], [Eor_Employee_Id], [State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_State_Is_Deleted_Internal_Param_Name] ON [CapsPay].[Eo_Eor_Employee_W4_State] ([Is_Deleted], [Internal_Param_Name]) INCLUDE ([Effective_Date], [Eor_Employee_Id], [Value]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Employee_W4_State_State] ON [CapsPay].[Eo_Eor_Employee_W4_State] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_eo_eor_employee_w4_state_state_internal_param_name_value_is_deleted] ON [CapsPay].[Eo_Eor_Employee_W4_State] ([State], [Internal_Param_Name], [Value], [Is_Deleted]) INCLUDE ([Eor_Employee_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_W4_State] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_W4_State_Eor_Employee_Id_Eo_Eor_Employee] FOREIGN KEY ([Eor_Employee_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee] ([Eor_Employee_Id])
GO
