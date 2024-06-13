CREATE TABLE [CapsPay].[Cl_Project_Payfreq_Override]
(
[Project_Payfreq_Override_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Project_Id] [int] NULL,
[Pay_Freq] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Project_Payfreq_Override_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Project_Payfreq_Override] PRIMARY KEY CLUSTERED 
(
	[Project_Payfreq_Override_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Project_Payfreq_Override] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Project_Payfreq_Override] ADD CONSTRAINT [PK_Cl_Project_Payfreq_Override] PRIMARY KEY CLUSTERED  ([Project_Payfreq_Override_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Cl_Project_Payfreq_Override] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Project_Payfreq_Override_Project_Id_Cl_Project] FOREIGN KEY ([Project_Id]) REFERENCES [CapsPay].[Cl_Project] ([Project_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Project_Payfreq_Override]
ON [CapsPay].[Cl_Project_Payfreq_Override]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Project_Payfreq_Override
    (
        Project_Payfreq_Override_Id,
        Project_Id,
        Pay_Freq,
        Is_Deleted,
        Created_On,
        Created_By,
        Updated_On,
        Updated_By
    )
    SELECT dd.Project_Payfreq_Override_Id,
           dd.Project_Id,
           dd.Pay_Freq,
           dd.Is_Deleted,
           dd.Created_On,
           dd.Created_By,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Project_Payfreq_Override_Id = dd.Project_Payfreq_Override_Id
    WHERE (
              ISNULL(id.Project_Id, 0) != ISNULL(dd.Project_Id, 0)
              OR ISNULL(id.Pay_Freq, '') != ISNULL(dd.Pay_Freq, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO