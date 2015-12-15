package com.capspay.dao.system;

import java.util.List;

import com.capspay.dto.system.WcMappingDto;
import com.capspay.model.system.WcMapping;

public interface WcMappingDao {

	List<WcMappingDto> getAllWcMappingList(Integer workersCompensationId);

	WcMapping saveOrUpdateWcMapping(WcMapping wcMapping);
}
