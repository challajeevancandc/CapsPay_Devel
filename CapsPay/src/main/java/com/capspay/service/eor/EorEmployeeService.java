package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.EorEmployeeSearchDto;

public interface EorEmployeeService {

	List<EorEmployeeSearchDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String searchBy, Integer page,
			Integer startIndex, Integer pageSize, String sortColumn,
			String sortDirection) throws Exception;

	
}
