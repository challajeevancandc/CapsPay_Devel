package com.capspay.dao.common;

import java.util.List;

import com.capspay.dto.common.AgentDto;

public interface AgentDao {
	
	List<AgentDto> getAgentList(String filterParams);
	AgentDto getAgentAddress(String ssn);
}
