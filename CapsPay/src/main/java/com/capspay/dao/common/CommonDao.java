package com.capspay.dao.common;

import java.util.List;

public interface CommonDao {

	List<Object[]> getContractList(String filterByParam, String orderByParam1,
			String orderByParam2);

	List<Object[]> getLookupComboList(String filterParam);

	List<Object[]> getCountryList(String filterParam);

	List<Object[]> getHireLocationList(String filterParam);

	List<Object[]> getStateList(String filterParam);

	List<Object[]> getLocationList(String filterParam);

	List<Object[]> getOfficeList(String filterParam);

	List<Object[]> getWorkStatusListByDistinctStatus(String filterParam);

	List<Object[]> getBenefitGroupList(String filterParam);

	List<Object[]> getHolidayList(String filterParam);

	List<Object[]> getGLAccountList(String filterParam);

	List<Object[]> getCostGroupList(Long ideor, String filterParam);

	List<Object[]> getCategoryTypeList(Long ideor, String filterParam);

	List<Object[]> getOverheadTypeList(Long ideor, String filterParam);
	
	List<Object[]> getWcGroupList(String filterParam);
	
	List<Object[]> getWcCodeList(String filterParam);
	
	List<Object[]> getUnionList(String filterParam);
	
	List<Object[]> getDeductionClassList(String filterParam);
}
