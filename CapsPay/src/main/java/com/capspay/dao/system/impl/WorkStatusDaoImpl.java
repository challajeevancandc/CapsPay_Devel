package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WorkStatusDao;
import com.capspay.dto.combo.WorkStatusComboDto;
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

	/**
	 * get all WorkStatus values from database and assign it to list of
	 * WorkStatus dtos.
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<WorkStatus> getWorkStatusList(String contractType, Long unionLocalId) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusList");
		List<WorkStatus> workStatusList = new ArrayList<WorkStatus>();
		Query query = null;
		try {
			query = entityManager.createNamedQuery(WorkStatus.GET_WORK_STATUS_LIST);
			query.setParameter("contractType", contractType);
			if (unionLocalId == null) {
				query.setParameter("unionLocalId", 0L);
			} else {
				query.setParameter("unionLocalId", unionLocalId);
			}
			workStatusList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusList;
	}
	
	/**
	 * adding/updating/deleting  WorkStatus values to database.
	 */

	@Override
	public WorkStatus saveOrUpateWorkStatus(WorkStatus workStatus) {
		logger.info("WorkStatusDaoImpl -> saveOrUpateWorkStatus");
		try {
			workStatus = entityManager.merge(workStatus);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatus;
	}
	
	/**
	 * to get the all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 */

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListByDistinctStatus");
		List<WorkStatusComboDto> workStatusComboDtoDistinctList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoDistinctList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListByDistinctStatus");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusComboDtoDistinctList;
	}
	
	/**
	 * to get the all Work ZOne combo list for Day Type
	 * 
	 * @author svangara
	 */

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListForDayType() {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListForDayType");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListForDayType");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusComboDtoList;
	}
	
	/**
	 * to get the all Work Status combo list Add Pay COde
	 * 
	 * @author svangara
	 */

	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListAddPayCode() {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListAddPayCode");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListAddPayCode");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusComboDtoList;
	}
	
	@Override
	public List<WorkStatusComboDto> getWorkStatusComboListByStatus(String contractType, String workStatus) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListByStatus");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractType", contractType);
		params.put("workStatus", workStatus);
		workStatusComboDtoList = sessionTemplate.selectList("workStatusComboSqlMap.getWorkStatusComboListByStatus",params);
		return workStatusComboDtoList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}