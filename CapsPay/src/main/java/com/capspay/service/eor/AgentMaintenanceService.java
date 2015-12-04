package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.AgentMaintenanceDto;

public interface AgentMaintenanceService {
	
	List<AgentMaintenanceDto> getAgentMaintenanceList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception;
	
	Long getTotalAgentMaintenance() throws Exception;

	AgentMaintenanceDto saveOrUpdateAgentMaintenance(AgentMaintenanceDto agentMaintenanceDto) throws Exception;
}
