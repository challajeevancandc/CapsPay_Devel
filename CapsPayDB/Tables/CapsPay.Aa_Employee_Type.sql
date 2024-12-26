CREATE TABLE [CapsPay].[Aa_Employee_Type]
(
[Employee_Type_Id] [smallint] NOT NULL CONSTRAINT [DF_Aa_Employee_Type_Employee_Type_Id] DEFAULT ((0)),
[Employee_Type] [varchar] (5) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Exempt_Fwt] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Fwt] DEFAULT ((0)),
[Is_Exempt_Swt] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Swt] DEFAULT ((0)),
[Is_Exempt_Lwt] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Lwt] DEFAULT ((0)),
[Is_Exempt_Fica] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Fica] DEFAULT ((0)),
[Is_Exempt_Medi] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Medi] DEFAULT ((0)),
[Is_Exempt_Futa] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Futa] DEFAULT ((0)),
[Is_Exempt_Suta] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Suta] DEFAULT ((0)),
[Is_Exempt_Sdi] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Exempt_Sdi] DEFAULT ((0)),
[Is_Symmetry_Nra] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Symmetry_Nra] DEFAULT ((0)),
[Is_Allow_Fed_W4_Override] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Allow_Fed_W4_Override] DEFAULT ((0)),
[Display_Order] [smallint] NULL CONSTRAINT [DF_Aa_Employee_Type_Display_Order] DEFAULT ((0)),
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Aa_Employee_Type_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Aa_Employee_Type_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Aa_Employee_Type] PRIMARY KEY CLUSTERED 
(
	[Employee_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Employee_Type] )
--)
--GO

