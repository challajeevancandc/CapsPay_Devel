CREATE TABLE [CapsPay].[Eo_Eor_Employee_Pay_Sheet_W4_State](
	[Eor_Employee_Pay_Sheet_W4__Id] [BIGINT] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Eor_Employee_W4_State_Id] [BIGINT] NULL,
	[Pay_sheet_id] [BIGINT] NULL,
	[Eor_Employee_Id] [INT] NULL,
	[State] [VARCHAR](2) NULL,
	[Effective_Date] [DATETIME] NULL,
	[Internal_Param_Name] [VARCHAR](128) NULL,
	[Value] [VARCHAR](20) NULL,
	[Is_Deleted] [BIT] NULL,
	[Is_Current_State_W4] [BIT] CONSTRAINT [DF_Eo_Eor_Employee_Pay_Sheet_W4_State_Is_Current_State_W4] DEFAULT NULL,
	[Exempt_Expiry_Date] [date] NULL,
 CONSTRAINT [PK_Eo_Eor_Employee_Pay_Sheet_W4_State] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Pay_Sheet_W4__Id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]

GO

SET ANSI_PADDING OFF
GO

CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Pay_Sheet_W4_State_Is_Deleted ON CapsPay.Eo_Eor_Employee_Pay_Sheet_W4_State (Is_Deleted) INCLUDE ( Effective_Date , Pay_sheet_id) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Pay_Sheet_W4_State_Pay_sheet_id_Is_Deleted ON [CapsPay].[Eo_Eor_Employee_Pay_Sheet_W4_State] ([Pay_sheet_id],[Is_Deleted]) INCLUDE ([Eor_Employee_W4_State_Id],[Eor_Employee_Id],[Internal_Param_Name]) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Pay_Sheet_W4_State]  WITH NOCHECK ADD  CONSTRAINT [FK_Eo_Eor_Employee_Pay_Sheet_W4_State_Eor_Employee_W4_State_Id_Eo_Eor_Employee_W4_State] FOREIGN KEY([Eor_Employee_W4_State_Id])
REFERENCES [CapsPay].[Eo_Eor_Employee_W4_State] ([Eor_Employee_W4_State_Id])
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Pay_Sheet_W4_State] CHECK CONSTRAINT [FK_Eo_Eor_Employee_Pay_Sheet_W4_State_Eor_Employee_W4_State_Id_Eo_Eor_Employee_W4_State]
GO


