CREATE TABLE [CapsPay].[Ax_Sales_Person]
(
[Sales_Person_Id] [smallint] NOT NULL IDENTITY(34, 1) NOT FOR REPLICATION,
[Salesperson_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sales_Person_Name] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_ax_sales_person_Is_Active] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_ax_sales_person_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_ax_sales_person_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [INT] NULL CONSTRAINT [DF_ax_sales_person_Updated_By] DEFAULT ((0))
--[Valid_From] [DATETIME2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [DATETIME2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Ax_Sales_Person] PRIMARY KEY CLUSTERED 
(
	[Sales_Person_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Ax_Sales_Person] )
--)
--GO
