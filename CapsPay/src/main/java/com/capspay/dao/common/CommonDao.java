package com.capspay.dao.common;

import java.util.List;

import com.capspay.model.setup.Contract;
import com.capspay.model.system.Lookup;

public interface CommonDao {
	
	List<Contract> getContractList(String filterParam);
	List<Lookup> getLookupComboList(String filterParam);
}
