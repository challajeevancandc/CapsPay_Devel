package com.capspay.dao.batch.Impl;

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

import com.capspay.dao.batch.BatchExpenseCostCodeDao;
import com.capspay.dto.batch.BatchExpenseCostCodeDto;
import com.capspay.model.batch.BatchExpenseCostCode;

@Repository
public class BatchExpenseCostCodeDaoImpl implements BatchExpenseCostCodeDao {
	private static final Logger logger = LoggerFactory.getLogger(BatchExpenseCostCodeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(Long batchId, Long contractId) {
		logger.info("BatchExpenseCostCodeDaoImpl -> getBatchExpenseCostCodeList");
		List<BatchExpenseCostCodeDto> batchExpenseCostCodeDtoList = new ArrayList<BatchExpenseCostCodeDto>();
		Map<String, Object> parms = new HashMap<String, Object>();
		parms.put("batchId", batchId);
		parms.put("contractId", contractId);
		batchExpenseCostCodeDtoList = sessionTemplate.selectList("batchExpenseCostCodeSqlMap.getBatchExpenseCostCodeList", parms);
		return batchExpenseCostCodeDtoList;
	}

	@Override
	public BatchExpenseCostCode saveOrUpdateBatchExpenseCostCode(BatchExpenseCostCode batchExpenseCostCode) {
		logger.info("BatchExpenseCostCodeDaoImpl -> saveOrUpdateBatchExpenseCostCode");
		batchExpenseCostCode = entityManager.merge(batchExpenseCostCode);
		return batchExpenseCostCode;
	}

	@Override
	public BatchExpenseCostCodeDto getBatchExpenseCostCodeListById(Long batchExpenseCostCodeId) {
		logger.info("BatchExpenseCostCodeDaoImpl -> getBatchExpenseCostCodeListById");
		BatchExpenseCostCodeDto batchExpenseCostCodeDto = new BatchExpenseCostCodeDto();
		batchExpenseCostCodeDto = sessionTemplate.selectOne("batchExpenseCostCodeSqlMap.getBatchExpenseCostCodeListById", batchExpenseCostCodeId);
		return batchExpenseCostCodeDto;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
