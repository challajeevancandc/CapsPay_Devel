package com.capspay.service.system;

import java.util.List;
import com.capspay.dto.system.PayTypeMappingDto;

public interface PayTypeMappingService {

	List<PayTypeMappingDto> getPayTypeMappingList() throws Exception;

	PayTypeMappingDto saveOrUpdatePayTypeMapping(PayTypeMappingDto payTypeMappingDto) throws Exception;
}
