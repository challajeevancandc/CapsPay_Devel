package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.combo.BenefitGroupComboDto;
import com.capspay.dto.combo.CategoryTypeComboDto;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.combo.DeductionClassComboDto;
import com.capspay.dto.combo.GLAccountComboDto;
import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.combo.OverheadTypeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.combo.WcCodeComboDto;
import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.common.CountryDto;
import com.capspay.dto.common.StateDto;

public interface CommonService {
	List<LookupComboDto> getLookupComboList(String filterParam);

	/* List<ContractDto> getContractsList(String filterParam); */
	List<ContractComboDto> getContractsList(String filterByParam,
			String orderByParam1, String orderByParam2);

	List<CountryDto> getCountryList(String filterParam);

	List<StateDto> getStateList(String filterParam);

	List<HireLocationComboDto> getHireLocationList(String filterParam);

	List<LocationComboDto> getLocationList(String filterParam);

	List<OfficeComboDto> getOfficeList(String filterParam);

	List<WorkStatusComboDto> getWorkStatusListByDistinctStatus(
			String filterParam);

	List<BenefitGroupComboDto> getBenefitGroupList(String filterParam);

	List<HolidayDefinitionComboDto> getHolidayList(String filterParam);

	List<GLAccountComboDto> getGLAccountList(String filterParam);

	List<CostGroupComboDto> getCostGroupList(Long ideor, String filterParam);

	List<CategoryTypeComboDto> getCategoryTypeList(Long ideor,
			String filterParam);

	List<OverheadTypeComboDto> getOverheadTypeList(Long ideor,
			String filterParam);

	List<WcGroupComboDto> getWcGroupList(String filterParam);
	
	List<WcCodeComboDto> getWcCodeList(String filterParam);
	
	List<UnionComboDto> getUnionList(String filterParam);
	
	List<DeductionClassComboDto> getDeductionClassList(String filterParam);
}
