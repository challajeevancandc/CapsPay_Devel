package com.capspay.dao.eor;


import java.util.List;

import com.capspay.model.eor.EorSUI;

public interface EorSUIDao {

	List<EorSUI> getEorSUIList(Long eorId, Integer year);

	EorSUI saveOrUpdateEorSUI(EorSUI eorSUI);

	List<Object[]> getYearComboList(Long ideor, String filterParam);
}
