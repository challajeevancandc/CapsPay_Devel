SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [CapsPay].[vwIF_GetOccupationList]
AS
SELECT
  c.Contract_Id       AS Contract_Id,
  c.contract_name    AS contract_name,
  hct.contract_type    AS contract_type,
  c.description      AS contract_description,
  sc.schedule_code   AS schedule_code,
  sc.schedule_name   AS schedule_name,
  sc.description     AS schedule_description,
  so.occ_code        AS occ_code,
  so.am_occ_code     AS am_occ_code,
  so.description     AS description,
  so.wcomp_type_code AS wcomp_type_code,
  vi.occ_code_in     AS occ_code_in,
  vi.occ_code_out    AS occ_code_out,
  un.union_id        AS union_id
FROM capspay.hg_schedule_occupation so
       JOIN capspay.hg_schedule sc
         ON so.Schedule_Id = sc.Schedule_Id
      JOIN capspay.hg_union_contract uc
        ON sc.Union_Contract_Id = uc.Union_Contract_Id
     JOIN capspay.hg_contract c
       ON uc.Contract_Id = c.Contract_Id
	  join capspay.hg_contract_type hct on c.Contract_Type_Id = hct.Contract_Type_Id
		and hct.Is_Deleted = 0
    LEFT JOIN capspay.vi_interface_occ_code_map vi
      ON c.Contract_Id = vi.Contract_Id
           AND so.occ_code = vi.occ_code_out
   LEFT JOIN capspay.ax_union_local un
     ON un.Union_Local_Id = uc.Union_Local_Id
WHERE so.Is_Deleted = 0
       AND sc.Is_Deleted = 0
       AND uc.Is_Deleted = 0
       AND c.Is_Deleted = 0
       AND un.Is_Deleted = 0


GO
