CREATE TABLE [CapsPay].[Pr_Tax_States_Non_Res_Cert]
(
[Tax_State_Non_Res_Cert_Id] [smallint] NOT NULL IDENTITY(120, 1) NOT FOR REPLICATION,
[Work_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Res_State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Tax_States_Non_Res_Cert_Is_Deleted] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Tax_States_Non_Res_Cert] PRIMARY KEY CLUSTERED
(
	[Tax_State_Non_Res_Cert_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Tax_States_Non_Res_Cert])
--)
--GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Pr_Tax_States_Non_Res_Cert]
ON [CapsPay].[Pr_Tax_States_Non_Res_Cert]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Pr_Tax_States_Non_Res_Cert
    (
        Tax_State_Non_Res_Cert_Id,
        Work_State,
        Res_State,
        Is_Deleted,
        Updated_On,
        Updated_By
    )
    SELECT dd.Tax_State_Non_Res_Cert_Id,
           dd.Work_State,
           dd.Res_State,
           dd.Is_Deleted,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Tax_State_Non_Res_Cert_Id = dd.Tax_State_Non_Res_Cert_Id
    WHERE (
              ISNULL(id.Work_State, '') != ISNULL(dd.Work_State, '')
              OR ISNULL(id.Res_State, '') != ISNULL(dd.Res_State, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;
GO