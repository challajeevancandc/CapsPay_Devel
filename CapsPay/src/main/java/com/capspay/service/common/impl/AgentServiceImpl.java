package com.capspay.service.common.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.AgentDao;
import com.capspay.dto.common.AgentDto;
import com.capspay.service.common.AgentService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service (value = "agentService")
public class AgentServiceImpl extends ConcurrencyControllServiceUtility implements AgentService {

	private static final Logger logger = LoggerFactory.getLogger(AgentServiceImpl.class);
	
	@Autowired
	AgentDao agentDao;
	
	@Override
	public List<AgentDto> getAgentList(String param, String paramValue) throws Exception {
		logger.info("AgentServiceImpl -> getAgentList");
		try {
			StringBuilder filterParams = new StringBuilder();
			if ("agentNumber".equals(param)) {
				filterParams.append(" AND t1.agent_num LIKE '%" + paramValue + "%'");	
			} else if ("agentName".equals(param)) {
				filterParams.append(" AND t1.agent_name LIKE '%" + paramValue + "%'");
			}
			return agentDao.getAgentList(filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	
	public AgentDto getAgentAddress(String ssn) {
		
		logger.info("AgentServiceImpl -> getAgentList");
		AgentDto agntDto=new AgentDto();
		try {
			return agentDao.getAgentAddress(ssn);
		}
		catch(Exception e) {
			
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	
		}
	

	public void setAgentDao(AgentDao agentDao) {
		this.agentDao = agentDao;
	}

}
