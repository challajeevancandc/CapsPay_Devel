package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.model.client.ClientEmployee;

public interface ClientEmployeeDao {

    public List<ClientEmployeeDto> getClientEmployeeList(Integer clientId, String lastName, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParams);

    public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee);

    public Integer getTotalClientEmployees(Integer clientId, String lastName, String filter);

    public List<ClientEmployeeDto> getClientEmployeeSearchList(Integer clientId, Integer projectId, String lastName, String firstName, String ssn);
    
    public ClientEmployeeDto getOneEmEmployee(Integer clientEmployeeId);
    
    public Long getEmployeeKey(Integer clientId, String amEmployeeNumber, String lastName, String firstName);
    
    public String checkEmployeeNumber(Integer clientId, String amEmployeeNumber);

	public ClientEmployeeDto getClientEmployeeByClientIdAndEorEmployeeId(Integer clientId, Integer eorEmployeeId);

	public boolean checkClientEmployeeInUse(Integer clientEmployeeId);

	public void deleteClientEmployeeById(Integer clientEmployeeId);
}
