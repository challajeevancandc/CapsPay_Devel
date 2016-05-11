CREATE TABLE [CapsPay].[cf_wc_code]
(
[Wc_Code_Id] [smallint] NOT NULL IDENTITY(136, 1),
[Wc_Code] [int] NULL,
[Description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL
)
GO
