package com.capspay.dao.setup;

import java.util.List;

import com.capspay.model.setup.BenefitGroup;

public interface BenefitGroupDao {

	List<BenefitGroup> getBenefitGroupList();

	BenefitGroup saveOrUpdateBenefitGroup(BenefitGroup benefitGroup);
	
	List<BenefitGroup> getBenefitGroupComboList(String filterParam);
}
