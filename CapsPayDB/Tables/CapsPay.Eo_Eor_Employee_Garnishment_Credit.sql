CREATE TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit]
(
[Eor_Employee_Garnishment_Credit_Id] [int] NOT NULL IDENTITY(638, 1) NOT FOR REPLICATION,
[Eor_Employee_Garnishment_Id] [int] NULL,
[Invoice_Group_Id] [bigint] NULL,
[Timecard_Deduction_Id] [bigint] NULL,
[Amount] [decimal] (18, 2) NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Credit_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Eo_Eor_Employee_Garnishment_Credit_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Pay_Sheet_Id] [bigint] NULL,
[Eor_Employee_Id] [int] NULL,
[Garnishment_Type_Id] [tinyint] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Eo_Eor_Employee_Garnishment_Credit] PRIMARY KEY CLUSTERED 
(
	[Eor_Employee_Garnishment_Credit_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Eo_Eor_Employee_Garnishment_Credit] )
--)
--GO
--ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] ADD CONSTRAINT [PK_Eo_Eor_Employee_Garnishment_Credit] PRIMARY KEY CLUSTERED  ([Eor_Employee_Garnishment_Credit_Id]) ON [PRIMARY]
--GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Credit_Eor_Employee_Garnishment_Id_Eo_Eor_Employee_Garnishment] FOREIGN KEY ([Eor_Employee_Garnishment_Id]) REFERENCES [CapsPay].[Eo_Eor_Employee_Garnishment] ([Eor_Employee_Garnishment_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Credit_Invoice_Group_Id_Pr_Invoice_Group] FOREIGN KEY ([Invoice_Group_Id]) REFERENCES [CapsPay].[Pr_Invoice_Group] ([Invoice_Group_Id])
GO
ALTER TABLE [CapsPay].[Eo_Eor_Employee_Garnishment_Credit] WITH NOCHECK ADD CONSTRAINT [FK_Eo_Eor_Employee_Garnishment_Credit_Timecard_Deduction_Id_Tc_Timecard_Deduction] FOREIGN KEY ([Timecard_Deduction_Id]) REFERENCES [CapsPay].[Tc_Timecard_Deduction] ([Timecard_Deduction_Id])
GO
