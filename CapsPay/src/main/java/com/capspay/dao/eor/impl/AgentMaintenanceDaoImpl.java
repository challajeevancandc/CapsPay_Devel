package com.capspay.dao.eor.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.AgentMaintenanceDao;
import com.capspay.dto.eor.AgentMaintenanceDto;
import com.capspay.model.eor.AgentMaintenance;
import com.capspay.utils.ApplicationConstants;

@Repository
public class AgentMaintenanceDaoImpl implements AgentMaintenanceDao {

	private static final Logger logger = LoggerFactory.getLogger(AgentMaintenanceDaoImpl.class);

	@PersistenceContext
	EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<AgentMaintenanceDto> getAgentMaintenanceList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) {
		logger.info("AgentMaintenanceDaoImpl -> getAgentMaintenanceList");
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "agentName";
		}

		if ((sortDirection == null) || (sortDirection.length() < 1)) {
			sortDirection = "ASC";
		}
		
		String orderCols = ApplicationConstants.EMPTY_STRING;
		if ("agentName".equalsIgnoreCase(sortColumn)) {
			orderCols = "t1.agent_name " + sortDirection + ", t1.agent_num";
		} else {
			if ("agentNumber".equalsIgnoreCase(sortColumn)) {
				orderCols = "t1.agent_num "+sortDirection+", t1.agent_name";
			}
			else {
				orderCols = "t1.agent_name "+ sortDirection + ", t1.agent_num";
			}
		}
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("orderCols", orderCols);
		parameterMap.put("startIndex", startIndex);
		parameterMap.put("filter", filter);
		return sessionTemplate.selectList("agentMaintenanceSqlMap.getAgentMaintenanceList", parameterMap);
	}

	@Override
	public Integer getTotalAgentMaintenance(String filter) {
		logger.info("AgentMaintenanceDaoImpl -> getTotalAgentMaintenance");
		
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("filter", filter);
		return sessionTemplate.selectOne("agentMaintenanceSqlMap.getTotalAgentMaintenance", parameterMap);
	}
	
	@Override
	public AgentMaintenance saveOrUpdateAgentMaintenance(AgentMaintenance agentMaintenance) {
		logger.info("AgentMaintenanceDaoImpl -> saveOrUpdateAgentMaintenance");
		agentMaintenance = entityManager.merge(agentMaintenance);
		return agentMaintenance;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public String getAgentNumberById(Integer agentId) {
		String agentNum = sessionTemplate.selectOne("agentMaintenanceSqlMap.getAgentNumByAgent", agentId);
		return agentNum;
	}

	@Override
	public Integer checkEmployeeByAgentId(Integer agentId) {
		Integer count = sessionTemplate.selectOne("agentMaintenanceSqlMap.checkEmployeeByAgentId", agentId);
		return CommonUtil.nullCheck(count);
	}
}
