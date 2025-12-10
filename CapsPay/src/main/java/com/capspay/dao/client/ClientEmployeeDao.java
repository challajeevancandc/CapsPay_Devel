package com.capspay.dao.client;

import java.util.List;
import java.util.Map;

import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.combo.EorClientEmployeeDto;
import com.capspay.model.client.ClientEmployee;

public interface ClientEmployeeDao {

    public List<ClientEmployeeDto> getClientEmployeeList(Integer clientId, String lastName, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParams);

    public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee);

    public Integer getTotalClientEmployees(Integer clientId, String lastName, String filter);

    public List<EorClientEmployeeDto> getClientEmployeeSearchList(Integer clientId, Integer projectId, String lastName, String firstName, String sscn, Integer eorId);
    
    public ClientEmployeeDto getOneEmEmployee(Integer clientEmployeeId);
    
    public Long getEmployeeKey(Integer clientId, String amEmployeeNumber, String lastName, String firstName);
    
    public ClientEmployeeDto checkForExistingEmployee(Integer clientId, String amEmployeeNumber, Integer eorEmployeeId);

	public ClientEmployeeDto getClientEmployeeByClientIdAndEorEmployeeId(Integer clientId, Integer eorEmployeeId);

    public List<ClientEmployeeDto> getClientEmployeesWithFPSProjectsByEorEmployeeId(Integer eorEmployeeId);

	public boolean checkClientEmployeeInUse(Integer clientEmployeeId);

	public void deleteClientEmployeeById(Integer clientEmployeeId);

	List<Integer> getEorEmployeeBySsn(Integer eorId, String firstName, String lastName, String ssn);

	ClientEmployeeDto getClientEmployeeByNameAndSsn(Integer clientId, String ssn, String firstName, String lastName, Integer projectId, Integer contractId, Integer contractUnionId, Integer contractUnionScheduleId, Integer eorEmployeeId);

	void updateClientEmployeeById(Integer clientEmployeeId, Integer eorEmployeeId);
	
	public Long checkClientEmployeeToDelete(Integer clientEmployeeId);
	
	public void deleteProjectEmployeeByClientEmployee(Integer clientEmployeeId, Integer updateUser);

	public Map<String, Object> getClientEmployeeByEorEmployeeId(Integer clientId, Integer eorEmployeeId, String last4ssn);

	EorClientEmployeeDto getEorEmployeeTypeDetails(Integer eorEmployeeId, Integer clientId) throws Exception;
}
