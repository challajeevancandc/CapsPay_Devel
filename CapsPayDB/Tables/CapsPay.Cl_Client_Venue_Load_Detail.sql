CREATE TABLE [CapsPay].[Cl_Client_Venue_Load_Detail]
(
[Client_Venue_Load_Date_Id] [smallint] NOT NULL IDENTITY(30, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Load_Date] [date] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Venue_Load_Detail] PRIMARY KEY CLUSTERED 
(
	[Client_Venue_Load_Date_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Venue_Load_Detail] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Client_Venue_Load_Detail] ADD CONSTRAINT [PK_Cl_Client_Venue_Load_Detail] PRIMARY KEY CLUSTERED  ([Client_Venue_Load_Date_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Cl_Client_Venue_Load_Detail] WITH NOCHECK ADD CONSTRAINT [FK_cl_client_venue_load_detail_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Cl_Client_Venue_Load_Detail]
ON [CapsPay].[Cl_Client_Venue_Load_Detail]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Cl_Client_Venue_Load_Detail
    (
        Client_Venue_Load_Date_Id,
        Client_Id,
        Load_Date,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By
    )
    SELECT dd.Client_Venue_Load_Date_Id,
           dd.Client_Id,
           dd.Load_Date,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Client_Venue_Load_Date_Id = dd.Client_Venue_Load_Date_Id
    WHERE (
              ISNULL(id.Client_Id, 0) != ISNULL(dd.Client_Id, 0)
              OR ISNULL(id.Load_Date, '') != ISNULL(dd.Load_Date, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
          );
END;

GO