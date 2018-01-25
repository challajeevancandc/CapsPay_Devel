SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	  CREATE VIEW [CapsPay].[vw_union_contract_benefit_group]
	  AS
	  SELECT distinct benefitGroup.Benefit_group, uncontbenefit.effective_date, hgScheduleOcc.Schedule_Occupation_Id,  cont.Contract_id, unLocal.Union_Local_Id, unContBenefit.union_code, unContBenefit.Rate_group, unContBenefit.Production_code
	  FROM [CapsPay].hg_schedule_occupation hgScheduleOcc 
      INNER JOIN [CapsPay].hg_schedule hgSchedule ON hgScheduleOcc.Schedule_id = hgSchedule.Schedule_id
		AND hgScheduleOcc.Is_Deleted = 0
		AND hgSchedule.Is_Deleted = 0
      INNER JOIN [CapsPay].hg_union_contract unCont ON hgSchedule.Union_Contract_id = unCont.Union_Contract_id
		AND unCont.Is_Deleted = 0
      INNER JOIN [CapsPay].hg_union_contract_benefit_group unContBenefit ON unCont.Union_Contract_Id = unContBenefit.Union_Contract_id
                                                                  AND unContBenefit.Is_Deleted = 0
      INNER JOIN [CapsPay].ax_union_local unLocal ON unCont.Union_Local_Id = unLocal.Union_Local_id
		AND unLocal.Is_Deleted = 0
      INNER JOIN [CapsPay].hg_contract cont ON unCont.Contract_id = cont.Contract_id
		AND cont.Is_Deleted = 0
	  INNER JOIN [CapsPay].Hg_Contract_Type ct ON ct.contract_type_id = cont.contract_type_id
		AND ct.Is_Deleted = 0
      LEFT JOIN  [CapsPay].cc_benefit_group BenefitGroup ON unContBenefit.benefit_group_Id = BenefitGroup.benefit_group_id
                                                  AND BenefitGroup.Is_Deleted = 0
	  LEFT JOIN [CapsPay].[Cl_Project_Contract] projcont on projcont.contract_id = cont.contract_id
		AND projcont.Is_Deleted = 0




GO
