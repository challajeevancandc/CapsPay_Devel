package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.EorClientEmployeeDto;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.model.client.ClientEmployee;

public interface ClientEmployeeService {
	
	public List<ClientEmployeeDto> getClientEmployeeList(Integer clientId, String lastName, Integer page, Integer startIndex,Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception;
	
	public ClientEmployeeDto saveOrUpdateClientEmployee(ClientEmployeeDto clientEmployeeDto) throws Exception;
	
	public Integer getTotalClientEmployees(Integer clientId, String lastName, String filter) throws Exception;
	
	public List<EorClientEmployeeDto> getClientEmployeeSearchList(Integer clientId, Integer projectId, String lastName, String firstName, String sscn, Integer eorId) throws Exception;

	ClientEmployee createDraftClientEmployeeFromEorEmployeeData(EorEmployeeDataDto eorEmployeeDataDto) throws Exception;

	EorClientEmployeeDto getEorEmployeeTypeDetails(Integer eorEmployeeId, Integer clientId) throws Exception;

}
