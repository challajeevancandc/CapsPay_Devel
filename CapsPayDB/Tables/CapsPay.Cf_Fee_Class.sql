CREATE TABLE [CapsPay].[Cf_Fee_Class]
(
[Fee_Class_Id] [tinyint] NOT NULL IDENTITY(11, 1) NOT FOR REPLICATION,
[Fee_Class] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Wc] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Wc] DEFAULT ((0)),
[Is_Pension] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Pension] DEFAULT ((0)),
[Is_Taxable] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Taxable] DEFAULT ((0)),
[Is_Commission] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Commission] DEFAULT ((0)),
[Is_Handle] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Handle] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Fee_Class_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Fee_Class_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cf_Fee_Class] PRIMARY KEY CLUSTERED 
(
	[Fee_Class_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cf_Fee_Class] )
--)
--GO
