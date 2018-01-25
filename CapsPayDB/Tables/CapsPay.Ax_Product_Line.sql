CREATE TABLE [CapsPay].[Ax_Product_Line]
(
[Product_Line_Id] [tinyint] NOT NULL IDENTITY(7, 1) NOT FOR REPLICATION,
[Product_Line] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Acct_Mask] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Status] [varchar] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NULL CONSTRAINT [DF_Ax_Product_Line_Status] DEFAULT ('A'),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Ax_Product_Line_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Ax_Product_Line_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Ax_Product_Line_Updated_By] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Product_Line] ADD CONSTRAINT [PK_Ax_Product_Line] PRIMARY KEY CLUSTERED  ([Product_Line_Id]) ON [PRIMARY]
GO
