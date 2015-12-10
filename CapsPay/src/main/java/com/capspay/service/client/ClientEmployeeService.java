package com.capspay.service.client;

import java.util.List;

import com.capspay.dto.client.ClientEmployeeDto;

public interface ClientEmployeeService {
	
	public List<ClientEmployeeDto> getClientEmployeeList(Long clientId, String lastName, Integer page, Integer startIndex,Integer pageSize, String sortColumn, String sortOrder, String filterParam) throws Exception;
	
	public ClientEmployeeDto saveOrUpdateClientEmployee(ClientEmployeeDto clientEmployeeDto) throws Exception;
	
	public Long getTotalClientEmployees(Long clientId, String lastName) throws Exception;
	
	public List<ClientEmployeeDto> getClientEmployeeSearchList(Long clientId, Long projectId, String lastName, String firstName, String ssn) throws Exception;

}
