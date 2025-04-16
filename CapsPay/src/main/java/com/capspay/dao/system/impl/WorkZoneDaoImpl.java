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

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;

	@Override
	public List<WorkZoneDto> getWorkZoneList(String contractType, Integer unionLocalId) {
		logger.info("WorkZoneDaoImpl -> getWorkZoneList");
		if (unionLocalId == null) {
			unionLocalId = 0;
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractType", contractType);
		params.put("unionLocalId", unionLocalId);
		return sessionTemplate.selectList("workZoneComboSqlMap.getWorkZoneList", params);
	}

	@Override
	public WorkZone saveOrUpateWorkZone(WorkZone workZone) {
		logger.info("WorkZoneDaoImpl -> saveOrUpateWorkZone");
		workZone = entityManager.merge(workZone);
		return workZone;
	}

	@Override
	public List<WorkZoneDto> getWorkZoneComboList(final String contractType, final Integer unionLocalId) {
		logger.info("WorkZoneServiceImpl -> getWorkZoneComboList");
		List<WorkZoneDto> workZoneDtoList = new ArrayList<WorkZoneDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractType", contractType);
		params.put("unionLocalId", unionLocalId);
		workZoneDtoList = sessionTemplate.selectList("workZoneComboSqlMap.getWorkZoneComboList", params);
		return workZoneDtoList;
	}
	
	@Override
	public List<WorkZoneDto> getWorkZoneComboListByUnionId(final String contractType, final String unionId) {
		logger.info("WorkZoneServiceImpl -> getWorkZoneComboListByUnionId");
		List<WorkZoneDto> workZoneDtoList = new ArrayList<WorkZoneDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractType", contractType);
		params.put("unionId", unionId);
		workZoneDtoList = externalRSessionTemplate.selectList("workZoneComboSqlMap.getWorkZoneComboListByUnionId", params);
		if(workZoneDtoList.size() == 0 && unionId.length() > 0) {
			workZoneDtoList = externalRSessionTemplate.selectList("workZoneComboSqlMap.getWorkZoneComboListWithNoUnion", contractType);
		}
		return workZoneDtoList;
	}

	@Override
	public List<WorkZoneDto> getWorkZoneByProjectIdAndUnionIdAndWorkZone(Integer projectId, String unionId, String workZone) {
		logger.info("WorkZoneServiceImpl -> getWorkZoneComboListByProjectIdAndUnionId");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("unionId", unionId);
		params.put("workZone", workZone);
		List<WorkZoneDto> workZoneDto = externalRSessionTemplate.selectList("workZoneComboSqlMap.getWorkZoneByProjectIdAndUnionIdAndWorkZone", params);
		if(workZoneDto == null && !unionId.isEmpty()) {
			workZoneDto = externalRSessionTemplate.selectList("workZoneComboSqlMap.getWorkZoneWithNoUnionByProjectIdAndWorkZone", params);
		}
		return workZoneDto;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
