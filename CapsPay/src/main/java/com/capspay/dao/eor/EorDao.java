package com.capspay.dao.eor;

import java.util.List;

import com.capspay.model.eor.Eor;

public interface EorDao {
	
	List<Eor> getEorComboList(String filterParam);
}
