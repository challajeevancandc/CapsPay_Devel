package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AgentMaintenanceDao;
import com.capspay.dto.eor.AgentMaintenanceDto;
import com.capspay.model.eor.AgentMaintenance;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.eor.AgentMaintenanceService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

@Service("agentMaintenanceService")
@Transactional
public class AgentMaintenanceServiceImpl extends ConcurrencyControllServiceUtility implements AgentMaintenanceService {
	
	private static final Logger logger = LoggerFactory.getLogger(AgentMaintenanceServiceImpl.class);

	@Autowired
	AgentMaintenanceDao agentMaintenanceDao;

	@Autowired
	com.capspay.dao.common.CommonDao commonDao;

	@Override
	public List<AgentMaintenanceDto> getAgentMaintenanceList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("AgentMaintenanceServiceImpl -> getAgentMaintenanceList");
		List<AgentMaintenanceDto> agentMaintenanceDtoList = new ArrayList<AgentMaintenanceDto>();
		try {
			StringBuilder filterParams = getFilterParams(filter);
			agentMaintenanceDtoList = agentMaintenanceDao.getAgentMaintenanceList(page, startIndex, pageSize, sortColumn, sortDirection, filterParams.toString());
			return agentMaintenanceDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public Integer getTotalAgentMaintenance(String filter) throws Exception {
		logger.info("AgentMaintenanceServiceImpl -> getTotalAgentMaintenance");
		try {
			StringBuilder filterParams = getFilterParams(filter);
			return agentMaintenanceDao.getTotalAgentMaintenance(filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public AgentMaintenanceDto saveOrUpdateAgentMaintenance(AgentMaintenanceDto agentMaintenanceDto) throws Exception {
		logger.info("AgentMaintenanceServiceImpl -> saveOrUpdateAgentMaintenance");
		try {
			AgentMaintenance agentMaintenance = new AgentMaintenance();

			// Concurrency
			if (agentMaintenanceDto.getAgentId() != null && agentMaintenanceDto.getAgentId() > 0) {
				agentMaintenance = getEntityById(AgentMaintenance.class, agentMaintenanceDto.getAgentId());
				checkConcurrencyControl(agentMaintenance.getUpdateCount(), agentMaintenanceDto.getUpdateCount());
			}
			agentMaintenanceDto.setCreateDatetime(agentMaintenance.getCreateDatetime());
			BeanUtils.copyProperties(agentMaintenanceDto, agentMaintenance);
			// Save/Update
			if (agentMaintenance.getAgentId() == null || agentMaintenance.getAgentId() <= 0) {
				agentMaintenance.setAgentId(null);
				agentMaintenance.setUpdateCount(0);
				agentMaintenance.setCreateDatetime(new Date());
			} else {
				agentMaintenance.setUpdateCount(agentMaintenanceDto.getUpdateCount() + 1);
			}
			agentMaintenance.setUpdateDatetime(new Date());
			agentMaintenance = agentMaintenanceDao.saveOrUpdateAgentMaintenance(agentMaintenance);
			BeanUtils.copyProperties(agentMaintenance, agentMaintenanceDto);
			return agentMaintenanceDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	private StringBuilder getFilterParams(String filterParam) {
		StringBuilder filterParams = new StringBuilder();
		
		if (filterParam != null && !filterParam.isEmpty()) {
			// AND t1.client_name LIKE 'TEST%'
			
			List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
			
			for (Filter filter : filterList) {
				if ("agentNumber".equals(filter.getProperty())) {
					filterParams.append(" AND t1.agent_num LIKE '%" + filter.getValue() + "%'");	
				} else if ("agentName".equals(filter.getProperty())) {
					filterParams.append(" AND t1.agent_name LIKE '%" + filter.getValue() + "%'");	
				} else if ("city".equals(filter.getProperty())) {
					filterParams.append(" AND t1.city LIKE '%" + filter.getValue() + "%'");	
				} else if ("zip".equals(filter.getProperty())) {
					filterParams.append(" AND t1.zip LIKE '%" + filter.getValue() + "%'");	
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");	
		}
		
		return filterParams;
	}
	
	public void setAgentMaintenanceDao(AgentMaintenanceDao agentMaintenanceDao) {
		this.agentMaintenanceDao = agentMaintenanceDao;
	}

	@Override
	public Integer checkEmployeeByAgentId(Integer agentId) throws Exception {
		try {
			return agentMaintenanceDao.checkEmployeeByAgentId(agentId);
		} catch (Exception e) {
			commonDao.saveAPILog("checkEmployeeByAgentId", "Check Employee By AgentId","Exception in Class "+ ExceptionUtils.getStackTrace(e), null);
			throw e;
		}
	}
}
