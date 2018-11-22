CREATE TABLE [dbo].[prodco_mapping_06_16_2017]
(
[id] [bigint] NOT NULL IDENTITY(1, 1) NOT FOR REPLICATION,
[client_id] [bigint] NULL,
[cc_prodco] [int] NULL,
[project_id] [bigint] NULL,
[cl_proj] [int] NULL
) ON [PRIMARY]
GO
ALTER TABLE [dbo].[prodco_mapping_06_16_2017] ADD CONSTRAINT [PK__prodco_m__3213E83F79C4048E] PRIMARY KEY CLUSTERED  ([id]) ON [PRIMARY]
GO
