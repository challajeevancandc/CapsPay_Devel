CREATE TABLE [CapsPay].[Ax_Union_Local]
(
[Union_Local_Id] [INT] NOT NULL IDENTITY(1020, 1) NOT FOR REPLICATION,
[Union_Id] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [VARCHAR] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Parent_Union] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Non_Union] [BIT] NULL CONSTRAINT [DF_Ax_Union_Local_Is_Non_Union] DEFAULT ((0)),
[Is_Allow_Ot_Premium] [BIT] NULL CONSTRAINT [DF_Ax_Union_Local_Is_Allow_Ot_Premium] DEFAULT ((0)),
[Addr_Line_1] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [VARCHAR] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [VARCHAR] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [VARCHAR] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone1] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone2] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fax] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [VARCHAR] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [BIT] NULL,
[Update_Count] [INT] NULL,
[Updated_On] [DATETIME] NULL,
[Updated_By] [INT] NULL,
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Use_Nondiscretionary_Paycodes] [BIT] NOT NULL CONSTRAINT [DF_Ax_Union_Local_Is_Use_Nondiscretionary_Paycodes] DEFAULT((0))
 CONSTRAINT [PK_Ax_Union_Local] PRIMARY KEY CLUSTERED 
(
	[Union_Local_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Union_Local] )
--)
--GO


SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Ax_Union_Local]
ON [CapsPay].[Ax_Union_Local]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Ax_Union_Local
    (
        Union_Local_Id,
        Union_Id,
        Description,
        Parent_Union,
        Is_Non_Union,
        Is_Allow_Ot_Premium,
        Addr_Line_1,
        Addr_Line_2,
        City,
        State,
        Zip,
        Country,
        Phone1,
        Phone2,
        Fax,
        Email,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Is_Use_Nondiscretionary_Paycodes
    )
    SELECT dd.Union_Local_Id,
           dd.Union_Id,
           dd.Description,
           dd.Parent_Union,
           dd.Is_Non_Union,
           dd.Is_Allow_Ot_Premium,
           dd.Addr_Line_1,
           dd.Addr_Line_2,
           dd.City,
           dd.State,
           dd.Zip,
           dd.Country,
           dd.Phone1,
           dd.Phone2,
           dd.Fax,
           dd.Email,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Is_Use_Nondiscretionary_Paycodes
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Union_Local_Id = dd.Union_Local_Id
    WHERE (
              ISNULL(id.Union_Id, '') != ISNULL(dd.Union_Id, '')
              OR ISNULL(id.Description, '') != ISNULL(dd.Description, '')
              OR ISNULL(id.Parent_Union, '') != ISNULL(dd.Parent_Union, '')
              OR ISNULL(id.Is_Non_Union, 0) != ISNULL(dd.Is_Non_Union, 0)
              OR ISNULL(id.Is_Allow_Ot_Premium, 0) != ISNULL(dd.Is_Allow_Ot_Premium, 0)
              OR ISNULL(id.Addr_Line_1, '') != ISNULL(dd.Addr_Line_1, '')
              OR ISNULL(id.Addr_Line_2, '') != ISNULL(dd.Addr_Line_2, '')
              OR ISNULL(id.City, '') != ISNULL(dd.City, '')
              OR ISNULL(id.State, '') != ISNULL(dd.State, '')
              OR ISNULL(id.Zip, '') != ISNULL(dd.Zip, '')
              OR ISNULL(id.Country, '') != ISNULL(dd.Country, '')
              OR ISNULL(id.Phone1, '') != ISNULL(dd.Phone1, '')
              OR ISNULL(id.Phone2, '') != ISNULL(dd.Phone2, '')
              OR ISNULL(id.Fax, '') != ISNULL(dd.Fax, '')
              OR ISNULL(id.Email, '') != ISNULL(dd.Email, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Is_Use_Nondiscretionary_Paycodes, 0) != ISNULL(dd.Is_Use_Nondiscretionary_Paycodes, 0)
             
          );
END;
GO