CREATE TABLE [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping](
	[Wc_Occ_Code_Department_Mapping_Id] [bigint] IDENTITY(1,1) NOT FOR REPLICATION NOT NULL,
	[Occ_Code] [varchar](20) NULL,
	[Description] [varchar] (255) NULL,
	[Wc_Department_Type_Id] [bigint] NULL,
	[Is_Deleted] [bit] NULL,
	[Update_Count] [int] NULL,
	[Created_On] [datetime] NULL,
	[Updated_On] [datetime] NULL,
	[Updated_By] [int] NULL
	--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Cf_Wc_Occ_Code_Department_Mapping] PRIMARY KEY CLUSTERED
(
	[Wc_Occ_Code_Department_Mapping_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Wc_Occ_Code_Department_Mapping])
--)
--GO
CREATE NONCLUSTERED INDEX IX_Cf_Wc_Occ_Code_Department_Mapping ON [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping] ([Occ_Code], [Wc_Department_Type_Id], [Is_Deleted]);
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cf_Wc_Occ_Code_Department_Mapping]
ON [CapsPay].[Cf_Wc_Occ_Code_Department_Mapping]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cf_Wc_Occ_Code_Department_Mapping
    (
        Wc_Occ_Code_Department_Mapping_Id,
        Occ_Code,
        Description,
        Wc_Department_Type_Id,
        Is_Deleted,
        Update_Count,
        Created_On,
        Updated_On,
        Updated_By
    )
    SELECT dd.Wc_Occ_Code_Department_Mapping_Id,
           dd.Occ_Code,
           dd.Description,
           dd.Wc_Department_Type_Id,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Created_On,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Wc_Occ_Code_Department_Mapping_Id = dd.Wc_Occ_Code_Department_Mapping_Id
    WHERE (
              ISNULL(id.Occ_Code, '') != ISNULL(dd.Occ_Code, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Wc_Department_Type_Id, 0) != ISNULL(dd.Wc_Department_Type_Id, 0)
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              
          );
END;
GO


