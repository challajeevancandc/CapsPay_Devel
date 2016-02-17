package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.EorEmployeeClientRehireDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;

public interface EorEmployeeDao {

	List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String ssn, String lastName, Integer employeeId,
			String phone, String corporation, String corporationFedId,
			String firstName, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection, String filter);
			
	List<EorEmployeeSearchDto> getEorEmployeeSearchByParams(Integer eorId,
			String searchType, String searchBy, Integer startIndex,
			Integer pageSize, String sortParams);
	
	List<EorEmployeeDataDto> getEorEmployeeDataDetails(Integer eorId, Integer eorEmployeeId);
	
	List<EorEmployeeClientRehireDto> getEorEmployeeClientRehireList(Integer eorId, Integer clientId, Integer eorEmployeeId);
}
