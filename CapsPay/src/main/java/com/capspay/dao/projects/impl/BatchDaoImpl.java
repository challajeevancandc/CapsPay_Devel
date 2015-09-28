package com.capspay.dao.projects.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.projects.BatchDao;
import com.capspay.model.projects.Batch;

@Repository
public class BatchDaoImpl implements BatchDao {
	
	private static final Logger logger = LoggerFactory.getLogger(BatchDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	public List<Object[]> getBatchList(final Long projectId, final String batchStatus, final String batchType) {
		logger.info("BatchDaoImpl -> getBatchList");
		return null;
	}
	
	@Override
	public Batch getBatchDetailByBatchNumber(Long batchId, Integer eorId, Long clientId) {
		logger.info("BatchDaoImpl -> getBatchDetailByBatchNumber");
		return null;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
