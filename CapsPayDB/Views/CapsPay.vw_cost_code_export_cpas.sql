SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [CapsPay].[vw_cost_code_export_cpas] WITH SCHEMABINDING AS
SELECT           pr.client_id         AS idclient,
                 cgo.cost_group_id    AS idcost_group,
                 cgo.eor_id           AS ideor,
                 cc.tk1_val,
                 cgo.tk1_val          AS tk1_val_fringe,
                 cat.cat_type_id      AS idcat_type,
                 cat.cat_type,
                 coh.overhead_type_id AS idoverhead_type,
                 coh.overhead_type,
				 COUNT_BIG(*)         AS [count]
      FROM       capspay.cl_client cl
      JOIN       capspay.cl_project pr ON cl.client_id = pr.client_id
                                          AND cl.is_deleted = 0
                                          AND pr.is_deleted = 0
      JOIN       capspay.cc_cost_group cg ON cg.cost_group_id = COALESCE(pr.cost_group_id, cl.cost_group_id)
                                             AND cg.eor_id = cl.eor_id
      JOIN       capspay.cc_cost_group_detail cgd ON cg.cost_group_id = cgd.cost_group_id
                                                     AND cgd.cost_group_id = COALESCE(pr.cost_group_id, cl.cost_group_id)
                                                     AND cg.is_deleted = 0
                                                     AND cgd.is_deleted = 0
      JOIN       capspay.cc_cat_type cat ON cgd.cat_type_id = cat.cat_type_id
                                            AND cg.eor_id = cat.eor_id
                                            AND cat.is_deleted = 0
      JOIN       capspay.cc_cost_group_overhead cgo ON cgo.cat_type_id = cat.cat_type_id
                                                       AND cgo.cost_group_id = COALESCE(pr.cost_group_id, cl.cost_group_id)
                                                       AND cgo.eor_id = cat.eor_id
                                                       AND cgo.is_deleted = 0
      INNER JOIN capspay.cc_overhead_type coh ON coh.eor_id = cl.eor_id
                                                 AND coh.is_deleted = 0
                                                 AND coh.overhead_type_id = cgo.overhead_type_id
      INNER JOIN capspay.cc_cost_code cc ON cc.cost_code_id = cgd.cost_code_id
                                            AND cc.is_deleted = 0
                                            AND cc.eor_id = cg.eor_id
GROUP BY         pr.client_id,
                 cgo.cost_group_id,
                 cgo.eor_id,
                 cc.tk1_val,
                 cgo.tk1_val,
                 cat.cat_type_id,
                 cat.cat_type,
                 coh.overhead_type_id,
                 coh.overhead_type;
GO

CREATE UNIQUE CLUSTERED INDEX [PK_vw_cost_code_export_cpas] ON [CapsPay].[vw_cost_code_export_cpas]
(
	[idclient] ASC,
	[idcost_group] ASC,
	[ideor] ASC,
	[tk1_val] ASC,
	[tk1_val_fringe] ASC,
	[idcat_type] ASC,
	[cat_type] ASC,
	[idoverhead_type] ASC,
	[overhead_type] ASC
)WITH (MAXDOP=1, PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [Caps_Payroll_Index_fg]
GO

CREATE NONCLUSTERED INDEX [IX_vw_cost_code_export_cpas_idcost_group] ON [CapsPay].[vw_cost_code_export_cpas]
(
	[idcost_group] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = ON, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [Caps_Payroll_Index_fg]
GO



