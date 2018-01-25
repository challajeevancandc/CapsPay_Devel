CREATE TABLE [CapsPay].[Cc_Overhead_Type]
(
[Overhead_Type_Id] [smallint] NOT NULL IDENTITY(183, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Overhead_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cc_Overhead_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cc_Overhead_Type_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Overhead_Type] ADD CONSTRAINT [PK_Cc_Overhead_Type] PRIMARY KEY CLUSTERED  ([Overhead_Type_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cc_Overhead_Type] WITH NOCHECK ADD CONSTRAINT [FK_Cc_Overhead_Type_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
