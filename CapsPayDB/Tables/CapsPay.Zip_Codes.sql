CREATE TABLE [CapsPay].[Zip_Codes]
(
[Zip_Code_Id] [smallint] NOT NULL IDENTITY(1,1) NOT FOR REPLICATION,
[Zip_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Location_Id] [smallint] NOT NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Zip_Codes_Is_Deleted] DEFAULT ((0)),
[Created_On] [datetime] NOT NULL CONSTRAINT [DF_Zip_Codes_Created_On] DEFAULT ((GETDATE())),
[Created_By] [int] NOT NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
CONSTRAINT [PK_Zip_Codes] PRIMARY KEY CLUSTERED
(
	[Zip_Code_Id] ASC
)
) ON [PRIMARY]

ALTER TABLE [CapsPay].[Zip_Codes] WITH NOCHECK ADD CONSTRAINT [FK_Zip_Codes_Location_Id_Su_Location] FOREIGN KEY ([Location_Id]) REFERENCES [CapsPay].[Su_Location] ([Location_Id])

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Zip_Codes]
ON [CapsPay].[Zip_Codes]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Zip_Codes (Zip_Code_Id,
														 Zip_Code,
														 Location_Id,
														 Is_Deleted, 
														 Created_On,
														 Created_By,
														 Update_Count,
														 Updated_On, 
														 Updated_By)
    SELECT      dd.Zip_Code_Id,
				dd.Zip_Code,
				dd.Location_Id,
				dd.Is_Deleted, 
				dd.Created_On,
				dd.Created_By,
				dd.Update_Count,
				dd.Updated_On, 
				dd.Updated_By				
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Zip_Code_Id = dd.Zip_Code_Id
     WHERE      (   ISNULL(id.Zip_Code, '') != ISNULL(dd.Zip_Code, '')
			   OR   ISNULL(id.Location_Id, 0) != ISNULL(dd.Location_Id, 0)
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
			   OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
			   OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0));
END;
GO