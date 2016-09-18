SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE VIEW [CapsPay].[vwIF_BarryFialkTiers] ([tier], [union_local], [am_contract_type])
AS 
   SELECT 'Tier1' AS tier, '100' AS union_local, 'BAR' AS am_contract_type
    UNION
   SELECT 'Tier2' AS tier, '100' AS union_local, 'BAR2' AS am_contract_type
    UNION
   SELECT 'Tier3' AS tier, '100' AS union_local, 'BAR3' AS am_contract_type
    UNION
   SELECT 'Tier4' AS tier, '100' AS union_local, 'BAR4' AS am_contract_type
    UNION
   SELECT 'Tier5' AS tier, '100' AS union_local, 'BAR5' AS am_contract_type
















GO


