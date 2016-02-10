package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.EorEmployeeDto;

public interface EorEmployeeService {

	List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String ssn, String lastName, Integer employeeId,
			String phone, String corporation, String corporationFedId,
			String firstName, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection, String filter)
			throws Exception;

	
}
