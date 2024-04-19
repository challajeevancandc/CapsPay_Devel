CREATE TABLE [CapsPay].[Aa_Eor]
(
[Eor_Id] [tinyint] NOT NULL IDENTITY(4, 1) NOT FOR REPLICATION,
[Corp_Code] [varchar] (8) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Corp_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Mastertax_Code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Dba_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fed_Id] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Sui_Id] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Accountmate_Db] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_1] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Addr_Line_2] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[City] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[State] [varchar] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Zip] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Country] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Last_Invoice_Num] [bigint] NULL,
[Max_Pmt_Amt] [decimal] (18, 2) NULL,
[Logo_Path] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Export_Path] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Employer_Number] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Force_Sui_On_Res] [bit] NULL CONSTRAINT [DF_Aa_Eor_Is_Force_Sui_On_Res] DEFAULT ((0)),
[Is_Active] [bit] NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Legal_Name] [varchar] (45) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Is_Copy_Check_File_In_Export_Path] [bit] NULL CONSTRAINT [DF_Aa_Eor_Is_Copy_Check_File_In_Export_Path] DEFAULT ((0))
 CONSTRAINT [PK_Aa_Eor] PRIMARY KEY CLUSTERED 
(
	[Eor_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Aa_Eor] )
)
GO
