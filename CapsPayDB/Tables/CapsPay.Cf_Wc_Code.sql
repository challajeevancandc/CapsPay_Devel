CREATE TABLE [CapsPay].[Cf_Wc_Code]
(
[Wc_Code_Id] [smallint] NOT NULL IDENTITY(136, 1) NOT FOR REPLICATION,
[Wc_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Wc_Code_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Wc_Code_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Wc_Code] ADD CONSTRAINT [PK_Cf_Wc_Code] PRIMARY KEY CLUSTERED  ([Wc_Code_Id]) ON [PRIMARY]
GO
