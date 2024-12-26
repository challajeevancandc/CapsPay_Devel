CREATE TABLE [CapsPay].[Pr_Vendor]
(
[Pr_Vendor_Id] [int] NOT NULL IDENTITY(37981, 1) NOT FOR REPLICATION,
[Eor_Id] [tinyint] NULL,
[Am_Vendor_No] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Vendor_Name] [varchar] (100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Active] [bit] NULL CONSTRAINT [DF_Pr_Vendor_Is_Active] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Pr_Vendor_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Pr_Vendor_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Type] [varchar] (20) NULL,
[Paygroup] [varchar] (20) NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Pr_Vendor] PRIMARY KEY CLUSTERED
(
	[Pr_Vendor_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Pr_Vendor])
--)
--GO
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_Created_On] ON [CapsPay].[Pr_Vendor] ([Created_On]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_Eor_Id_Am_Vendor_No] ON [CapsPay].[Pr_Vendor] ([Eor_Id], [Am_Vendor_No]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [City], [Country], [Is_Active], [Is_Deleted], [State], [Update_Count], [Updated_By], [Updated_On], [Vendor_Name], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_Eor_Id_Is_Active_Is_Deleted] ON [CapsPay].[Pr_Vendor] ([Eor_Id], [Is_Active], [Is_Deleted]) INCLUDE ([Addr_Line_1], [Addr_Line_2], [Am_Vendor_No], [City], [Country], [Pr_Vendor_Id], [State], [Update_Count], [Updated_By], [Updated_On], [Vendor_Name], [Zip]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_State] ON [CapsPay].[Pr_Vendor] ([State]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Pr_Vendor_Updated_On] ON [CapsPay].[Pr_Vendor] ([Updated_On]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Pr_Vendor] WITH NOCHECK ADD CONSTRAINT [FK_Pr_Vendor_Eor_Id_Aa_Eor] FOREIGN KEY ([Eor_Id]) REFERENCES [CapsPay].[Aa_Eor] ([Eor_Id])
GO
