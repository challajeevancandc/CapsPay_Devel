package com.capspay.dao.projects.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.projects.ProjectAccruedDao;
import com.capspay.dto.projects.ProjectAccruedDto;
import com.capspay.utils.ApplicationConstants;

@Repository
public class ProjectAccruedDaoImpl implements ProjectAccruedDao {

	private static final Logger logger = LoggerFactory.getLogger(ProjectAccruedDaoImpl.class);

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ProjectAccruedDto> getProjectProjectAccruedList(Integer projectId, String startOfWeekFrom, String startOfWeekTo, Integer fringeTypeId, String showPendingBatches, String filter, String sortParam, String sortDirection, Integer pageOffset, Integer pageLimit) {
		logger.info("ProjectAccruedDaoImpl -> getProjectProjectAccruedList");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("projectId", projectId);
		parameterMap.put("startOfWeekFrom", (startOfWeekFrom == null || startOfWeekFrom.equals(ApplicationConstants.EMPTY_STRING)) ? null : startOfWeekFrom);
		parameterMap.put("startOfWeekTo", (startOfWeekTo == null || startOfWeekTo.equals(ApplicationConstants.EMPTY_STRING)) ? null : startOfWeekTo);
		parameterMap.put("fringeTypeId", fringeTypeId);
		parameterMap.put("showPendingBatches", showPendingBatches);
		parameterMap.put("filter", filter);
		parameterMap.put("orderBy", sortParam +" "+sortDirection);
		parameterMap.put("pageOffset", pageOffset);
		parameterMap.put("pageLimit", pageLimit);
		return sessionTemplate.selectList("projectAccruedSqlMap.getProjectProjectAccruedList", parameterMap);	
		}
	
	@Override
	public Integer payOutBatch(Integer batchId, Integer userId, Integer projectId, String fromDate, String toDate, Integer fringeTypeId) {
		logger.info("ProjectAccruedDaoImpl -> getProjectProjectAccruedList");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("batchId", batchId);
		parameterMap.put("userId", userId);
		parameterMap.put("projectId", projectId);
		parameterMap.put("fromDate", (fromDate == null || fromDate.equals(ApplicationConstants.EMPTY_STRING)) ? null : fromDate);
		parameterMap.put("toDate", (toDate == null || toDate.equals(ApplicationConstants.EMPTY_STRING)) ? null : toDate);
		parameterMap.put("fringeTypeId", fringeTypeId == 0 ? null : fringeTypeId);
		return sessionTemplate.selectOne("projectAccruedSqlMap.payOutBatch", parameterMap);	
		}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	
}
