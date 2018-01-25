CREATE TABLE [CapsPay].[Cl_Client_Venue_Load_Detail]
(
[Client_Venue_Load_Date_Id] [smallint] NOT NULL IDENTITY(30, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Load_Date] [date] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Venue_Load_Detail] ADD CONSTRAINT [PK_Cl_Client_Venue_Load_Detail] PRIMARY KEY CLUSTERED  ([Client_Venue_Load_Date_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Venue_Load_Detail] WITH NOCHECK ADD CONSTRAINT [FK_cl_client_venue_load_detail_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
