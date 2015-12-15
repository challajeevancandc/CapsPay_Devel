package com.capspay.dao.projects.impl;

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

import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.combo.BatchHeaderComboDto;

@Repository
public class BatchDaoImpl implements BatchDao {
	
	private static final Logger logger = LoggerFactory.getLogger(BatchDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType) {
		logger.info("BatchDaoImpl -> getBatchHeaderComboList");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("batchStatus", batchStatus);
		params.put("batchType", batchType);
		try {
			if (batchStatus.isEmpty() && batchType.isEmpty()) {
				logger.info("BatchDaoImpl -> getBatchHeaderComboList");
				batchHeaderComboDtoList = sessionTemplate.selectList("batchHeaderComboSqlMap.getProjectHeaderComboList", projectId);
			} else {
				logger.info("BatchDaoImpl -> getProjectHeaderComboListOpenBatch");
				batchHeaderComboDtoList = sessionTemplate.selectList("batchHeaderComboSqlMap.getProjectHeaderComboListOpenBatch", params);
			}
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return batchHeaderComboDtoList;
	}
	
	@Override
	public List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Integer batchId, final Integer eorId, final Integer clientId) {
		logger.info("BatchDaoImpl -> getBatchHeaderComboByBatchNumber");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		try {
			batchHeaderComboDtoList = sessionTemplate.selectList("batchHeaderComboSqlMap.getBatchHeaderComboByBatchNumber", params);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return batchHeaderComboDtoList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
