SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [capspay].[vw_cost_code_export_cpas]
AS
SELECT sb.[idclient]
	,cgo.[cost_group_id] AS [idcost_group]
	,cgo.[eor_id] AS [ideor]
	,cc.[tk1_val]
	,cgo.[tk1_val] AS [tk1_val_fringe]
	,cat.[cat_type_id] AS [idcat_type]
	,cat.[cat_type]
	,coh.[overhead_type_id] AS [idoverhead_type]
	,coh.[overhead_type]
FROM [capspay].[sb_vw_cost_code_export_cpas] sb WITH (NOEXPAND)
INNER JOIN capspay.[cc_cat_type] cat ON sb.[cgd_cat_type_id] = cat.[cat_type_id]
	AND sb.[cg_eor_id] = cat.[eor_id]
	AND cat.[is_deleted] = 0
INNER JOIN capspay.[cc_cost_group_overhead] cgo ON cgo.[cat_type_id] = cat.[cat_type_id]
	AND cgo.[cost_group_id] = coalesce(sb.[pr_cost_group_id], sb.[cl_cost_group_id])
	AND cgo.[eor_id] = cat.[eor_id]
	AND cgo.[is_deleted] = 0
INNER JOIN capspay.[cc_overhead_type] coh ON coh.[eor_id] = sb.[cl_eor_id]
	AND coh.[is_deleted] = 0
	AND coh.[overhead_type_id] = cgo.[overhead_type_id]
INNER JOIN capspay.[cc_cost_code] cc ON cc.[cost_code_id] = sb.[cgd_cost_code_id]
	AND cc.[is_deleted] = 0
	AND cc.[eor_id] = sb.[cg_eor_id]
GROUP BY sb.[idclient]
	,cgo.[cost_group_id]
	,cgo.[eor_id]
	,cc.[tk1_val]
	,cgo.[tk1_val]
	,cat.[cat_type_id]
	,cat.[cat_type]
	,coh.[overhead_type_id]
	,coh.[overhead_type];
GO