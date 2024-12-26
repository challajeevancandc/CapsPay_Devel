CREATE TABLE [CapsPay].[Fr_Fringe_Type]
(
[Fr_Fringe_Type_Id] [smallint] NOT NULL IDENTITY(158, 1) NOT FOR REPLICATION,
[Fringe_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Fringe_Sub_Type] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [varchar] (200) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Lia_Gl_Acct] [varchar] (30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Print_Order] [int] NULL,
[Calc_Order] [int] NULL CONSTRAINT [DF_Fr_Fringe_Type_Calc_Order] DEFAULT ((0)),
[Is_Holiday] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Holiday] DEFAULT ((0)),
[Is_Vacation] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Vacation] DEFAULT ((0)),
[Is_Pension] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Pension] DEFAULT ((0)),
[Is_Welfare] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Welfare] DEFAULT ((0)),
[Is_Annuity] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Annuity] DEFAULT ((0)),
[Is_401K] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_401K] DEFAULT ((0)),
[Tk1_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk2_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk3_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk4_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk5_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk6_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk7_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk8_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk9_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Tk10_Val] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Is_Send_To_AP] [bit] NULL CONSTRAINT [DF_Fr_Fringe_Type_Is_Send_To_AP] DEFAULT ((0))
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
 CONSTRAINT [PK_Fr_Fringe_Type] PRIMARY KEY CLUSTERED 
(
	[Fr_Fringe_Type_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Fr_Fringe_Type] )
--)
--GO
GO