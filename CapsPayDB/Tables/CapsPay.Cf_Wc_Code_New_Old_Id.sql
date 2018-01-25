CREATE TABLE [CapsPay].[Cf_Wc_Code_New_Old_Id]
(
[wc_code_id] [smallint] NULL,
[wc_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[description] [varchar] (40) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[is_deleted] [bit] NULL,
[update_count] [int] NULL,
[updated_on] [datetime] NULL,
[updated_by] [int] NULL,
[sub_wc_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[orig_wc_code] [varchar] (10) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
[new_wc_code_id] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [CapsPay].[Cf_Wc_Code_New_Old_Id] WITH NOCHECK ADD CONSTRAINT [FK_Cf_Wc_Code_New_Old_Id_wc_code_id_Cf_Wc_Code] FOREIGN KEY ([wc_code_id]) REFERENCES [CapsPay].[Cf_Wc_Code] ([Wc_Code_Id])
GO
