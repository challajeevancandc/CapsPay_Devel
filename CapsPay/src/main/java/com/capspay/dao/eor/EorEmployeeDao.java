package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.EorEmployeeSearchDto;

public interface EorEmployeeDao {

	List<EorEmployeeSearchDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String searchBy, Integer startIndex,
			Integer pageSize, String sortParams);
}
