CREATE TABLE [CapsPay].[Tc_Timecard_Modified_Tk]
(
    [Timecard_Modified_Tk_Id] [INT] IDENTITY(1, 1) NOT FOR REPLICATION NOT NULL,
    [Timecard_Header_Id]  [BIGINT] NULL,
    [Current_Tk_Json] [VARCHAR](MAX) NULL,
    [Previous_Tk_Json] [VARCHAR](MAX) NULL,
    [Is_Deleted] [BIT] NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Is_Deleted] DEFAULT ((0)),
    [Created_By] [INT] NULL,
    [Created_On] [DATETIME] NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Created_On] DEFAULT ((GETDATE())),
    [Updated_By] [INT] NULL,
    [Updated_On] [DATETIME] NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Updated_On] DEFAULT ((GETDATE())),
    [Change_Type] [VARCHAR] (10) NOT NULL CONSTRAINT [DF_Tc_Timecard_Modified_Tk_Change_Type] DEFAULT (('Timecard'))
	--[Valid_From] [datetime2](7) GENERATED ALWAYS AS ROW START NOT NULL,
	--[Valid_To] [datetime2](7) GENERATED ALWAYS AS ROW END NOT NULL
CONSTRAINT [PK_Tc_Timecard_Modified_Tk] PRIMARY KEY CLUSTERED
(
	[Timecard_Modified_Tk_Id] ASC
)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 70, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY],
	--PERIOD FOR SYSTEM_TIME ([Valid_From], [Valid_To])
) ON [PRIMARY]
--WITH
--(
--SYSTEM_VERSIONING = ON ( HISTORY_TABLE = [HIST].[Tc_Timecard_Modified_Tk] )
--)
--GO

SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
CREATE TRIGGER [CapsPay].[utrig_Tc_Timecard_Modified_Tk]
ON [CapsPay].[Tc_Timecard_Modified_Tk]
AFTER UPDATE
AS
BEGIN
SET NOCOUNT ON
    INSERT INTO Caps_Pay_Payroll_History.HIST.Tc_Timecard_Modified_Tk (Timecard_Modified_Tk_Id,
                                                                       Timecard_Header_Id,
                                                                       Current_Tk_Json,
                                                                       Previous_Tk_Json,
                                                                       Is_Deleted,
                                                                       Created_By,
                                                                       Created_On,
                                                                       Updated_By,
                                                                       Updated_On,
                                                                       Change_Type)
    SELECT      dd.Timecard_Modified_Tk_Id,
                dd.Timecard_Header_Id,
                dd.Current_Tk_Json,
                dd.Previous_Tk_Json,
                dd.Is_Deleted,
                dd.Created_By,
                dd.Created_On,
                dd.Updated_By,
                dd.Updated_On,
                dd.Change_Type
      FROM      Inserted id
     INNER JOIN Deleted dd
        ON id.Timecard_Modified_Tk_Id = dd.Timecard_Modified_Tk_Id
     WHERE      (   ISNULL(id.Timecard_Header_Id, 0) != ISNULL(dd.Timecard_Header_Id, 0)
               OR   ISNULL(id.Current_Tk_Json, '') != ISNULL(dd.Current_Tk_Json, '')
               OR   ISNULL(id.Previous_Tk_Json, '') != ISNULL(dd.Previous_Tk_Json, '')
               OR   ISNULL(id.Is_Deleted, 0) != ISNULL(dd.Is_Deleted, 0)
               OR   ISNULL(id.Created_By, 0) != ISNULL(dd.Created_By, 0)
               OR   ISNULL(id.Created_On, '') != ISNULL(dd.Created_On, '')
               OR   ISNULL(id.Updated_By, 0) != ISNULL(dd.Updated_By, 0)
               OR   ISNULL(id.Updated_On, '') != ISNULL(dd.Updated_On, '')
               OR   ISNULL(id.Change_Type, '') != ISNULL(dd.Change_Type, ''));
END;

GO
