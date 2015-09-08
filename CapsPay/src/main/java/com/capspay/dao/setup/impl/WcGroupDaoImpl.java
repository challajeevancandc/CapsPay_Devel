package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.WcGroupDao;
import com.capspay.model.setup.WcGroup;

/**
 * DB layer for cf_wc_group(WcGroup) table
 * 
 * @author svangara
 * 
 */
@Repository
public class WcGroupDaoImpl implements WcGroupDao {
	
	private static final Logger logger = LoggerFactory.getLogger(WcGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<WcGroup> getWcGroupList() {
		logger.info("WcGroupDaoImpl -> getWcGroupList");
		return  (List<WcGroup>) entityManager.createNamedQuery(WcGroup.GET_WC_GROUP_LIST).getResultList();
	}

	/**
	 * saving or update WcGroup data to database .
	 */
	@Override
	public WcGroup saveOrUpdateWcGroup(WcGroup wcGroup) {
		/*Serializable idwcGroup = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("WcGroupDaoImpl -> saveOrUpdateWcGroup");
		try {
			// To update/delete WcGroup if idwcGroup is already exist
			if (wcGroup.getWcGroupId() != null) {
				logger.info("WcGroupDaoImpl -> Update WcGroup");
				session.update(wcGroup);
				idwcGroup = wcGroup.getWcGroupId();
			} else { // save WcGroup in case of new or copy
				logger.info("WcGroupDaoImpl -> save WcGroup");
				idwcGroup = session.save(wcGroup);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(WcGroup.class, idwcGroup);
		WcGroup wcGroupObj = (WcGroup) obj;
		return wcGroupObj;*/
		return null;
	}

	/**
	 * to get the all WcGroup combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<WcGroup> getWcGroupComboList(String filterParam) {
		logger.info("WcGroupDaoImpl -> getWcGroupComboList");
		try {
			return (List<WcGroup>) entityManager.createNamedQuery(WcGroup.GET_WC_GROUP_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
