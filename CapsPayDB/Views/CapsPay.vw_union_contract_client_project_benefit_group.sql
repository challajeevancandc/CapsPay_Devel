SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	  CREATE VIEW [CapsPay].[vw_union_contract_client_project_benefit_group]
	  AS
	  SELECT distinct benefitGroup.Benefit_group, uncontbenefit.effective_date, hgScheduleOcc.Schedule_Occupation_Id,  cont.Contract_id, unLocal.Union_Local_Id, unContBenefit.union_code, unContBenefit.Rate_group, unContBenefit.Production_code, cbg.Benefit_Grp_id as client_benefit_grp_id, cbg.client_id, proj.project_id, pbg.Benefit_Grp_Id as project_benefit_grp_id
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
	  LEFT JOIN [CapsPay].cl_project proj on projcont.project_id = proj.project_id
		AND proj.Is_Deleted = 0
	  LEFT join [CapsPay].cl_client cli on proj.client_id = cli.client_id
		AND cli.Is_Deleted = 0
      LEFT JOIN [CapsPay].cl_client_benefit_grp cbg ON proj.Client_id = cbg.Client_Id
                                              AND cbg.benefit_group_Id = BenefitGroup.benefit_group_id
                                              AND cbg.Is_Deleted = 0
      LEFT JOIN [CapsPay].cl_project_benefit_grp pbg ON proj.Project_id = pbg.Project_Id
                                              AND pbg.benefit_group_Id = BenefitGroup.benefit_group_id
                                              AND pbg.Is_Deleted = 0





GO
