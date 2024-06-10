CREATE TABLE [CapsPay].[Cl_Client_Salesperson]
(
[Client_Sales_Person_Id] [int] NOT NULL IDENTITY(3557, 1) NOT FOR REPLICATION,
[Client_Id] [int] NULL,
[Sales_Person_Id] [smallint] NULL,
[Salesperson_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Customer_Num] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rate_Year_1] [decimal] (16, 6) NULL CONSTRAINT [DF_Cl_Client_Salesperson_Rate_Year_1] DEFAULT ((0.0000)),
[Rate_Year_2] [decimal] (16, 6) NULL CONSTRAINT [DF_Cl_Client_Salesperson_Rate_Year_2] DEFAULT ((0.0000)),
[Rate_Year_3] [decimal] (16, 6) NULL CONSTRAINT [DF_Cl_Client_Salesperson_Rate_Year_3] DEFAULT ((0.0000)),
[Effective_Date] [date] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cl_Client_Salesperson_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cl_Client_Salesperson_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL CONSTRAINT [DF_Cl_Client_Salesperson_Updated_By] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Cl_Client_Salesperson] PRIMARY KEY CLUSTERED 
(
	[Client_Sales_Person_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Cl_Client_Salesperson] )
--)
--GO
--ALTER TABLE [CapsPay].[Cl_Client_Salesperson] ADD CONSTRAINT [PK_Cl_Client_Salesperson] PRIMARY KEY CLUSTERED  ([Client_Sales_Person_Id]) ON [PRIMARY]
--GO
CREATE NONCLUSTERED INDEX [IX_Cl_Client_Salesperson_Client_Id_Is_Deleted] ON [CapsPay].[Cl_Client_Salesperson] ([Client_Id], [Is_Deleted]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cl_Client_Salesperson] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Salesperson_Client_Id_Cl_Client] FOREIGN KEY ([Client_Id]) REFERENCES [CapsPay].[Cl_Client] ([Client_Id])
GO
ALTER TABLE [CapsPay].[Cl_Client_Salesperson] WITH NOCHECK ADD CONSTRAINT [FK_Cl_Client_Salesperson_Sales_Person_Id_ax_sales_person] FOREIGN KEY ([Sales_Person_Id]) REFERENCES [CapsPay].[Ax_Sales_Person] ([Sales_Person_Id])
GO
