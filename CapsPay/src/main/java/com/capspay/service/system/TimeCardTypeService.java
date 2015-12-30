package com.capspay.service.system;

import java.util.List;

import com.capspay.dto.system.TimeCardTypeDto;

public interface TimeCardTypeService {
	
	List<TimeCardTypeDto> getTimeCardTypeList() throws Exception;

}
