CREATE TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp_State]
(
[Eor_Loan_Out_Corp_State_Id] [int] NOT NULL IDENTITY(4641, 1) NOT FOR REPLICATION,
[Eor_Loan_Out_Corp_Id] [int] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Registration_Id] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Status] [varchar] (3) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Eo_Eor_Loan_Out_Corp_State_Status] DEFAULT ('ACT'),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Last_Payroll_Input_Id] [bigint] NULL,
[EDD_Registration_Number] [varchar] (10) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Eo_Eor_Loan_Out_Corp_State] PRIMARY KEY CLUSTERED
(
	[Eor_Loan_Out_Corp_State_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Loan_Out_Corp_State])
--)
--GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Is_Deleted] ON [CapsPay].[Eo_Eor_Loan_Out_Corp_State] ([Eor_Loan_Out_Corp_Id], [Is_Deleted]) INCLUDE ([State], [Status]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Eo_Eor_Loan_Out_Corp_State_State] ON [CapsPay].[Eo_Eor_Loan_Out_Corp_State] ([State]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Eo_Eor_Loan_Out_Corp_State] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Loan_Out_Corp_State_Eor_Loan_Out_Corp_Id_Eo_Eor_Loan_Out_Corp] FOREIGN KEY ([Eor_Loan_Out_Corp_Id]) REFERENCES [CapsPay].[Eo_Eor_Loan_Out_Corp] ([Eor_Loan_Out_Corp_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Eo_Eor_Loan_Out_Corp_State]
ON [CapsPay].[Eo_Eor_Loan_Out_Corp_State]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Eo_Eor_Loan_Out_Corp_State
    (
        Eor_Loan_Out_Corp_State_Id,
        Eor_Loan_Out_Corp_Id,
        State,
        State_Registration_Id,
        Status,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Last_Payroll_Input_Id
    )
    SELECT dd.Eor_Loan_Out_Corp_State_Id,
           dd.Eor_Loan_Out_Corp_Id,
           dd.State,
           dd.State_Registration_Id,
           dd.Status,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Last_Payroll_Input_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Eor_Loan_Out_Corp_State_Id = dd.Eor_Loan_Out_Corp_State_Id
    WHERE (
              ISNULL(id.Eor_Loan_Out_Corp_Id, 0) != ISNULL(dd.Eor_Loan_Out_Corp_Id, 0)
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.State_Registration_Id, '') != ISNULL(dd.State_Registration_Id, '')
              OR ISNULL(id.Status, '') != ISNULL(dd.Status, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Last_Payroll_Input_Id, 0) != ISNULL(dd.Last_Payroll_Input_Id, 0)
          );
END;

GO
SET ANSI_NULLS ON;
GO