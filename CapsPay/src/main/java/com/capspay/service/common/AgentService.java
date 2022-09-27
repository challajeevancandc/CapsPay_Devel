package com.capspay.service.common;

import java.util.List;

import com.capspay.dto.common.AgentDto;

public interface AgentService {

	List<AgentDto> getAgentList(String param, String paramValue) throws Exception;

	AgentDto getAgentAddress(String ssn);

}
