package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.WcTypeDto;

public interface WcTypeService {

	List<WcTypeDto> getAllWcTypeList(String contractType);

	WcTypeDto saveOrUpdateWcType(WcTypeDto wcTypeDto);
}
