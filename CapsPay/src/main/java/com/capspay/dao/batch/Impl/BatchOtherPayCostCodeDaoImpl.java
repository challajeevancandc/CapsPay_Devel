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

import com.capspay.dao.batch.BatchOtherPayCostCodeDao;
import com.capspay.dto.batch.BatchOtherPayCostCodeDto;
import com.capspay.model.batch.BatchOtherPayCostCode;
@Repository
public class BatchOtherPayCostCodeDaoImpl implements BatchOtherPayCostCodeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(BatchOtherPayCostCodeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<BatchOtherPayCostCodeDto> getBatchOtherPayCostCodeList(Integer batchId, Integer contractId) {
		logger.info("BatchOtherPayCostCodeDaoImpl -> getBatchOtherPayCostCodeList");
		List<BatchOtherPayCostCodeDto> batchOtherPayCostCodeDtoList = new ArrayList<BatchOtherPayCostCodeDto>();
		Map<String, Object> parms = new HashMap<String, Object>();
		parms.put("batchId", batchId);
		parms.put("contractId", contractId);
		batchOtherPayCostCodeDtoList = sessionTemplate.selectList("batchOtherPayCostCodeSqlMap.getBatchOtherPayCostCodeList", parms);
		return batchOtherPayCostCodeDtoList;
	}

	@Override
	public BatchOtherPayCostCode saveOrUpdateBatchOtherPayCostCode(BatchOtherPayCostCode batchOtherPayCostCode) {
		logger.info("BatchOtherPayCostCodeDaoImpl -> saveOrUpdateBatchOtherPayCostCode");
		batchOtherPayCostCode = entityManager.merge(batchOtherPayCostCode);
		return batchOtherPayCostCode;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
