package com.capspay.dao.system.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WorkStatusDao;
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

	/**
	 * to get the all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<WorkStatus> getWorkStatusComboListByDistinctStatus(
			String filterParam) {
		logger.info("WorkStatusDaoImpl -> getWorkStatusComboListByDistinctStatus");
		return  (List<WorkStatus>) entityManager.createNamedQuery(WorkStatus.GET_WORK_STATUS_COMBO_LIST).getResultList();
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}