CREATE TABLE [CapsPay].[Fr_Fringe_Line]
(
[Fr_Fringe_Line_Id] [int] NOT NULL IDENTITY(2285, 1) NOT FOR REPLICATION,
[Fr_Fringe_Rule_Id] [int] NULL,
[Fr_Fringe_Type_Id] [smallint] NULL,
[Overhead_Type] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Pay_To_Employee] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Pay_To_Employee] DEFAULT ((0)),
[Is_Bill_To_Client] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Bill_To_Client] DEFAULT ((0)),
[Is_Send_To_Am] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Send_To_Am] DEFAULT ((0)),
[Pay_Type_Code] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Include_Mp] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Include_Mp] DEFAULT ((0)),
[Is_Include_Np] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Include_Np] DEFAULT ((0)),
[Is_Include_Ld] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Include_Ld] DEFAULT ((0)),
[Is_Include_Rv] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Include_Rv] DEFAULT ((0)),
[Is_Include_Pf] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Include_Pf] DEFAULT ((0)),
[Is_Incl_Gross] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Incl_Gross] DEFAULT ((1)),
[Is_Incl_Holiday] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Incl_Holiday] DEFAULT ((0)),
[Is_Incl_Vacation] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Incl_Vacation] DEFAULT ((0)),
[Is_Incl_Travel_Day] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Incl_Travel_Day] DEFAULT ((0)),
[Is_Incl_Idle_Day] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Incl_Idle_Day] DEFAULT ((0)),
[Is_Include_Expenses] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Include_Expenses] DEFAULT ((0)),
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Include_Pension_Gross] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Include_Pension_Gross] DEFAULT ((0)),
[Is_Include_Pension_Units] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Include_Pension_Units] DEFAULT ((0)),
[Is_Training_Trust] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Training_Trust] DEFAULT ((0)),
[Is_HNW_Do_Not_Calculate] [BIT] NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_HNW_Do_Not_Calculate] DEFAULT ((0)),
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
[Is_Info_Only] [bit] NOT NULL CONSTRAINT [DF_Fr_Fringe_Line_Is_Info_Only]  DEFAULT ((0))
 CONSTRAINT [PK_Fr_Fringe_Line] PRIMARY KEY CLUSTERED 
(
	[Fr_Fringe_Line_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Fr_Fringe_Line] )
--)
--GO
CREATE NONCLUSTERED INDEX [ix_fr_fringe_line_fr_fringe_rule_id_fr_fringe_type_id] ON [CapsPay].[Fr_Fringe_Line] ([Fr_Fringe_Rule_Id], [Fr_Fringe_Type_Id]) INCLUDE ([Pay_Type_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_fr_fringe_line_is_bill_to_client] ON [CapsPay].[Fr_Fringe_Line] ([Is_Bill_To_Client]) INCLUDE ([Fr_Fringe_Type_Id], [Overhead_Type]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Is_Deleted] ON [CapsPay].[Fr_Fringe_Line] ([Is_Deleted]) INCLUDE ([Fr_Fringe_Rule_Id], [Fr_Fringe_Type_Id], [Is_Bill_To_Client], [Is_Incl_Gross], [Is_Incl_Holiday], [Is_Incl_Vacation], [Is_Include_Np], [Is_Pay_To_Employee], [Is_Training_Trust], [Pay_Type_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [ix_fr_fringe_line_pay_type_code_is_deleted] ON [CapsPay].[Fr_Fringe_Line] ([Pay_Type_Code], [Is_Deleted]) INCLUDE ([Fr_Fringe_Rule_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Fr_Fringe_Line_Is_Pay_To_Employee] ON [CapsPay].[Fr_Fringe_Line] ([Is_Pay_To_Employee]) INCLUDE ([Is_Incl_Gross], [Is_Incl_Holiday], [Is_Incl_Vacation], [Fr_Fringe_Type_Id]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Line] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Line_Fr_Fringe_Rule_Id_Fr_Fringe_Rule] FOREIGN KEY ([Fr_Fringe_Rule_Id]) REFERENCES [CapsPay].[Fr_Fringe_Rule] ([Fr_Fringe_Rule_Id])
GO
ALTER TABLE [CapsPay].[Fr_Fringe_Line] WITH NOCHECK ADD CONSTRAINT [FK_Fr_Fringe_Line_Fr_Fringe_Type_Id_Fr_Fringe_Type] FOREIGN KEY ([Fr_Fringe_Type_Id]) REFERENCES [CapsPay].[Fr_Fringe_Type] ([Fr_Fringe_Type_Id])
GO
