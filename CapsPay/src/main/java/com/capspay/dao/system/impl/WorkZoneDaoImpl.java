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

import com.capspay.dao.system.WorkZoneDao;
import com.capspay.dto.system.WorkZoneDto;
import com.capspay.model.system.WorkZone;

@Repository
public class WorkZoneDaoImpl implements WorkZoneDao {

private static final Logger logger = LoggerFactory.getLogger(WorkZoneDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * get all WorkZone values from database and assign it to list of
	 * WorkZone dtos.
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<WorkZone> getWorkZoneList(String contractType, Long unionLocalId) {
		logger.info("WorkZoneDaoImpl -> getWorkZoneList");
		List<WorkZone> workZoneList = new ArrayList<WorkZone>();
		Query query = null;
		try {
			query = entityManager.createNamedQuery(WorkZone.GET_WORK_ZONE_LIST);
			query.setParameter("contractType", contractType);
			if (unionLocalId == null) {
				query.setParameter("unionLocalId", 0L);
			} else {
				query.setParameter("unionLocalId", unionLocalId);
			}
			workZoneList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workZoneList;
	}
	
	/**
	 * adding/updating/deleting  WorkZone values to database.
	 */

	@Override
	public WorkZone saveOrUpateWorkZone(WorkZone workZone) {
		logger.info("WorkZoneDaoImpl -> saveOrUpateWorkZone");
		try {
			workZone = entityManager.merge(workZone);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workZone;
	}
	
	@Override
	public List<WorkZoneDto> getWorkZoneComboList(final String contractType,final Long unionLocalId) {
		logger.info("WorkZoneServiceImpl -> getWorkZoneComboList");
		List<WorkZoneDto> WorkZoneDtoList = new ArrayList<WorkZoneDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractType", contractType);
		params.put("unionLocalId", unionLocalId);
		try {
			WorkZoneDtoList = sessionTemplate.selectList("workZoneComboSqlMap.getWorkZoneComboList", params);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return WorkZoneDtoList;
	}
	

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
