package com.capspay.dao.eor;


import java.util.List;

import com.capspay.model.eor.EorSUI;

public interface EorSUIDao {

	List<EorSUI> getEorSUIList(Integer eorId, Integer year);

	EorSUI saveOrUpdateEorSUI(EorSUI eorSUI);

	List<Object[]> getYearComboList(Integer ideor, String filterParam);
	
	Integer getExistingEorSuiId(Integer eorId, Integer year, String state, String effectiveDate);
}
