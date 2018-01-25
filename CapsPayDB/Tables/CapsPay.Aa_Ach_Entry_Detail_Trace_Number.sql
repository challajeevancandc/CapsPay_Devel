CREATE TABLE [CapsPay].[Aa_Ach_Entry_Detail_Trace_Number]
(
[Ach_Entry_Detail_Trace_Number_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Column_Name] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_En__Colum__607715EF] DEFAULT (''),
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_En__Descr__616B3A28] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Ach_Entry_Detail_Trace_Number] ADD CONSTRAINT [PK_Aa_Ach_Entry_Detail_Trace_Number] PRIMARY KEY CLUSTERED  ([Ach_Entry_Detail_Trace_Number_Id]) ON [PRIMARY]
GO
