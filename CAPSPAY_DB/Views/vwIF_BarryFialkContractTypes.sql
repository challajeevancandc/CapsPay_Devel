SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [CapsPay].[vwIF_BarryFialkContractTypes] 
AS 
SELECT
  hg_contract.Contract_Id           AS Contract_Id,
  hg_contract.contract_name        AS contract_name,
  hg_contract.description          AS description,
  hg_contract_type.contract_type        AS contract_type,
  hg_contract.am_contract_type     AS am_contract_type,
  vwIF_BarryFialkTiers.tier        AS tier,
  vwIF_BarryFialkTiers.union_local AS union_local
FROM ([CapsPay].hg_contract
   JOIN [CapsPay].vwIF_BarryFialkTiers
     ON (
		(hg_contract.am_contract_type = vwIF_BarryFialkTiers.am_contract_type)
		)
	)
	join [CapsPay].hg_contract_type on hg_contract.contract_type_id = hg_contract_type.contract_type_id









GO


