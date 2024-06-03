SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE VIEW [capspay].[sb_vw_cost_code_export_cpas]
	WITH schemabinding
AS
SELECT pr.[client_id] AS [idclient]
	,cl.[cost_group_id] AS [cl_cost_group_id]
	,cl.[eor_id] AS [cl_eor_id]
	,pr.[cost_group_id] AS [pr_cost_group_id]
	,cg.[eor_id] AS [cg_eor_id]
	,cgd.[cost_code_id] AS [cgd_cost_code_id]
	,cgd.[cat_type_id] AS [cgd_cat_type_id]
	,COUNT_BIG(*) AS [count]
FROM capspay.[cl_client] cl
INNER JOIN capspay.[cl_project] pr ON cl.[client_id] = pr.[client_id]
	AND cl.[is_deleted] = 0
	AND pr.[is_deleted] = 0
INNER JOIN capspay.cc_cost_group cg ON cg.[cost_group_id] = COALESCE(pr.[cost_group_id], cl.[cost_group_id])
	AND cg.[eor_id] = cl.[eor_id]
INNER JOIN capspay.[cc_cost_group_detail] cgd ON cg.[cost_group_id] = cgd.[cost_group_id]
	AND cgd.[cost_group_id] = COALESCE(pr.[cost_group_id], cl.[cost_group_id])
	AND cg.[is_deleted] = 0
	AND cgd.[is_deleted] = 0
GROUP BY pr.[client_id]
	,cl.[cost_group_id]
	,cl.[eor_id]
	,pr.[cost_group_id]
	,cg.[eor_id]
	,cgd.[cost_code_id]
	,cgd.[cat_type_id];
GO

SET ARITHABORT ON
SET CONCAT_NULL_YIELDS_NULL ON
SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
SET ANSI_PADDING ON
SET ANSI_WARNINGS ON
SET NUMERIC_ROUNDABORT OFF
GO

CREATE UNIQUE CLUSTERED INDEX [pk_sb_vw_sb_cost_code_export_cpas] ON [capspay].[sb_vw_cost_code_export_cpas] (
	[idclient] ASC
	,[cl_cost_group_id] ASC
	,[cl_eor_id] ASC
	,[pr_cost_group_id] ASC
	,[cg_eor_id] ASC
	,[cgd_cost_code_id] ASC
	,[cgd_cat_type_id] ASC
	)
	WITH (
			pad_index = OFF
			,statistics_norecompute = OFF
			,sort_in_tempdb = ON
			,ignore_dup_key = OFF
			,drop_existing = OFF
			,online = OFF
			,allow_row_locks = ON
			,allow_page_locks = ON
			,FILLFACTOR = 90
			,optimize_for_sequential_key = OFF
			) ON [caps_payroll_index_fg]
GO

CREATE NONCLUSTERED INDEX [IX_sb_vw_cost_code_export_cpas_idclient_pr_cost_group_id_cgd_cost_code_id_cgd_cat_type_id] ON [CapsPay].[sb_vw_cost_code_export_cpas] ([idclient], [pr_cost_group_id], [cgd_cost_code_id], [cgd_cat_type_id]) INCLUDE ([count]) ON [PRIMARY]
GO
CREATE NONCLUSTERED INDEX [IX_sb_vw_cost_code_export_cpas_cl_eor_id_cg_eor_id_cgd_cat_type_id] ON [CapsPay].[sb_vw_cost_code_export_cpas] ([cl_eor_id], [cg_eor_id], [cgd_cat_type_id]) ON [PRIMARY]
GO

