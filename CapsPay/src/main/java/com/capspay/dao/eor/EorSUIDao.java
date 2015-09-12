package com.capspay.dao.eor;


import java.util.List;

import com.capspay.model.eor.EorSUI;

public interface EorSUIDao {

	List<EorSUI> getEorSUIList(Long ideor, Integer year);

	EorSUI saveOrUpdateEorSUI(EorSUI eorSUI);

	//List<Integer> getYearComboList1(Long ideor, String filterParam);
	
	List<Object[]> getYearComboList(Long ideor, String filterParam);
}
