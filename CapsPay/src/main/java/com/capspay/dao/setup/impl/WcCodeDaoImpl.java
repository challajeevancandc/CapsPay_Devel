package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.WcCodeDao;
import com.capspay.model.setup.WcCode;

/**
 * 
 * @author svangara
 * 
 */
@Repository
public class WcCodeDaoImpl implements WcCodeDao {
	private static final Logger logger = LoggerFactory.getLogger(WcCodeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcCode> getWcCodeList() {
		logger.info("WcCodeDaoImpl -> getWcCodeList");
		return (List<WcCode>) entityManager.createNamedQuery(WcCode.GET_WC_CODE_LIST).getResultList();
	}

	@Override
	public WcCode saveOrUpdateWcCode(WcCode wcCode) {
		logger.info("WcCodeDaoImpl -> saveOrUpdateWcCode");
		wcCode = entityManager.merge(wcCode);
		return wcCode;
	}

	@Override
	@SuppressWarnings("unchecked")
	public List<WcCode> getWcCodeComboList(String filterParam) {
		logger.info("WcCodeDaoImpl -> getWcCodeComboList");
		return (List<WcCode>) entityManager.createNamedQuery(WcCode.GET_WC_CODE_COMBO_LIST).getResultList();
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
