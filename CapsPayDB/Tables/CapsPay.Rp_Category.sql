CREATE TABLE [CapsPay].[Rp_Category]
(
[Category_Id] [smallint] NOT NULL IDENTITY(29, 1) NOT FOR REPLICATION,
[Report_Category] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Display_Order] [smallint] NULL CONSTRAINT [DF_Rp_Category_Display_Order] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Rp_Category_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Rp_Category_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Rp_Category] ADD CONSTRAINT [PK_Rp_Category] PRIMARY KEY CLUSTERED  ([Category_Id]) ON [PRIMARY]
GO
