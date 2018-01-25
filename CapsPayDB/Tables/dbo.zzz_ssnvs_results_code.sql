CREATE TABLE [dbo].[zzz_ssnvs_results_code]
(
[verification_code] [varchar] (2) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
[description] [varchar] (80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IDX_zzz_ssnvs_results_code] ON [dbo].[zzz_ssnvs_results_code] ([verification_code]) ON [PRIMARY]
GO
