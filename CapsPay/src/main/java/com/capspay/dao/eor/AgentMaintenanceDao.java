package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.AgentMaintenanceDto;
import com.capspay.model.eor.AgentMaintenance;

public interface AgentMaintenanceDao {
	
	List<AgentMaintenanceDto> getAgentMaintenanceList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter);
	
	Integer getTotalAgentMaintenance(String filter);

	AgentMaintenance saveOrUpdateAgentMaintenance(AgentMaintenance agentMaintenance);

	String getAgentNumberById(Integer agentId);

	Integer checkEmployeeByAgentId(Integer agentId);
}
