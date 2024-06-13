CREATE TABLE [CapsPay].[Cl_Client_Prod_Job_Num]
(
[Client_Prod_Job_Num_Id] [int] NOT NULL IDENTITY(1840, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Prod_Job_Num] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (60) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Prod_Job_Num_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Prod_Job_Num_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Prod_Job_Num] PRIMARY KEY CLUSTERED 
(
	[Client_Prod_Job_Num_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Prod_Job_Num] )
--)
--GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Prod_Job_Num_Is_Deleted ON [CapsPay].[Cl_Client_Prod_Job_Num] ([Is_Deleted]) INCLUDE ([Client_Id],[Prod_Job_Num], [Description])
GO
CREATE NONCLUSTERED INDEX IX_Cl_Client_Prod_Job_Num_Client_Id_Is_Deleted ON [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Id],[Is_Deleted]) INCLUDE([Description], [Prod_Job_Num], [Updated_By])
GO
CREATE INDEX [IX_Cl_Client_Prod_Job_Num_Client_Id_Description_Is_Deleted] ON [CapsPay].[Cl_Client_Prod_Job_Num] ([Client_Id], [Description], [Is_Deleted]) ON [PRIMARY]
GO
CREATE INDEX [IX_Cl_Client_Prod_Job_Num_Prod_Job_Num] ON [CapsPay].[Cl_Client_Prod_Job_Num] ([Prod_Job_Num]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Prod_Job_Num] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Prod_Job_Num_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Prod_Job_Num]
ON [CapsPay].[Cl_Client_Prod_Job_Num]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Prod_Job_Num
    (
        Client_Prod_Job_Num_Id,
        Client_Id,
        Prod_Job_Num,
        Description,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Client_Prod_Job_Num_Id,
           dd.Client_Id,
           dd.Prod_Job_Num,
           dd.Description,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Prod_Job_Num_Id = dd.Client_Prod_Job_Num_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Prod_Job_Num, '') != ISNULL(dd.Prod_Job_Num, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO
