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
[Updated_By] [int] NULL CONSTRAINT [DF_ax_sales_person_Updated_By] DEFAULT ((0))
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Ax_Sales_Person] ADD CONSTRAINT [PK_Ax_Sales_Person] PRIMARY KEY CLUSTERED  ([Sales_Person_Id]) ON [PRIMARY]
GO
