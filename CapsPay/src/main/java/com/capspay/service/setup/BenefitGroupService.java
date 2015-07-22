package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.BenefitGroupComboDto;
import com.capspay.dto.setup.BenefitGroupDto;

public interface BenefitGroupService {

	List<BenefitGroupDto> getBenefitGroupList();

	BenefitGroupDto saveOrUpdateBenefitGroup(BenefitGroupDto benefitGroupDto);

	List<BenefitGroupComboDto> getBenefitGroupComboList(String filterParam);
}
