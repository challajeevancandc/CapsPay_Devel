CREATE TABLE [CapsPay].[Aa_Sequence]
(
[Sequence] [int] NOT NULL,
[Word] [varchar] (25) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Aa_Sequence] ADD CONSTRAINT [PK_Aa_Sequence] PRIMARY KEY CLUSTERED  ([Sequence]) ON [PRIMARY]
GO
