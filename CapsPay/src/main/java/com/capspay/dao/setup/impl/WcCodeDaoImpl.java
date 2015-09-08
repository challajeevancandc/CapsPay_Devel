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
 * DB layer for cf_wc_code(WcCode) table
 * 
 * @author svangara
 * 
 */
@Repository
public class WcCodeDaoImpl implements WcCodeDao {
	private static final Logger logger = LoggerFactory
			.getLogger(WcCodeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcCode> getWcCodeList() {
		logger.info("WcCodeDaoImpl -> getWcCodeList");
		return  (List<WcCode>) entityManager.createNamedQuery(WcCode.GET_WC_CODE_LIST).getResultList();
	}

	/**
	 * saving or update WcCode data to database .
	 */
	@Override
	public WcCode saveOrUpdateWcCode(WcCode wcCode) {/*
		Serializable wcCodeId = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("WcCodeDaoImpl -> saveOrUpdateWcCode");
		try {
			// To update/delete WcCode if idwcCode is already exist
			if (wcCode.getWcCodeId() != null) {
				logger.info("WcCodeDaoImpl -> Update WcCode");
				session.update(wcCode);
				wcCodeId = wcCode.getWcCodeId();
			} else { // save WcCode in case of new or copy
				logger.info("WcCodeDaoImpl -> save WcCode");
				wcCodeId = session.save(wcCode);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(WcCode.class, wcCodeId);
		WcCode wcCodeObj = (WcCode) obj;
		return wcCodeObj;
	*/
		return null;
	}

	/**
	 * to get the all WcCode combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<WcCode> getWcCodeComboList(String filterParam) {
		logger.info("WcCodeDaoImpl -> getWcCodeComboList");
		try {
			logger.info("WcCodeDaoImpl -> getWcCodeList");
			return  (List<WcCode>) entityManager.createNamedQuery(WcCode.GET_WC_CODE_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
