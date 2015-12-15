package com.capspay.dao.batch.Impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.batch.BatchFeeDao;
import com.capspay.dto.batch.BatchFeeDto;
import com.capspay.model.batch.BatchFee;

@Repository
public class BatchFeeDaoImpl implements BatchFeeDao {
	
	private static final Logger logger = LoggerFactory.getLogger(BatchFeeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<BatchFeeDto> getBatchFeeList(final Integer batchId) {
		logger.info("BatchFeeDaoImpl -> getBatchFeeList");
		return sessionTemplate.selectList("batchFeeSqlMap.getBatchFeeList", batchId);
	}

	@Override
	public BatchFee saveOrUpdateBatchFee(BatchFee batchFee) {
		logger.info("BatchFeeDaoImpl -> saveOrUpdateBatchFee");
		return entityManager.merge(batchFee);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
