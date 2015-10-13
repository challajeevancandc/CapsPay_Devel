package com.capspay.service.setup;

import java.util.List;

import com.capspay.dto.combo.BenefitGroupComboDto;
import com.capspay.dto.setup.BenefitGroupDto;

public interface BenefitGroupService {

	List<BenefitGroupDto> getBenefitGroupList() throws Exception;

	BenefitGroupDto saveOrUpdateBenefitGroup(BenefitGroupDto benefitGroupDto) throws Exception;

	List<BenefitGroupComboDto> getBenefitGroupComboList(String filterParam) throws Exception;
}
