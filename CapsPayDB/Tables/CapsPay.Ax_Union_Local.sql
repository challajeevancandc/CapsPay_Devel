CREATE TABLE [CapsPay].[Ax_Union_Local]
(
[Union_Local_Id] [int] NOT NULL IDENTITY(1020, 1) NOT FOR REPLICATION,
[Union_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Parent_Union] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Non_Union] [bit] NULL CONSTRAINT [DF_Ax_Union_Local_Is_Non_Union] DEFAULT ((0)),
[Is_Allow_Ot_Premium] [bit] NULL CONSTRAINT [DF_Ax_Union_Local_Is_Allow_Ot_Premium] DEFAULT ((0)),
[Addr_Line_1] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone1] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Phone2] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fax] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Email] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Use_Nondiscretionary_Paycodes] [bIT] NOT NULL CONSTRAINT [DF_Ax_Union_Local_Is_Use_Nondiscretionary_Paycodes] DEFAULT((0))
 CONSTRAINT [PK_Ax_Union_Local] PRIMARY KEY CLUSTERED 
(
	[Union_Local_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Union_Local] ADD CONSTRAINT [PK_Ax_Union_Local] PRIMARY KEY CLUSTERED  ([Union_Local_Id]) ON [PRIMARY]
GO

