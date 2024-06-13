CREATE TABLE [CapsPay].[Aa_Eor_State]
(
[Eor_Id] [tinyint] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Employer_State_Id_Number] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State_Unemployment_Number] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Accountmate_Db] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Aa_Eor_State_Id] [smallint] NOT NULL IDENTITY(105, 1) NOT FOR REPLICATION
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Eor_State] PRIMARY KEY CLUSTERED 
(
	[Aa_Eor_State_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Eor_State] )
--)
--GO
ALTER TABLE [CapsPay].[Aa_Eor_State] WITH NOCHECK ADD CONSTRAINT [FK_Aa_Eor_State_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Aa_Eor_State]
ON [CapsPay].[Aa_Eor_State]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Caps_Pay_Payroll_History.HIST.Aa_Eor_State
    (
        Eor_Id,
        State,
        Employer_State_Id_Number,
        State_Unemployment_Number,
        Accountmate_Db,
        Aa_Eor_State_Id
    )
    SELECT dd.Eor_Id,
           dd.State,
           dd.Employer_State_Id_Number,
           dd.State_Unemployment_Number,
           dd.Accountmate_Db,
           dd.Aa_Eor_State_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Aa_Eor_State_Id = dd.Aa_Eor_State_Id
    WHERE (
              ISNULL(id.Eor_Id, 0) != ISNULL(dd.Eor_Id, 0)
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Employer_State_Id_Number, '') != ISNULL(dd.Employer_State_Id_Number, '')
              OR ISNULL(id.State_Unemployment_Number, '') != ISNULL(dd.State_Unemployment_Number, '')
              OR ISNULL(id.Accountmate_Db, '') != ISNULL(dd.Accountmate_Db, '')
          );
END;
GO