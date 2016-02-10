package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.EorEmployeeDto;

public interface EorEmployeeDao {

	List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String ssn, String lastName, Integer employeeId,
			String phone, String corporation, String corporationFedId,
			String firstName, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection, String filter);
}
