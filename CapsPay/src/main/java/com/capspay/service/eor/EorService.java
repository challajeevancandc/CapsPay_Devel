package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.EorDto;
import com.capspay.dto.eor.EorStatusDto;

public interface EorService {

	List<EorDto> getEorComboList(String filterParam) throws Exception;

	List<EorDto> getEorList() throws Exception;

	EorDto saveOrUpdateEor(EorDto eorDto) throws Exception;

	List<EorStatusDto> getEorStatusList(Integer eorId) throws Exception;
}
