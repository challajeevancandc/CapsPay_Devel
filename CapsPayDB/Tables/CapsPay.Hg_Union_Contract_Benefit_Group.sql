CREATE TABLE [CapsPay].[Hg_Union_Contract_Benefit_Group]
(
[Union_Contract_Benefit_Group_Id] [int] NOT NULL IDENTITY(1010, 1) NOT FOR REPLICATION,
[Union_Contract_Id] [int] NULL,
[Benefit_Group_Id] [tinyint] NULL,
[Effective_Date] [date] NULL,
[Union_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Rate_Group] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Production_Code] [varchar] (20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Created_On] [datetime] NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Hg_Union_Contract_Benefit_Group_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Hg_Union_Contract_Benefit_Group_Update_Count] DEFAULT ((0)),
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Sag_Xml_Contract_Type_Id] [INT] NULL
--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Hg_Union_Contract_Benefit_Group] PRIMARY KEY CLUSTERED
(
	[Union_Contract_Benefit_Group_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Hg_Union_Contract_Benefit_Group]
ON [CapsPay].[Hg_Union_Contract_Benefit_Group]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Hg_Union_Contract_Benefit_Group
    (
        Union_Contract_Benefit_Group_Id,
        Union_Contract_Id,
        Benefit_Group_Id,
        Effective_Date,
        Union_Code,
        Rate_Group,
        Production_Code,
        Created_On,
        Is_Deleted,
        Update_Count,
        Updated_On,
        Updated_By,
        Sag_Xml_Contract_Type_Id
    )
    SELECT dd.Union_Contract_Benefit_Group_Id,
           dd.Union_Contract_Id,
           dd.Benefit_Group_Id,
           dd.Effective_Date,
           dd.Union_Code,
           dd.Rate_Group,
           dd.Production_Code,
           dd.Created_On,
           dd.Is_Deleted,
           dd.Update_Count,
           dd.Updated_On,
           dd.Updated_By,
           dd.Sag_Xml_Contract_Type_Id
    FROM Inserted id
        INNER JOIN Deleted dd
            ON id.Union_Contract_Benefit_Group_Id = dd.Union_Contract_Benefit_Group_Id
    WHERE (
              ISNULL(id.Union_Contract_Id, 0) != ISNULL(dd.Union_Contract_Id, 0)
              OR ISNULL(id.Benefit_Group_Id, 0) != ISNULL(dd.Benefit_Group_Id, 0)
              OR ISNULL(id.Effective_Date, '') != ISNULL(dd.Effective_Date, '')
              OR ISNULL(id.Union_Code, '') != ISNULL(dd.Union_Code, '')
              OR ISNULL(id.Rate_Group, '') != ISNULL(dd.Rate_Group, '')
              OR ISNULL(id.Production_Code, '') != ISNULL(dd.Production_Code, '')
              OR ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
              OR ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
              OR ISNULL(id.Update_Count, 0) != ISNULL(dd.Update_Count, 0)
              OR ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
              OR ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
              OR ISNULL(id.Sag_Xml_Contract_Type_Id, 0) != ISNULL(dd.Sag_Xml_Contract_Type_Id, 0)
          );
END;
GO
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Hg_Union_Contract_Benefit_Group] )
--)
--GO
CREATE NONCLUSTERED INDEX ix_Hg_Union_Contract_Benefit_Group_Benefit_Group_Id_Is_Deleted ON CapsPay.Hg_Union_Contract_Benefit_Group ( Benefit_Group_Id ASC  , Is_Deleted ASC )   INCLUDE ( Effective_Date , Union_Contract_Id)  ON [PRIMARY] 
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Benefit_Group_Union_Contract_Id_Effective_Date_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Benefit_Group] ([Union_Contract_Id], [Effective_Date], [Is_Deleted]) INCLUDE ([Benefit_Group_Id], [Rate_Group]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Hg_Union_Contract_Benefit_Group_Is_Deleted] ON [CapsPay].[Hg_Union_Contract_Benefit_Group] ([Is_Deleted]) INCLUDE ([Effective_Date], [Union_Contract_Id], [Rate_Group]) WITH(SORT_IN_TEMPDB=ON,ONLINE=OFF) ON [PRIMARY]
GO	
ALTER TABLE [CapsPay].[Hg_Union_Contract_Benefit_Group] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Benefit_Group_Benefit_Group_Id_Cc_Benefit_Group] FOREIGN KEY ([Benefit_Group_Id]) REFERENCES [CapsPay].[Cc_Benefit_Group] ([Benefit_Group_Id])
GO
ALTER TABLE [CapsPay].[Hg_Union_Contract_Benefit_Group] WITH NOCHECK ADD CONSTRAINT [FK_Hg_Union_Contract_Benefit_Group_Union_Contract_Id_Hg_Union_Contract] FOREIGN KEY ([Union_Contract_Id]) REFERENCES [CapsPay].[Hg_Union_Contract] ([Union_Contract_Id])
GO
