CREATE TABLE [CapsPay].[Hg_Schedule_Occupation]
(
[Schedule_Occupation_Id] [INT] NOT NULL IDENTITY(218435, 1) NOT FOR REPLICATION,
[Schedule_Id] [INT] NULL,
[Occ_Code] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Description] [VARCHAR] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Am_Occ_Code] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Guarantee_Hours] [DECIMAL] (9, 2) NULL,
[Distant_Guarantee_Hours] [DECIMAL] (9, 2) NULL,
[Guarantee_Days] [INT] NULL,
[Distant_Guarantee_Days] [INT] NULL,
[Is_Calc_Prod_Fee] [BIT] NULL,
[Wcomp_Type_Code] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Wcomp_Fee_Override] [VARCHAR] (15) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Union_Occ_Code] [VARCHAR] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Talent] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Talent] DEFAULT ((0)),
[Is_Allowed_For_Corp] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Allowed_For_Corp] DEFAULT ((0)),
[Is_Active] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Active] DEFAULT ((1)),
[Is_Deleted] [BIT] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [INT] NULL,
[Is_Executive] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Executive] DEFAULT ((0)),
[Is_Nymtf] [BIT] NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Nymtf] DEFAULT ((0)),
[EEO1_Code] [VARCHAR] (20) NULL,
[MDR_Rate] [DECIMAL] (16, 2) NULL CONSTRAINT [DF_Hg_Union_Contract_MDR_Rate] DEFAULT ((0.00)),
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL,
[Expiry_Date] [date] NULL,
[Is_Presumed_Salary] [BIT]  NULL CONSTRAINT [DF_Hg_Schedule_Occupation_Is_Presumed_Salary] DEFAULT ((0)),
[Presumed_Salary] [decimal] (9, 2) NULL,
[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Schedule_Occupation] PRIMARY KEY CLUSTERED
(
	[Schedule_Occupation_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
WITH
(
SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Schedule_Occupation] )
)
GO
CREATE NONCLUSTERED INDEX ix_Hg_Schedule_Occupation_Schedule_Id_Occ_Code_Is_Active_Is_Deleted ON CapsPay.Hg_Schedule_Occupation ( Schedule_Id ASC  , Occ_Code ASC  , Is_Active ASC  , Is_Deleted ASC )   INCLUDE ( Description)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Is_Active_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Is_Active], [Is_Deleted]) INCLUDE ([Occ_Code], [Schedule_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Is_Deleted]) INCLUDE ([Description], [Occ_Code], [Schedule_Id], [Schedule_Occupation_Id], [Wcomp_Type_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Occ_Code] ON [CapsPay].[Hg_Schedule_Occupation] ([Occ_Code]) INCLUDE ([Schedule_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Schedule_Id_Is_Active_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Id], [Is_Active], [Is_Deleted]) INCLUDE ([Description], [Occ_Code]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Schedule_Id_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Schedule_Id], [Is_Deleted]) INCLUDE ([Schedule_Occupation_Id], [Occ_Code], [Description], [Guarantee_Hours], [Distant_Guarantee_Hours], [Guarantee_Days], [Distant_Guarantee_Days], [Is_Active], [Update_Count], [Updated_By]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Schedule_Occupation_Wcomp_Type_Code_Is_Deleted] ON [CapsPay].[Hg_Schedule_Occupation] ([Wcomp_Type_Code], [Is_Deleted]) INCLUDE ([Schedule_Occupation_Id]) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Hg_Schedule_Occupation] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Schedule_Occupation_Schedule_Id_Hg_Schedule] FOREIGN KEY ([Schedule_Id]) REFERENCES [CapsPay].[Hg_Schedule] ([Schedule_Id])
GO
EXEC sp_addextendedproperty N'MS_Description', 'accountmate occ code', 'SCHEMA', N'CapsPay', 'TABLE', N'Hg_Schedule_Occupation', 'COLUMN', N'Am_Occ_Code'
GO
