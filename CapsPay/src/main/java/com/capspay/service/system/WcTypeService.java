package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.combo.WcTypeComboDto;
import com.capspay.dto.system.WcTypeDto;

public interface WcTypeService {

	List<WcTypeDto> getAllWcTypeList(String contractType) throws Exception;

	WcTypeDto saveOrUpdateWcType(WcTypeDto wcTypeDto) throws Exception;
	
	List<WcTypeComboDto> getWcTypeComboListByContractType(String contractType) throws Exception;
}
