package com.capspay.dao.common.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.common.AgentDao;
import com.capspay.dto.common.AgentDto;

@Repository
public class AgentDaoImpl implements AgentDao {

	private static final Logger logger = LoggerFactory.getLogger(VendorDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<AgentDto> getAgentList(String filterParams) {
		logger.info("AgentDaoImpl -> getAgentList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("filterParams", filterParams);
		return sessionTemplate.selectList("agentListSqlMap.getAgentList", params);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public AgentDto getAgentAddress(String ssn) {
		logger.info("AgentDaoImpl -> getAgentAddress");
		return sessionTemplate.selectOne("agentListSqlMap.getAgentAddress", ssn);
	
	}

}
