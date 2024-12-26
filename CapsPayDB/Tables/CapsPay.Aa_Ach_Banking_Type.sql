CREATE TABLE [CapsPay].[Aa_Ach_Banking_Type]
(
[Ach_Bank_Type_Id] [tinyint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[Transaction_Code] [char] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_Ba__Trans__4F4C89ED] DEFAULT (''),
[Bank_Account_Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_Ba__Bank___5040AE26] DEFAULT (''),
[Transaction_Type] [char] (1) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_Ba__Trans__5134D25F] DEFAULT (''),
[Description] [varchar] (50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL CONSTRAINT [DF__Aa_Ach_Ba__Descr__5228F698] DEFAULT ('')
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Ach_Banking_Type] ADD CONSTRAINT [PK_Aa_Ach_Banking_Type] PRIMARY KEY CLUSTERED  ([Ach_Bank_Type_Id]) ON [PRIMARY]
GO
