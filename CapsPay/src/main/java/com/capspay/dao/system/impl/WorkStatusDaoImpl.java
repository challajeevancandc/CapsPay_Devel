package com.capspay.dao.system.impl;

import java.util.ArrayList;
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

import com.capspay.dao.system.WorkStatusDao;
import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.model.system.WorkStatus;

/**
 * DB layer for the su_work_status table
 * 
 * @author svangara
 * 
 */

@Repository
public class WorkStatusDaoImpl implements WorkStatusDao {

	private static final Logger logger = LoggerFactory.getLogger(WorkStatusDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<WorkStatusDto> getWorkStatusList(String contractType,Integer unionLocalId) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusList");
		if (unionLocalId == null) {
			unionLocalId = 0;
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractType", contractType);
		params.put("unionLocalId", unionLocalId);
		return sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusList", params);
	}

	@Override
	public WorkStatus saveOrUpateWorkStatus(WorkStatus workStatus) {
		logger.info("WorkStatusDaoImpl -> saveOrUpateWorkStatus");
		workStatus = entityManager.merge(workStatus);
		return workStatus;
	}

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListByDistinctStatus");
		List<WorkStatusComboDto> workStatusComboDtoDistinctList = new ArrayList<WorkStatusComboDto>();
		workStatusComboDtoDistinctList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListByDistinctStatus");
		return workStatusComboDtoDistinctList;
	}

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListForDayType() {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListForDayType");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListForDayType");
		return workStatusComboDtoList;
	}

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListAddPayCode() {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListAddPayCode");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListAddPayCode");
		return workStatusComboDtoList;
	}

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListByStatus(String contractType, String workStatus) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListByStatus");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractType", contractType);
		params.put("workStatus", workStatus);
		workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListByStatus", params);
		return workStatusComboDtoList;
	}
	
	@Override
	public List<TCWorkStatusComboDto> getWorkStatusComboListByUnionId(String contractType, String unionId, Integer isInternalUser) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListByUnionId");
		List<TCWorkStatusComboDto> workStatusComboDtoList = new ArrayList<TCWorkStatusComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractType", contractType);
		params.put("unionId", unionId);
		params.put("isInternalUser", isInternalUser);
		workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListByUnionId", params);
		if(workStatusComboDtoList.size() == 0 && unionId.length() > 0) {
			workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListWithNoUnion", params);
		}
		return workStatusComboDtoList;
	}

	@Override
	public List<TCWorkStatusComboDto> getWorkStatusByProjectIdAndUnionIdAndWorkStatus(Integer projectId, String unionId, Integer isInternalUser, String workStatus) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusByUnionIdAndProjectId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("unionId", unionId);
		params.put("workStatus", workStatus);
		params.put("isInternalUser", isInternalUser);
		List<TCWorkStatusComboDto> workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusByProjectIdAndUnionIdAndWorkStatus", params);
		if(workStatusComboDtoList == null && !unionId.isEmpty()) {
			workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusWithNoUnionByProjectIdAndWorkStatus", params);
		}
		return workStatusComboDtoList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}