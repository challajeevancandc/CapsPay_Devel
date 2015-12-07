package com.capspay.dao.batch.Impl;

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

import com.capspay.dao.batch.BatchDeductionDao;
import com.capspay.dto.batch.BatchDeductionDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.model.batch.BatchDeduction;

@Repository
public class BatchDeductionDaoImpl implements BatchDeductionDao {

	private static final Logger logger = LoggerFactory.getLogger(BatchDeductionDaoImpl.class);

	@PersistenceContext
	EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<DeductionTypeDto> getDeductionTypeComboList(String lookup, Integer isUnionDeduction, Integer isAllowForBatch, Integer isAllowForTc, Integer isRestrictToClient) {
		logger.info("BatchDeductionDaoImpl -> getDeductionTypeComboList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		isUnionDeduction = 0;
		isAllowForBatch = 1;
		if (isUnionDeduction != null) {
			params.put("isUnionDeduction", isUnionDeduction);
		}
		if (isAllowForBatch != null) {
			params.put("isAllowForBatch", isAllowForBatch);
		}
		if (isAllowForTc != null) {
			params.put("isAllowForTc", isAllowForTc);
		}
		if (isRestrictToClient != null) {
			params.put("isRestrictToClient", isRestrictToClient);
		}
		
		return sessionTemplate.selectList("batchDeductionSqlMap.getDeductionTypeComboList", params);
	}
	
	@Override
	public List<BatchDeductionDto> getBatchDeductionList(final Long batchId) {
		logger.info("BatchDeductionDaoImpl -> getBatchDeductionList");
		return sessionTemplate.selectList("batchDeductionSqlMap.getBatchDeductionList", batchId);
	}

	@Override
	public BatchDeduction saveOrUpdateBatchDeduction(BatchDeduction batchDeduction) {
		logger.info("BatchDeductionDaoImpl -> saveOrUpdateBatchDeduction");
		return entityManager.merge(batchDeduction);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
