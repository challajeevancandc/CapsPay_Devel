CREATE TABLE [CapsPay].[Cl_Client_Benefit_Grp]
(
[Client_Benefit_Grp_Id] [int] NOT NULL IDENTITY(2070, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Benefit_Group_Id] [tinyint] NULL,
[Benefit_Grp_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Benefit_Grp_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Benefit_Grp_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Benefit_Grp] PRIMARY KEY CLUSTERED 
(
	[Client_Benefit_Grp_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Benefit_Grp] )
--)
--GO
ALTER TABLE [CapsPay].[Cl_Client_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Benefit_Grp_Benefit_Group_Id_Cc_Benefit_Group] FOREIGN KEY ([Benefit_Group_Id]) REFERENCES [CapsPay].[Cc_Benefit_Group] ([Benefit_Group_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Benefit_Grp] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Benefit_Grp_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER CapsPay.utrig_Cl_Client_Benefit_Grp
ON CapsPay.Cl_Client_Benefit_Grp
AFTER UPDATE
AS
BEGIN
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Benefit_Grp
    (
        Client_Benefit_Grp_Id,
        Client_Id,
        Benefit_Group_Id,
        Benefit_Grp_Id,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
        --Valid_From,
        --Valid_To
    )
    SELECT dd.Client_Benefit_Grp_Id,
           dd.Client_Id,
           dd.Benefit_Group_Id,
           dd.Benefit_Grp_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
           --dd.Valid_From,
           --dd.Valid_To
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Benefit_Grp_Id = dd.Client_Benefit_Grp_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Benefit_Group_Id, 0) != ISNULL(dd.Benefit_Group_Id, 0)
              OR ISNULL(id.Benefit_Grp_Id, '') != ISNULL(dd.Benefit_Grp_Id, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
             
          );
END;
GO
