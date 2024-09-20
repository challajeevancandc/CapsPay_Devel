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
    [Test_pipeline] [BIT] NULL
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
CREATE NONCLUSTERED INDEX IX_Eo_Eor_Employee_Pay_Sheet_W4_State_Pay_sheet_id_Is_Deleted ON [CapsPay].[Eo_Eor_Employee_Pay_Sheet_W4_State] ([Pay_sheet_id],[Is_Deleted]) INCLUDE ([Eor_Employee_W4_State_Id],[Eor_Employee_Id],[Internal_Param_Name],[Effective_Date]) ON [PRIMARY]
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Pay_Sheet_W4_State]  WITH NOCHECK ADD  CONSTRAINT [FK_Eo_Eor_Employee_Pay_Sheet_W4_State_Eor_Employee_W4_State_Id_Eo_Eor_Employee_W4_State] FOREIGN KEY([Eor_Employee_W4_State_Id])
REFERENCES [CapsPay].[Eo_Eor_Employee_W4_State] ([Eor_Employee_W4_State_Id])
GO

ALTER TABLE [CapsPay].[Eo_Eor_Employee_Pay_Sheet_W4_State] CHECK CONSTRAINT [FK_Eo_Eor_Employee_Pay_Sheet_W4_State_Eor_Employee_W4_State_Id_Eo_Eor_Employee_W4_State]
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Employee_Pay_Sheet_W4_State]
ON [CapsPay].[Eo_Eor_Employee_Pay_Sheet_W4_State]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Employee_Pay_Sheet_W4_State
    (
        Eor_Employee_Pay_Sheet_W4__Id,
        Eor_Employee_W4_State_Id,
        Pay_sheet_id,
        Eor_Employee_Id,
        State,
        Effective_Date,
        Internal_Param_Name,
        Value,
        Is_Deleted,
        Is_Current_State_W4,
        Test_pipeline
    )
    SELECT dd.Eor_Employee_Pay_Sheet_W4__Id,
           dd.Eor_Employee_W4_State_Id,
           dd.Pay_sheet_id,
           dd.Eor_Employee_Id,
           dd.State,
           dd.Effective_Date,
           dd.Internal_Param_Name,
           dd.Value,
           dd.Is_Deleted,
           dd.Is_Current_State_W4,
           dd.Test_pipeline
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Employee_Pay_Sheet_W4__Id = dd.Eor_Employee_Pay_Sheet_W4__Id
    WHERE (
              ISNULL(id.Eor_Employee_W4_State_Id, 0) != ISNULL(dd.Eor_Employee_W4_State_Id, 0)
              OR ISNULL(id.Pay_sheet_id, 0) != ISNULL(dd.Pay_sheet_id, 0)
              OR ISNULL(id.Eor_Employee_Id, 0) != ISNULL(dd.Eor_Employee_Id, 0)
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Internal_Param_Name, '') != ISNULL(dd.Internal_Param_Name, '')
              OR ISNULL(id.Value, '') != ISNULL(dd.Value, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Is_Current_State_W4, 0) != ISNULL(dd.Is_Current_State_W4, 0)
              OR ISNULL(id.Test_pipeline, 0) != ISNULL(dd.Test_pipeline, 0)
          );
END;

GO

