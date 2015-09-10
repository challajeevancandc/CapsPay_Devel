package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.WcMapping;

public interface WcMappingDao {

	List<WcMapping> getAllWcMappingList(Long workersCompensationId);
	
	WcMapping saveOrUpdateWcMapping(WcMapping wcMapping);
}
