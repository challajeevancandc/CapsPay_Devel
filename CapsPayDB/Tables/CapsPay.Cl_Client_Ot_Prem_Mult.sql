CREATE TABLE [CapsPay].[Cl_Client_Ot_Prem_Mult]
(
[Client_Ot_Prem_Mult_Id] [smallint] NOT NULL IDENTITY(27, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Ot_Premium_Based_On] [int] NULL,
[G_Mult] [int] NULL,
[Ot_Prem_Mult] [int] NULL,
[Ot_Prem_Mult_Dec] [decimal] (9, 6) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Ot_Prem_Mult] PRIMARY KEY CLUSTERED 
(
	[Client_Ot_Prem_Mult_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Ot_Prem_Mult] )
--)
--GO
ALTER TABLE [CapsPay].[Cl_Client_Ot_Prem_Mult] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Ot_Prem_Mult_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Ot_Prem_Mult]
ON [CapsPay].[Cl_Client_Ot_Prem_Mult]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Ot_Prem_Mult
    (
        Client_Ot_Prem_Mult_Id,
        Client_Id,
        Ot_Premium_Based_On,
        G_Mult,
        Ot_Prem_Mult,
        Ot_Prem_Mult_Dec,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Client_Ot_Prem_Mult_Id,
           dd.Client_Id,
           dd.Ot_Premium_Based_On,
           dd.G_Mult,
           dd.Ot_Prem_Mult,
           dd.Ot_Prem_Mult_Dec,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Ot_Prem_Mult_Id = dd.Client_Ot_Prem_Mult_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Ot_Premium_Based_On, 0) != ISNULL(dd.Ot_Premium_Based_On, 0)
              OR ISNULL(id.G_Mult, 0) != ISNULL(dd.G_Mult, 0)
              OR ISNULL(id.Ot_Prem_Mult, 0) != ISNULL(dd.Ot_Prem_Mult, 0)
              OR ISNULL(id.Ot_Prem_Mult_Dec, 0) != ISNULL(dd.Ot_Prem_Mult_Dec, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO
