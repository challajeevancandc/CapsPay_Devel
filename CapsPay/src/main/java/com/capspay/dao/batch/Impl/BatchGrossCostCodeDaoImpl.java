package com.capspay.dao.batch.Impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.batch.BatchGrossCostCodeDao;
import com.capspay.dto.batch.BatchGrossCostCodeDto;
import com.capspay.model.batch.BatchGrossCostCode;

@Repository
public class BatchGrossCostCodeDaoImpl implements BatchGrossCostCodeDao{
	
private static final Logger logger = LoggerFactory.getLogger(BatchGrossCostCodeDaoImpl.class);
	
	@PersistenceContext
	EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	

	@Override
	public List<BatchGrossCostCodeDto> getBatchGrossCostCodeList(Integer batchId) {
		logger.info("BatchGrossCostCodeDaoImpl -> getBatchGrossCostCodeList");
		List<BatchGrossCostCodeDto> batchGrossCostCodeDtoList = new ArrayList<BatchGrossCostCodeDto>();
		batchGrossCostCodeDtoList = sessionTemplate.selectList("batchGrossCostCodeSqlMap.getBatchGrossCostCodeList", batchId);
		return batchGrossCostCodeDtoList;
	}

	@Override
	public BatchGrossCostCode saveOrUpdateBatchGrossCostCode(BatchGrossCostCode batchGrossCostCode) {
		logger.info("BatchGrossCostCodeDaoImpl -> saveOrUpdateBatchGrossCostCode");
		batchGrossCostCode = entityManager.merge(batchGrossCostCode);
		return batchGrossCostCode;
	}
	
	/*@Override
	public Integer checkDuplicateBatchGrossCostCode(Integer batchId) {
		logger.info("BatchGrossCostCodeDaoImpl -> checkDuplicateBatchGrossCostCode");
		return sessionTemplate.selectOne("batchGrossCostCodeSqlMap.checkDuplicateBatchGrossCostCode", batchId);
	}	*/
		
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	

}
