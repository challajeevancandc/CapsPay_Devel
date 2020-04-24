package com.capspay.dao.system;

import java.util.List;
import java.util.Map;

import com.capspay.dto.system.PayTypeMappingDto;
import com.capspay.model.system.PayTypeMapping;

public interface PayTypeMappingDao {

	List<PayTypeMappingDto> getPayTypeMappingList();

	PayTypeMapping saveOrUpdatePayTypeMapping(PayTypeMapping payTypeMapping);

	PayTypeMappingDto getPayTypeMappingByPaycode(Map<String, Object> params);
}
