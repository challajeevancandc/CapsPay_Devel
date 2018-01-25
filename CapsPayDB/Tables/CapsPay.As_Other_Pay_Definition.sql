CREATE TABLE [CapsPay].[As_Other_Pay_Definition]
(
[Other_Pay_Definition_Id] [smallint] NOT NULL IDENTITY(23, 1) NOT FOR REPLICATION,
[Other_Pay_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Pay_Code] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Scale_Rate] [decimal] (16, 6) NULL,
[Is_Affects_Ot_Rate] [bit] NULL,
[Is_Pay_Using_Occ_Scale_Rate] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Supplemental_Pay] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[As_Other_Pay_Definition] ADD CONSTRAINT [PK_As_Other_Pay_Definition] PRIMARY KEY CLUSTERED  ([Other_Pay_Definition_Id]) ON [PRIMARY]
GO
