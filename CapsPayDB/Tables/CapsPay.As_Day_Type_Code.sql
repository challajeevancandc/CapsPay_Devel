CREATE TABLE [CapsPay].[As_Day_Type_Code]
(
[Day_Type_Code_Id] [smallint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Day_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Day_Type_Group] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sort_Order] [int] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF__As_Day_Ty__Is_De__51B3F54C] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[As_Day_Type_Code] ADD CONSTRAINT [PK_As_Day_Type_Code] PRIMARY KEY CLUSTERED  ([Day_Type_Code_Id]) ON [PRIMARY]
GO
