package com.capspay.dao.client;

import java.util.List;

import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.model.client.ClientEmployee;

public interface ClientEmployeeDao {

    public List<ClientEmployeeDto> getClientEmployeeList(Long clientId, String lastName, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParam);

    public ClientEmployee saveOrUpdateClientEmployee(ClientEmployee clientEmployee);

    public Long getTotalClientEmployees(Long clientId, String lastName);

    public List<ClientEmployeeDto> getClientEmployeeSearchList(Long clientId, Long projectId, String lastName, String firstName, String ssn);
}
