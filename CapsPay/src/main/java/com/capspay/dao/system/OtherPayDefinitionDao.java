package com.capspay.dao.system;

import java.util.List;

import com.capspay.model.system.OtherPayDefinition;

public interface OtherPayDefinitionDao {
	List<OtherPayDefinition> getOtherPayDefinitionList();
	OtherPayDefinition saveOrUpdateOtherPayDefinition(OtherPayDefinition hireLocation);
}
