CREATE TABLE [CapsPay].[Cf_Wc_State_Bkp]
(
[Wc_State_Id] [int] NOT NULL IDENTITY(21672, 1),
[Wc_Group_Id] [int] NULL,
[Wc_Code_Id] [smallint] NULL,
[State] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Effective_Date] [date] NULL,
[Import_Datetime] [datetime] NULL,
[Import_File_Name] [varchar] (255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Based_On_Hours] [bit] NULL,
[Is_Exclude_Corp] [bit] NULL,
[Rate] [decimal] (16, 6) NULL,
[Limit] [decimal] (16, 4) NULL,
[Is_Deleted] [bit] NULL,
[Update_Count] [int] NULL,
[Updated_On] [datetime] NULL,
[Updated_By] [int] NULL,
[Drop_zz_wc_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Drop_zz_wc_group] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[Is_Employee_Workers_Comp] [bit] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Wc_State_Bkp] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Wc_State_Bkp_Wc_Code_Id_Cf_Wc_Code] FOREIGN KEY ([Wc_Code_Id]) REFERENCES [CapsPay].[Cf_Wc_Code] ([Wc_Code_Id])
GO
ALTER TABLE [CapsPay].[Cf_Wc_State_Bkp] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Wc_State_Bkp_Wc_Group_Id_Cf_Wc_Group] FOREIGN KEY ([Wc_Group_Id]) REFERENCES [CapsPay].[Cf_Wc_Group] ([Wc_Group_Id])
GO
ALTER TABLE [CapsPay].[Cf_Wc_State_Bkp] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Wc_State_Bkp_Wc_State_Id_Cf_Wc_State] FOREIGN KEY ([Wc_State_Id]) REFERENCES [CapsPay].[Cf_Wc_State] ([Wc_State_Id])
GO
