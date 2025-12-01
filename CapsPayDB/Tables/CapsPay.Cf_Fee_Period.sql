CREATE TABLE [CapsPay].[Cf_Fee_Period]
(
[Fee_Period_Id] [int] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Start_Date] [date] NOT NULL,
[End_Date] [date] NOT NULL,
[Cap_Amount] [decimal] (16, 2) NOT NULL,
[Is_Deleted] [bit] NULL CONSTRAINT [DF_Cf_Fee_Period_Is_Deleted] DEFAULT ((0)),
[Update_Count] [int] NULL CONSTRAINT [DF_Cf_Fee_Period_Update_Count] DEFAULT ((0)),
[Created_On] [datetime] NULL,
[Created_By] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Fee_Period] ADD CONSTRAINT [PK_Cf_Fee_Period] PRIMARY KEY CLUSTERED ([Fee_Period_Id]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_Cf_Fee_Period_Date_Range] ON [CapsPay].[Cf_Fee_Period] ([Start_Date], [End_Date], [Is_Deleted]) ON [PRIMARY]
GO

