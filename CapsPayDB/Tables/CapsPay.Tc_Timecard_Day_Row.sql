CREATE TABLE [CapsPay].[Tc_Timecard_Day_Row]
(
[Timecard_Day_Row_Id] [int] NOT NULL IDENTITY(8, 1) NOT FOR REPLICATION,
[Grid_Row] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Tc_Timecard_Day_Row] ADD CONSTRAINT [PK_Tc_Timecard_Day_Row] PRIMARY KEY CLUSTERED  ([Timecard_Day_Row_Id]) ON [PRIMARY]
GO
