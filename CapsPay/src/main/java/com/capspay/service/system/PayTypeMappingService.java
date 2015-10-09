package com.capspay.service.system;

import java.util.List;
import com.capspay.dto.system.PayTypeMappingDto;

public interface PayTypeMappingService {

	List<PayTypeMappingDto> getPayTypeMappingList();

	PayTypeMappingDto saveOrUpdatePayTypeMapping(PayTypeMappingDto payTypeMappingDto);
}
